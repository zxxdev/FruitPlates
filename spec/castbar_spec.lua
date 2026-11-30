-- Cast bars: a cast already on the bar is kept, not rebuilt on every refresh.
-- Run with `busted` from the repository root.

local client_helper = require("spec.helpers.client")
local widget = client_helper.widget

local DIVINE_SHIELD = 642

describe("Update_CastBar", function()
    local client, NP, frame, castBar

    before_each(function()
        client, NP = client_helper.load()

        castBar = widget({
            Icon = widget({texture = widget()}),
            Name = widget(),
            StateText = widget(),
            Spark = widget(),
            Time = widget(),
        })
        frame = widget({
            UnitType = "ENEMY_PLAYER",
            unit = "target",
            Health = widget({shown = true}),
            CastBar = castBar,
        })

        client.units.target = {name = "Jaina", guid = "0x02", reaction = 2, player = 1}
        -- A 2-second cast that started 0.5 s ago.
        client.casts.target = {name = "Fireball", startMS = 99500, endMS = 101500}
    end)

    it("builds the bar for a new cast, with the buff check", function()
        NP:Update_CastBar(frame)

        assert.is_true(castBar.shown)
        assert.is_true(castBar.casting)
        assert.equal("Fireball", castBar.spellName)
        assert.is_true(client.buffCalls > 0)
    end)

    it("leaves the same cast alone on the next refreshes", function()
        NP:Update_CastBar(frame)
        local buffCalls = client.buffCalls
        local setValues = castBar.calls.SetValue

        client.now = client.now + 0.05
        NP:Update_CastBar(frame)
        client.now = client.now + 0.05
        NP:Update_CastBar(frame)

        assert.equal(buffCalls, client.buffCalls)
        assert.equal(setValues, castBar.calls.SetValue)
        assert.is_true(castBar.shown)
    end)

    it("re-checks the protected buffs a few times a second, and shows DO NOT KICK", function()
        NP:Update_CastBar(frame)
        assert.is_falsy(castBar.protectedCast)

        client.buffs.target = {DIVINE_SHIELD}
        client.now = client.now + 0.25
        NP:Update_CastBar(frame)

        assert.is_true(castBar.protectedCast)
        assert.is_true(castBar.StateText.shown)
    end)

    it("rebuilds a cast that was pushed back", function()
        NP:Update_CastBar(frame)
        client.casts.target.endMS = 101800

        client.now = client.now + 0.05
        NP:Update_CastBar(frame)

        assert.equal(101.8, castBar.endTime)
    end)

    it("looks up interrupts only when a shown cast stops", function()
        local lookups = 0
        local realLookup = NP.GetRecentInterrupt
        NP.GetRecentInterrupt = function(...)
            lookups = lookups + 1
            return realLookup(...)
        end

        client.casts.target = nil
        NP:Update_CastBar(frame)
        NP:Update_CastBar(frame)
        assert.equal(0, lookups)

        client.casts.target = {name = "Fireball", startMS = 99500, endMS = 101500}
        NP:Update_CastBar(frame)
        client.casts.target = nil
        NP:Update_CastBar(frame)
        assert.equal(1, lookups)
        -- Stopped half way: held as canceled, as before.
        assert.equal("CANCELED", castBar.holdState)
    end)
end)
