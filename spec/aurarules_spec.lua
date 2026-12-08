-- Aura rules: the list names one rank of each spell, and the rule also covers
-- the other ranks, which the client reports under their own IDs.
-- Run with `busted` from the repository root.

local client_helper = require("spec.helpers.client")

-- The names the 3.3.5a client gives these IDs.
local NAMES = {
    [116] = "Frostbolt", [42842] = "Frostbolt",
    [5782] = "Fear", [6213] = "Fear", [6215] = "Fear",
}

describe("FindAuraRule", function()
    local FP, manager

    local function compile()
        FP:CompileAuraRules()
    end

    before_each(function()
        local _
        _, _, FP = client_helper.load()
        _G.GetSpellInfo = function(id) return NAMES[id] end
        manager = {overrides = {}}
        FP.db = {nameplates = {auras = {manager = manager, blacklist = {spells = {}, names = {}}}}}
        assert(loadfile("FruitPlates/Modules/Nameplates/AuraPriorityData.lua"))("FruitPlates", {})
        assert(loadfile("FruitPlates/Core/AuraRules.lua"))("FruitPlates", {})
        compile()
    end)

    it("gives the level 80 Frostbolt the rule of rank 1, a slow in the centre", function()
        local rule = FP:FindAuraRule(42842, "Frostbolt")

        assert.is_not_nil(rule)
        assert.equal("center", rule.group)
        assert.equal(FP:FindAuraRule(116, "Frostbolt"), rule)
    end)

    it("keeps the rule of an ID the list names, over the rule of its name", function()
        -- 6215 has its own highlight; 5782, the lowest Fear, has none.
        assert.equal(4, FP:FindAuraRule(6215, "Fear").highlight)
        assert.is_nil(FP:FindAuraRule(5782, "Fear").highlight)
        assert.equal(FP:FindAuraRule(5782, "Fear"), FP:FindAuraRule(99999, "Fear"))
    end)

    it("finds nothing for a spell the list does not name", function()
        assert.is_nil(FP:FindAuraRule(99998, "Not In The List"))
        assert.is_nil(FP:FindAuraRule(99998, nil))
    end)

    it("lends no rule to other ranks of a spell the player hid", function()
        manager.overrides[116] = {group = "hidden"}
        compile()

        assert.equal("hidden", FP:FindAuraRule(116, "Frostbolt").group)
        assert.is_nil(FP:FindAuraRule(42842, "Frostbolt"))
    end)

    it("lends no rule to other ranks of a spell the player removed", function()
        FP:RemoveAuraRules({116})

        assert.is_nil(FP:FindAuraRule(116, "Frostbolt"))
        assert.is_nil(FP:FindAuraRule(42842, "Frostbolt"))
    end)

    it("lets a rank the player moved keep its own group", function()
        FP:EditAuraRules({42842}, {group = "bottom"})

        assert.equal("bottom", FP:FindAuraRule(42842, "Frostbolt").group)
        assert.equal("center", FP:FindAuraRule(116, "Frostbolt").group)
    end)
end)
