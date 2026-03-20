--[[
    MIDIActions.lua
    
    Handles all MIDI operations including note placement,
    text event creation, and lyric modification.
    
    Public Functions:
        - GetActiveMIDITrack(): Get active MIDI editor track/take
        - PlaceWord(word, spacing): Place lyric word with MIDI note
        - PlaceSlide(): Place slide marker "+"
        - PlaceAnimationMarker(markerText): Place animation text event
        - ModifySelectedLyrics(suffix): Modify selected lyric text events
]]--

local Config = require('Config')
local Utils = require('Utils')

local MIDIActions = {}

-- Allowed track names for MIDI operations
local ALLOWED_TRACKS = {
    ["PART VOCALS"] = true,
    ["HARM1"] = true,
    ["HARM2"] = true,
    ["HARM3"] = true,
}

--[[
    Check if track name is allowed for MIDI operations
    
    Parameters:
        track - REAPER track object
        
    Returns:
        boolean - true if track is allowed
        string - track name
]]--
local function IsTrackAllowed(track)
    if not track then return false, "" end
    
    local _, trackName = reaper.GetTrackName(track)
    
    if ALLOWED_TRACKS[trackName] then
        return true, trackName
    end
    
    return false, trackName
end

--[[
    Get active MIDI track and take
    
    Returns:
        track|nil - Active MIDI track
        take|nil - Active MIDI take
]]--
function MIDIActions.GetActiveMIDITrack()
    local midiEditor = reaper.MIDIEditor_GetActive()
    if not midiEditor then return nil, nil end
    
    local take = reaper.MIDIEditor_GetTake(midiEditor)
    if not take then return nil, nil end
    
    local item = reaper.GetMediaItemTake_Item(take)
    if not item then return nil, nil end
    
    local track = reaper.GetMediaItemTrack(item)
    
    -- Validate track is allowed
    local isAllowed, trackName = IsTrackAllowed(track)
    if not isAllowed then
        Utils.ShowError("MIDI operations only allowed on:\nPART VOCALS, HARM1, HARM2, HARM3\n\nCurrent track: " .. trackName)
        return nil, nil
    end
    
    return track, take
end

--[[
    Add MIDI note at specific position
    
    Parameters:
        take - MIDI take
        noteNumber (number) - MIDI note number
        velocity (number) - Note velocity
        length (number) - Note length in quarter notes
        positionQN (number) - Position in quarter notes
        
    Returns:
        boolean - true if successful
]]--
local function AddNoteAtPosition(take, noteNumber, velocity, length, positionQN)
    if not take then return false end
    
    local startPPQ = reaper.MIDI_GetPPQPosFromProjQN(take, positionQN)
    local endPosQN = positionQN + length
    local endPPQ = reaper.MIDI_GetPPQPosFromProjQN(take, endPosQN)
    
    reaper.MIDI_InsertNote(take, true, false, startPPQ, endPPQ, 0, noteNumber, velocity, false)
    
    return true
end

--[[
    Add text event at specific position
    
    Parameters:
        take - MIDI take
        text (string) - Text content
        positionQN (number) - Position in quarter notes
        eventType (number) - MIDI text event type (1=text, 5=lyrics)
        
    Returns:
        boolean - true if successful
]]--
local function AddTextEventAtPosition(take, text, positionQN, eventType)
    if not take then return false end
    
    local positionPPQ = reaper.MIDI_GetPPQPosFromProjQN(take, positionQN)
    reaper.MIDI_InsertTextSysexEvt(take, true, false, positionPPQ, eventType or Config.MIDI.EVENT_TYPE_LYRICS, text)
    
    return true
end

--[[
    Move edit cursor forward
    
    Parameters:
        spacing (number) - Amount to advance in quarter notes
]]--
local function AdvanceCursor(spacing)
    local currentPos = reaper.GetCursorPosition()
    local currentPosQN = reaper.TimeMap2_timeToQN(0, currentPos)
    local newPosQN = currentPosQN + spacing
    local newPos = reaper.TimeMap2_QNToTime(0, newPosQN)
    reaper.SetEditCurPos(newPos, true, false)
end

--[[
    Place lyric word with MIDI note and/or text event
    
    Parameters:
        word (string) - Lyric word to place
        spacing (number) - Spacing to next word in quarter notes
        mode (string) - Placement mode: "midi_only", "midi_lyric", or "lyric_only"
        
    Returns:
        boolean - true if successful
]]--
function MIDIActions.PlaceWord(word, spacing, mode)
    local track, take = MIDIActions.GetActiveMIDITrack()
    
    if not track or not take then
        Utils.ShowError("No active MIDI editor or track!")
        return false
    end
    
    -- Default to midi_lyric if mode not specified
    mode = mode or "midi_lyric"
    
    reaper.Undo_BeginBlock()
    
    -- Get current cursor position
    local cursorTime = reaper.GetCursorPosition()
    local cursorQN = reaper.TimeMap2_timeToQN(0, cursorTime)
    
    -- Place MIDI note if mode requires it
    if mode == "midi_only" or mode == "midi_lyric" then
        AddNoteAtPosition(take, Config.MIDI.NOTE_C3, Config.MIDI.NOTE_VELOCITY, Config.MIDI.NOTE_LENGTH, cursorQN)
    end
    
    -- Place lyric text event if mode requires it
    if mode == "lyric_only" or mode == "midi_lyric" then
        AddTextEventAtPosition(take, word, cursorQN, Config.MIDI.EVENT_TYPE_LYRICS)
    end
    
    -- Advance cursor by spacing amount
    AdvanceCursor(spacing)
    
    reaper.MIDI_Sort(take)
    reaper.UpdateArrange()
    
    reaper.Undo_EndBlock("Place Lyric: " .. word, -1)
    
    return true
end

--[[
    Place slide marker "+" at playhead
    
    Returns:
        boolean - true if successful
]]--
function MIDIActions.PlaceSlide()
    local track, take = MIDIActions.GetActiveMIDITrack()
    
    if not track or not take then
        Utils.ShowError("No active MIDI editor or track!")
        return false
    end
    
    reaper.Undo_BeginBlock()
    
    local cursorTime = reaper.GetCursorPosition()
    local cursorQN = reaper.TimeMap2_timeToQN(0, cursorTime)
    
    -- Place lyric text event (no MIDI note)
    AddTextEventAtPosition(take, "+", cursorQN, Config.MIDI.EVENT_TYPE_LYRICS)
    
    reaper.MIDI_Sort(take)
    reaper.UpdateArrange()
    
    reaper.Undo_EndBlock("Place Slide +", -1)
    
    return true
end

--[[
    Place animation marker at playhead
    
    Parameters:
        markerText (string) - Animation marker text (e.g., "[idle]")
        
    Returns:
        boolean - true if successful
]]--
function MIDIActions.PlaceAnimationMarker(markerText)
    local track, take = MIDIActions.GetActiveMIDITrack()
    
    if not track or not take then
        Utils.ShowError("No active MIDI editor or track!")
        return false
    end
    
    reaper.Undo_BeginBlock()
    
    local cursorTime = reaper.GetCursorPosition()
    local cursorQN = reaper.TimeMap2_timeToQN(0, cursorTime)
    
    -- Place generic text event (not lyrics, no MIDI note)
    AddTextEventAtPosition(take, markerText, cursorQN, Config.MIDI.EVENT_TYPE_TEXT)
    
    reaper.MIDI_Sort(take)
    reaper.UpdateArrange()
    
    reaper.Undo_EndBlock("Place Animation: " .. markerText, -1)
    
    return true
end

--[[
    Modify selected lyric text events by adding/removing suffixes
    
    Parameters:
        suffix (string) - Suffix to add ("", "#", or "^")
        
    Returns:
        boolean - true if any events were modified
]]--
function MIDIActions.ModifySelectedLyrics(suffix)
    local track, take = MIDIActions.GetActiveMIDITrack()
    
    if not track or not take then
        Utils.ShowError("No active MIDI editor or track!")
        return false
    end
    
    reaper.Undo_BeginBlock()
    
    local _, notecnt, ccevtcnt, textsyxevtcnt = reaper.MIDI_CountEvts(take)
    local modifiedCount = 0
    
    -- Iterate backwards to avoid index issues
    for i = textsyxevtcnt - 1, 0, -1 do
        local retval, selected, muted, ppqpos, eventType, msg = reaper.MIDI_GetTextSysexEvt(take, i)
        
        -- Only process selected Lyrics events (type 5)
        if selected and eventType == Config.MIDI.EVENT_TYPE_LYRICS then
            local newMsg = msg
            
            -- Remove existing # or ^ suffix
            newMsg = newMsg:gsub("#$", "")
            newMsg = newMsg:gsub("%^$", "")
            
            -- Add new suffix if specified
            if suffix ~= "" then
                newMsg = newMsg .. suffix
            end
            
            -- Update the text event
            reaper.MIDI_SetTextSysexEvt(take, i, selected, muted, ppqpos, eventType, newMsg)
            modifiedCount = modifiedCount + 1
        end
    end
    
    if modifiedCount == 0 then
        Utils.ShowInfo("No lyric text events selected!")
    end
    
    reaper.MIDI_Sort(take)
    reaper.UpdateArrange()
    
    reaper.Undo_EndBlock("Modify Lyric Type: " .. modifiedCount .. " events", -1)
    
    return modifiedCount > 0
end

--[[
    Create a timeline selection matching the current MIDI editor visible range.
    Uses the state chunk to read the MIDI editor's actual scroll/zoom position,
    falling back to the media item's boundaries if parsing fails.

    Returns:
        boolean - true if successful
]]--
--[[
    Create a timeline selection spanning one measure before and one measure after
    the MIDI editor's current scroll position, using js_ReaScriptAPI.

    Returns:
        boolean - true if successful
]]--
--[[
    Create a timeline selection of 2 measures starting from the nearest measure
    boundary at the current project cursor position.

    Returns:
        boolean - true if successful
]]--
function MIDIActions.CreateTimelineSelection()
    local cursorTime = reaper.GetCursorPosition()

    -- Get beats per measure at cursor position using time signature
    local _, _, _, _, timesig_num = reaper.TimeMap2_timeToBeats(0, cursorTime)
    local beatsPerMeasure = timesig_num or 4

    -- Convert cursor to QN, select 2 measures forward
    local cursorQN = reaper.TimeMap2_timeToQN(0, cursorTime)
    local endQN    = cursorQN + (beatsPerMeasure * 2)

    local selStart = cursorTime
    local selEnd   = reaper.TimeMap2_QNToTime(0, endQN)

    reaper.GetSet_LoopTimeRange(true, false, selStart, selEnd, false)
    return true
end

return MIDIActions
