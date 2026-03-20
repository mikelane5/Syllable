--[[
    Utils.lua
    
    Utility functions and helpers for Syllable.
    Provides common operations like error handling, file checks, and UI helpers.
]]--

local Utils = {}

--[[
    Show an error message dialog
    
    Parameters:
        message (string) - Error message to display
]]--
function Utils.ShowError(message)
    reaper.ShowMessageBox(message, "Error", 0)
end

--[[
    Show an info message dialog
    
    Parameters:
        message (string) - Info message to display
]]--
function Utils.ShowInfo(message)
    reaper.ShowMessageBox(message, "Info", 0)
end

--[[
    Check if a file exists
    
    Parameters:
        path (string) - File path to check
        
    Returns:
        boolean - true if file exists and is readable
]]--
function Utils.FileExists(path)
    if not path or path == "" then
        return false
    end
    
    local file = io.open(path, "r")
    if file then
        file:close()
        return true
    end
    return false
end

--[[
    Read entire file contents
    
    Parameters:
        path (string) - File path to read
        
    Returns:
        string|nil - File contents, or nil if failed
        string|nil - Error message if failed
]]--
function Utils.ReadFile(path)
    local file = io.open(path, "r")
    if not file then
        return nil, "Failed to open file: " .. path
    end
    
    local content = file:read("*all")
    file:close()
    return content, nil
end

--[[
    Safely execute a function with error handling
    
    Parameters:
        func (function) - Function to execute
        errorMessage (string) - Message to show on error
        
    Returns:
        boolean - true if successful
        any - Return value from function if successful
]]--
function Utils.SafeExecute(func, errorMessage)
    local success, result = pcall(func)
    if not success then
        Utils.ShowError((errorMessage or "Operation failed") .. "\n" .. tostring(result))
        return false, nil
    end
    return true, result
end

--[[
    Get directory from full file path
    
    Parameters:
        filepath (string) - Full file path
        
    Returns:
        string|nil - Directory path
]]--
function Utils.GetDirectory(filepath)
    return filepath:match("(.+)[/\\]")
end

--[[
    Trim whitespace from string
    
    Parameters:
        str (string) - String to trim
        
    Returns:
        string - Trimmed string
]]--
function Utils.Trim(str)
    return str:match("^%s*(.-)%s*$")
end

return Utils