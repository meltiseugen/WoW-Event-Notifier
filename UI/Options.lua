local _, addon = ...
local window
local LayoutRows
local RebuildReminders

local function EditableReminders(row)
    local settings = addon:GetOptionEntry("earlyReminders", row.event.key, true)
    for index, control in ipairs(row.earlyControls) do
        control.settings = settings.reminders[index]
    end
    return settings
end

local function Label(parent, text, x, y, template)
    local label = parent:CreateFontString(nil, "OVERLAY", template or "GameFontHighlightSmall")
    label:SetPoint("TOPLEFT", x, y)
    label:SetText(text)
    label:SetJustifyH("LEFT")
    return label
end

local function Checkbox(parent, text, x, y)
    local button = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    button:SetPoint("TOPLEFT", x, y)
    button:SetHitRectInsets(0, -320, 0, 0)
    button.label = button:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    button.label:SetPoint("LEFT", button, "RIGHT", 0, 0)
    button.label:SetText(text)
    return button
end

local function TopTab(parent, text, x, y, width)
    parent.tabPadding, parent.minTabWidth, parent.maxTabWidth = 0, width, width
    local tab = CreateFrame("Button", nil, parent, "PanelTopTabButtonTemplate")
    tab:SetText(text)
    PanelTemplates_TabResize(tab, 0, width)
    tab:HookScript("OnShow", function(button) PanelTemplates_TabResize(button, 0, width) end)
    tab:SetPoint("TOPLEFT", x, y)
    return tab
end

local function TabContent(parent)
    local panel = CreateFrame("Frame", nil, parent)
    local border = panel:CreateTexture(nil, "BORDER")
    border:SetColorTexture(0.35, 0.35, 0.35)
    border:SetHeight(1)
    border:SetPoint("TOPLEFT")
    border:SetPoint("TOPRIGHT")
    return panel
end

local function SaveFocusedReminders()
    for _, input in ipairs(window and window.settingInputs or {}) do
        if input:HasFocus() then input:ClearFocus() end
    end
    for _, row in ipairs(window and window.rows or {}) do
        for _, control in ipairs(row.earlyControls) do
            if control.input:HasFocus() then control.input:ClearFocus() end
        end
    end
end

local function EventDestination(event)
    for _, entry in pairs(addon.active or {}) do
        if entry.event and entry.event.key == event.key then
            local point = addon:GetNotificationDestination({ eventKey = event.key, areaPoiID = entry.areaPoiID,
                mapID = entry.mapID, questID = entry.questID, vignetteGUID = entry.vignetteGUID,
                waypoint = entry.waypoint, endTime = entry.endTime, calendar = entry.calendar,
                reminder = entry.reminder })
            if point then return point end
        end
    end
    return addon:GetNotificationDestination({ eventKey = event.key })
end

local function EarlyControls(parent, event, row, settings)
    local field = event.earlyReminderDays and "days" or "minutes"
    local Normalize = event.earlyReminderDays and addon.NormalizeEarlyDays or addon.NormalizeEarlyMinutes
    local control = { settings = settings, field = field }
    control.frame = CreateFrame("Frame", nil, parent)
    control.frame:SetSize(394, 30)
    local early = Checkbox(control.frame, "Enable early reminder", 0, 0)
    early:SetSize(24, 24)
    early:SetHitRectInsets(0, -150, 0, 0)
    early.label:SetFontObject(GameFontHighlightSmall)
    early:SetScript("OnClick", function(button)
        EditableReminders(row)
        control.settings.enabled = button:GetChecked() and true or false
        addon:UpdateOptions()
        addon:QueueRefresh()
    end)
    local minutes = CreateFrame("EditBox", nil, control.frame, "InputBoxTemplate")
    minutes:SetSize(44, 22)
    minutes:SetPoint("TOPLEFT", 182, -1)
    minutes:SetAutoFocus(false)
    minutes:SetNumeric(true)
    minutes:SetMaxLetters(event.earlyReminderDays and 3 or 2)
    local function SaveMinutes(input)
        local value = Normalize(addon, input:GetText())
        if value ~= control.settings[field] then
            EditableReminders(row)
            control.settings[field] = value
        end
        input:SetText(value and tostring(value) or "")
        addon:QueueRefresh()
    end
    minutes:SetScript("OnEditFocusLost", SaveMinutes)
    minutes:SetScript("OnEnterPressed", function(input)
        SaveMinutes(input)
        input:ClearFocus()
    end)
    minutes:SetScript("OnEscapePressed", function(input)
        input:SetText(control.settings[field] and tostring(control.settings[field]) or "")
        input:ClearFocus()
    end)
    Label(control.frame, event.earlyReminderDays and "days before (1-365)" or "min before (1-10)", 232, -7)
    control.check, control.input = early, minutes
    control.remove = CreateFrame("Button", nil, control.frame, "UIPanelButtonTemplate")
    control.remove:SetSize(22, 22)
    control.remove:SetPoint("TOPLEFT", 364, -1)
    control.remove:SetText("-")
    control.remove:SetScript("OnClick", function()
        SaveFocusedReminders()
        local saved = EditableReminders(row).reminders
        for index, value in ipairs(saved) do
            if value == control.settings then table.remove(saved, index); break end
        end
        for index, value in ipairs(row.earlyControls) do
            if value == control then table.remove(row.earlyControls, index); break end
        end
        control.frame:Hide()
        LayoutRows()
        addon:UpdateOptions()
        addon:QueueRefresh()
    end)
    row.earlyControls[#row.earlyControls + 1] = control
    return control
end

function addon:UpdateOptions()
    if not window or not window:IsShown() then return end
    if window.countdownCheck then window.countdownCheck:SetChecked(self:GetOption("countdownHUDEnabled")) end
    if window.perCharacterCheck then window.perCharacterCheck:SetChecked(EventNotifierDB.perCharacterEnabled ~= false) end
    if window.minimapCheck then
        window.minimapCheck:SetChecked(not self.db.minimap.hide)
    end
    if window.redundantCheck then
        window.redundantCheck:SetChecked(self:GetOption("redundantReminders"))
        window.intervalInput:SetEnabled(self:GetOption("redundantReminders"))
        for _, input in ipairs(window.settingInputs) do
            if not input:HasFocus() then input:SetText(tostring(self:GetOption(input.settingKey))) end
        end
    end
    for _, row in ipairs(window.rows) do
        if row.waypoint then
            if not InCombatLockdown() then
                row.waypointAvailable = EventDestination(row.event) ~= nil
            elseif row.waypointAvailable == nil then
                local point = row.event.waypoint
                if row.event.factionWaypoints and UnitFactionGroup then
                    point = row.event.factionWaypoints[UnitFactionGroup("player")] or point
                end
                row.waypointAvailable = point and self:Location(point.mapID, point.x, point.y) ~= nil or false
            end
            row.waypoint:SetShown(row.waypointAvailable)
        end
        local selected = self:GetOptionEntry("selected", row.event.key)
        row.check:SetChecked(selected)
        for _, control in ipairs(row.earlyControls) do
            control.check:SetChecked(control.settings.enabled)
            control.check:SetEnabled(selected)
            control.input:SetEnabled(selected and control.settings.enabled)
            if not control.input:HasFocus() then
                local value = control.settings[control.field]
                control.input:SetText(value and tostring(value) or "")
            end
        end
        if row.addReminder then row.addReminder:SetEnabled(selected) end
        local available = false
        for _, entry in pairs(self.active or {}) do
            if entry.event.key == row.event.key then
                available = true
                break
            end
        end
        row.status:SetText(available and (row.event.visitReminder and "|cffffcc66Reminder|r"
            or "|cff66dd88Available|r") or "")
    end
end

function addon:ToggleOptions()
    if window then
        window:SetShown(not window:IsShown())
        if window:IsShown() then
            self:QueueRefresh(true)
            self:UpdateOptions()
        end
        return
    end

    window = CreateFrame("Frame", "EventNotifierOptions", UIParent, "BasicFrameTemplateWithInset")
    window:SetSize(480, 648)
    window:SetPoint("CENTER")
    window:SetClampedToScreen(true)
    window:SetMovable(true)
    window:EnableMouse(true)
    window:RegisterForDrag("LeftButton")
    window:SetScript("OnDragStart", window.StartMoving)
    window:SetScript("OnDragStop", window.StopMovingOrSizing)
    -- Keep every main-window control below the Rewards dialog.
    window:SetFrameStrata("HIGH")
    window.TitleText:SetText("Event Notifier")
    table.insert(UISpecialFrames, "EventNotifierOptions")

    local content = TabContent(window)
    content:SetPoint("TOPLEFT", 12, -99)
    content:SetPoint("BOTTOMRIGHT", -12, 76)
    window.panels, window.tabs, window.rows = {}, {}, {}
    window:SetScript("OnHide", SaveFocusedReminders)
    window.scopeTabs = {}
    local SelectTab, settingsTab
    local function UpdateScopeTabs()
        local scope = self:GetOptionsScope()
        for key, tab in pairs(window.scopeTabs) do
            if window.selectedTab ~= "settings" and key == scope then PanelTemplates_SelectTab(tab)
            else PanelTemplates_DeselectTab(tab) end
            if key == "character" then tab:SetShown(EventNotifierDB.perCharacterEnabled ~= false) end
        end
        if settingsTab then
            settingsTab:ClearAllPoints()
            settingsTab:SetPoint("TOPLEFT", EventNotifierDB.perCharacterEnabled ~= false and 320 or 170, -40)
        end
    end
    local function SelectScope(scope)
        SaveFocusedReminders()
        self.optionsScope = scope
        if window.resetOverrides then window.resetOverrides:SetShown(scope == "character") end
        if window.selectedTab == "settings" then
            SelectTab(window.lastEventTab or "expansions")
        end
        UpdateScopeTabs()
        if RebuildReminders then RebuildReminders() end
        self:UpdateOptions()
    end
    for index, scope in ipairs({ { key = "global", label = "Global" },
        { key = "character", label = "Per Character" } }) do
        local tab = TopTab(window, scope.label, 20 + (index - 1) * 150, -40, 145)
        window.scopeTabs[scope.key] = tab
        tab:SetScript("OnClick", function() SelectScope(scope.key) end)
    end
    window.resetOverrides = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
    window.resetOverrides:SetSize(180, 24)
    window.resetOverrides:SetPoint("BOTTOMRIGHT", -20, 38)
    window.resetOverrides:SetText("Use Global for All")
    window.resetOverrides:SetScript("OnClick", function()
        SaveFocusedReminders()
        for key in pairs(EventNotifierCharacterDB.selected) do EventNotifierCharacterDB.selected[key] = nil end
        for key in pairs(EventNotifierCharacterDB.earlyReminders) do EventNotifierCharacterDB.earlyReminders[key] = nil end
        RebuildReminders()
        self:UpdateOptions()
        self:QueueRefresh(true)
    end)
    settingsTab = TopTab(window, "Settings", 320, -40, 140)
    settingsTab:SetScript("OnClick", function() SelectTab("settings") end)
    local categories = {
        { key = "expansions", name = "Expansions" },
        { key = "holidays", name = "Holidays" },
        { key = "general", name = "General" },
        { key = "settings", name = "Settings" },
    }
    SelectTab = function(key)
        SaveFocusedReminders()
        window.selectedTab = key
        if key ~= "settings" then window.lastEventTab = key end
        if key == "settings" then PanelTemplates_SelectTab(settingsTab)
        else PanelTemplates_DeselectTab(settingsTab) end
        window.resetOverrides:SetShown(key ~= "settings" and self:GetOptionsScope() == "character")
        UpdateScopeTabs()
        for category, panel in pairs(window.panels) do
            panel:SetShown(category == key)
            local tab = window.tabs[category]
            if tab then
                if category == key then PanelTemplates_SelectTab(tab)
                else PanelTemplates_DeselectTab(tab) end
                tab:SetShown(key ~= "settings")
            end
        end
        if LayoutRows then LayoutRows() end
        self:UpdateOptions()
    end
    for index, category in ipairs(categories) do
        local panel = CreateFrame("Frame", nil, window)
        panel:SetPoint("TOPLEFT", 16, -110)
        panel:SetSize(448, 450)
        window.panels[category.key] = panel
        if category.key ~= "settings" then
            local tab = TopTab(window, category.name, 20 + (index - 1) * 110, -70, 106)
            tab:SetScript("OnClick", function() SelectTab(category.key) end)
            window.tabs[category.key] = tab
        end
    end

    local expansionNames = { "Midnight", "The War Within", "Dragonflight", "Shadowlands", "Battle for Azeroth", "Legion" }
    local knownExpansions = {}
    for _, name in ipairs(expansionNames) do knownExpansions[name] = true end
    for _, event in ipairs(self.events) do
        if event.expansion and not knownExpansions[event.expansion] then
            expansionNames[#expansionNames + 1] = event.expansion
            knownExpansions[event.expansion] = true
        end
    end
    local expansionTabs, expansionPanels, expansionChecklists, expansionPositions = {}, {}, {}, {}
    local function SelectExpansionTab(name)
        SaveFocusedReminders()
        for group, panel in pairs(expansionPanels) do
            panel:SetShown(group == name)
            if group == name then PanelTemplates_SelectTab(expansionTabs[group])
            else PanelTemplates_DeselectTab(expansionTabs[group]) end
        end
        if LayoutRows then LayoutRows() end
        self:UpdateOptions()
    end
    local tabRows = math.ceil(#expansionNames / 3)
    for index, name in ipairs(expansionNames) do
        local tab = TopTab(window.panels.expansions, name, 4 + ((index - 1) % 3) * 148,
            -8 - math.floor((index - 1) / 3) * 30, 144)
        tab:SetScript("OnClick", function() SelectExpansionTab(name) end)
        expansionTabs[name] = tab
        local panel = TabContent(window.panels.expansions)
        panel:SetPoint("TOPLEFT", 0, -10 - tabRows * 30)
        panel:SetSize(448, 310)
        expansionPanels[name] = panel
        local groupScroll = CreateFrame("ScrollFrame", nil, panel, "UIPanelScrollFrameTemplate")
        groupScroll:SetPoint("TOPLEFT", 0, -2)
        groupScroll:SetPoint("BOTTOMRIGHT", -26, 0)
        local groupChecklist = CreateFrame("Frame", nil, groupScroll)
        groupChecklist:SetSize(422, 310)
        groupScroll:SetScrollChild(groupChecklist)
        expansionChecklists[name], expansionPositions[name] = groupChecklist, -8
    end

    local holidayGroups = {
        { key = "major", name = "Major", group = "Major holidays" },
        { key = "minor", name = "Minor", group = "Minor holidays" },
        { key = "recurring", name = "Recurring", group = "Recurring celebrations" },
        { key = "micro", name = "Micro-holidays", group = "Micro-holidays" },
    }
    window.holidayTabs, window.holidayPanels = {}, {}
    local holidayChecklists, holidayPositions = {}, {}
    local function SelectHolidayTab(key)
        SaveFocusedReminders()
        window.selectedHolidayTab = key
        for group, panel in pairs(window.holidayPanels) do
            panel:SetShown(group == key)
            if group == key then
                PanelTemplates_SelectTab(window.holidayTabs[group])
            else
                PanelTemplates_DeselectTab(window.holidayTabs[group])
            end
        end
        if LayoutRows then LayoutRows() end
        self:UpdateOptions()
    end
    for index, group in ipairs(holidayGroups) do
        local tab = TopTab(window.panels.holidays, group.name, 4 + (index - 1) * 110, -8, 106)
        tab:SetScript("OnClick", function() SelectHolidayTab(group.key) end)
        window.holidayTabs[group.key] = tab
        local panel = TabContent(window.panels.holidays)
        panel:SetPoint("TOPLEFT", 0, -40)
        panel:SetSize(448, 310)
        window.holidayPanels[group.key] = panel
        local groupScroll = CreateFrame("ScrollFrame", nil, panel, "UIPanelScrollFrameTemplate")
        groupScroll:SetPoint("TOPLEFT", 0, -2)
        groupScroll:SetPoint("BOTTOMRIGHT", -26, 0)
        local groupChecklist = CreateFrame("Frame", nil, groupScroll)
        groupChecklist:SetSize(422, 310)
        groupScroll:SetScrollChild(groupChecklist)
        holidayChecklists[group.group], holidayPositions[group.group] = groupChecklist, -8
    end

    local positions = { general = -12 }
    local previousGroup = {}
    for _, event in ipairs(self.events) do
        local category = event.category or "midnight"
        local expansion = event.expansion or "Midnight"
        local parent = category == "general" and window.panels.general
            or category == "holidays" and holidayChecklists[event.holidayGroup] or expansionChecklists[expansion]
        local y = category == "holidays" and holidayPositions[event.holidayGroup]
            or category == "general" and positions.general or expansionPositions[expansion]
        local heading
        if category == "midnight" then
            local group = expansion == "Midnight" and (event.reminder and "Weekly and on-demand activities" or "Recurring world events") or nil
            if group and group ~= previousGroup[expansion] then
                heading = Label(parent, group, 4, y - 4, "GameFontNormal")
                y = y - 28
                previousGroup[expansion] = group
            end
        end
        local check = Checkbox(parent, event.name, 0, y)
        check:SetHitRectInsets(0, -240, 0, 0)
        check:SetScript("OnClick", function(button)
            local target = self:GetOptionsScope() == "character" and EventNotifierCharacterDB or EventNotifierDB
            target.selected[event.key] = button:GetChecked() and true or false
            self:UpdateOptions()
            self:QueueRefresh()
        end)
        check:SetScript("OnEnter", function(button)
            GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
            GameTooltip:SetText(event.name)
            GameTooltip:AddLine(event.description, 1, 1, 1, true)
            if event.location then GameTooltip:AddLine("Where: " .. event.location, 1, 0.82, 0, true) end
            if event.recurrence then GameTooltip:AddLine(event.recurrence .. ". Exact times follow the calendar.", 0.8, 0.8, 0.8, true) end
            GameTooltip:Show()
        end)
        check:SetScript("OnLeave", function() GameTooltip:Hide() end)
        local status = Label(parent, "", 352, y - 10)
        local note = Label(parent, category == "holidays" and "" or event.timing, 34, y - 30)
        note:SetWidth(category == "midnight" and 380 or 404)
        note:SetWordWrap(true)
        note:SetTextColor(0.65, 0.65, 0.65)
        local row = { event = event, check = check, status = status, note = note,
            parent = parent, heading = heading, earlyControls = {} }
        row.waypoint = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
        row.waypoint:SetSize(22, 22)
        row.waypoint:Hide()
        local waypointIcon = row.waypoint:CreateTexture(nil, "ARTWORK")
        waypointIcon:SetPoint("TOPLEFT", 3, -3)
        waypointIcon:SetPoint("BOTTOMRIGHT", -3, 3)
        waypointIcon:SetTexture("Interface\\Icons\\INV_Misc_Map_01")
        row.waypoint:SetScript("OnClick", function() self:SetWaypoint(EventDestination(event)) end)
        row.waypoint:SetScript("OnEnter", function(button)
            GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
            GameTooltip:SetText("Event waypoint")
            if EventDestination(event) then
                GameTooltip:AddLine("Click to set the destination.", 1, 1, 1, true)
            elseif InCombatLockdown() then
                GameTooltip:AddLine("Unavailable during combat.", 1, 1, 1, true)
            else
                GameTooltip:AddLine("No location is currently available for this event.", 1, 1, 1, true)
            end
            GameTooltip:Show()
        end)
        row.waypoint:SetScript("OnLeave", function() GameTooltip:Hide() end)
        if self:HasEventRewards(event.key) then
            note:SetWidth(264)
            row.rewards = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
            row.rewards:SetSize(80, 22)
            row.rewards:SetPoint("TOPLEFT", 330, y - 4)
            row.rewards:SetText("Rewards")
            row.rewards:SetScript("OnClick", function() self:ShowEventRewards(event.key) end)
        end
        if event.earlyReminder or event.earlyReminderDays then
            local settings = self:GetOptionEntry("earlyReminders", event.key)
            for _, saved in ipairs(settings.reminders) do EarlyControls(parent, event, row, saved) end
            row.addReminder = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
            row.addReminder:SetSize(22, 22)
            row.addReminder:SetText("+")
            row.addReminder:SetScript("OnClick", function()
                if not self:GetOptionEntry("selected", event.key) then return end
                SaveFocusedReminders()
                settings = EditableReminders(row)
                local saved = { enabled = true }
                settings.reminders[#settings.reminders + 1] = saved
                local control = EarlyControls(parent, event, row, saved)
                LayoutRows()
                self:UpdateOptions()
                control.input:SetFocus()
                self:QueueRefresh()
            end)
            row.addReminder:SetScript("OnEnter", function(button)
                GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
                GameTooltip:SetText("Add an early reminder")
                GameTooltip:AddLine(event.earlyReminderDays
                    and "Remind each day from this many days before the holiday through its start date. Overlapping windows give one alert per day."
                    or "Add another reminder 1-10 minutes before this event starts.", 1, 1, 1, true)
                GameTooltip:Show()
            end)
            row.addReminder:SetScript("OnLeave", function() GameTooltip:Hide() end)
        end
        window.rows[#window.rows + 1] = row
        if category == "holidays" then
            holidayPositions[event.holidayGroup] = y - (44 + 32 * #row.earlyControls + 4)
        elseif category == "general" then
            positions.general = y - (#row.earlyControls > 0 and (48 + 32 * #row.earlyControls) or 44)
        else
            expansionPositions[expansion] = y - (#row.earlyControls > 0 and (48 + 32 * #row.earlyControls) or 44)
        end
    end
    LayoutRows = function()
        local offsets = {}
        for _, row in ipairs(window.rows) do
            local y = offsets[row.parent] or (row.event.category == "general" and -12 or -8)
            local function Place(widget, x, offset)
                if not widget then return end
                widget:ClearAllPoints()
                widget:SetPoint("TOPLEFT", x, y + offset)
            end
            if row.heading then Place(row.heading, 4, -4); y = y - 28 end
            Place(row.check, 0, 0); Place(row.note, 34, -30)
            Place(row.status, row.rewards and 306 or 352, row.rewards and -30 or -10)
            Place(row.waypoint, 280, -4); Place(row.addReminder, 306, -4); Place(row.rewards, 330, -4)
            local extraNoteHeight = math.max(0, (row.note:GetStringHeight() or 0) - 14)
            for index, control in ipairs(row.earlyControls) do
                Place(control.frame, 28, -44 - extraNoteHeight - (index - 1) * 32)
            end
            offsets[row.parent] = y - (#row.earlyControls > 0 and (48 + 32 * #row.earlyControls) or 44) - extraNoteHeight
        end
        for _, groupChecklist in pairs(expansionChecklists) do
            groupChecklist:SetHeight(math.max(310, -(offsets[groupChecklist] or 0) + 8))
        end
        for _, groupChecklist in pairs(holidayChecklists) do
            groupChecklist:SetHeight(math.max(310, -(offsets[groupChecklist] or 0) + 8))
        end
    end
    LayoutRows()
    RebuildReminders = function()
        for _, row in ipairs(window.rows) do
            if row.event.earlyReminder or row.event.earlyReminderDays then
                for _, control in ipairs(row.earlyControls) do control.frame:Hide() end
                row.earlyControls = {}
                local settings = self:GetOptionEntry("earlyReminders", row.event.key)
                for _, saved in ipairs(settings.reminders) do EarlyControls(row.parent, row.event, row, saved) end
            end
        end
        LayoutRows()
    end
    SelectExpansionTab("Midnight")
    SelectHolidayTab("major")

    local settingsPanels, settingsTabs = {}, {}
    local function SelectSettingsSection(key)
        SaveFocusedReminders()
        for section, panel in pairs(settingsPanels) do
            panel:SetShown(section == key)
            if section == key then PanelTemplates_SelectTab(settingsTabs[section])
            else PanelTemplates_DeselectTab(settingsTabs[section]) end
        end
        self:UpdateOptions()
    end
    for index, section in ipairs({ { key = "notifications", name = "Notifications" },
        { key = "display", name = "HUD & Minimap" } }) do
        local tab = TopTab(window.panels.settings, section.name, 4 + (index - 1) * 148, 40, 144)
        tab:SetScript("OnClick", function() SelectSettingsSection(section.key) end)
        settingsTabs[section.key] = tab
        local panel = CreateFrame("Frame", nil, window.panels.settings)
        panel:SetAllPoints()
        settingsPanels[section.key] = panel
    end
    local notificationsPanel, displayPanel = settingsPanels.notifications, settingsPanels.display

    Label(notificationsPanel, "Notification position", 4, -12, "GameFontNormal")
    local move = CreateFrame("Button", nil, notificationsPanel, "UIPanelButtonTemplate")
    move:SetSize(160, 26)
    move:SetPoint("TOPLEFT", 4, -36)
    move:SetText("Move Notifications")
    move:SetScript("OnClick", function() self:ToggleNotificationMove() end)
    local resetPosition = CreateFrame("Button", nil, notificationsPanel, "UIPanelButtonTemplate")
    resetPosition:SetSize(130, 26)
    resetPosition:SetPoint("LEFT", move, "RIGHT", 10, 0)
    resetPosition:SetText("Reset Position")
    resetPosition:SetScript("OnClick", function() self:ResetNotificationPosition() end)

    Label(notificationsPanel, "Reminders", 4, -112, "GameFontNormal")
    window.redundantCheck = Checkbox(notificationsPanel, "Enable redundant reminders", 0, -132)
    window.redundantCheck:SetScript("OnClick", function(button)
        self:SetOption("redundantReminders", button:GetChecked() and true or false)
        self:ResetRedundantReminderTimer()
        self:UpdateOptions()
    end)
    window.settingInputs = {}
    local function NumberSetting(parent, key, x, y, maximum, changed, minimum)
        local input = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
        input:SetSize(48, 22)
        input:SetPoint("TOPLEFT", x, y)
        input:SetAutoFocus(false)
        input:SetNumeric(true)
        input:SetMaxLetters(4)
        input.settingKey = key
        local function Save(box)
            local value = tonumber(box:GetText()) or self:GetOption(key)
            value = math.max(minimum or 1, math.min(maximum, math.floor(value)))
            if value ~= self:GetOption(key) then self:SetOption(key, value) end
            box:SetText(tostring(value))
            if changed then changed() end
        end
        input:SetScript("OnEditFocusLost", Save)
        input:SetScript("OnEnterPressed", function(box) box:ClearFocus() end)
        input:SetScript("OnEscapePressed", function(box)
            box:SetText(tostring(self:GetOption(key))); box:ClearFocus()
        end)
        window.settingInputs[#window.settingInputs + 1] = input
        return input
    end
    NumberSetting(notificationsPanel, "notificationScale", 16, -70, 150, function()
        self:UpdateNotificationScale()
    end, 50)
    Label(notificationsPanel, "notification size % (50–150)", 76, -76)
    window.intervalInput = NumberSetting(notificationsPanel, "redundantInterval", 16, -168, 1440, function()
        self:ResetRedundantReminderTimer()
    end)
    Label(notificationsPanel, "minutes between reminders (1–1440)", 76, -174)
    Label(notificationsPanel, "Notification duration", 4, -207, "GameFontNormal")
    NumberSetting(notificationsPanel, "notificationDuration", 16, -230, 300)
    Label(notificationsPanel, "seconds to display alerts (1–300)", 76, -236)

    Label(notificationsPanel, "Test notifications", 4, -272, "GameFontNormal")
    local test = CreateFrame("Button", nil, notificationsPanel, "UIPanelButtonTemplate")
    test:SetSize(200, 26)
    test:SetPoint("TOPLEFT", 4, -292)
    test:SetText("Test All")
    test:SetScript("OnClick", function() self:TestAlert("all") end)

    Label(notificationsPanel, "Event tracking", 4, -337, "GameFontNormal")
    window.perCharacterCheck = Checkbox(notificationsPanel, "Enable per-character event tracking", 0, -357)
    window.perCharacterCheck:SetScript("OnClick", function(button)
        SaveFocusedReminders()
        local previouslySelected = {}
        for _, event in ipairs(self.events) do previouslySelected[event.key] = self.db.selected[event.key] end
        EventNotifierDB.perCharacterEnabled = button:GetChecked() and true or false
        if not EventNotifierDB.perCharacterEnabled then self.optionsScope = "global" end
        for _, event in ipairs(self.events) do
            if previouslySelected[event.key] and not self.db.selected[event.key] then
                self:DismissEventNotifications(event.key)
            end
        end
        UpdateScopeTabs()
        RebuildReminders()
        self:UpdateCountdownHUD()
        self:UpdateOptions()
        self:QueueRefresh(true)
    end)

    Label(displayPanel, "Minimap button", 4, -12, "GameFontNormal")
    window.minimapCheck = Checkbox(displayPanel, "Show minimap button", 0, -32)
    window.minimapCheck:SetScript("OnClick", function(button)
        self:SetMinimapButtonShown(button:GetChecked() and true or false)
    end)

    Label(displayPanel, "Countdown HUD", 4, -78, "GameFontNormal")
    window.countdownCheck = Checkbox(displayPanel, "Show countdown HUD", 0, -98)
    window.countdownCheck:SetScript("OnClick", function(button)
        self:SetOption("countdownHUDEnabled", button:GetChecked() and true or false)
        self:UpdateCountdownHUD()
        self:QueueRefresh(true)
        self:UpdateOptions()
    end)
    local moveHUD = CreateFrame("Button", nil, displayPanel, "UIPanelButtonTemplate")
    moveHUD:SetSize(150, 26)
    moveHUD:SetPoint("TOPLEFT", 4, -132)
    moveHUD:SetText("Move / Resize HUD")
    moveHUD:SetScript("OnClick", function() self:ToggleCountdownHUDMove() end)
    local resetHUD = CreateFrame("Button", nil, displayPanel, "UIPanelButtonTemplate")
    resetHUD:SetSize(130, 26)
    resetHUD:SetPoint("LEFT", moveHUD, "RIGHT", 10, 0)
    resetHUD:SetText("Reset HUD Position")
    resetHUD:SetScript("OnClick", function() self:ResetCountdownHUDPosition() end)
    NumberSetting(displayPanel, "countdownHUDScale", 310, -134, 150, function() self:UpdateCountdownHUDScale() end, 50)
    Label(displayPanel, "HUD % (50–150)", 370, -140)
    NumberSetting(displayPanel, "countdownHUDIconsPerRow", 16, -166, 30, function() self:UpdateCountdownHUD() end)
    Label(displayPanel, "icons per row (1–30)", 76, -172)

    SelectSettingsSection("notifications")
    SelectScope(self:GetOptionsScope())
    SelectTab("expansions")
    self:QueueRefresh(true)
end

function addon:ShowOptions()
    if not window or not window:IsShown() then self:ToggleOptions() end
end
