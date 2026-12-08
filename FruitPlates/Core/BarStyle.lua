local FP = _G.FruitPlates

-- Split the border into end caps and a stretchable center to preserve the corners.
local function NewStrip(bar, layer, sublevel)
    local strip = {}
    for i = 1, 3 do
        local tex = bar:CreateTexture(nil, layer)
        if tex.SetDrawLayer then tex:SetDrawLayer(layer, sublevel) end
        strip[i] = tex
    end
    return strip
end

local function SetClassicBorder(bar, shown)
    local method = shown and "Show" or "Hide"
    bar.bordertop[method](bar.bordertop)
    bar.borderbottom[method](bar.borderbottom)
    bar.borderleft[method](bar.borderleft)
    bar.borderright[method](bar.borderright)
end

-- The healthbar art's gold, which the colour picker shows when nothing is saved.
FP.ROUNDED_BORDER_GOLD = {r = 0.91, g = 0.66, b = 0}

-- Tint for the rounded border art, saved per plate type with the healthbar
-- (health.borderColor). Nothing saved keeps the shipped gold art untinted;
-- the fourth value says so. A saved colour, white included, is that colour.
function FP:GetRoundedBorderColor(color)
    if not color then return 1, 1, 1, true end
    return tonumber(color.r) or 1, tonumber(color.g) or 1, tonumber(color.b) or 1, false
end

-- Each style keeps its own border colour, saved per plate type with the
-- healthbar: the Rounded styles in borderColor, Classic in classicBorderColor.
-- Nothing saved is the style's original border: the gold art, or Classic's
-- 1 px line in the addon's border colour (black).
local function BorderField(self, style)
    return self:GetBarStyle(style) == "CLASSIC" and "classicBorderColor" or "borderColor"
end

function FP:GetDefaultBorderColor(style)
    if self:GetBarStyle(style) == "CLASSIC" then
        local c = self.media and self.media.bordercolor or {0, 0, 0, 1}
        return {r = c[1] or 0, g = c[2] or 0, b = c[3] or 0}
    end
    local gold = self.ROUNDED_BORDER_GOLD
    return {r = gold.r, g = gold.g, b = gold.b}
end

function FP:GetSavedBorderColor(health, style)
    return health and health[BorderField(self, style)]
end

-- Saves the colour the Border Color picker hands back. The style's original
-- colour is saved as nothing, so it stays the original border: cancelling the
-- picker hands back the colour it was opened with, and the client may round
-- it on the way.
local DEFAULT_MARGIN = 0.005

function FP:SaveBorderColor(health, style, r, g, b)
    if not health then return end
    local field = BorderField(self, style)
    local d = self:GetDefaultBorderColor(style)
    if math.abs(r - d.r) <= DEFAULT_MARGIN and math.abs(g - d.g) <= DEFAULT_MARGIN
        and math.abs(b - d.b) <= DEFAULT_MARGIN then
        health[field] = nil
        return
    end
    health[field] = health[field] or {}
    local c = health[field]
    c.r, c.g, c.b = r, g, b
end

-- The Default button: forget the style's saved colour, which brings back
-- its original border.
function FP:ResetBorderColor(health, style)
    if health then health[BorderField(self, style)] = nil end
end

function FP:IsBorderDefault(health, style)
    return self:GetSavedBorderColor(health, style) == nil
end

-- Part of the healthbar and castbar layout keys, so a new tint reaches the
-- plates through the same path as any other layout change.
function FP:GetBorderKey(color)
    if not color then return "default" end
    return tostring(color.r) .. "," .. tostring(color.g) .. "," .. tostring(color.b)
end

-- Keep the original saved key for the shadowed style.
function FP:GetBarStyle(style)
    if style == "ROUNDED" or style == "ROUNDED_CLEAN" then return style end
    return "CLASSIC"
end

-- Art geometry of the two rounded styles: texture path, texcoords in pixels of
-- the 128x32 file, and how far the stroke is inset from the texture's edge.
-- white asks for the white copy of the art, which a tint shows in its own colour.
local function RoundedArt(self, style, white)
    local media = self.media or {}
    if style == "ROUNDED_CLEAN" then
        return white and media.roundedCastBorderWhite or media.roundedCastBorder, 21, 29, 117, 125, 18, 30, 0.75
    end
    return white and media.roundedHealthBorderWhite or media.roundedHealthBorder, 2, 10, 102, 110, 17, 32, 2.75
end

-- The end-cap width and how far the border art reaches outside a bar of w x h.
local function RoundedOutset(w, h, castbar, top, bottom, inset)
    local scale = math.min(1.6, math.max(0.5, h / (castbar and 8 or 9)))
    -- Bound the cap width so the middle remains positive even on tiny bars.
    local cap = math.min(8 * scale, (w - 0.5) / (2 * (1 - inset / 8)))
    return cap, inset * cap / 8, h * inset / (bottom - top - 2 * inset)
end

-- How far a bar's border is drawn outside the bar itself, sideways and up or
-- down. The click area uses it to reach the border's outer edge exactly.
function FP:GetBarOutset(style, w, h, castbar)
    style = self:GetBarStyle(style)
    if style == "CLASSIC" then
        local m = self.mult or 1
        return m, m
    end
    local _, _, _, _, _, top, bottom, inset = RoundedArt(self, style)
    local _, x, y = RoundedOutset(w or 0, h or 0, castbar, top, bottom, inset)
    return x, y
end

function FP:ApplyBarStyle(bar, style, castbar, borderColor)
    style = self:GetBarStyle(style)
    if style == "CLASSIC" then
        if bar._fruitplatesRounded then
            for i = 1, 3 do bar._fruitplatesRoundedBorder[i]:Hide() end
            SetClassicBorder(bar, true)
            bar._fruitplatesRounded = nil
            bar._fruitplatesBarStyle = nil
        end
        -- The 1 px line: the saved Classic colour, or the addon's border
        -- colour it was drawn with. Sent only when it changes.
        local d = self:GetDefaultBorderColor("CLASSIC")
        local r, g, b = d.r, d.g, d.b
        if borderColor then
            r, g, b = tonumber(borderColor.r) or r, tonumber(borderColor.g) or g, tonumber(borderColor.b) or b
        end
        if bar._fruitplatesClassicR ~= r or bar._fruitplatesClassicG ~= g or bar._fruitplatesClassicB ~= b then
            self:SetBorderColor(bar, r, g, b, 1)
            bar._fruitplatesClassicR, bar._fruitplatesClassicG, bar._fruitplatesClassicB = r, g, b
        end
        return
    end

    -- The supplied castbar artwork has no outer shadow. Use it for the
    -- clean variant, and the healthbar artwork for the shadowed variant.
    -- Nothing saved keeps the gold art as shipped. A saved colour tints the
    -- white copy instead, so it shows as picked: the client multiplies, and
    -- the gold has almost no blue, so tinting the gold turned blue into black.
    -- Greying the gold in the client (SetDesaturated) is no way round it: a
    -- greyed texture loses its tint.
    local tr, tg, tb, shipped = self:GetRoundedBorderColor(borderColor)
    local path, l, a, b, r, top, bottom, inset = RoundedArt(self, style, not shipped)

    local strip = bar._fruitplatesRoundedBorder
    if not strip then
        strip = NewStrip(bar, "OVERLAY", 1)
        bar._fruitplatesRoundedBorder = strip
    end
    local newArt = bar._fruitplatesBorderPath ~= path
    if newArt then
        bar._fruitplatesBorderPath = path
        strip[1]:SetTexture(path)
        strip[1]:SetTexCoord(l / 128, a / 128, top / 32, bottom / 32)
        strip[2]:SetTexture(path)
        strip[2]:SetTexCoord(a / 128, b / 128, top / 32, bottom / 32)
        strip[3]:SetTexture(path)
        strip[3]:SetTexCoord(b / 128, r / 128, top / 32, bottom / 32)
    end

    -- Sent only when the tint or the art changes; this runs on layout changes,
    -- never per refresh.
    if newArt or bar._fruitplatesBorderR ~= tr or bar._fruitplatesBorderG ~= tg or bar._fruitplatesBorderB ~= tb then
        for i = 1, 3 do
            strip[i]:SetVertexColor(tr, tg, tb)
        end
        bar._fruitplatesBorderR, bar._fruitplatesBorderG, bar._fruitplatesBorderB = tr, tg, tb
    end

    -- Align the gold stroke to the fill edges, not the transparent padding.
    local w, h = bar:GetWidth(), bar:GetHeight()
    local cap, x, y = RoundedOutset(w, h, castbar, top, bottom, inset)

    local left, middle, right = strip[1], strip[2], strip[3]
    left:ClearAllPoints()
    left:SetPoint("TOPLEFT", bar, "TOPLEFT", -x, y)
    left:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", -x, -y)
    left:SetWidth(cap)
    right:ClearAllPoints()
    right:SetPoint("TOPRIGHT", bar, "TOPRIGHT", x, y)
    right:SetPoint("BOTTOMRIGHT", bar, "BOTTOMRIGHT", x, -y)
    right:SetWidth(cap)
    middle:ClearAllPoints()
    middle:SetPoint("TOPLEFT", left, "TOPRIGHT", 0, 0)
    middle:SetPoint("BOTTOMRIGHT", right, "BOTTOMLEFT", 0, 0)

    if not bar._fruitplatesRounded then
        SetClassicBorder(bar, false)
        if bar.OutlineTop then
            bar.OutlineTop:Hide()
            bar.OutlineBottom:Hide()
            bar.OutlineLeft:Hide()
            bar.OutlineRight:Hide()
        end
        for i = 1, 3 do strip[i]:Show() end
    end
    bar._fruitplatesRounded = true
    bar._fruitplatesBarStyle = style
end

-- 3.3.5 has no texture masks. Crop the icon into seven horizontal strips
-- over an alpha-edged backing. Keep the original texture loaded for Classic.
local ICON_BANDS = {
    {0.135, 0, 0.025},
    {0.075, 0.025, 0.065},
    {0.035, 0.065, 0.12},
    {0, 0.12, 0.88},
    {0.035, 0.88, 0.935},
    {0.075, 0.935, 0.975},
    {0.135, 0.975, 1},
}
local ICON_BACKING = [[Interface\AddOns\FruitPlates\Media\Textures\RoundedIconBacking.tga]]

function FP:SetIconSquareBorder(icon, shown)
    SetClassicBorder(icon, shown)
    if shown then icon.backdrop:Show() else icon.backdrop:Hide() end
end

function FP:ApplyRoundedIcon(icon, source, rounded, path, left, right, top, bottom)
    local skin = icon._fruitplatesRoundedIconSkin
    if not rounded then
        if not icon._fruitplatesRoundedIcon then return end
        skin.backing:Hide()
        for i = 1, #ICON_BANDS do skin[i]:Hide() end
        source:Show()
        icon._fruitplatesRoundedIcon = nil
        return
    end

    if not skin then
        skin = {}
        local backing = icon:CreateTexture(nil, "BACKGROUND")
        backing:SetTexture(ICON_BACKING)
        local m = self.mult or 1
        backing:SetPoint("TOPLEFT", icon, "TOPLEFT", -m, m)
        backing:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", m, -m)
        skin.backing = backing
        for i = 1, #ICON_BANDS do
            skin[i] = icon:CreateTexture(nil, "ARTWORK")
        end
        icon._fruitplatesRoundedIconSkin = skin
    end

    local wasRounded = icon._fruitplatesRoundedIcon
    if not wasRounded then
        source:Hide()
        skin.backing:Show()
        icon._fruitplatesRoundedIcon = true
    end

    local w, h = icon:GetWidth(), icon:GetHeight()
    if skin.width ~= w or skin.height ~= h then
        for i, band in ipairs(ICON_BANDS) do
            local tex = skin[i]
            tex:ClearAllPoints()
            tex:SetPoint("TOPLEFT", icon, "TOPLEFT", w * band[1], -h * band[2])
            tex:SetPoint("BOTTOMRIGHT", icon, "TOPLEFT", w * (1 - band[1]), -h * band[3])
        end
        skin.width, skin.height = w, h
    end

    if not path then
        if not wasRounded or skin.hasTexture then
            for i = 1, #ICON_BANDS do skin[i]:Hide() end
        end
        skin.hasTexture = nil
        return
    end

    if skin.texture ~= path then
        for i = 1, #ICON_BANDS do skin[i]:SetTexture(path) end
        skin.texture = path
    end
    if skin.left ~= left or skin.right ~= right or skin.top ~= top or skin.bottom ~= bottom then
        local dx, dy = right - left, bottom - top
        for i, band in ipairs(ICON_BANDS) do
            skin[i]:SetTexCoord(left + dx * band[1], right - dx * band[1],
                top + dy * band[2], top + dy * band[3])
        end
        skin.left, skin.right, skin.top, skin.bottom = left, right, top, bottom
    end
    if not wasRounded or not skin.hasTexture then
        for i = 1, #ICON_BANDS do skin[i]:Show() end
        skin.hasTexture = true
    end
end
