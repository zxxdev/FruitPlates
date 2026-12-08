-- Saved settings: the hover highlight migration turns on a profile that was
-- saved before the highlight existed, and leaves a later one as the player
-- left it.
-- Run with `busted` from the repository root.

local client_helper = require("spec.helpers.client")

describe("MigrateMouseoverHighlightDB", function()
    local FP

    local function profile(mouseover)
        FP.db = {nameplates = {highlight = {mouseover = mouseover}}}
        return mouseover
    end

    before_each(function()
        local _
        _, _, FP = client_helper.load()
        assert(loadfile("FruitPlates/Core/Database.lua"))("FruitPlates", {})
    end)

    it("turns on the zeroed table a profile saved before the highlight", function()
        local mouseover = profile({enable = false, alpha = 0, padding = 0, color = {r = 1, g = 1, b = 1, a = 0}})

        FP:MigrateMouseoverHighlightDB()

        assert.is_true(mouseover.enable)
        assert.equal(0.4, mouseover.alpha)
        assert.equal(5, mouseover.padding)
        assert.equal("BLIZZARD", mouseover.mode)
        assert.is_nil(mouseover.color.a)
        assert.equal(2, mouseover.hoverVersion)
    end)

    it("leaves the highlight off when the player turned it off", function()
        local mouseover = profile({enable = false, alpha = 0.6, padding = 3, mode = "BOX", hoverVersion = 2})

        FP:MigrateMouseoverHighlightDB()

        assert.is_false(mouseover.enable)
        assert.equal(0.6, mouseover.alpha)
        assert.equal(3, mouseover.padding)
        assert.equal("BOX", mouseover.mode)
    end)

    it("takes the 28 px that 0.9.8d-fork.1 wrote into every profile down to 0, once", function()
        FP.db = {nameplates = {hitboxHeight = 28}}

        FP:MigrateHitboxDB()
        assert.equal(0, FP.db.nameplates.hitboxHeight)
        assert.equal(1, FP.db.nameplates.hitboxVersion)

        -- Chosen again after the update: kept.
        FP.db.nameplates.hitboxHeight = 28
        FP:MigrateHitboxDB()
        assert.equal(28, FP.db.nameplates.hitboxHeight)
    end)

    it("keeps any other Plate Hit Height a profile saved", function()
        FP.db = {nameplates = {hitboxHeight = 6}}

        FP:MigrateHitboxDB()

        assert.equal(6, FP.db.nameplates.hitboxHeight)
    end)

    it("adds the styles to a profile from the first hover build, keeping its choices", function()
        local mouseover = profile({enable = false, alpha = 0.7, hoverMigrated = true})

        FP:MigrateMouseoverHighlightDB()

        assert.is_false(mouseover.enable)
        assert.equal(0.7, mouseover.alpha)
        assert.equal("BLIZZARD", mouseover.mode)
        assert.equal(5, mouseover.padding)
        assert.is_nil(mouseover.hoverMigrated)
        assert.equal(2, mouseover.hoverVersion)
    end)
end)
