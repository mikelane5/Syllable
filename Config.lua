--[[
    Config.lua
    
    Central configuration file for Syllable.
    Contains all constants, UI dimensions, and configurable values.
]]--

local Config = {}

-- UI Dimensions
Config.UI = {
    WINDOW_WIDTH = 800,
    WINDOW_HEIGHT = 600,
    BUTTON_WIDTH_STANDARD = 120,
    BUTTON_WIDTH_WORD = 100,
    BUTTON_HEIGHT_SMALL = 30,
    BUTTON_HEIGHT_WORD = 40,
}

-- Colors (RGBA format: 0xRRGGBBAA)
Config.COLORS = {
    BUTTON_GREEN = 0x228B22FF,  -- Green for clicked/selected
    BUTTON_RED = 0xFF0000FF,     -- Red for extra words
}

-- MIDI Settings
Config.MIDI = {
    NOTE_C3 = 60,                -- MIDI note number for C3
    NOTE_LENGTH = 0.125,         -- 32nd note in quarter notes
    NOTE_VELOCITY = 96,
    DEFAULT_SPACING = 1.0,       -- 1/4 note spacing
    
    -- Text event types
    EVENT_TYPE_TEXT = 1,         -- Generic text event
    EVENT_TYPE_LYRICS = 5,       -- Lyrics event
}

-- Note spacing options (in quarter notes)
Config.NOTE_SPACINGS = {
    SIXTEENTH = 0.25,  -- 1/16 note
    EIGHTH = 0.5,      -- 1/8 note
    QUARTER = 1.0,     -- 1/4 note
    HALF = 2.0,        -- 1/2 note
}

-- Extended state keys for persistence
Config.EXTSTATE = {
    SECTION = "Syllable",
    KEY_LAST_FILE = "LastFilePath",
    KEY_LAST_PATH = "LastBrowsePath",
}

-- Animation markers
Config.ANIMATIONS = {
    {label = "Idle Realtime", marker = "[idle_realtime]"},
    {label = "Idle", marker = "[idle]"},
    {label = "Idle Intense", marker = "[idle_intense]"},
    {label = "Play", marker = "[play]"},
    {label = "Mellow", marker = "[mellow]"},
    {label = "Intense", marker = "[intense]"},
}

-- File settings
Config.FILE = {
    EXTENSION = ".txt",
    FILTER_NAME = "Select Lyrics Text File",
}

return Config