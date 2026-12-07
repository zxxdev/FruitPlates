-- Rounded bar border tint: sent to the client once, not on every layout pass.
-- Run with `busted` from the repository root.

local client_helper = require("spec.helpers.client")
local widget = client_helper.widget

describe("ApplyBarStyle", function()
    local FP, bar, strips

    before_each(function()
        local _
        _, _, FP = client_helper.load()
        assert(loadfile("FruitPlates/Core/BarStyle.lua"))("FruitPlates", {})
        FP.media = {roundedCastBorder = "cast", roundedHealthBorder = "health"}
        FP.db = {nameplates = {roundedBorderColor = {r = 0, g = 0, b = 0}}}

        strips = {}
        bar = widget({
            bordertop = widget(), borderbottom = widget(),
            borderleft = widget(), borderright = widget(),
        })
        bar.GetWidth = function() return 120 end
        bar.GetHeight = function() return 10 end
        bar.CreateTexture = function()
            local tex = widget()
            tex.SetVertexColor = function(self, r, g, b)
                self.calls.SetVertexColor = (self.calls.SetVertexColor or 0) + 1
                self.color = {r, g, b}
            end
            tex.SetDesaturated = function(self, on) self.grey = on end
            strips[#strips + 1] = tex
            return tex
        end
    end)

    it("tints the rounded border once, then leaves it alone", function()
        FP:ApplyBarStyle(bar, "ROUNDED_CLEAN", false)
        FP:ApplyBarStyle(bar, "ROUNDED_CLEAN", false)

        assert.equal(3, #strips)
        for _, tex in ipairs(strips) do
            assert.equal(1, tex.calls.SetVertexColor)
            assert.same({0, 0, 0}, tex.color)
        end
    end)

    it("tints the art in grey, so a colour keeps its hue, but leaves white as gold", function()
        FP.db.nameplates.roundedBorderColor = {r = 0, g = 0, b = 1}
        FP:ApplyBarStyle(bar, "ROUNDED_CLEAN", false)
        assert.is_true(strips[1].grey)

        FP.db.nameplates.roundedBorderColor = {r = 1, g = 1, b = 1}
        FP:ApplyBarStyle(bar, "ROUNDED_CLEAN", false)
        assert.is_false(strips[1].grey)
    end)

    it("tints again when the colour changes", function()
        FP:ApplyBarStyle(bar, "ROUNDED_CLEAN", false)
        FP.db.nameplates.roundedBorderColor = {r = 1, g = 0, b = 0}
        FP:ApplyBarStyle(bar, "ROUNDED_CLEAN", false)

        assert.equal(2, strips[1].calls.SetVertexColor)
        assert.same({1, 0, 0}, strips[1].color)
    end)

    it("changes the layout key with the colour, so the plates pick it up", function()
        local black = FP:GetRoundedBorderKey()
        FP.db.nameplates.roundedBorderColor = {r = 1, g = 1, b = 1}

        assert.are_not.equal(black, FP:GetRoundedBorderKey())
    end)

    it("leaves the original gold when nothing is set", function()
        FP.db = nil

        assert.same({1, 1, 1}, {FP:GetRoundedBorderColor()})
    end)
end)
