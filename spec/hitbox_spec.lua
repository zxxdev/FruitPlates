-- Click area: the raw plate's box is measured from what is drawn (the bars,
-- their borders and, if asked for, the name), and the visible plate stays put
-- when the box changes size, wherever the client anchors it.
-- Run with `busted` from the repository root.

local client_helper = require("spec.helpers.client")
local widget = client_helper.widget

describe("SetSize", function()
    local NP, FP, plate, unitFrame

    before_each(function()
        local _
        _, NP, FP = client_helper.load()
        FP.mult = 1
        FP.media = {roundedCastBorder = "cast", roundedHealthBorder = "health"}
        NP.ResizeQueue = NP.ResizeQueue or {}
        NP.db.plateSize = {enemyWidth = 120, friendlyWidth = 120}
        NP.db.clickThrough = {enemy = false, friendly = false}
        NP.db.hitboxPadding = 0
        NP.db.hitboxHeight = 0
        NP.db.units.ENEMY_PLAYER.health = {width = 120, height = 10, style = "CLASSIC"}
        NP.db.units.ENEMY_PLAYER.castbar = {enable = false}

        unitFrame = widget({UnitType = "ENEMY_PLAYER", points = {}})
        unitFrame.SetPoint = function(self, point, _, _, x, y)
            self.points[point] = {x, y}
        end
        plate = widget({UnitFrame = unitFrame})
        plate.SetWidth = function(self, w) self.width = w end
        plate.SetHeight = function(self, h) self.height = h end
        plate.GetWidth = function(self) return self.width end
        plate.GetHeight = function(self) return self.height end
        -- This client anchors the raw plate by its top edge.
        plate.GetPoint = function() return "TOP" end
    end)

    local function shift()
        return unitFrame.points.TOPLEFT and unitFrame.points.TOPLEFT[2]
    end

    it("ends at the bar's border with no padding and no tail", function()
        NP:SetSize(plate)

        -- 1 px classic border on every side.
        assert.equal(120 + 2, plate.width)
        assert.equal(1 + 10 + 1, plate.height)
        -- The border above the bar fits only if the plate is drawn 1 lower.
        assert.equal(-1, shift())
        assert.same({0, -1}, unitFrame.points.BOTTOMRIGHT)
    end)

    it("adds the padding on both sides and the tail below", function()
        NP.db.hitboxPadding = 4
        NP.db.hitboxHeight = 6

        NP:SetSize(plate)

        assert.equal(120 + 2 + 2 * 4, plate.width)
        assert.equal(1 + 10 + 1 + 6, plate.height)
    end)

    it("adds no tail when none is saved, so the plate below keeps its hover", function()
        NP.db.hitboxHeight = nil

        NP:SetSize(plate)

        assert.equal(1 + 10 + 1, plate.height)
    end)

    it("ships with no tail and the padding at 4", function()
        assert(loadfile("FruitPlates/Settings/Defaults.lua"))("FruitPlates", {})

        assert.equal(0, FP.Defaults.nameplates.hitboxHeight)
        assert.equal(4, FP.Defaults.nameplates.hitboxPadding)
    end)

    it("reaches the bottom of the castbar, gap included", function()
        NP.db.units.ENEMY_PLAYER.castbar = {enable = true, width = 100, height = 10, yOffset = -4}

        NP:SetSize(plate)

        -- Bar 10, gap 4, castbar 10 and its 1 px border.
        assert.equal(1 + 10 + 4 + 10 + 1, plate.height)
        assert.equal(120 + 2, plate.width)
    end)

    it("covers a castbar wider than the healthbar", function()
        NP.db.units.ENEMY_PLAYER.castbar = {enable = true, width = 140, height = 8, yOffset = -3}

        NP:SetSize(plate)

        assert.equal(140 + 2, plate.width)
    end)

    it("covers a bar nudged sideways", function()
        NP.db.units.ENEMY_PLAYER.health.xOffset = -10

        NP:SetSize(plate)

        assert.equal(120 + 2 + 2 * 10, plate.width)
    end)

    it("reaches the rounded border's outer edge", function()
        NP.db.units.ENEMY_PLAYER.health.style = "ROUNDED"
        local outX, outY = FP:GetBarOutset("ROUNDED", 120, 10, false)

        NP:SetSize(plate)

        assert.is_true(outX > 1 and outY > 1)
        assert.equal(120 + 2 * outX, plate.width)
        assert.equal(outY + 10 + outY, plate.height)
        assert.equal(-outY, shift())
    end)

    it("does not move a bar its own offset already lowered", function()
        NP.db.units.ENEMY_PLAYER.health.yOffset = -5

        NP:SetSize(plate)

        -- 5 above the bar, already inside the box: nothing to slide.
        assert.equal(5 + 10 + 1, plate.height)
        assert.is_nil(unitFrame.calls.ClearAllPoints)
    end)

    describe("with the name in the click area", function()
        before_each(function()
            NP.db.hitboxIncludeName = true
            NP.db.units.ENEMY_PLAYER.name = {enable = true, fontSize = 11, yOffset = 0, parent = "Health"}
        end)

        it("grows the box up to the name and draws the plate that much lower", function()
            NP:SetSize(plate)

            -- The name's bottom is 2 above the bar, and it is 11 tall.
            assert.equal(13 + 10 + 1, plate.height)
            assert.equal(-13, shift())
        end)

        it("leaves the name out when it is off", function()
            NP.db.units.ENEMY_PLAYER.name.enable = false

            NP:SetSize(plate)

            assert.equal(1 + 10 + 1, plate.height)
            assert.equal(-1, shift())
        end)

        it("is off unless asked for", function()
            NP.db.hitboxIncludeName = nil

            NP:SetSize(plate)

            assert.equal(1 + 10 + 1, plate.height)
        end)
    end)

    it("slides the visible plate back by how far a centred box's top edge moved", function()
        plate.GetPoint = function() return "CENTER" end

        NP:SetSize(plate)

        -- 1.0.0's box was 10 + 28 = 38 tall, this one 12: a centred box's top
        -- edge comes down 13. Up 13 to stay put, then down 1 for the border.
        assert.equal(13 - 1, shift())
    end)
end)
