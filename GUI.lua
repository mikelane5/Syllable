--[[
    GUI.lua
    
    Handles all ImGui rendering for Syllable.
    Separated from main logic for better maintainability.
]]--

local ImGui = require 'imgui' '0.9.3'
local Config = require('Config')
local Utils = require('Utils')
local FileManager = require('FileManager')
local LyricManager = require('LyricManager')
local MIDIActions = require('MIDIActions')

local GUI = {}

-- Note spacing state
local noteSpacing = Config.MIDI.DEFAULT_SPACING

-- Placement mode state: "midi_only", "midi_lyric", "lyric_only"
local placementMode = "lyric_only"

--[[
    Render File Manager section
]]--
local function RenderFileManager(ctx, onFileLoaded)
    ImGui.SeparatorText(ctx, 'File Manager')
    
    -- Load button
    if ImGui.Button(ctx, 'Load', Config.UI.BUTTON_WIDTH_STANDARD, Config.UI.BUTTON_HEIGHT_SMALL) then
        if FileManager.BrowseAndLoadFile() then
            onFileLoaded()
        end
    end
    
    ImGui.SameLine(ctx)
    
    -- Reload button
    if ImGui.Button(ctx, 'Reload', Config.UI.BUTTON_WIDTH_STANDARD, Config.UI.BUTTON_HEIGHT_SMALL) then
        if FileManager.ReloadCurrentFile() then
            onFileLoaded()
        end
    end
    
    ImGui.SameLine(ctx)
    
    -- Edit button - open file in default text editor
    local hasFile = FileManager.currentFile and FileManager.currentFile ~= ""
    if not hasFile then
        ImGui.BeginDisabled(ctx)
    end
    
    if ImGui.Button(ctx, 'Edit', Config.UI.BUTTON_WIDTH_STANDARD, Config.UI.BUTTON_HEIGHT_SMALL) then
        local os = reaper.GetOS()
        if os:find("Win") then
            reaper.ExecProcess('cmd /c start "" "' .. FileManager.currentFile .. '"', 0)
        else
            reaper.ExecProcess('open "' .. FileManager.currentFile .. '"', 0)
        end
    end
    
    if not hasFile then
        ImGui.EndDisabled(ctx)
    end
    
    ImGui.Spacing(ctx)
end

--[[
    Render Navigation section
]]--
local function RenderNavigation(ctx, onSync)
    ImGui.SeparatorText(ctx, 'Navigation')
    
    -- Previous button
    if ImGui.Button(ctx, '< Previous', Config.UI.BUTTON_WIDTH_STANDARD, Config.UI.BUTTON_HEIGHT_SMALL) then
        LyricManager.PreviousLine()
        onSync()
    end
    
    ImGui.SameLine(ctx)
    
    -- Next button
    if ImGui.Button(ctx, 'Next >', Config.UI.BUTTON_WIDTH_STANDARD, Config.UI.BUTTON_HEIGHT_SMALL) then
        LyricManager.NextLine()
        onSync()
    end
    
    ImGui.SameLine(ctx)
    
    -- Jump button
    if ImGui.Button(ctx, 'Jump', Config.UI.BUTTON_WIDTH_STANDARD, Config.UI.BUTTON_HEIGHT_SMALL) then
        local firstUnplacedLine = LyricManager.FindFirstUnplacedLine()
        if firstUnplacedLine then
            LyricManager.currentLineNumber = firstUnplacedLine
        else
            Utils.ShowInfo("All words have been placed!")
        end
    end
    
    ImGui.SameLine(ctx)
    
    -- Refresh button
    if ImGui.Button(ctx, 'Refresh', Config.UI.BUTTON_WIDTH_STANDARD, Config.UI.BUTTON_HEIGHT_SMALL) then
        onSync()
    end
    
    ImGui.Spacing(ctx)
end

--[[
    Render word buttons for current line
]]--
local function RenderWordButtons(ctx)
    ImGui.Text(ctx, string.format('Line %d of %d', LyricManager.currentLineNumber, LyricManager.totalLines))
    
    local words = LyricManager.GetCurrentWords()
    local extraWords = LyricManager.GetExtraWordsForLine(LyricManager.currentLineNumber)
    
    local availWidth = ImGui.GetContentRegionAvail(ctx)
    local buttonWidth = Config.UI.BUTTON_WIDTH_WORD
    local styleSpacingX = ImGui.GetStyleVar(ctx, ImGui.StyleVar_ItemSpacing)
    local lineWidth = 0
    
    -- Helper function to fix display of Unicode apostrophes and quotes
    local function FixApostrophe(text)
        -- Replace various Unicode apostrophes and quotes with ASCII equivalents
        -- This is only for display - the original text is preserved in MIDI
        text = text:gsub("\226\128\153", "'")  -- U+2019 RIGHT SINGLE QUOTATION MARK
        text = text:gsub("\226\128\152", "'")  -- U+2018 LEFT SINGLE QUOTATION MARK
        text = text:gsub("\226\128\153", "'")  -- U+2019 (alternate encoding)
        text = text:gsub("\194\146", "'")      -- Windows CP1252 encoding
        text = text:gsub("\xe2\x80\x99", "'")  -- UTF-8 encoding of '
        text = text:gsub("'", "'")             -- Fallback pattern
        text = text:gsub("'", "'")             -- Fallback pattern
        text = text:gsub("'", "'")             -- Fallback pattern
        return text
    end
    
    -- Render regular lyric words
    for i, word in ipairs(words) do
        local isClicked = LyricManager.IsWordClicked(LyricManager.currentLineNumber, i)
        local buttonWidthWithSpacing = buttonWidth + (i > 1 and styleSpacingX or 0)
        
        -- Wrap to new line if needed
        if i > 1 and lineWidth + buttonWidthWithSpacing > availWidth then
            lineWidth = 0
        elseif i > 1 then
            ImGui.SameLine(ctx)
        end
        
        -- Green button if clicked
        if isClicked then
            ImGui.PushStyleColor(ctx, ImGui.Col_Button, Config.COLORS.BUTTON_GREEN)
        end
        
        -- Display word with fixed apostrophe, but place original word
        local displayWord = FixApostrophe(word)
        if ImGui.Button(ctx, displayWord .. '##word' .. i, buttonWidth, Config.UI.BUTTON_HEIGHT_WORD) then
            if MIDIActions.PlaceWord(word, noteSpacing, placementMode) then  -- Use original word for MIDI
                LyricManager.MarkWordClicked(LyricManager.currentLineNumber, i)
            end
        end
        
        if isClicked then
            ImGui.PopStyleColor(ctx)
        end
        
        lineWidth = lineWidth + buttonWidthWithSpacing
    end
    
    -- Render extra words (red buttons)
    for i, word in ipairs(extraWords) do
        local buttonWidthWithSpacing = buttonWidth + styleSpacingX
        
        if lineWidth + buttonWidthWithSpacing > availWidth then
            lineWidth = 0
        else
            ImGui.SameLine(ctx)
        end
        
        ImGui.PushStyleColor(ctx, ImGui.Col_Button, Config.COLORS.BUTTON_RED)
        local displayWord = FixApostrophe(word)
        ImGui.Button(ctx, displayWord .. '##extra' .. i, buttonWidth, Config.UI.BUTTON_HEIGHT_WORD)
        ImGui.PopStyleColor(ctx)
        
        lineWidth = lineWidth + buttonWidthWithSpacing
    end
    
    ImGui.Spacing(ctx)
end

--[[
    Render Playback Speed and Note / Lyric Placement Options section
]]--
local function RenderPlaybackSpeed(ctx)
    ImGui.SeparatorText(ctx, 'Playback Speed and Note / Lyric Placement Options')
    
    -- Get current playback speed from extended state or default to 1.0
    local speedStr = reaper.GetExtState('Syllable', 'playback_speed')
    local currentSpeed = (speedStr and speedStr ~= '') and tonumber(speedStr) or 1.0
    
    -- 0.5 button
    local is05Speed = math.abs(currentSpeed - 0.5) < 0.01
    if is05Speed then
        ImGui.PushStyleColor(ctx, ImGui.Col_Button, Config.COLORS.BUTTON_GREEN)
    end
    
    if ImGui.Button(ctx, '0.5', Config.UI.BUTTON_WIDTH_STANDARD, Config.UI.BUTTON_HEIGHT_SMALL) then
        reaper.CSurf_OnPlayRateChange(0.5)
        reaper.SetExtState('Syllable', 'playback_speed', '0.5', true)
    end
    
    if is05Speed then
        ImGui.PopStyleColor(ctx)
    end
    
    ImGui.SameLine(ctx)
    
    -- 1.0 button
    local is10Speed = math.abs(currentSpeed - 1.0) < 0.01
    if is10Speed then
        ImGui.PushStyleColor(ctx, ImGui.Col_Button, Config.COLORS.BUTTON_GREEN)
    end
    
    if ImGui.Button(ctx, '1.0', Config.UI.BUTTON_WIDTH_STANDARD, Config.UI.BUTTON_HEIGHT_SMALL) then
        reaper.CSurf_OnPlayRateChange(1.0)
        reaper.SetExtState('Syllable', 'playback_speed', '1.0', true)
    end
    
    if is10Speed then
        ImGui.PopStyleColor(ctx)
    end
    
    ImGui.SameLine(ctx)
    
    -- Placement mode buttons
    local modes = {
        {label = 'MIDI only',    value = 'midi_only'},
        {label = 'MIDI + Lyric', value = 'midi_lyric'},
        {label = 'Lyric Only',   value = 'lyric_only'},
    }
    
    for _, mode in ipairs(modes) do
        local isActive = placementMode == mode.value
        if isActive then
            ImGui.PushStyleColor(ctx, ImGui.Col_Button, Config.COLORS.BUTTON_GREEN)
        else
            ImGui.PushStyleColor(ctx, ImGui.Col_Button, Config.COLORS.BUTTON_RED)
        end
        
        if ImGui.Button(ctx, mode.label, Config.UI.BUTTON_WIDTH_STANDARD, Config.UI.BUTTON_HEIGHT_SMALL) then
            placementMode = mode.value
        end
        
        ImGui.PopStyleColor(ctx)
        ImGui.SameLine(ctx)
    end
    
    ImGui.Spacing(ctx)
end

--[[
    Render Bulk Insert section
]]--
local function RenderBulkInsert(ctx)
    ImGui.SeparatorText(ctx, 'Bulk Insert')
    
    -- Note spacing buttons
    local spacings = {
        {label = '1/16', value = Config.NOTE_SPACINGS.SIXTEENTH},
        {label = '1/8', value = Config.NOTE_SPACINGS.EIGHTH},
        {label = '1/4', value = Config.NOTE_SPACINGS.QUARTER},
        {label = '1/2', value = Config.NOTE_SPACINGS.HALF},
    }
    
    for i, spacing in ipairs(spacings) do
        if i > 1 then ImGui.SameLine(ctx) end
        
        local isSelected = noteSpacing == spacing.value
        if isSelected then
            ImGui.PushStyleColor(ctx, ImGui.Col_Button, Config.COLORS.BUTTON_GREEN)
        end
        
        if ImGui.Button(ctx, spacing.label, Config.UI.BUTTON_WIDTH_STANDARD, Config.UI.BUTTON_HEIGHT_SMALL) then
            noteSpacing = spacing.value
        end
        
        if isSelected then
            ImGui.PopStyleColor(ctx)
        end
    end
    
    ImGui.SameLine(ctx)
    
    -- Insert All button
    if ImGui.Button(ctx, 'Insert All', Config.UI.BUTTON_WIDTH_STANDARD, Config.UI.BUTTON_HEIGHT_SMALL) then
        local words = LyricManager.GetCurrentWords()
        local currentLine = LyricManager.currentLineNumber
        local placedAny = false
        
        for i, word in ipairs(words) do
            if not LyricManager.IsWordClicked(currentLine, i) then
                if MIDIActions.PlaceWord(word, noteSpacing, placementMode) then
                    LyricManager.MarkWordClicked(currentLine, i)
                    placedAny = true
                end
            end
        end
        
        if not placedAny then
            Utils.ShowInfo("All words on this line have already been placed!")
        end
    end
    
    ImGui.Spacing(ctx)
end

--[[
    Render Lyric Types, Add Slide, and Timeline Selection section
]]--
local function RenderLyricType(ctx)
    ImGui.SeparatorText(ctx, 'Lyric Types, Add Slide, and Timeline Selection')
    
    -- Pitched button
    if ImGui.Button(ctx, 'Pitched', Config.UI.BUTTON_WIDTH_STANDARD, Config.UI.BUTTON_HEIGHT_SMALL) then
        MIDIActions.ModifySelectedLyrics("")
    end
    
    ImGui.SameLine(ctx)
    
    -- Non-Pitched # button
    if ImGui.Button(ctx, 'Non-Pitched #', Config.UI.BUTTON_WIDTH_STANDARD, Config.UI.BUTTON_HEIGHT_SMALL) then
        MIDIActions.ModifySelectedLyrics("#")
    end
    
    ImGui.SameLine(ctx)
    
    -- Non-Pitched ^ button
    if ImGui.Button(ctx, 'Non-Pitched ^', Config.UI.BUTTON_WIDTH_STANDARD, Config.UI.BUTTON_HEIGHT_SMALL) then
        MIDIActions.ModifySelectedLyrics("^")
    end
    
    ImGui.SameLine(ctx)
    
    -- Add Slide + button
    if ImGui.Button(ctx, 'Add Slide +', Config.UI.BUTTON_WIDTH_STANDARD, Config.UI.BUTTON_HEIGHT_SMALL) then
        MIDIActions.PlaceSlide()
    end
    
    ImGui.SameLine(ctx)
    
    -- Create Selection button
    if ImGui.Button(ctx, 'Create Selection', Config.UI.BUTTON_WIDTH_STANDARD, Config.UI.BUTTON_HEIGHT_SMALL) then
        MIDIActions.CreateTimelineSelection()
    end
    
    ImGui.Spacing(ctx)
end

--[[
    Render Character Animation section
]]--
local function RenderCharacterAnimation(ctx)
    ImGui.SeparatorText(ctx, 'Character Animation Text Events')
    
    -- Single row: Idle Realtime, Idle, Idle Intense, Play, Mellow, Intense
    for i, anim in ipairs({Config.ANIMATIONS[1], Config.ANIMATIONS[2], Config.ANIMATIONS[3], Config.ANIMATIONS[4], Config.ANIMATIONS[5], Config.ANIMATIONS[6]}) do
        if i > 1 then ImGui.SameLine(ctx) end
        
        if ImGui.Button(ctx, anim.label, Config.UI.BUTTON_WIDTH_STANDARD, Config.UI.BUTTON_HEIGHT_SMALL) then
            MIDIActions.PlaceAnimationMarker(anim.marker)
        end
    end
end

--[[
    Main render function
    
    Parameters:
        ctx - ImGui context
        onFileLoaded (function) - Callback when file is loaded
        onSync (function) - Callback to sync with MIDI
        
    Returns:
        boolean - Window is open
]]--
function GUI.Render(ctx, onFileLoaded, onSync)
    ImGui.SetNextWindowSize(ctx, Config.UI.WINDOW_WIDTH, Config.UI.WINDOW_HEIGHT, ImGui.Cond_Always)
    local visible, open = ImGui.Begin(ctx, 'Syllable - PART_VOCALS Tools', true, ImGui.WindowFlags_NoDocking)
    
    if visible then
        RenderFileManager(ctx, onFileLoaded)
        
        if FileManager.currentFile and LyricManager.totalLines > 0 then
            -- Show current file path
            ImGui.PushTextWrapPos(ctx, 0)
            ImGui.Text(ctx, 'Current file: ' .. FileManager.currentFile)
            ImGui.PopTextWrapPos(ctx)
            ImGui.Spacing(ctx)
            ImGui.Spacing(ctx)
            
            RenderNavigation(ctx, onSync)
            RenderWordButtons(ctx)
            RenderLyricType(ctx)
            RenderPlaybackSpeed(ctx)
            RenderBulkInsert(ctx)
            RenderCharacterAnimation(ctx)
            
        elseif FileManager.currentFile then
            ImGui.Text(ctx, 'File loaded but no lines found.')
        else
            ImGui.TextDisabled(ctx, 'No file loaded')
        end
        
        ImGui.End(ctx)
    end
    
    return open
end

return GUI