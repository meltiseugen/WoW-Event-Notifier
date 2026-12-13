local _, addon = ...
local frame, title, done, rows, scroll, content, resize
local moving = false
local entryWidth, entryHeight = 42, 49
-- The map atlases give the HUD the same transparent event symbols as the map.
local eventAtlases = {
    communityFeast = "MajorFactions_MapIcons_Tuskarr64", researchersUnderFire = "MajorFactions_MapIcons_Niffen64",
    dragonbaneKeep = "MajorFactions_MapIcons_Expedition64", timeRift = "unitframeicon-chromietime",
    dragonflightRares = "VignetteKillElite", dreamsurge = "dreamsurge_hub-icon",
    stormsFury = "ElementalStorm-Boss-Water", trialElements = "VignetteLootElite",
    elementalStorm = "stormcapture-rightglow-earth", superbloom = "MajorFactions_MapIcons_Dream64",
    bigDig = "Mobile-Archeology", aylaagCamp = "MajorFactions_MapIcons_Centaur64",
    grandHunts = "minimap-genericevent-hornicon-pressed", emeraldFrenzy = "MajorFactions_Icons_Dream512",
    theaterTroupe = "UI-EventPoi-TheatreTroupe", beledarsSpawn = "poi-torghast",
    surgePricing = "ui-eventpoi-shippingandhandling", nightfall = "UI-EventPoi-Nightfall",
    backToDepths = "nazjatar-nagaevent", factionAssaults = "countdown-swords",
    nzothMajor = "poi-nzothpylon", nzothMinor = "UI-EventPoi-horrificvision",
    tormentors = "Tormentors-Boss", covenantAssaults = "NecrolordAssaults-64x64",
    legionAssaults = "legioninvasion-map-icon-portal", abundance = "UI-EventPoi-abundancebountiful",
    stormarionAssault = "UI-EventPoi-stormarionassault", curseSurges = "UI-EventPoi-venomoustides",
}

-- Store only observed quest flags. They are snapshots, not live queries of alts.
function addon:UpdateActivityCompletionSnapshots()
    if not self.db or not C_QuestLog or not C_QuestLog.IsQuestFlaggedCompleted then return end
    local name, realm
    if UnitFullName then name, realm = UnitFullName("player") end
    if not name and UnitName then name = UnitName("player") end
    if not realm or realm == "" then realm = GetRealmName and GetRealmName() end
    if not name or not realm or not self:Accessible(name) or not self:Accessible(realm) then return end
    EventNotifierDB.activityCompletion = type(EventNotifierDB.activityCompletion) == "table" and EventNotifierDB.activityCompletion or {}
    local character = name .. " - " .. realm
    local snapshot = EventNotifierDB.activityCompletion[character]
    if type(snapshot) ~= "table" then snapshot = {}; EventNotifierDB.activityCompletion[character] = snapshot end
    snapshot.events = type(snapshot.events) == "table" and snapshot.events or {}
    for _, event in ipairs(self.events) do
        if self.db.selected[event.key] and event.completionQuests then
            local completed, available = false, true
            for _, questID in ipairs(event.completionQuests) do
                local flag = C_QuestLog.IsQuestFlaggedCompleted(questID)
                if not self:Accessible(flag) or type(flag) ~= "boolean" then available = false; break end
                if flag then completed = true end
            end
            if available then snapshot.events[event.key] = { completed = completed, seen = GetServerTime() } end
        end
    end
end

local function FormatTime(seconds)
    seconds = math.max(0, math.ceil(seconds))
    if seconds >= 86400 then return string.format("%dd %dh", math.floor(seconds / 86400), math.floor(seconds / 3600) % 24) end
    if seconds >= 3600 then return string.format("%dh %02dm", math.floor(seconds / 3600), math.floor(seconds / 60) % 60) end
    return string.format("%02d:%02d", math.floor(seconds / 60), seconds % 60)
end

local function Position()
    local saved = addon.db.countdownHUDPosition
    local scale = frame:GetScale()
    frame:ClearAllPoints()
    if type(saved) == "table" and type(saved.x) == "number" and type(saved.y) == "number" then
        frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", saved.x * UIParent:GetWidth() / scale, saved.y * UIParent:GetHeight() / scale)
    else
        frame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 30 / scale, -220 / scale)
    end
end

local function EnsureFrame()
    if frame then return end
    frame = CreateFrame("Frame", "EventNotifierCountdownHUD", UIParent, "BackdropTemplate")
    frame:SetScale(addon.db.countdownHUDScale / 100)
    frame:SetSize(250, 80)
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12 })
    frame:SetBackdropColor(0, 0, 0, 0.6)
    frame:SetBackdropBorderColor(0.8, 0.65, 0.25, 0.7)
    frame:SetScript("OnDragStart", function(self) if moving then self:StartMoving() end end)
    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local x, y = self:GetLeft(), self:GetTop()
        if x and y then
            local scale = self:GetScale()
            addon:SetOption("countdownHUDPosition", { x = x * scale / UIParent:GetWidth(), y = y * scale / UIParent:GetHeight() })
        end
    end)
    title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    title:SetPoint("TOPLEFT", 8, -8)
    title:SetText("Event countdowns")
    done = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    done:SetSize(55, 20)
    done:SetPoint("TOPRIGHT", -5, -4)
    done:SetText("Done")
    done:SetScript("OnClick", function() addon:ToggleCountdownHUDMove() end)
    done:Hide()
    resize = CreateFrame("Button", nil, frame)
    resize:SetSize(18, 18)
    resize:SetPoint("BOTTOMRIGHT", -2, 2)
    resize:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    resize:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    resize:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
    resize:SetFrameLevel(frame:GetFrameLevel() + 10)
    resize:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Resize countdown HUD")
        GameTooltip:AddLine("Drag to change the HUD size (50–150%).", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    resize:SetScript("OnLeave", function() GameTooltip:Hide() end)
    resize:SetScript("OnMouseDown", function(self, button)
        if button ~= "LeftButton" or not moving then return end
        local startX = GetCursorPosition()
        local startScale = frame:GetScale()
        local started = false
        self:SetScript("OnUpdate", function()
            local cursorX = GetCursorPosition()
            if not started and math.abs(cursorX - startX) < 1 then return end
            started = true
            local scale = startScale + (cursorX - startX) / (frame:GetWidth() * UIParent:GetEffectiveScale())
            local percent = math.max(50, math.min(150, math.floor(scale * 100 + 0.5)))
            if percent ~= addon:GetOption("countdownHUDScale") then
                addon:SetOption("countdownHUDScale", percent)
                addon:UpdateCountdownHUDScale()
                addon:UpdateOptions()
            end
        end)
    end)
    resize:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
    resize:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
    resize:Hide()
    scroll = CreateFrame("ScrollFrame", nil, frame)
    scroll:SetPoint("TOPLEFT", 6, -26)
    scroll:SetPoint("BOTTOMRIGHT", -6, 6)
    content = CreateFrame("Frame", nil, scroll)
    content:SetSize(entryWidth, entryHeight)
    scroll:SetScrollChild(content)
    rows = {}
    Position()
end

local function WaypointInfo(row)
    local info = row.info or {}
    return { eventKey = row.event.key, areaPoiID = info.areaPoiID,
        mapID = info.mapID, questID = info.questID, vignetteGUID = info.vignetteGUID,
        waypoint = info.waypoint, endTime = info.endTime }
end

local function Countdown(row, now)
    local info = row.info
    if not info then return end
    if row.isActive then
        if info.endTime then return info.endTime end
        local policy = row.event.schedule
        if policy and policy.estimateEnd then
            local duration = policy.displayDuration
            local start = info.scheduleStart
            if type(start) == "number" and type(duration) == "number" and duration > 0
                and start <= now and start + duration > now then
                return start + duration, true
            end
        end
    elseif info.scheduled then
        return info.nextStart or info.startTime
    else
        return info.startTime
    end
end

local function ShowEventTooltip(row)
    if not row.event then return end
    local event, info = row.event, row.info
    GameTooltip:SetOwner(row, "ANCHOR_BOTTOM", 0, -8)
    GameTooltip:SetText(event.name, 0, 1, 0.5)

    local point = addon:GetNotificationDestination(WaypointInfo(row))
    local mapID = point and point.mapID or info and info.mapID
        or info and info.rotation and info.rotation.mapID
        or event.waypoint and event.waypoint.mapID
    local map = mapID and C_Map and C_Map.GetMapInfo and C_Map.GetMapInfo(mapID)
    if map and map.name then GameTooltip:AddLine(map.name, 0, 0.85, 1) end
    if info and info.rotation and info.rotation.name then
        GameTooltip:AddLine(info.rotation.name, 0, 1, 0.5, true)
    end

    if event.completionQuests and C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then
        local complete, available = false, true
        for _, questID in ipairs(event.completionQuests) do
            local flag = C_QuestLog.IsQuestFlaggedCompleted(questID)
            if not addon:Accessible(flag) or type(flag) ~= "boolean" then available = false; break end
            if flag then complete = true end
        end
        if available then
            GameTooltip:AddLine(complete and "Reward quest: completed" or "Reward quest: not completed",
                complete and 0.2 or 1, complete and 1 or 0.25, 0.2)
        end
    end
    for _, achievementID in ipairs(event.achievements or {}) do
        if GetAchievementInfo then
            local _, name, _, completed = GetAchievementInfo(achievementID)
            if name then
                GameTooltip:AddLine(name .. (completed and ": completed" or ": not completed"),
                    completed and 0.2 or 1, completed and 1 or 0.25, 0.2, true)
            end
        end
    end
    local timing = addon:GetTimingText(info, event)
    if timing then GameTooltip:AddLine(timing, 0.7, 0.7, 0.7) end
    local endTime, approximate = Countdown(row, GetServerTime())
    if row.isActive and endTime and endTime > GetServerTime() then
        GameTooltip:AddLine("Ends in " .. (approximate and "~" or "") .. FormatTime(endTime - GetServerTime()), 0.7, 0.7, 0.7)
    end
    if info and info.nextStart and info.nextStart > GetServerTime() then
        GameTooltip:AddLine(addon:GetNextTimerLabel(event) .. FormatTime(math.max(0, info.nextStart - GetServerTime())),
            0.7, 0.7, 0.7)
    elseif info and not row.isActive and info.startTime then
        GameTooltip:AddLine(addon:GetNextTimerLabel(event) .. FormatTime(math.max(0, info.startTime - GetServerTime())),
            0.7, 0.7, 0.7)
    end

    local snapshots = EventNotifierDB and EventNotifierDB.activityCompletion
    local names = {}
    if type(snapshots) == "table" then
        for character, snapshot in pairs(snapshots) do
            if type(snapshot) == "table" and type(snapshot.events) == "table"
                and type(snapshot.events[event.key]) == "table" then names[#names + 1] = character end
        end
    end
    table.sort(names)
    if #names > 0 and IsShiftKeyDown and IsShiftKeyDown() then
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine("Characters (last observed)", 1, 0.82, 0)
        for _, character in ipairs(names) do
            local state = snapshots[character].events[event.key]
            local when = type(state.seen) == "number" and date("%Y-%m-%d", state.seen) or "unknown date"
            GameTooltip:AddLine(character .. ": " .. (state.completed and "completed" or "not completed")
                .. " (" .. when .. ")", 0.8, 0.8, 0.8, true)
        end
    end

    local left = CreateAtlasMarkup and CreateAtlasMarkup("NPE_LeftClick", 16, 16) or "Left-click"
    local right = CreateAtlasMarkup and CreateAtlasMarkup("NPE_RightClick", 16, 16) or "Right-click"
    GameTooltip:AddLine(" ")
    if point then GameTooltip:AddLine(left .. "  Set waypoint", 1, 0.82, 0) end
    if addon:HasEventRewards(event.key) then GameTooltip:AddLine(right .. "  Show rewards", 1, 0.82, 0) end
    GameTooltip:AddLine("Shift + " .. right .. (EventNotifierDB.perCharacterEnabled == false
        and "  Untrack for all characters" or "  Untrack for this character"), 1, 0.82, 0)
    if #names > 0 and not (IsShiftKeyDown and IsShiftKeyDown()) then
        GameTooltip:AddLine("Shift  Character progress", 1, 0.82, 0)
    end
    GameTooltip:Show()
end

local function MakeRow(index)
    local row = CreateFrame("Button", nil, content)
    row:SetSize(entryWidth, entryHeight)
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(36, 36)
    row.icon:SetPoint("TOP", 0, 0)
    row.activeLabel = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    row.activeLabel:SetPoint("CENTER", row.icon, "CENTER")
    row.activeLabel:SetFont(STANDARD_TEXT_FONT, 9, "OUTLINE")
    row.activeLabel:SetText("ACTIVE")
    row.activeLabel:SetTextColor(1, 1, 1)
    row.activeLabel:Hide()
    row.time = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    row.time:SetPoint("TOP", row.icon, "BOTTOM", 0, 1)
    row.time:SetWidth(entryWidth)
    row.time:SetJustifyH("CENTER")
    row.time:SetFont(STANDARD_TEXT_FONT, 10, "OUTLINE")
    row.time:SetWordWrap(false)
    row:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    row:SetScript("OnEnter", function(self)
        ShowEventTooltip(self)
        self:RegisterEvent("MODIFIER_STATE_CHANGED")
    end)
    row:SetScript("OnEvent", function(self)
        if GameTooltip:IsOwned(self) then ShowEventTooltip(self) end
    end)
    row:SetScript("OnLeave", function(self)
        self:UnregisterEvent("MODIFIER_STATE_CHANGED")
        GameTooltip:Hide()
    end)
    row:SetScript("OnClick", function(self, button)
        if not self.event or moving then return end
        local eventKey, info = self.event.key, WaypointInfo(self)
        if button == "LeftButton" then
            addon:SetNotificationWaypoint(info)
        elseif button == "RightButton" then
            GameTooltip:Hide()
            if IsShiftKeyDown and IsShiftKeyDown() then
                local selections = EventNotifierDB.perCharacterEnabled == false
                    and EventNotifierDB.selected or EventNotifierCharacterDB.selected
                selections[eventKey] = false
                addon:DismissEventNotifications(eventKey)
                addon:UpdateCountdownHUD()
                addon:UpdateOptions()
                addon:QueueRefresh(true)
            else
                addon:ShowEventRewards(eventKey)
            end
        end
    end)
    return row
end

function addon:UpdateCountdownHUD()
    if not self.db or not self.db.countdownHUDEnabled and not moving then
        if frame then frame:Hide(); frame:SetScript("OnUpdate", nil) end
        return
    end
    EnsureFrame()
    local active = {}
    for _, entry in pairs(self.active or {}) do
        local current = active[entry.event.key]
        if not current or current.scheduled and not entry.scheduled then active[entry.event.key] = entry end
    end
    local count = 0
    local perRow = math.max(1, math.min(30, math.floor(tonumber(self.db.countdownHUDIconsPerRow) or 12)))
    for _, event in ipairs(self.events) do
        if self.db.selected[event.key] then
            count = count + 1
            local row = rows[count] or MakeRow(count)
            rows[count] = row
            row:ClearAllPoints()
            row:SetPoint("TOPLEFT", ((count - 1) % perRow) * entryWidth, -math.floor((count - 1) / perRow) * entryHeight)
            row.event = event
            local current, upcoming = active[event.key], self.hudUpcoming and self.hudUpcoming[event.key]
            row.info = current and current.scheduled and upcoming and upcoming.scheduledWindow and upcoming
                or current or upcoming
            row.isActive = current and not current.scheduled
                or row.info and row.info.cachedActive == true and not row.info.scheduledWindow
            row.activeLabel:SetShown(row.isActive and true or false)
            local atlas = eventAtlases[event.key]
            if atlas and C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(atlas) then
                row.icon:SetAtlas(atlas, false)
            else
                row.icon:SetTexture(event.icon)
            end
            row:Show()
        end
    end
    for index = count + 1, #rows do rows[index]:Hide(); rows[index].event = nil end
    local visibleWidth = math.max(1, math.min(count, perRow)) * entryWidth
    local visibleHeight = math.max(1, math.ceil(count / perRow)) * entryHeight
    frame:SetSize(math.max(moving and 130 or 0, visibleWidth + 12), visibleHeight + (moving and 32 or 12))
    content:SetSize(visibleWidth, visibleHeight)
    scroll:ClearAllPoints()
    scroll:SetPoint("TOPLEFT", 6, moving and -26 or -6)
    scroll:SetPoint("BOTTOMRIGHT", -6, 6)
    frame:EnableMouse(moving)
    frame:SetBackdropColor(0, 0, 0, moving and 0.6 or 0)
    frame:SetBackdropBorderColor(0.8, 0.65, 0.25, moving and 0.7 or 0)
    title:SetShown(moving)
    done:SetShown(moving)
    resize:SetShown(moving)
    frame:Show()
    local function Tick()
        local now = GetServerTime()
        for index = 1, count do
            local row, info = rows[index], rows[index].info
            local stamp, approximate = Countdown(row, now)
            if stamp and stamp > now then
                local remaining = stamp - now
                row.time:SetText((approximate and "~" or "") .. FormatTime(remaining))
                local cycle = info.cycle or row.event.interval
                -- Calendar events have a known active window, even when their
                -- recurrence is irregular (for example, Timewalking).
                if row.isActive and info.calendar and type(info.startTime) == "number"
                    and type(info.endTime) == "number" and info.endTime > info.startTime then
                    cycle = info.endTime - info.startTime
                end
                if type(cycle) == "number" and cycle > 0 and remaining < cycle * 0.1 then
                    row.time:SetTextColor(1, 0.1, 0.1)
                elseif type(cycle) == "number" and cycle > 0 and remaining < cycle * 0.2 then
                    row.time:SetTextColor(1, 0.5, 0)
                elseif type(cycle) == "number" and cycle > 0 and remaining < cycle * 0.3 then
                    row.time:SetTextColor(1, 1, 0)
                else
                    row.time:SetTextColor(0.1, 1, 0.1)
                end
            elseif row.isActive then
                row.time:SetText("")
            else
                row.time:SetText("No timer")
                row.time:SetTextColor(0.75, 0.75, 0.75)
            end
        end
    end
    Tick()
    frame:SetScript("OnUpdate", function(self, elapsed)
        self.elapsed = (self.elapsed or 0) + elapsed
        if self.elapsed >= 1 then self.elapsed = 0; Tick() end
    end)
end

function addon:ToggleCountdownHUDMove()
    EnsureFrame()
    moving = not moving
    if not moving then frame:StopMovingOrSizing() end
    self:UpdateCountdownHUD()
end

function addon:ResetCountdownHUDPosition()
    self:SetOption("countdownHUDPosition", nil)
    if frame then Position() end
end

function addon:RefreshCountdownHUDPosition()
    if frame then Position() end
end

function addon:UpdateCountdownHUDScale()
    if frame then frame:SetScale(self.db.countdownHUDScale / 100); Position() end
end
