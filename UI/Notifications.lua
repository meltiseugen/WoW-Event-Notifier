local _, addon = ...
local WIDTH, HEIGHT, GAP, LIMIT = 300, 84, 8, 4
local FADE_SPACING = 2
local SECTION_HEIGHT, COLUMN_GAP = 24, 16
local DISPLAY_HEIGHT = LIMIT * HEIGHT + (LIMIT - 1) * GAP + SECTION_HEIGHT + 64
local CATEGORIES = {
    { key = "expansions", title = "Expansion" },
    { key = "allday", title = "All-day events" },
    { key = "holidays", title = "Holidays" },
    { key = "general", title = "General" },
}
local categoryOrder = { expansions = 1, allday = 2, holidays = 3, general = 4 }
local FULL_WIDTH = #CATEGORIES * WIDTH + (#CATEGORIES - 1) * COLUMN_GAP + 20
local holder, header, done, reset
local cards, previews, pending = {}, {}, {}
local sections = {}
local moving = false
local hoveredCard, hoveredSource
local sequence = 0
local FillCards

local function ReleaseHover(card, source)
    if not card or hoveredCard ~= card or source and source ~= hoveredSource then return end
    hoveredCard, hoveredSource = nil, nil
    GameTooltip:Hide()
    for _, other in ipairs(cards) do
        if other.info then other:SetAlpha(math.min(1, other.remaining)) end
    end
end

local function Category(info)
    if info.eventKey == "timewalking" then return "general" end
    local event = info.eventKey and addon.eventsByKey[info.eventKey]
    local reminder = info.reminder or (event and event.reminder)
    if info.group == "daily" or reminder == "daily" or reminder == "weekly" then return "allday" end
    local category = info.category or (event and event.category)
    if category == "holidays" or category == "general" or category == "allday" then return category end
    return "expansions"
end

local function Duration(seconds)
    seconds = math.max(0, math.ceil(seconds))
    local days = math.floor(seconds / 86400)
    local hours = math.floor(seconds / 3600) % 24
    local minutes = math.floor(seconds / 60) % 60
    local text = minutes .. "m " .. seconds % 60 .. "s"
    if hours > 0 or days > 0 then text = hours .. "h " .. text end
    if days > 0 then text = days .. "d " .. text end
    return text
end

local function Timestamp(stamp)
    local now = GetServerTime()
    if C_DateAndTime and C_DateAndTime.AdjustTimeByMinutes then
        local current = C_DateAndTime.GetCurrentCalendarTime()
        if current then
            local value = C_DateAndTime.AdjustTimeByMinutes(current,
                math.floor(stamp / 60) - math.floor(now / 60))
            if value then
                return string.format("%02d/%02d/%04d %02d:%02d", value.monthDay, value.month,
                    value.year, value.hour, value.minute)
            end
        end
    end
    return date("%d/%m/%Y %H:%M", stamp)
end

local function RefreshText(card)
    local info = card.info
    card.title:SetText((info.upcoming and "Upcoming: " or "") .. info.title)
    card.timestamp:SetText(Timestamp(info.startTime or info.created))
    local now = GetServerTime()
    local event = info.eventKey and addon.eventsByKey[info.eventKey]
    local text = info.statusText or info.zone or "Available now"
    if info.upcoming and info.startTime then
        text = info.startTime > now and ("Starts in " .. Duration(info.startTime - now)) or "Active now"
    elseif info.nextStart and info.nextStart > now and event and event.schedule
        and event.schedule.kind and event.schedule.kind ~= "rotation" then
        text = addon:GetNextTimerLabel(event) .. Duration(info.nextStart - now)
    elseif info.endTime then
        if info.objectivePhase then
            text = info.endTime > now and ("Boss phase in " .. Duration(info.endTime - now)) or "Check boss marker"
        elseif event and event.schedule and event.schedule.kind == "rotation" then
            text = info.endTime > now and ("Next rotation in " .. Duration(info.endTime - now)) or "Check current rotation"
        else
            text = info.endTime > now and ("Ends in " .. Duration(info.endTime - now)) or "Event ended"
        end
    elseif info.nextStart and info.nextStart > now then
        text = (event and addon:GetNextTimerLabel(event) or "Next start in ") .. Duration(info.nextStart - now)
    end
    card.details:SetText(text)
end

local function CreateCard(isPreview)
    local card = CreateFrame("Frame", nil, holder, "BackdropTemplate")
    card:SetSize(WIDTH, HEIGHT)
    card:EnableMouse(not isPreview)
    if not isPreview then
        local function MouseUp(self, button)
            if moving or not self.info then return end
            if button == "LeftButton" then
                addon:SetNotificationWaypoint(self.info)
                return
            end
            if button ~= "RightButton" then return end
            ReleaseHover(self)
            self.info = nil
            self:Hide()
            FillCards()
        end
        local function Enter(self, source)
            if moving or not self.info then return end
            hoveredCard, hoveredSource = self, source or self
            for _, other in ipairs(cards) do
                if other.info then other:SetAlpha(1) end
            end
            GameTooltip:SetOwner(self, "ANCHOR_LEFT")
            GameTooltip:SetText(self.info.title)
            local event = self.info.eventKey and addon.eventsByKey[self.info.eventKey]
            local timing = addon:GetTimingText(self.info, event)
            if timing then GameTooltip:AddLine(timing, 0.7, 0.7, 0.7) end
            if event and event.location then GameTooltip:AddLine(event.location, 1, 1, 1, true) end
            if addon:HasEventRewards(self.info.eventKey) then
                GameTooltip:AddLine("Click the gift icon to view rewards.", 1, 0.82, 0)
            end
            if addon:GetNotificationDestination(self.info) then
                GameTooltip:AddLine("Left-click to set a waypoint.", 1, 1, 1)
            end
            GameTooltip:AddLine("Right-click to dismiss.", 1, 1, 1)
            GameTooltip:Show()
        end
        card:SetScript("OnMouseUp", MouseUp)
        card:SetScript("OnEnter", function(self) Enter(self) end)
        card:SetScript("OnLeave", function(self) ReleaseHover(self, self) end)
        card:SetScript("OnHide", ReleaseHover)
        local rewards = CreateFrame("Button", nil, card)
        rewards:SetSize(18, 18)
        rewards:SetPoint("BOTTOMLEFT", 54, 8)
        rewards:SetNormalTexture("Interface\\Icons\\INV_Misc_Gift_01")
        rewards:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
        rewards:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        rewards:SetScript("OnClick", function(_, button)
            if moving or not card.info then return end
            if button == "RightButton" then MouseUp(card, button); return end
            if button == "LeftButton" then addon:ShowEventRewards(card.info.eventKey) end
        end)
        rewards:SetScript("OnEnter", function(self)
            Enter(card, self)
            GameTooltip:SetOwner(self, "ANCHOR_LEFT")
            local event = card.info and addon.eventsByKey[card.info.eventKey]
            GameTooltip:SetText((event and event.name or "Event") .. " rewards")
            GameTooltip:AddLine("Left-click to view collectibles. Right-click to dismiss.", 1, 1, 1, true)
            GameTooltip:Show()
        end)
        rewards:SetScript("OnLeave", function(self) ReleaseHover(card, self) end)
        rewards:Hide()
        card.rewardButton = rewards
    end
    card:SetBackdrop({
        bgFile = "Interface\\AchievementFrame\\UI-Achievement-Parchment-Horizontal",
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        tile = false, edgeSize = 16, insets = { left = 4, right = 4, top = 4, bottom = 4 },
    })
    card:SetBackdropBorderColor(1, 0.76, 0.25, 1)
    local strip = card:CreateTexture(nil, "ARTWORK")
    strip:SetPoint("TOPLEFT", 72, -7)
    strip:SetPoint("TOPRIGHT", -6, -7)
    strip:SetHeight(22)
    strip:SetTexture("Interface\\AchievementFrame\\UI-Achievement-Borders")
    strip:SetTexCoord(0, 0.9765625, 0.66015625, 0.73828125)
    card.icon = card:CreateTexture(nil, "ARTWORK")
    card.icon:SetSize(50, 50)
    card.icon:SetPoint("LEFT", 12, 0)
    card.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    local border = card:CreateTexture(nil, "OVERLAY")
    border:SetTexture("Interface\\AchievementFrame\\AchievementToast")
    border:SetTexCoord(0.107421875, 0.1796875, 0.505859375, 0.578125)
    border:SetSize(74, 74)
    border:SetPoint("CENTER", card.icon, "CENTER", 0, 0)
    local function Text(template, y, height)
        local text = card:CreateFontString(nil, "OVERLAY", template)
        text:SetPoint("TOPLEFT", 76, y)
        text:SetSize(216, height)
        text:SetJustifyH("CENTER")
        text:SetMaxLines(1)
        text:SetWordWrap(false)
        return text
    end
    card.title = Text("GameFontHighlightSmall", -11, 16)
    card.timestamp = Text("GameFontBlack", -34, 17)
    card.details = Text("GameFontBlack", -53, 17)
    card:Hide()
    return card
end

local function Position()
    holder:ClearAllPoints()
    local screenWidth, screenHeight = UIParent:GetWidth(), UIParent:GetHeight()
    local scale = holder:GetScale()
    local fullWidth = FULL_WIDTH * scale
    local saved = addon.db.notificationPosition
    local centerX, topY
    if type(saved) == "table" and type(saved.x) == "number" and type(saved.y) == "number"
        and saved.x == saved.x and saved.y == saved.y then
        if type(saved.centerX) == "number" and saved.centerX == saved.centerX then
            centerX = math.max(0, math.min(1, saved.centerX)) * screenWidth
        else
            -- Older saves identify the full drag preview's left edge.
            centerX = math.max(0, math.min(1, saved.x)) * screenWidth + fullWidth / 2
        end
        topY = math.max(0, math.min(1, saved.y)) * screenHeight
    else
        -- Keep the full preview's default placement, centering smaller sets inside it.
        centerX, topY = screenWidth - 35 - fullWidth / 2, screenHeight - 150
    end
    local halfWidth = math.min(fullWidth, screenWidth) / 2
    centerX = math.max(halfWidth, math.min(screenWidth - halfWidth, centerX))
    holder:SetPoint("TOP", UIParent, "BOTTOMLEFT", centerX / scale, topY / scale)
end

local function SavePosition()
    local x, y = holder:GetLeft(), holder:GetTop()
    if x and y then
        local scale = holder:GetScale()
        addon.db.notificationPosition = {
            x = x * scale / UIParent:GetWidth(), y = y * scale / UIParent:GetHeight(),
            centerX = (x + holder:GetWidth() / 2) * scale / UIParent:GetWidth(),
        }
    end
end

local Update
local function LayoutGroups(list)
    local visibleColumns = 0
    for _, category in ipairs(CATEGORIES) do
        local column = sections[category.key]
        column:Hide()
        local count = 0
        for _, card in ipairs(list) do
            if card.info and Category(card.info) == category.key then
                count = count + 1
            end
        end
        if count > 0 then
            local x, y = 10 + visibleColumns * (WIDTH + COLUMN_GAP), 32
            column:ClearAllPoints()
            column:SetPoint("TOPLEFT", x, -y)
            column:Show()
            y = y + SECTION_HEIGHT
            for _, card in ipairs(list) do
                if card.info and Category(card.info) == category.key then
                    card:ClearAllPoints()
                    card:SetPoint("TOPLEFT", x, -y)
                    y = y + HEIGHT + GAP
                end
            end
            visibleColumns = visibleColumns + 1
        end
    end
    local columns = math.max(1, visibleColumns)
    local width = columns * WIDTH + (columns - 1) * COLUMN_GAP + 20
    if holder:GetWidth() ~= width then
        holder:SetSize(width, DISPLAY_HEIGHT)
        Position()
    end
end

local function CardOrder(a, b)
    if not a.info then return not b.info and a.poolIndex < b.poolIndex end
    if not b.info then return true end
    local aCategory, bCategory = Category(a.info), Category(b.info)
    if aCategory ~= bCategory then return categoryOrder[aCategory] < categoryOrder[bCategory] end
    return a.sequence < b.sequence
end

FillCards = function()
    -- Put vacant frames after the surviving alerts so queued arrivals append.
    table.sort(cards, CardOrder)
    local counts = {}
    for _, card in ipairs(cards) do
        if card.info then
            local category = Category(card.info)
            counts[category] = (counts[category] or 0) + 1
        end
    end
    for _, card in ipairs(cards) do
        if not card.info and #pending > 0 then
            -- A full column must not block queued alerts for another category.
            for index, info in ipairs(pending) do
                local category = Category(info)
                if (counts[category] or 0) < LIMIT then
                    card.info = table.remove(pending, index)
                    counts[category] = (counts[category] or 0) + 1
                    sequence = sequence + 1
                    card.sequence = sequence
                    card.remaining, card.textElapsed = addon.db.notificationDuration, 0
                    card.icon:SetTexture(card.info.icon or "Interface\\Icons\\INV_Misc_PocketWatch_01")
                    RefreshText(card)
                    break
                end
            end
        end
    end
    -- Maintain each section's arrival order when a free frame is reused.
    table.sort(cards, CardOrder)
    local shown, remainingByCategory = 0, {}
    for _, card in ipairs(cards) do
        if card.info then
            local category = Category(card.info)
            local previousRemaining = remainingByCategory[category]
            -- A burst must fade from the top down, not all at the same time.
            if previousRemaining then
                card.remaining = math.max(card.remaining, previousRemaining + FADE_SPACING)
            end
            remainingByCategory[category] = card.remaining
            card:SetAlpha(hoveredCard and 1 or math.min(1, card.remaining))
            card.rewardButton:SetShown(not moving and addon:HasEventRewards(card.info.eventKey))
            card:SetShown(not moving)
            shown = shown + 1
        else
            card:Hide()
        end
    end
    LayoutGroups(moving and previews or cards)
    holder:SetShown(moving or shown > 0)
    holder:SetScript("OnUpdate", not moving and shown > 0 and Update or nil)
end

Update = function(_, elapsed)
    if hoveredCard and (not hoveredCard.info or not hoveredCard:IsShown()) then
        ReleaseHover(hoveredCard)
    end
    local paused = hoveredCard ~= nil
    local expired = false
    for _, card in ipairs(cards) do
        if card.info then
            if not paused then card.remaining = card.remaining - elapsed end
            card.textElapsed = card.textElapsed + elapsed
            if card.remaining <= 0 then
                card.info = nil
                card:Hide()
                expired = true
            else
                card:SetAlpha(paused and 1 or math.min(1, card.remaining))
                if card.textElapsed >= 1 then
                    RefreshText(card)
                    card.textElapsed = 0
                end
            end
        end
    end
    if expired then FillCards() end
end

local function EnsureHolder()
    if holder then return end
    holder = CreateFrame("Frame", "EventNotifierNotificationAnchor", UIParent, "BackdropTemplate")
    holder:SetScale(addon.db.notificationScale / 100)
    holder:SetSize(WIDTH + 20, DISPLAY_HEIGHT)
    holder:SetFrameStrata("DIALOG")
    holder:SetClampedToScreen(true)
    holder:SetMovable(true)
    holder:EnableMouse(false)
    holder:RegisterForDrag("LeftButton")
    holder:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
    holder:SetBackdropColor(0, 0, 0, 0)
    holder:SetBackdropBorderColor(0, 0, 0, 0)
    holder:SetScript("OnDragStart", function(self) if moving then self:StartMoving() end end)
    holder:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); SavePosition() end)
    header = holder:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    header:SetPoint("TOP", 0, -10)
    header:SetText("Drag to move notifications")
    done = CreateFrame("Button", nil, holder, "UIPanelButtonTemplate")
    done:SetSize(90, 24)
    done:SetPoint("BOTTOMLEFT", 12, 6)
    done:SetText("Done")
    done:SetScript("OnClick", function() addon:ToggleNotificationMove() end)
    reset = CreateFrame("Button", nil, holder, "UIPanelButtonTemplate")
    reset:SetSize(130, 24)
    reset:SetPoint("BOTTOMRIGHT", -12, 6)
    reset:SetText("Reset Position")
    reset:SetScript("OnClick", function() addon:ResetNotificationPosition() end)
    local function Section(title, font)
        local section = CreateFrame("Frame", nil, holder)
        section:SetSize(WIDTH, 18)
        section:EnableMouse(false)
        section.label = section:CreateFontString(nil, "OVERLAY", font or "GameFontNormalSmall")
        section.label:SetPoint("LEFT", 2, 0)
        section.label:SetText(title)
        local line = section:CreateTexture(nil, "ARTWORK")
        line:SetPoint("LEFT", section.label, "RIGHT", 10, 0)
        line:SetPoint("RIGHT", -2, 0)
        line:SetHeight(1)
        line:SetColorTexture(0.8, 0.65, 0.25, 0.75)
        section:Hide()
        return section
    end
    for _, category in ipairs(CATEGORIES) do
        sections[category.key] = Section(category.title, "GameFontNormal")
    end
    for index = 1, LIMIT * #CATEGORIES do
        cards[index] = CreateCard()
        cards[index].poolIndex = index
    end
    for index = 1, LIMIT do previews[index] = CreateCard(true) end
    header:Hide(); done:Hide(); reset:Hide()
    Position()
    holder:Hide()
end

function addon:UpdateNotificationScale()
    if not holder then return end
    holder:SetScale(self.db.notificationScale / 100)
    Position()
end

function addon:ShowNotification(info)
    EnsureHolder()
    if info.notificationKey and not info.isTest then
        for _, card in ipairs(cards) do
            if card.info and not card.info.isTest and card.info.notificationKey == info.notificationKey then return false end
        end
        for _, queued in ipairs(pending) do
            if not queued.isTest and queued.notificationKey == info.notificationKey then return false end
        end
    end
    if info.redundant then
        for _, card in ipairs(cards) do
            if card.info and card.info.eventKey == info.eventKey then return end
        end
        for _, queued in ipairs(pending) do
            if queued.eventKey == info.eventKey then return end
        end
    end
    local copy = {}
    for key, value in pairs(info) do copy[key] = value end
    copy.title, copy.created = copy.title or "Event Notifier", GetServerTime()
    if #pending >= 50 then table.remove(pending, 1) end
    pending[#pending + 1] = copy
    FillCards()
    return true
end

function addon:UpdateOccurrenceNotification(entry)
    local function UpdateInfo(info)
        if not info or info.isTest or info.notificationKey ~= entry.notificationKey then return false end
        for _, key in ipairs({ "startTime", "endTime", "nextStart", "timingSource", "waypoint" }) do
            if entry[key] ~= nil then info[key] = entry[key] end
        end
        if not entry.scheduled then
            info.title = entry.poi and entry.poi.name or entry.event.name
            info.statusText, info.scheduled = nil, nil
            info.areaPoiID, info.questID, info.vignetteGUID = entry.areaPoiID, entry.questID, entry.vignetteGUID
            info.mapID = entry.mapID or info.mapID
        end
        return true
    end
    for _, card in ipairs(cards) do
        if UpdateInfo(card.info) then RefreshText(card) end
    end
    for _, info in ipairs(pending) do UpdateInfo(info) end
end

function addon:DismissEventNotifications(eventKey)
    local function Matches(info)
        -- No key clears real banners for a fresh manual replay. Completed
        -- replay cards may finish displaying while automatic refreshes resume.
        return not info.isTest and (not eventKey
            or info.eventKey == eventKey and not info.completedReminder)
    end
    for index = #pending, 1, -1 do
        if Matches(pending[index]) then
            table.remove(pending, index)
        end
    end
    local changed = false
    for _, card in ipairs(cards) do
        if card.info and Matches(card.info) then
            ReleaseHover(card)
            card.info = nil
            card:Hide()
            changed = true
        end
    end
    if changed then FillCards() end
end

function addon:ResetNotificationPosition()
    EnsureHolder()
    holder:StopMovingOrSizing()
    self.db.notificationPosition = nil
    Position()
end

function addon:ToggleNotificationMove()
    EnsureHolder()
    ReleaseHover(hoveredCard)
    moving = not moving
    holder:EnableMouse(moving)
    header:SetShown(moving); done:SetShown(moving); reset:SetShown(moving)
    holder:SetBackdropColor(0.05, 0.05, 0.05, moving and 0.8 or 0)
    holder:SetBackdropBorderColor(0.8, 0.65, 0.25, moving and 1 or 0)
    if moving then
        local samples = {
            { event = self.eventsByKey.stormarionAssault },
            { event = { name = "Holiday activity (Preview)", icon = "Interface\\Icons\\INV_Misc_PocketWatch_01",
                category = "holidays" } },
            { event = self.timewalkingEvent },
            { event = { name = "Weekly reminder (Preview)", icon = "Interface\\Icons\\INV_Misc_Book_09",
                reminder = "weekly" } },
        }
        for index, preview in ipairs(previews) do
            local event = samples[index].event
            local daily = event.reminder ~= nil
            preview.info = { title = event.name, icon = event.icon, created = GetServerTime(),
                eventKey = event.key, category = event.category,
                startTime = GetServerTime() + (daily and -3600 or 300),
                endTime = daily and GetServerTime() + 2 * 86400 or nil,
                upcoming = not daily, group = daily and "daily" or "recurring" }
            preview.icon:SetTexture(event.icon)
            RefreshText(preview)
            preview:Show()
        end
    else
        holder:StopMovingOrSizing()
        SavePosition()
        for _, preview in ipairs(previews) do preview:Hide() end
    end
    FillCards()
end
