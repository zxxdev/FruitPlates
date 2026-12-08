-- Rounded bar border tint: sent to the client once, not on every layout pass.
-- Run with `busted` from the repository root.

local client_helper = require("spec.helpers.client")
local widget = client_helper.widget

describe("ApplyBarStyle", function()
    local FP, bar, strips, color

    before_each(function()
        local _
        _, _, FP = client_helper.load()
        assert(loadfile("FruitPlates/Core/BarStyle.lua"))("FruitPlates", {})
        FP.media = {
            roundedCastBorder = "cast", roundedHealthBorder = "health",
            roundedCastBorderWhite = "cast-white", roundedHealthBorderWhite = "health-white",
        }
        color = {r = 0, g = 0, b = 0}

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
            tex.SetTexture = function(self, path)
                self.calls.SetTexture = (self.calls.SetTexture or 0) + 1
                self.path = path
            end
            strips[#strips + 1] = tex
            return tex
        end
    end)

    it("tints the rounded border once, then leaves it alone", function()
        FP:ApplyBarStyle(bar, "ROUNDED_CLEAN", false, color)
        FP:ApplyBarStyle(bar, "ROUNDED_CLEAN", false, color)

        assert.equal(3, #strips)
        for _, tex in ipairs(strips) do
            assert.equal(1, tex.calls.SetVertexColor)
            assert.same({0, 0, 0}, tex.color)
        end
    end)

    it("never greys the art, which would drop the tint in this client", function()
        FP:ApplyBarStyle(bar, "ROUNDED_CLEAN", false, color)
        color = {r = 0, g = 0, b = 1}
        FP:ApplyBarStyle(bar, "ROUNDED_CLEAN", false, color)

        for _, tex in ipairs(strips) do
            assert.is_nil(tex.grey)
        end
    end)

    it("tints the white copy of the art, so a colour shows in its own hue", function()
        color = {r = 0, g = 0, b = 1}
        FP:ApplyBarStyle(bar, "ROUNDED", false, color)

        for _, tex in ipairs(strips) do
            assert.equal("health-white", tex.path)
            assert.same({0, 0, 1}, tex.color)
        end
    end)

    it("keeps the gold art as shipped when nothing is saved", function()
        FP:ApplyBarStyle(bar, "ROUNDED_CLEAN", false, nil)

        assert.equal("cast", strips[1].path)
        assert.same({1, 1, 1}, strips[1].color)
    end)

    it("makes a saved white really white", function()
        color = {r = 1, g = 1, b = 1}
        FP:ApplyBarStyle(bar, "ROUNDED_CLEAN", false, color)

        assert.equal("cast-white", strips[1].path)
    end)

    it("swaps the art only between the shipped gold and a saved colour", function()
        FP:ApplyBarStyle(bar, "ROUNDED", false, color)
        color = {r = 1, g = 0, b = 0}
        FP:ApplyBarStyle(bar, "ROUNDED", false, color)
        assert.equal(1, strips[1].calls.SetTexture)

        FP:ApplyBarStyle(bar, "ROUNDED", false, nil)
        assert.equal(2, strips[1].calls.SetTexture)
        assert.equal("health", strips[1].path)
    end)

    it("tints the new art again when the style changes", function()
        FP:ApplyBarStyle(bar, "ROUNDED_CLEAN", false, color)
        FP:ApplyBarStyle(bar, "ROUNDED", false, color)

        assert.equal(2, strips[1].calls.SetVertexColor)
        assert.same({0, 0, 0}, strips[1].color)
    end)

    it("tints again when the colour changes", function()
        FP:ApplyBarStyle(bar, "ROUNDED_CLEAN", false, color)
        color = {r = 1, g = 0, b = 0}
        FP:ApplyBarStyle(bar, "ROUNDED_CLEAN", false, color)

        assert.equal(2, strips[1].calls.SetVertexColor)
        assert.same({1, 0, 0}, strips[1].color)
    end)

    it("changes the layout key with the colour, so the plates pick it up", function()
        local before = FP:GetBorderKey(color)
        color = {r = 1, g = 1, b = 1}

        assert.are_not.equal(before, FP:GetBorderKey(color))
        assert.are_not.equal(FP:GetBorderKey(color), FP:GetBorderKey(nil))
    end)

    it("leaves the original gold untinted when nothing is set", function()
        assert.same({1, 1, 1, true}, {FP:GetRoundedBorderColor(nil)})
    end)
end)

describe("ApplyBarStyle on Classic", function()
    local FP, bar

    local function line()
        local w = widget()
        w.SetTexture = function(self, r, g, b)
            self.calls.SetTexture = (self.calls.SetTexture or 0) + 1
            self.color = {r, g, b}
        end
        return w
    end

    before_each(function()
        local _
        _, _, FP = client_helper.load()
        assert(loadfile("FruitPlates/Core/BarStyle.lua"))("FruitPlates", {})
        FP.media = {bordercolor = {0, 0, 0, 1}}
        bar = widget({bordertop = line(), borderbottom = line(), borderleft = line(), borderright = line()})
    end)

    it("colours the 1 px line once, then leaves it alone", function()
        local color = {r = 1, g = 0, b = 0}
        FP:ApplyBarStyle(bar, "CLASSIC", false, color)
        FP:ApplyBarStyle(bar, "CLASSIC", false, color)

        assert.equal(1, bar.bordertop.calls.SetTexture)
        assert.same({1, 0, 0}, bar.bordertop.color)
        assert.same({1, 0, 0}, bar.borderright.color)
    end)

    it("draws the line in the addon's black when nothing is saved", function()
        FP:ApplyBarStyle(bar, "CLASSIC", false, {r = 1, g = 1, b = 1})
        FP:ApplyBarStyle(bar, "CLASSIC", false, nil)

        assert.same({0, 0, 0}, bar.bordertop.color)
    end)
end)

describe("SaveBorderColor", function()
    local FP

    before_each(function()
        local _
        _, _, FP = client_helper.load()
        assert(loadfile("FruitPlates/Core/BarStyle.lua"))("FruitPlates", {})
        FP.media = {bordercolor = {0, 0, 0, 1}}
    end)

    it("saves nothing when the picker is cancelled on the shipped gold", function()
        local health = {}
        local gold = FP.ROUNDED_BORDER_GOLD
        FP:SaveBorderColor(health, "ROUNDED", gold.r, gold.g, gold.b)
        assert.is_nil(health.borderColor)
    end)

    it("takes the gold as rounded by the client as the gold too", function()
        local health = {}
        FP:SaveBorderColor(health, "ROUNDED", 232 / 255, 168 / 255, 0)
        assert.is_nil(health.borderColor)
    end)

    it("drops a saved colour when the gold is picked again", function()
        local health = {borderColor = {r = 0, g = 0, b = 0}}
        local gold = FP.ROUNDED_BORDER_GOLD
        FP:SaveBorderColor(health, "ROUNDED_CLEAN", gold.r, gold.g, gold.b)
        assert.is_nil(health.borderColor)
    end)

    it("saves any other colour, white and black included", function()
        local health = {}
        FP:SaveBorderColor(health, "ROUNDED", 1, 1, 1)
        assert.same({r = 1, g = 1, b = 1}, health.borderColor)
        FP:SaveBorderColor(health, "ROUNDED", 0, 0, 0)
        assert.same({r = 0, g = 0, b = 0}, health.borderColor)
    end)

    it("takes black as Classic's original, and gold as a colour there", function()
        local health = {}
        FP:SaveBorderColor(health, "CLASSIC", 0, 0, 0)
        assert.is_nil(health.classicBorderColor)

        local gold = FP.ROUNDED_BORDER_GOLD
        FP:SaveBorderColor(health, "CLASSIC", gold.r, gold.g, gold.b)
        assert.same({r = gold.r, g = gold.g, b = gold.b}, health.classicBorderColor)
    end)

    it("keeps a colour per style, so switching style keeps each one", function()
        local health = {}
        FP:SaveBorderColor(health, "ROUNDED", 1, 1, 1)
        FP:SaveBorderColor(health, "CLASSIC", 1, 0, 0)

        assert.same({r = 1, g = 1, b = 1}, FP:GetSavedBorderColor(health, "ROUNDED_CLEAN"))
        assert.same({r = 1, g = 0, b = 0}, FP:GetSavedBorderColor(health, "CLASSIC"))
    end)

    it("brings back only the current style's original border with the Default button", function()
        local health = {borderColor = {r = 1, g = 1, b = 1}, classicBorderColor = {r = 1, g = 0, b = 0}}
        assert.is_false(FP:IsBorderDefault(health, "CLASSIC"))

        FP:ResetBorderColor(health, "CLASSIC")

        assert.is_true(FP:IsBorderDefault(health, "CLASSIC"))
        assert.is_false(FP:IsBorderDefault(health, "ROUNDED"))
        assert.same({r = 0, g = 0, b = 0}, FP:GetDefaultBorderColor("CLASSIC"))
        assert.same({r = 0.91, g = 0.66, b = 0}, FP:GetDefaultBorderColor("ROUNDED"))
    end)
end)
