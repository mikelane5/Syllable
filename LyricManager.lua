--[[
    LyricManager.lua
    
    Manages current line and word states for the lyric display.
    Tracks which words have been placed and handles navigation.
    
    Public Functions:
        - Initialize(lines): Initialize with lyrics lines
        - GetCurrentLine(): Get text of current line
        - GetCurrentWords(): Get words array for current line
        - GetExtraWordsForLine(lineNumber): Get extra MIDI words for line
        - NextLine(): Navigate to next line
        - PreviousLine(): Navigate to previous line
        - MarkWordClicked(lineNumber, wordIndex): Mark word as placed
        - IsWordClicked(lineNumber, wordIndex): Check if word is placed
        - MarkWordAsExtra(word, lineNumber): Mark word as extra (not in lyrics)
        - ResetClickedWords(): Reset all clicked/extra word tracking
        - FindFirstUnplacedLine(): Find first line with unplaced words
]]--

local LyricManager = {}

-- State
LyricManager.currentLineNumber = 1
LyricManager.totalLines = 0
LyricManager.allLines = {}
LyricManager.clickedWords = {}  -- Track which words have been placed
LyricManager.extraWords = {}    -- Track extra words in MIDI (not in lyrics)

--[[
    Initialize from loaded file
    
    Parameters:
        lines (table) - Array of lyric lines
]]--
function LyricManager.Initialize(lines)
    LyricManager.allLines = lines
    LyricManager.totalLines = #lines
    LyricManager.currentLineNumber = 1
    LyricManager.clickedWords = {}
    LyricManager.extraWords = {}
end

--[[
    Get current line text
    
    Returns:
        string - Text of current line
]]--
function LyricManager.GetCurrentLine()
    if LyricManager.currentLineNumber > 0 and LyricManager.currentLineNumber <= LyricManager.totalLines then
        return LyricManager.allLines[LyricManager.currentLineNumber]
    end
    return ""
end

--[[
    Split current line into words
    
    Returns:
        table - Array of words from current line
]]--
function LyricManager.GetCurrentWords()
    local line = LyricManager.GetCurrentLine()
    local words = {}
    
    for word in line:gmatch("%S+") do
        table.insert(words, word)
    end
    
    return words
end

--[[
    Get extra words for a specific line
    Extra words are MIDI lyrics that don't match the text file
    
    Parameters:
        lineNumber (number) - Line number
        
    Returns:
        table - Array of extra words for this line
]]--
function LyricManager.GetExtraWordsForLine(lineNumber)
    return LyricManager.extraWords[lineNumber] or {}
end

--[[
    Navigate to next line
]]--
function LyricManager.NextLine()
    if LyricManager.currentLineNumber < LyricManager.totalLines then
        LyricManager.currentLineNumber = LyricManager.currentLineNumber + 1
    end
end

--[[
    Navigate to previous line
]]--
function LyricManager.PreviousLine()
    if LyricManager.currentLineNumber > 1 then
        LyricManager.currentLineNumber = LyricManager.currentLineNumber - 1
    end
end

--[[
    Mark word as clicked/placed
    
    Parameters:
        lineNumber (number) - Line number
        wordIndex (number) - Word index within line
]]--
function LyricManager.MarkWordClicked(lineNumber, wordIndex)
    local key = lineNumber .. "_" .. wordIndex
    LyricManager.clickedWords[key] = true
end

--[[
    Check if word has been clicked/placed
    
    Parameters:
        lineNumber (number) - Line number
        wordIndex (number) - Word index within line
        
    Returns:
        boolean - true if word has been placed
]]--
function LyricManager.IsWordClicked(lineNumber, wordIndex)
    local key = lineNumber .. "_" .. wordIndex
    return LyricManager.clickedWords[key] == true
end

--[[
    Mark word as extra (exists in MIDI but not in lyrics)
    
    Parameters:
        word (string) - The word text
        lineNumber (number) - Line number to associate with
]]--
function LyricManager.MarkWordAsExtra(word, lineNumber)
    if not LyricManager.extraWords[lineNumber] then
        LyricManager.extraWords[lineNumber] = {}
    end
    table.insert(LyricManager.extraWords[lineNumber], word)
end

--[[
    Reset all clicked and extra word tracking
]]--
function LyricManager.ResetClickedWords()
    LyricManager.clickedWords = {}
    LyricManager.extraWords = {}
end

--[[
    Find first line with unplaced words
    
    Returns:
        number|nil - Line number of first unplaced line, or nil if all placed
]]--
function LyricManager.FindFirstUnplacedLine()
    for lineNum = 1, LyricManager.totalLines do
        local line = LyricManager.allLines[lineNum]
        local wordIndex = 1
        
        for word in line:gmatch("%S+") do
            if not LyricManager.IsWordClicked(lineNum, wordIndex) then
                return lineNum
            end
            wordIndex = wordIndex + 1
        end
    end
    
    return nil
end

return LyricManager