-- The Auras page in ClassicAPI's Settings window (AddOn Options): one button to
-- the list, which the window cannot draw itself, and the minimap button's switch.
-- /auras opens the list directly.
local _, A = ...

local category
function A.OpenPage()
    if category then Settings.OpenToCategory(category:GetID()) end
end

SettingsRegistrar:AddRegistrant(function()
    local layout
    category, layout = Settings.RegisterVerticalLayoutCategory("Auras")
    local alert = Settings.RegisterAddOnSetting(category, "Auras_lossOfControl", "lossOfControl", AurasDB,
        Settings.VarType.Boolean, "Loss of control alert", true)
    alert:SetValueChangedCallback(A.LossOfControl)
    Settings.CreateCheckbox(category, alert,
        "While you are stunned, feared, silenced or school-locked, shows what it is and the time left near the center "
        .. "of the screen. Ctrl+Shift moves it. Turn it off if another addon does this.")
    layout:AddInitializer(CreateSettingsButtonInitializer("Watched auras", "Open the list", A.List,
        "Your buffs and your target's debuffs and buffs, each with its own icon and the time left, in groups "
        .. "that show everywhere or only in raids, dungeons, battlegrounds or the open world. "
        .. "Ctrl+Shift or Place icons moves the icons. Also: /auras", false))
    local minimap = Settings.RegisterAddOnSetting(category, "Auras_minimap", "minimap", AurasDB,
        Settings.VarType.Boolean, "Minimap button", true)
    minimap:SetValueChangedCallback(function() A.MinimapButton() end)
    Settings.CreateCheckbox(category, minimap,
        "A button on the minimap: click it for the list, Place icons and the alert; right-click it for this page.")
    Settings.RegisterAddOnCategory(category)
end)

SLASH_AURAS1 = "/auras"
SlashCmdList.AURAS = function() A.List() end

A.Rebuild() -- the icons from the saved list
