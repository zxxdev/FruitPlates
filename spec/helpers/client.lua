-- A stand-in for the 3.3.5a client, just big enough to load FruitPlates'
-- nameplate files outside the game and drive the functions under test.
--
-- Widgets are tables. Every Set*, Clear*, Register*, Enable* and Hook* method
-- that a test does not define is a no-op that is counted, so a test can ask
-- "how many times did this widget call SetPoint?". Anything else stays nil
-- unless set: the addon reads lower-case fields as data (castBar.casting) and
-- checks capitalised children for existence (frame.ClassIcon).

local M = {}

function M.widget(fields)
    local w = fields or {}
    w.calls = {}
    w.shown = w.shown or false

    function w.Show(self) self.calls.Show = (self.calls.Show or 0) + 1; self.shown = true end
    function w.Hide(self) self.calls.Hide = (self.calls.Hide or 0) + 1; self.shown = false end
    function w.IsShown(self) return self.shown end
    function w.GetFrameLevel(self) return self.level or 1 end
    function w.GetAlpha(self) return self.alpha or 1 end
    function w.SetAlpha(self, a)
        self.calls.SetAlpha = (self.calls.SetAlpha or 0) + 1
        self.alpha = a
    end

    return setmetatable(w, {
        __index = function(_, key)
            if type(key) == "string" and (key:match("^Set") or key:match("^Clear")
                or key:match("^Register") or key:match("^Enable") or key:match("^Hook")) then
                return function(self)
                    self.calls[key] = (self.calls[key] or 0) + 1
                end
            end
        end,
    })
end

local FILES = {
    "FruitPlates/Core/Init.lua",
    "FruitPlates/Core/Toolkit.lua",
    "FruitPlates/Core/BarStyle.lua",
    "FruitPlates/Modules/Nameplates/Elements/HealthBar.lua",
    "FruitPlates/Modules/Nameplates/Elements/CastBar.lua",
    "FruitPlates/Modules/Nameplates/Elements/Highlight.lua",
    "FruitPlates/Modules/Nameplates/Nameplates.lua",
}

--- Fresh globals and a fresh load of the addon. Returns the client state the
--- stubs read from, then the nameplate module (NP) and the addon (FP).
function M.load()
    local client = {
        now = 100,
        units = {},   -- token -> {name, guid, reaction, player, friend}
        casts = {},   -- token -> {name, startMS, endMS}
        buffs = {},   -- token -> {spellID, ...}
        buffCalls = 0,
    }

    local function unit(token) return client.units[token] end

    _G.FruitPlates = nil
    _G.CreateFrame = function() return M.widget() end
    _G.GetTime = function() return client.now end
    _G.debugprofilestop = function() return client.now * 1000 end
    _G.WorldFrame = M.widget()
    _G.DEFAULT_CHAT_FRAME = M.widget()
    _G.RAID_CLASS_COLORS = {
        MAGE = {r = 0.41, g = 0.80, b = 0.94},
        PRIEST = {r = 1.00, g = 1.00, b = 1.00},
        WARRIOR = {r = 0.78, g = 0.61, b = 0.43},
    }
    _G.CUSTOM_CLASS_COLORS = nil
    _G.UNKNOWN = "Unknown"

    _G.UnitExists = function(token) return unit(token) and 1 or nil end
    _G.UnitName = function(token) return unit(token) and unit(token).name end
    _G.UnitGUID = function(token) return unit(token) and unit(token).guid end
    _G.UnitIsUnit = function(a, b) return a == b end
    _G.UnitIsPlayer = function(token) return unit(token) and unit(token).player or nil end
    _G.UnitReaction = function(_, token) return unit(token) and unit(token).reaction end
    _G.UnitIsFriend = function(_, token) return unit(token) and unit(token).friend or nil end
    _G.UnitIsOtherPlayersPet = function() return nil end
    _G.UnitPlayerControlled = function() return nil end
    _G.UnitClass = function(token)
        local u = unit(token)
        return u and u.class, u and u.class
    end
    _G.UnitLevel = function() return 80 end
    _G.UnitCanAttack = function() return nil end
    _G.UnitFactionGroup = function() return "Horde" end
    _G.UnitHealthMax = function() return 1000 end
    _G.UnitCreatureFamily = function() return nil end
    _G.GetPlayerInfoByGUID = function() return nil end
    _G.GetNumPartyMembers = function() return 0 end
    _G.GetNumRaidMembers = function() return 0 end
    _G.InCombatLockdown = function() return nil end
    _G.GetCursorPosition = function() return 0, 0 end

    _G.UnitCastingInfo = function(token)
        local c = client.casts[token]
        if c then return c.name, nil, nil, "icon", c.startMS, c.endMS, nil, nil, nil end
    end
    _G.UnitChannelInfo = function() return nil end
    _G.UnitBuff = function(token, index)
        client.buffCalls = client.buffCalls + 1
        local list = client.buffs[token] or {}
        local spellID = list[index]
        if spellID then
            return "buff", nil, nil, nil, nil, nil, nil, nil, nil, nil, spellID
        end
    end

    for _, path in ipairs(FILES) do
        assert(loadfile(path))("FruitPlates", {})
    end

    local FP = _G.FruitPlates
    local NP = FP:GetModule("NamePlates")
    -- Media.lua is not loaded: paths do not matter outside the game.
    FP.FetchMedia = function(_, kind, name) return kind .. "/" .. tostring(name) end
    NP.db = {
        colors = {},
        castbarMode = "ENEMY",
        units = {
            ENEMY_PLAYER = {castbar = {enable = true}, health = {}},
        },
        highlight = {mouseover = {enable = true}},
    }

    return client, NP, FP
end

return M
