--[[
    FileManager.lua
    
    Handles all file I/O operations for lyric text files.
    Supports loading, parsing, and section management.
    
    Public Functions:
        - BrowseAndLoadFile(): Opens file dialog and loads selected file
        - ReloadCurrentFile(): Reloads the currently opened file
        - GetAllLines(): Returns array of all lines
        - GetSectionNames(): Returns array of section headers
        - GetSectionWords(sectionName): Returns words for a section
        - ParseLineByLine(callback): Iterates through lines with callback
]]--

local Config = require('Config')
local Utils = require('Utils')

local FileManager = {}

-- Current loaded file data
FileManager.currentFile = nil
FileManager.fileContent = ""
FileManager.sections = {}

--[[
    Save the last browsed directory to extended state
    
    Parameters:
        filepath (string) - Full file path
]]--
local function SaveLastBrowsePath(filepath)
    local directory = Utils.GetDirectory(filepath)
    if directory then
        reaper.SetExtState(Config.EXTSTATE.SECTION, Config.EXTSTATE.KEY_LAST_PATH, directory, true)
    end
end

--[[
    Load the last browsed directory from extended state
    
    Returns:
        string - Last directory path, or empty string
]]--
local function LoadLastBrowsePath()
    if reaper.HasExtState(Config.EXTSTATE.SECTION, Config.EXTSTATE.KEY_LAST_PATH) then
        return reaper.GetExtState(Config.EXTSTATE.SECTION, Config.EXTSTATE.KEY_LAST_PATH)
    end
    return ""
end

--[[
    Load a file from disk
    
    Parameters:
        filepath (string) - Path to file
        
    Returns:
        boolean - true if successful
]]--
local function LoadFile(filepath)
    local content, error = Utils.ReadFile(filepath)
    if not content then
        Utils.ShowError(error)
        return false
    end
    
    FileManager.fileContent = content
    FileManager.currentFile = filepath
    FileManager.ParseSections()
    
    return true
end

--[[
    Browse for and load a text file
    
    Returns:
        boolean - true if file was loaded successfully
]]--
function FileManager.BrowseAndLoadFile()
    local lastPath = LoadLastBrowsePath()
    local retval, filepath = reaper.GetUserFileNameForRead(lastPath, Config.FILE.FILTER_NAME, Config.FILE.EXTENSION)
    
    if retval and filepath then
        SaveLastBrowsePath(filepath)
        return LoadFile(filepath)
    end
    
    return false
end

--[[
    Reload the currently opened file
    
    Returns:
        boolean - true if file was reloaded successfully
]]--
function FileManager.ReloadCurrentFile()
    if not FileManager.currentFile then
        Utils.ShowError("No file currently loaded")
        return false
    end
    
    return LoadFile(FileManager.currentFile)
end

--[[
    Parse sections from file content
    Sections are defined by [section_name] headers
]]--
function FileManager.ParseSections()
    FileManager.sections = {}
    
    local currentSection = nil
    local currentWords = {}
    
    for line in FileManager.fileContent:gmatch("[^\r\n]+") do
        -- Check if line is a section header [section_name]
        local sectionName = line:match("%[([^%]]+)%]")
        
        if sectionName then
            -- Save previous section if exists
            if currentSection then
                FileManager.sections[currentSection] = currentWords
            end
            
            -- Start new section
            currentSection = sectionName
            currentWords = {}
        elseif currentSection and line:match("%S") then
            -- Add non-empty lines as words to current section
            table.insert(currentWords, Utils.Trim(line))
        end
    end
    
    -- Save last section
    if currentSection then
        FileManager.sections[currentSection] = currentWords
    end
end

--[[
    Get list of section names
    
    Returns:
        table - Array of section names (sorted alphabetically)
]]--
function FileManager.GetSectionNames()
    local names = {}
    for name, _ in pairs(FileManager.sections) do
        table.insert(names, name)
    end
    table.sort(names)
    return names
end

--[[
    Get words for a specific section
    
    Parameters:
        sectionName (string) - Name of section
        
    Returns:
        table - Array of words in section
]]--
function FileManager.GetSectionWords(sectionName)
    return FileManager.sections[sectionName] or {}
end

--[[
    Parse file line by line with callback
    
    Parameters:
        callback (function) - Called for each line with (lineNumber, lineContent)
]]--
function FileManager.ParseLineByLine(callback)
    if not FileManager.fileContent or FileManager.fileContent == "" then
        return
    end
    
    local lineNumber = 1
    for line in FileManager.fileContent:gmatch("[^\r\n]+") do
        if callback then
            callback(lineNumber, line)
        end
        lineNumber = lineNumber + 1
    end
end

--[[
    Get all lines as a table
    
    Returns:
        table - Array of all lines
]]--
function FileManager.GetAllLines()
    local lines = {}
    
    if FileManager.fileContent and FileManager.fileContent ~= "" then
        for line in FileManager.fileContent:gmatch("[^\r\n]+") do
            table.insert(lines, line)
        end
    end
    
    return lines
end

return FileManager