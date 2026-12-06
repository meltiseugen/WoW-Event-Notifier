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
    if window.minimapCheck then
        local hide = self.db.minimap.hide
        if self:GetOptionsScope() == "global" then hide = EventNotifierDB.minimap.hide end
        window.minimapCheck:SetChecked(not hide)
    end
    if window.redundantCheck then
        window.redundantCheck:SetChecked(self:GetOption("redundantReminders"))
        window.intervalInput:SetEnabled(self:GetOption("redundantReminders"))
        for _, input in ipairs(window.settingInputs) do
            if not input:HasFocus() then input:SetText(tostring(self:GetOption(input.settingKey))) end
        end
    end
    for _, row in ipairs(window.rows) do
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
    local function SelectScope(scope)
        SaveFocusedReminders()
        self.optionsScope = scope
        if window.resetOverrides then window.resetOverrides:SetShown(scope == "character") end
        for key, tab in pairs(window.scopeTabs) do
            if key == scope then PanelTemplates_SelectTab(tab) else PanelTemplates_DeselectTab(tab) end
        end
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
        for key in pairs(EventNotifierCharacterDB.minimap) do EventNotifierCharacterDB.minimap[key] = nil end
        for _, key in ipairs({ "redundantReminders", "redundantInterval", "notificationDuration",
            "notificationScale", "notificationPosition", "countdownHUDEnabled", "countdownHUDPosition", "countdownHUDScale" }) do EventNotifierCharacterDB[key] = nil end
        RebuildReminders()
        self:RefreshMinimapButton()
        self:UpdateNotificationScale()
        self:RefreshCountdownHUDPosition()
        self:UpdateCountdownHUDScale()
        self:UpdateCountdownHUD()
        self:ResetRedundantReminderTimer()
        self:UpdateOptions()
        self:QueueRefresh(true)
    end)
    local categories = {
        { key = "expansions", name = "Expansions" },
        { key = "holidays", name = "Holidays" },
        { key = "general", name = "General" },
        { key = "settings", name = "Settings" },
    }
    local function SelectTab(key)
        SaveFocusedReminders()
        window.selectedTab = key
        for category, panel in pairs(window.panels) do
            panel:SetShown(category == key)
            if category == key then
                PanelTemplates_SelectTab(window.tabs[category])
            else
                PanelTemplates_DeselectTab(window.tabs[category])
            end
        end
        self:UpdateOptions()
    end
    for index, category in ipairs(categories) do
        local panel = CreateFrame("Frame", nil, window)
        panel:SetPoint("TOPLEFT", 16, -110)
        panel:SetSize(448, 450)
        window.panels[category.key] = panel
        local tab = TopTab(window, category.name, 20 + (index - 1) * 110, -70, 106)
        tab:SetScript("OnClick", function() SelectTab(category.key) end)
        window.tabs[category.key] = tab
    end

    local midnightTab = TopTab(window.panels.expansions, "Midnight", 4, -8, 110)
    PanelTemplates_SelectTab(midnightTab)
    local midnight = TabContent(window.panels.expansions)
    midnight:SetPoint("TOPLEFT", 0, -40)
    midnight:SetSize(448, 310)

    local scroll = CreateFrame("ScrollFrame", nil, midnight, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 0, -2)
    scroll:SetPoint("BOTTOMRIGHT", -26, 0)
    local checklist = CreateFrame("Frame", nil, scroll)
    checklist:SetSize(422, 310)
    scroll:SetScrollChild(checklist)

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

    local positions = { midnight = -8, general = -12 }
    local previousGroup
    for _, event in ipairs(self.events) do
        local category = event.category or "midnight"
        local parent = category == "general" and window.panels.general
            or category == "holidays" and holidayChecklists[event.holidayGroup] or checklist
        local y = category == "holidays" and holidayPositions[event.holidayGroup] or positions[category]
        local heading
        if category == "midnight" then
            local group = event.expansion or (event.reminder and "Weekly and on-demand activities" or "Recurring world events")
            if group ~= previousGroup then
                heading = Label(parent, group, 4, y - 4, "GameFontNormal")
                y = y - 28
                previousGroup = group
            end
        end
        local check = Checkbox(parent, event.name, 0, y)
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
        local note = Label(parent, event.timing, 34, y - 30)
        note:SetWidth(category == "midnight" and 380 or 404)
        note:SetTextColor(0.65, 0.65, 0.65)
        local row = { event = event, check = check, status = status, note = note,
            parent = parent, heading = heading, earlyControls = {} }
        if self:HasEventRewards(event.key) then
            check:SetHitRectInsets(0, -270, 0, 0)
            note:SetWidth(264)
            note:SetWordWrap(false)
            note:SetMaxLines(1)
            row.rewards = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
            row.rewards:SetSize(80, 22)
            row.rewards:SetPoint("TOPLEFT", 330, y - 4)
            row.rewards:SetText("Rewards")
            row.rewards:SetScript("OnClick", function() self:ShowEventRewards(event.key) end)
        end
        if event.earlyReminder or event.earlyReminderDays then
            local settings = self:GetOptionEntry("earlyReminders", event.key)
            for _, saved in ipairs(settings.reminders) do EarlyControls(parent, event, row, saved) end
            check:SetHitRectInsets(0, -240, 0, 0)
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
        else
            positions[category] = y - (#row.earlyControls > 0 and (48 + 32 * #row.earlyControls) or 44)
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
            Place(row.rewards, 330, -4); Place(row.addReminder, 306, -4)
            for index, control in ipairs(row.earlyControls) do Place(control.frame, 28, -44 - (index - 1) * 32) end
            offsets[row.parent] = y - (#row.earlyControls > 0 and (48 + 32 * #row.earlyControls) or 44)
        end
        checklist:SetHeight(math.max(310, -(offsets[checklist] or 0) + 8))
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
    SelectHolidayTab("major")

    Label(window.panels.settings, "Notification position", 4, -12, "GameFontNormal")
    local move = CreateFrame("Button", nil, window.panels.settings, "UIPanelButtonTemplate")
    move:SetSize(160, 26)
    move:SetPoint("TOPLEFT", 4, -36)
    move:SetText("Move Notifications")
    move:SetScript("OnClick", function() self:ToggleNotificationMove() end)
    local resetPosition = CreateFrame("Button", nil, window.panels.settings, "UIPanelButtonTemplate")
    resetPosition:SetSize(130, 26)
    resetPosition:SetPoint("LEFT", move, "RIGHT", 10, 0)
    resetPosition:SetText("Reset Position")
    resetPosition:SetScript("OnClick", function() self:ResetNotificationPosition() end)
    local positionHint = Label(window.panels.settings, "Drag the preview window, then click Done. Your position is saved.", 4, -74)
    positionHint:SetWidth(420)

    Label(window.panels.settings, "Reminders and display", 4, -100, "GameFontNormal")
    window.redundantCheck = Checkbox(window.panels.settings, "Enable redundant reminders", 0, -120)
    window.redundantCheck:SetScript("OnClick", function(button)
        self:SetOption("redundantReminders", button:GetChecked() and true or false)
        self:ResetRedundantReminderTimer()
        self:UpdateOptions()
    end)
    window.settingInputs = {}
    local function NumberSetting(key, x, y, maximum, changed, minimum)
        local input = CreateFrame("EditBox", nil, window.panels.settings, "InputBoxTemplate")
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
    window.intervalInput = NumberSetting("redundantInterval", 16, -156, 1440, function()
        self:ResetRedundantReminderTimer()
    end)
    Label(window.panels.settings, "minutes between reminders (1–1440)", 76, -162)
    NumberSetting("notificationDuration", 16, -188, 300)
    Label(window.panels.settings, "seconds to display alerts (1–300)", 76, -194)
    NumberSetting("notificationScale", 16, -216, 150, function()
        self:UpdateNotificationScale()
    end, 50)
    Label(window.panels.settings, "notification size % (50–150)", 76, -222)

    Label(window.panels.settings, "Test notifications", 4, -244, "GameFontNormal")
    local test = CreateFrame("Button", nil, window.panels.settings, "UIPanelButtonTemplate")
    test:SetSize(200, 26)
    test:SetPoint("TOPLEFT", 4, -264)
    test:SetText("Test All")
    test:SetScript("OnClick", function() self:TestAlert("all") end)
    Label(window.panels.settings, "Samples work even when their event is not selected.", 214, -271)

    Label(window.panels.settings, "Minimap button", 4, -300, "GameFontNormal")
    window.minimapCheck = Checkbox(window.panels.settings, "Show minimap button", 0, -320)
    window.minimapCheck:SetScript("OnClick", function(button)
        self:SetMinimapButtonShown(button:GetChecked() and true or false)
    end)

    Label(window.panels.settings, "Countdown HUD", 4, -360, "GameFontNormal")
    window.countdownCheck = Checkbox(window.panels.settings, "Show countdown HUD", 0, -380)
    window.countdownCheck:SetScript("OnClick", function(button)
        self:SetOption("countdownHUDEnabled", button:GetChecked() and true or false)
        self:UpdateCountdownHUD()
        self:QueueRefresh(true)
        self:UpdateOptions()
    end)
    local moveHUD = CreateFrame("Button", nil, window.panels.settings, "UIPanelButtonTemplate")
    moveHUD:SetSize(150, 26)
    moveHUD:SetPoint("TOPLEFT", 4, -414)
    moveHUD:SetText("Move / Resize HUD")
    moveHUD:SetScript("OnClick", function() self:ToggleCountdownHUDMove() end)
    local resetHUD = CreateFrame("Button", nil, window.panels.settings, "UIPanelButtonTemplate")
    resetHUD:SetSize(130, 26)
    resetHUD:SetPoint("LEFT", moveHUD, "RIGHT", 10, 0)
    resetHUD:SetText("Reset HUD Position")
    resetHUD:SetScript("OnClick", function() self:ResetCountdownHUDPosition() end)
    NumberSetting("countdownHUDScale", 310, -416, 150, function() self:UpdateCountdownHUDScale() end, 50)
    Label(window.panels.settings, "HUD % (50–150)", 370, -422)

    SelectScope(self:GetOptionsScope())
    SelectTab("expansions")
    self:QueueRefresh(true)
end

function addon:ShowOptions()
    if not window or not window:IsShown() then self:ToggleOptions() end
end
