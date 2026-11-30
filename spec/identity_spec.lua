-- Identity lookups: GUID by name, name cleaning and the native colour reader.
-- Run with `busted` from the repository root.

local client_helper = require("spec.helpers.client")

describe("GetGUIDByName", function()
    local client, NP

    before_each(function()
        client, NP = client_helper.load()
    end)

    local function see(token, name, guid, reaction, player)
        client.units[token] = {name = name, guid = guid, reaction = reaction, player = player, friend = reaction >= 5}
        NP:CacheUnitGUID(token)
    end

    it("finds a GUID cached from a mouseover, by name and type", function()
        see("mouseover", "Thrall", "0x01", 5, 1)
        assert.equal("0x01", NP:GetGUIDByName("Thrall", "FRIENDLY_PLAYER"))
    end)

    it("keeps the same name apart by unit type", function()
        see("mouseover", "Guard", "0x0A", 2, nil)
        see("target", "Guard", "0x0B", 5, nil)
        assert.equal("0x0A", NP:GetGUIDByName("Guard", "ENEMY_NPC"))
        assert.equal("0x0B", NP:GetGUIDByName("Guard", "FRIENDLY_NPC"))
        assert.is_nil(NP:GetGUIDByName("Guard", "ENEMY_PLAYER"))
    end)

    it("returns nothing without a name or a type", function()
        see("mouseover", "Thrall", "0x01", 5, 1)
        assert.is_nil(NP:GetGUIDByName(nil, "FRIENDLY_PLAYER"))
        assert.is_nil(NP:GetGUIDByName("Thrall", nil))
    end)

    it("follows a GUID that changes name, and hands the old name to another GUID", function()
        see("mouseover", "Wolf", "0x10", 2, nil)
        see("target", "Wolf", "0x11", 2, nil)
        -- 0x11 was seen last, so it owns the name; then it is renamed.
        client.units.target.name = "Fang"
        NP:CacheUnitGUID("target")

        assert.equal("0x11", NP:GetGUIDByName("Fang", "ENEMY_NPC"))
        assert.equal("0x10", NP:GetGUIDByName("Wolf", "ENEMY_NPC"))
    end)

    it("forgets the old name when no other GUID has it", function()
        see("target", "Wolf", "0x11", 2, nil)
        client.units.target.name = "Fang"
        NP:CacheUnitGUID("target")

        assert.is_nil(NP:GetGUIDByName("Wolf", "ENEMY_NPC"))
    end)

    it("answers in one step however many GUIDs the session has seen", function()
        for i = 1, 5000 do
            NP.GUIDList["0x" .. i] = {name = "Player" .. i, unitType = "ENEMY_PLAYER"}
        end
        see("mouseover", "Thrall", "0x01", 5, 1)

        -- The list must not be walked: make walking it an error.
        local realPairs = pairs
        _G.pairs = function(t)
            if t == NP.GUIDList then error("GUIDList walked") end
            return realPairs(t)
        end
        local ok, guid = pcall(NP.GetGUIDByName, NP, "Thrall", "FRIENDLY_PLAYER")
        _G.pairs = realPairs

        assert.is_true(ok, guid)
        assert.equal("0x01", guid)
    end)
end)

describe("plate names", function()
    local NP

    before_each(function()
        NP = select(2, client_helper.load())
    end)

    local function plate(text)
        return {oldName = {GetText = function() return text end}}
    end

    it("drops the elite star and the realm", function()
        assert.equal("Ragnaros", NP:GetNativePlateName(plate("Ragnaros *")))
        assert.equal("Arthas", NP:GetNativePlateName(plate("Arthas - Icecrown")))
        assert.equal("Jaina", NP:GetNativePlateName(plate("Jaina")))
    end)

    it("gives the same answer the second time, from memory", function()
        assert.equal("Arthas", NP:GetNativePlateName(plate("Arthas - Icecrown")))
        assert.equal("Arthas", NP:GetNativePlateName(plate("Arthas - Icecrown")))
    end)
end)

describe("GetUnitInfo", function()
    local NP

    before_each(function()
        NP = select(2, client_helper.load())
    end)

    local function plateWithColor(r, g, b)
        return {oldHealthBar = {GetStatusBarColor = function() return r, g, b end}}
    end

    it("reads the Blizzard reaction colours", function()
        assert.same({5, "FRIENDLY_NPC"}, {NP:GetUnitInfo(plateWithColor(0, 1, 0))})
        assert.same({5, "FRIENDLY_PLAYER"}, {NP:GetUnitInfo(plateWithColor(0, 0, 1))})
        assert.same({4, "ENEMY_NPC"}, {NP:GetUnitInfo(plateWithColor(1, 1, 0))})
        assert.same({2, "ENEMY_NPC"}, {NP:GetUnitInfo(plateWithColor(1, 0, 0))})
    end)

    it("calls everything else an enemy player without matching a class", function()
        local matched = false
        NP.GetClassFromHealthBarColor = function() matched = true end
        assert.same({3, "ENEMY_PLAYER"}, {NP:GetUnitInfo(plateWithColor(0.41, 0.80, 0.94))})
        assert.same({3, "ENEMY_PLAYER"}, {NP:GetUnitInfo(plateWithColor(1, 1, 1))})
        assert.is_false(matched)
    end)
end)
