-- Highlight: work happens only where something is, or was, highlighted.
-- Run with `busted` from the repository root.

local client_helper = require("spec.helpers.client")
local widget = client_helper.widget

local function box()
    return widget({Top = widget(), Bottom = widget(), Left = widget(), Right = widget()})
end

describe("Update_Highlight", function()
    local client, NP, FP, frame, plate, hl

    before_each(function()
        client, NP, FP = client_helper.load()

        -- The plate's rectangle, with each read counted.
        plate = widget()
        for _, edge in ipairs({"GetLeft", "GetRight", "GetTop", "GetBottom", "GetEffectiveScale"}) do
            plate[edge] = function(self)
                self.calls.rect = (self.calls.rect or 0) + 1
                return 1
            end
        end
        hl = widget({
            HealthGlow = widget(),
            IconGlow = widget(),
            HoverHealthGlow = widget(),
            HoverIconGlow = widget(),
            HoverHealthBox = box(),
            HoverIconBox = box(),
        })
        frame = widget({
            shown = true,
            UnitType = "ENEMY_PLAYER",
            Health = widget({shown = true}),
            Highlight = hl,
            -- Muted by the addon (alpha 0) but driven by the client.
            oldHighlight = widget({shown = false, alpha = 0}),
        })
        frame.GetParent = function() return plate end
        NP.VisiblePlates = {[frame] = true}
    end)

    after_each(function()
        _G.GetMouseFocus = nil
        _G.UIParent = nil
        _G.GetCursorPosition = nil
    end)

    it("measures nothing while the cursor is on the interface", function()
        -- A unit frame under the cursor sets a mouseover unit, but no plate is
        -- there, and the plate behind it must not light up.
        client.units.mouseover = {name = "Jaina", guid = "0x02", reaction = 2, player = 1}
        _G.UIParent = widget()
        local unitFrame = widget()
        unitFrame.GetParent = function() return _G.UIParent end
        _G.GetMouseFocus = function() return unitFrame end
        frame.oldHighlight.shown = true

        NP:Update_Highlight(frame)

        assert.is_nil(frame.isHovered)
        assert.is_nil(plate.calls.rect)
    end)

    it("leaves your target alone while the cursor is on the interface over it", function()
        _G.UIParent = widget()
        local actionBar = widget()
        actionBar.GetParent = function() return _G.UIParent end
        _G.GetMouseFocus = function() return actionBar end
        frame.isTarget = true
        plate.IsMouseOver = function() return true end

        NP:Update_Highlight(frame)

        assert.is_nil(frame.isHovered)
    end)

    it("measures the plates while the cursor is on the world", function()
        client.units.mouseover = {name = "Jaina", guid = "0x02", reaction = 2, player = 1}
        local nativePlate = widget()
        nativePlate.GetParent = function() return _G.WorldFrame end
        _G.GetMouseFocus = function() return nativePlate end

        NP:Update_Highlight(frame)

        assert.is_true((plate.calls.rect or 0) > 0)
    end)

    it("highlights your target with the world itself under the cursor", function()
        _G.GetMouseFocus = function() return _G.WorldFrame end
        frame.isTarget = true
        plate.IsMouseOver = function() return true end

        NP:Update_Highlight(frame)

        assert.is_true(frame.isHovered)
    end)

    it("does not search the plates while the cursor is on no unit", function()
        local reads = 0
        frame.oldHighlight.IsShown = function(self)
            reads = reads + 1
            return self.shown
        end

        NP:Update_Highlight(frame)

        assert.is_nil(frame.isHovered)
        assert.equal(0, reads)
        assert.is_nil(plate.calls.rect)
    end)

    it("highlights your target under the cursor even when the client sets no mouseover", function()
        frame.isTarget = true
        plate.IsMouseOver = function() return true end

        NP:Update_Highlight(frame)

        assert.is_true(frame.isHovered)
    end)

    it("leaves your target alone when the cursor is not on its plate", function()
        frame.isTarget = true
        plate.IsMouseOver = function() return false end

        NP:Update_Highlight(frame)

        assert.is_nil(frame.isHovered)
    end)

    it("still measures the plates when the client's highlight is not showing", function()
        client.units.mouseover = {name = "Jaina", guid = "0x02", reaction = 2, player = 1}

        NP:Update_Highlight(frame)

        assert.is_true((plate.calls.rect or 0) > 0)
    end)

    it("finds the hovered plate from the client's own highlight", function()
        client.units.mouseover = {name = "Jaina", guid = "0x02", reaction = 2, player = 1}
        frame.oldHighlight.shown = true

        NP:Update_Highlight(frame)

        assert.is_true(frame.isHovered)
    end)

    it("takes the hover down when the cursor leaves the plate", function()
        NP.db.highlight.mouseover = {enable = true, mode = "BOX"}
        client.units.mouseover = {name = "Jaina", guid = "0x02", reaction = 2, player = 1}
        frame.oldHighlight.shown = true
        NP:Update_Highlight(frame)
        assert.is_true(hl.HoverHealthBox.shown)

        client.units.mouseover = nil
        frame.oldHighlight.shown = false
        client.now = client.now + 0.1
        NP:Update_Highlight(frame)

        assert.is_nil(frame.isHovered)
        assert.is_false(hl.HoverHealthBox.shown)
    end)

    it("keeps the client's highlight shown when the plate's native parts are hidden", function()
        -- Only the highlight region matters here.
        NP.SuppressNativeThreat = function() end
        NP.MakeNativeSensorInvisible = function() end
        frame.oldHighlight.shown = true
        frame.oldHighlight.alpha = 1

        NP:HideNativePlateParts(frame, true)

        assert.is_true(frame.oldHighlight.shown)
        assert.equal(0, frame.oldHighlight.alpha)
    end)

    it("picks the plate whose bar is nearer the cursor when two boxes overlap", function()
        local function rect(w, left, right, top, bottom)
            w.GetLeft = function() return left end
            w.GetRight = function() return right end
            w.GetTop = function() return top end
            w.GetBottom = function() return bottom end
            w.GetEffectiveScale = function() return 1 end
            return w
        end
        local function plateAt(top)
            local f = widget({
                shown = true,
                UnitType = "ENEMY_PLAYER",
                Health = rect(widget({shown = true}), 0, 100, top, top - 10),
                Highlight = hl,
                oldHighlight = widget({shown = false, alpha = 0}),
            })
            local raw = rect(widget(), 0, 100, top, top - 30)
            f.GetParent = function() return raw end
            return f
        end
        -- Two boxes 30 tall, 20 apart: the cursor at y = 75 is in both.
        local upper, lower = plateAt(100), plateAt(80)
        NP.VisiblePlates = {[upper] = true, [lower] = true}
        client.units.mouseover = {name = "Jaina", guid = "0x02", reaction = 2, player = 1}
        _G.GetCursorPosition = function() return 50, 75 end

        NP:Update_Highlight(upper)
        NP:Update_Highlight(lower)

        assert.is_true(lower.isHovered)
        assert.is_nil(upper.isHovered)
    end)

    it("keeps the client's highlight shown, only invisible, so it can still tell the hovered plate", function()
        frame.oldHighlight.shown = true
        frame.oldHighlight.alpha = 1

        FP:MuteObject(frame.oldHighlight)

        assert.is_true(frame.oldHighlight.shown)
        assert.equal(0, frame.oldHighlight.alpha)
    end)

    it("does not hide again what a plate that is not the target never showed", function()
        NP:Update_Highlight(frame)
        client.now = client.now + 0.1
        NP:Update_Highlight(frame)

        assert.is_nil(hl.calls.Hide)
        assert.is_nil(hl.HealthGlow.calls.Hide)
        assert.is_nil(hl.IconGlow.calls.Hide)
        assert.is_nil(hl.HoverHealthGlow.calls.Hide)
        assert.is_nil(hl.HoverHealthBox.calls.Hide)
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
