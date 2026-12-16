-- Auras: the minimap button (1.4.0). Click: a menu (Watched auras, Place icons,
-- the loss of control alert, Settings); right-click: the page; drag: round the
-- minimap, the angle saved per character. AutoLazy's tray takes it in like any
-- other minimap button.
local _, A = ...
local db = AurasDB
local RADIUS, ANGLE = 80, 70 -- UNVERIFIED with a square minimap (Tweaks): there the tray holds it

local button = CreateFrame("Button", "Auras_Minimap", Minimap)

local function Place()
    local angle = math.rad(db.minimapAngle or ANGLE)
    button:ClearAllPoints()
    button:SetPoint("CENTER", Minimap, "CENTER", RADIUS * math.cos(angle), RADIUS * math.sin(angle))
end

-- While dragged only: the angle from the minimap's centre to the pointer.
local function Drag()
    local x, y = GetCursorPosition()
    local scale, cx, cy = Minimap:GetEffectiveScale(), Minimap:GetCenter()
    db.minimapAngle = math.floor(math.deg(math.atan2(y / scale - cy, x / scale - cx)) + 0.5)
    Place()
end

-- The menu (XMLUtil.md, Menus and dropdowns). The alert goes through the page's
-- setting, so the page shows it too.
local function Alert() return db.lossOfControl end
local function Menu(_, root)
    root:CreateTitle("Auras")
    root:CreateButton("Watched auras", A.List)
    root:CreateCheckbox("Place icons", A.Placing, function() A.Place() end)
    root:CreateCheckbox("Loss of control alert", Alert,
        function() Settings.SetValue("Auras_lossOfControl", not db.lossOfControl) end)
    root:CreateDivider()
    root:CreateButton("Settings", A.OpenPage)
end

button:SetSize(32, 32)
button:SetFrameStrata("MEDIUM")
button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
button:RegisterForDrag("LeftButton")
local icon = button:CreateTexture(nil, "BACKGROUND")
icon:SetSize(20, 20)
icon:SetPoint("CENTER", button, "CENTER", 0, 1)
icon:SetTexture("Interface\\AddOns\\Auras\\media\\Auras-Icon") -- an aura with its time running out
local border = button:CreateTexture(nil, "OVERLAY")
border:SetSize(54, 54)
border:SetPoint("TOPLEFT", button, "TOPLEFT", 0, 0)
border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
button:SetScript("OnClick", function(self, click)
    GameTooltip:Hide()
    if click == "RightButton" then A.OpenPage() else MenuUtil.CreateContextMenu(self, Menu) end
end)
button:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:SetText("Auras")
    GameTooltip:AddLine("Click: the list, Place icons, the alert. Right-click: settings. Drag: move.", 1, 1, 1)
    GameTooltip:Show()
end)
button:SetScript("OnLeave", function() GameTooltip:Hide() end)
button:SetScript("OnDragStart", function(self) GameTooltip:Hide(); self:SetScript("OnUpdate", Drag) end)
button:SetScript("OnDragStop", function(self) self:SetScript("OnUpdate", nil) end)
button:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
Place()

-- The page's switch.
function A.MinimapButton() button:SetShown(db.minimap) end
A.MinimapButton()
