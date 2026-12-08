-- Lua 5.1, the version of the 3.3.5a client.
std = "lua51"
exclude_files = { ".luarocks", "lua_modules" }

-- Most of the code is the original addon's. Its style is not ours to change,
-- so style-only warnings are off: long lines, unused arguments (event handlers
-- keep their full signature), unused or unread locals, shadowed upvalues and
-- empty branches. What stays on is what catches real bugs: misspelled or
-- undeclared globals, and code that does not parse.
max_line_length = false
ignore = {
    "211", -- unused local variable
    "212", -- unused argument
    "221", -- local variable accessed but never set
    "231", -- local variable set but never accessed
    "421", -- shadowing a local variable (1.0.0)
    "431", -- shadowing an upvalue (1.0.0)
    "432", -- shadowing an upvalue argument
    "542", -- empty if branch
}

-- What the addon defines or changes for the game.
globals = {
    "ColorPickerFrame",
    "FruitPlates",
    "FruitPlatesDB",
    "SLASH_FRUITPLATES1",
    "SLASH_FRUITPLATES2",
    "SlashCmdList",
}

-- Game API and constants the addon reads.
read_globals = {
    "COMBATLOG_OBJECT_REACTION_FRIENDLY",
    "COMBATLOG_OBJECT_REACTION_HOSTILE",
    "CUSTOM_CLASS_COLORS",
    "CloseDropDownMenus",
    "CloseMenus",
    "CreateFrame",
    "DEFAULT_CHAT_FRAME",
    "FAILED",
    "GameFontDisableSmall",
    "GameFontHighlightSmall",
    "GameMenuFrame",
    "GameTooltip",
    "GetAddOnCPUUsage",
    "GetAddOnInfo",
    "GetCVar",
    "GetCurrentKeyBoardFocus",
    "GetCursorPosition",
    "GetFunctionCPUUsage",
    "GetMouseFocus",
    "GetNumAddOns",
    "GetNumPartyMembers",
    "GetNumRaidMembers",
    "GetPlayerInfoByGUID",
    "GetSpellInfo",
    "GetTime",
    "HideDropDownMenu",
    "HideUIPanel",
    "INTERRUPTED",
    "InCombatLockdown",
    "InterfaceOptionsFrame",
    "InterfaceOptions_AddCategory",
    "IsAddOnLoaded",
    "IsInInstance",
    "IsMouseButtonDown",
    "MouseIsOver",
    "RAID_CLASS_COLORS",
    "ReloadUI",
    "ResetCPUUsage",
    "SetCVar",
    "SetRaidTargetIconTexture",
    "UIDropDownMenu_AddButton",
    "UIDropDownMenu_CreateInfo",
    "UIDropDownMenu_Initialize",
    "UIDropDownMenu_SetText",
    "UIDropDownMenu_SetWidth",
    "UIParent",
    "UNKNOWN",
    "UnitAffectingCombat",
    "UnitBuff",
    "UnitCanAttack",
    "UnitCastingInfo",
    "UnitChannelInfo",
    "UnitClass",
    "UnitCreatureFamily",
    "UnitDebuff",
    "UnitExists",
    "UnitFactionGroup",
    "UnitGUID",
    "UnitHealthMax",
    "UnitIsFriend",
    "UnitIsOtherPlayersPet",
    "UnitIsPlayer",
    "UnitIsUnit",
    "UnitLevel",
    "UnitName",
    "UnitPlayerControlled",
    "UnitReaction",
    "UpdateAddOnCPUUsage",
    "WorldFrame",
    "bit",
    "debugprofilestop",
    "wipe",
}

files["spec/**/*.lua"] = {
    std = "+busted",
    -- The tests play the game, so they define its API.
    globals = { "_G" },
    allow_defined_top = true,
}
