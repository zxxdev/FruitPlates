-- Click area: the raw plate's box covers the bar and no more empty tail than
-- asked for, and the visible plate does not move when the box shrinks.
-- Run with `busted` from the repository root.

local client_helper = require("spec.helpers.client")
local widget = client_helper.widget

describe("SetSize", function()
    local NP, plate, unitFrame

    before_each(function()
        local _
        _, NP = client_helper.load()
        NP.ResizeQueue = NP.ResizeQueue or {}
        NP.db.plateSize = {enemyWidth = 120, friendlyWidth = 120}
        NP.db.clickThrough = {enemy = false, friendly = false}
        NP.db.units.ENEMY_PLAYER.health = {width = 120, height = 10}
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
        -- The client centres the raw plate on the unit.
        plate.GetPoint = function() return "CENTER" end
    end)

    it("covers the bar plus the padding, with the shipped tail by default", function()
        NP:SetSize(plate)

        assert.equal(120 + 2 * 4, plate.width)
        assert.equal(10 + 28, plate.height)
        assert.is_nil(unitFrame.calls.ClearAllPoints)
    end)

    it("shrinks the tail, so stacked plates and your target can be reached", function()
        NP.db.hitboxHeight = 4

        NP:SetSize(plate)

        assert.equal(10 + 4, plate.height)
    end)

    it("slides the visible plate back by how far a centred box's top edge moved", function()
        NP.db.hitboxHeight = 4

        NP:SetSize(plate)

        -- A centred box loses half of the 24 px from its top edge.
        assert.same({0, 12}, unitFrame.points.TOPLEFT)
        assert.same({0, 12}, unitFrame.points.BOTTOMRIGHT)
    end)

    describe("with the name in the click area", function()
        before_each(function()
            NP.db.hitboxHeight = 4
            NP.db.hitboxIncludeName = true
            NP.db.units.ENEMY_PLAYER.name = {enable = true, fontSize = 11, yOffset = 0, parent = "Health"}
            -- This client anchors the raw plate by its top edge.
            plate.GetPoint = function() return "TOP" end
        end)

        it("grows the box by the name's height and draws the plate that much lower", function()
            NP:SetSize(plate)

            -- The name's bottom is 2 above the bar, and it is 11 tall.
            assert.equal(10 + 4 + 13, plate.height)
            assert.same({0, -13}, unitFrame.points.TOPLEFT)
            assert.same({0, -13}, unitFrame.points.BOTTOMRIGHT)
        end)

        it("leaves the box alone when the name is off", function()
            NP.db.units.ENEMY_PLAYER.name.enable = false

            NP:SetSize(plate)

            assert.equal(10 + 4, plate.height)
            assert.is_nil(unitFrame.calls.ClearAllPoints)
        end)

        it("is off unless asked for", function()
            NP.db.hitboxIncludeName = nil

            NP:SetSize(plate)

            assert.equal(10 + 4, plate.height)
        end)
    end)

    it("covers a bar nudged sideways", function()
        NP.db.units.ENEMY_PLAYER.health.xOffset = -10
        NP.db.hitboxPadding = 0

        NP:SetSize(plate)

        assert.equal(120 + 2 * 10, plate.width)
    end)
end)
