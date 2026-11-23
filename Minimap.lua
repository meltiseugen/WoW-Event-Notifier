local addonName, addon = ...
local icon = LibStub("LibDBIcon-1.0")

function addon:InitializeMinimapButton()
    self.db.minimap = type(self.db.minimap) == "table" and self.db.minimap or {}
    self.db.minimap.hide = self.db.minimap.hide == true

    local launcher = LibStub("LibDataBroker-1.1"):NewDataObject(addonName, {
        type = "launcher",
        label = "Event Notifier",
        icon = "Interface\\Icons\\INV_Misc_PocketWatch_01",
        OnClick = function() addon:ShowOptions() end,
        OnTooltipShow = function(tooltip)
            tooltip:AddLine("Event Notifier")
            tooltip:AddLine("Click to open the event selection window.", 1, 1, 1)
            tooltip:AddLine("Drag to move around the minimap.", 0.7, 0.7, 0.7)
        end,
    })
    icon:Register(addonName, launcher, self.db.minimap)
end

function addon:SetMinimapButtonShown(shown)
    self.db.minimap.hide = not shown
    if shown then icon:Show(addonName) else icon:Hide(addonName) end
    self:UpdateOptions()
end
