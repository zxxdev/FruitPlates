-- The native plate alpha that tells your target's plate from same-named ones.
-- While you hold a target the client dims every other plate and leaves the
-- target at full alpha; the addon puts the plates back to full with 0.99 and
-- never records a 0.99 it reads back. Run with `busted` from the repository root.

local client_helper = require("spec.helpers.client")

describe("native plate alpha", function()
    local client, NP

    before_each(function()
        client, NP = client_helper.load()
    end)

    --- A plate of an enemy NPC called `name`, on its Blizzard plate.
    local function plate(name, alpha)
        local raw = client_helper.widget({ alpha = alpha })
        local frame = client_helper.widget({ UnitName = name, UnitType = "ENEMY_NPC" })
        frame.GetParent = function() return raw end
        return frame, raw
    end

    it("puts a dimmed plate back to full with 0.99, and keeps what the client wrote", function()
        local frame, raw = plate("Wolf", 0.5)
        NP:SampleNativePlateAlpha(frame, true)
        assert.equal(0.5, frame.parentAlpha)
        assert.equal(0.99, raw.alpha)
    end)

    it("does not take its own 0.99 for the client's full alpha", function()
        local frame, raw = plate("Wolf", 0.5)
        NP:SampleNativePlateAlpha(frame, true) -- dimmed by the client, put back by us
        local writes = raw.calls.SetAlpha
        NP:SampleNativePlateAlpha(frame, true) -- the client has not dimmed it again yet
        assert.equal(0.5, frame.parentAlpha)
        assert.equal(writes, raw.calls.SetAlpha) -- already ours: not written again
    end)

    it("records the client's full alpha on the target", function()
        local frame = plate("Wolf", 1)
        NP:SampleNativePlateAlpha(frame, true)
        assert.equal(1, frame.parentAlpha)
    end)

    it("hands the plate back at 1 once the target is dropped", function()
        local frame, raw = plate("Wolf", 0.5)
        NP:SampleNativePlateAlpha(frame, true)
        NP:SampleNativePlateAlpha(frame, false)
        assert.equal(1, raw.alpha)
    end)

    it("totem and layout writes use the marker only while a target is held", function()
        local raw = client_helper.widget({ alpha = 0.5 })
        NP:SetNativePlateAlpha(raw, true)
        assert.equal(0.99, raw.alpha)
        NP:SetNativePlateAlpha(raw, false)
        assert.equal(1, raw.alpha)
    end)

    it("keeps two same-named plates apart, even after a totem or layout write", function()
        client.units.target = { name = "Wolf", guid = "0x10", reaction = 2 }
        local target = plate("Wolf", 1)
        local other, otherRaw = plate("Wolf", 0.5)
        NP:SampleNativePlateAlpha(target, true)
        NP:SampleNativePlateAlpha(other, true)
        assert.is_true(NP:IsNativeTargetNPCPlate(target))
        assert.is_false(NP:IsNativeTargetNPCPlate(other))

        -- Before the client dims it again, a totem icon or the layout puts
        -- the other plate back to full: it must still not be the target.
        NP:SetNativePlateAlpha(otherRaw, true)
        NP:SampleNativePlateAlpha(other, true)
        assert.is_false(NP:IsNativeTargetNPCPlate(other))
    end)
end)
