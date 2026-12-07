-- Target highlight: work happens only where a glow is, or was, shown.
-- Run with `busted` from the repository root.

local client_helper = require("spec.helpers.client")
local widget = client_helper.widget

describe("Update_Highlight", function()
    local client, NP, frame, hl

    before_each(function()
        client, NP = client_helper.load()

        hl = widget({
            HealthGlow = widget(),
            IconGlow = widget(),
        })
        frame = widget({
            shown = true,
            UnitType = "ENEMY_PLAYER",
            Health = widget({shown = true}),
            Highlight = hl,
        })
        NP.VisiblePlates = {[frame] = true}
    end)

    it("does not hide again what a plate that is not the target never showed", function()
        NP:Update_Highlight(frame)
        client.now = client.now + 0.1
        NP:Update_Highlight(frame)

        assert.is_nil(hl.calls.Hide)
        assert.is_nil(hl.HealthGlow.calls.Hide)
        assert.is_nil(hl.IconGlow.calls.Hide)
    end)

    it("shows the target glow once, then leaves its anchor alone", function()
        NP.db.highlight.target = {enable = true, mode = "HEALTHBAR"}
        frame.isTarget = true

        NP:Update_Highlight(frame)
        client.now = client.now + 0.1
        NP:Update_Highlight(frame)

        assert.is_true(hl.HealthGlow.shown)
        assert.equal(1, hl.HealthGlow.calls.ClearAllPoints)
        assert.equal(1, hl.HealthGlow.calls.SetBackdropBorderColor)
    end)

    it("takes the target glow down when the target changes", function()
        NP.db.highlight.target = {enable = true, mode = "HEALTHBAR"}
        frame.isTarget = true
        NP:Update_Highlight(frame)

        frame.isTarget = nil
        client.now = client.now + 0.1
        NP:Update_Highlight(frame)

        assert.is_false(hl.HealthGlow.shown)
        assert.is_false(hl.shown)
    end)

    it("shows the glow again after the totem path hid it directly", function()
        NP.db.highlight.target = {enable = true, mode = "HEALTHBAR"}
        frame.isTarget = true
        NP:Update_Highlight(frame)

        -- TotemIcon.lua hides the glows itself, without going through the flag.
        hl.HealthGlow:Hide()
        client.now = client.now + 0.1
        NP:Update_Highlight(frame)

        assert.is_true(hl.HealthGlow.shown)
    end)
end)
