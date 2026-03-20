--[[
    Syllable - PART_VOCALS Tools
    
    Main entry point for the Syllable lyric-to-MIDI mapper.
    
    A tool for placing lyric text events and MIDI notes in REAPER,
    designed for PART_VOCALS workflows.
    
    Features:
        - Load lyrics from text files
        - Place words as MIDI notes with text events
        - Adjustable note spacing (1/16, 1/8, 1/4, 1/2)
        - Mark lyrics as pitched/non-pitched
        - Add slide markers
        - Place character animation markers
        - Track placed vs unplaced words
        - Detect extra MIDI lyrics not in text file
    
    Author: [Your Name]
    Version: 1.0
    Date: 2025
]]--

-- Setup module paths
package.path = reaper.ImGui_GetBuiltinPath() .. '/?.lua'
package.path = reaper.GetResourcePath() .. "/Scripts/Syllable/?.lua;" .. package.path

-- Load ImGui
local ImGui = require 'imgui' '0.9.3'
local ctx = ImGui.CreateContext('Syllable')

-- Load modules
local Config = require('Config')
local Utils = require('Utils')
local FileManager = require('FileManager')
local LyricManager = require('LyricManager')
local MIDIActions = require('MIDIActions')
local GUI = require('GUI')

--[[
    Sync lyrics with MIDI take
    Scans MIDI take for existing lyric events and marks words as placed
]]--
local function SyncWithMIDITake()
    local track, take = MIDIActions.GetActiveMIDITrack()
    if not take then return end
    
    -- Reset tracking
    LyricManager.ResetClickedWords()
    
    -- Get all lyric text events from MIDI
    local _, _, _, textsyxevtcnt = reaper.MIDI_CountEvts(take)
    
    local midiWords = {}
    for i = 0, textsyxevtcnt - 1 do
        local _, _, _, ppqpos, eventType, msg = reaper.MIDI_GetTextSysexEvt(take, i)
        if eventType == Config.MIDI.EVENT_TYPE_LYRICS and msg and msg ~= "" then
            -- Strip trailing # or ^ for comparison (but keep original for display)
            local wordForComparison = msg:gsub("[#^]$", "")
            table.insert(midiWords, {word = msg, compareWord = wordForComparison, ppq = ppqpos})
        end
    end
    
    -- Sort by position
    table.sort(midiWords, function(a, b) return a.ppq < b.ppq end)
    
    -- Build lyrics word list
    local lyricsWords = {}
    for lineNum = 1, LyricManager.totalLines do
        local line = LyricManager.allLines[lineNum]
        local wordIndex = 1
        for word in line:gmatch("%S+") do
            table.insert(lyricsWords, {word = word, line = lineNum, index = wordIndex})
            wordIndex = wordIndex + 1
        end
    end
    
    -- Match MIDI words to lyrics
    local lyricIndex = 1
    local lastMatchedLine = 1
    
    for midiIndex = 1, #midiWords do
        local midiWord = midiWords[midiIndex]
        local matched = false
        
        -- Try to find this MIDI word starting from current lyric position
        local tempLyricIndex = lyricIndex
        while tempLyricIndex <= #lyricsWords do
            local lyricWord = lyricsWords[tempLyricIndex]
            
            -- Compare using stripped version (without # or ^)
            if midiWord.compareWord == lyricWord.word then
                -- Match found
                LyricManager.MarkWordClicked(lyricWord.line, lyricWord.index)
                lyricIndex = tempLyricIndex + 1  -- Advance past this match
                lastMatchedLine = lyricWord.line  -- Track which line we just matched
                matched = true
                break
            else
                -- No match, try next lyric word
                tempLyricIndex = tempLyricIndex + 1
            end
        end
        
        if not matched then
            -- MIDI word not found in lyrics - it's an extra word
            -- Assign to the line of the last successfully matched word
            -- Use original word (with # or ^) for display
            LyricManager.MarkWordAsExtra(midiWord.word, lastMatchedLine)
        end
    end
end

--[[
    Save last file path to extended state
]]--
local function SaveLastFilePath(filepath)
    reaper.SetExtState(Config.EXTSTATE.SECTION, Config.EXTSTATE.KEY_LAST_FILE, filepath, true)
end

--[[
    Load last file path from extended state
]]--
local function LoadLastFilePath()
    if reaper.HasExtState(Config.EXTSTATE.SECTION, Config.EXTSTATE.KEY_LAST_FILE) then
        return reaper.GetExtState(Config.EXTSTATE.SECTION, Config.EXTSTATE.KEY_LAST_FILE)
    end
    return ""
end

--[[
    Initialize application on startup
    Loads last opened file if available
]]--
local function Initialize()
    local lastFile = LoadLastFilePath()
    
    if lastFile ~= "" and Utils.FileExists(lastFile) then
        local content, error = Utils.ReadFile(lastFile)
        if content then
            FileManager.fileContent = content
            FileManager.currentFile = lastFile
            FileManager.ParseSections()
            
            local lines = FileManager.GetAllLines()
            LyricManager.Initialize(lines)
            SyncWithMIDITake()
        end
    end
end

--[[
    File loaded callback
    Called when a file is successfully loaded
]]--
local function OnFileLoaded()
    SaveLastFilePath(FileManager.currentFile)
    local lines = FileManager.GetAllLines()
    LyricManager.Initialize(lines)
    SyncWithMIDITake()
end

--[[
    Main GUI loop
]]--
local function Loop()
    local open = GUI.Render(ctx, OnFileLoaded, SyncWithMIDITake)
    
    if open then
        reaper.defer(Loop)
    end
end

-- Initialize and start
Initialize()
reaper.defer(Loop)