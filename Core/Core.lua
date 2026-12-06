local addonName, addon = ...

local frame = CreateFrame("Frame")
local scheduled = {}
local ongoing = {}
local notified = {}
local ready, queued, reading
local boundaryTimer
local readRequested = true
local nextRead = 0
local worldEntered = false
local reminderDay
local manualReplay
local nextRedundantReminder

local settingKeys = { redundantReminders = true, redundantInterval = true, notificationDuration = true,
    notificationScale = true, notificationPosition = true, countdownHUDEnabled = true, countdownHUDPosition = true,
    countdownHUDScale = true }

local function Copy(value)
    if type(value) ~= "table" then return value end
    local result = {}
    for key, item in pairs(value) do result[key] = Copy(item) end
    return result
end

function addon:GetOptionsScope()
    return self.optionsScope or "global"
end

function addon:GetOption(key)
    if self:GetOptionsScope() == "character" then return self.db[key] end
    return EventNotifierDB[key]
end

function addon:SetOption(key, value)
    local target = self:GetOptionsScope() == "character" and EventNotifierCharacterDB or EventNotifierDB
    if (key == "notificationPosition" or key == "countdownHUDPosition") and value == nil and target == EventNotifierCharacterDB then
        target[key] = false
    else
        target[key] = value
    end
end

function addon:GetOptionEntry(key, entry, edit)
    local global = EventNotifierDB[key]
    if self:GetOptionsScope() == "global" then return global[entry] end
    local overrides = EventNotifierCharacterDB[key]
    if edit and overrides[entry] == nil then overrides[entry] = Copy(global[entry]) end
    if overrides[entry] ~= nil then return overrides[entry] end
    return global[entry]
end

local function InitializeScopedSettings()
    EventNotifierCharacterDB = type(EventNotifierCharacterDB) == "table" and EventNotifierCharacterDB or {}
    local character, global = EventNotifierCharacterDB, EventNotifierDB
    character.selected = type(character.selected) == "table" and character.selected or {}
    character.earlyReminders = type(character.earlyReminders) == "table" and character.earlyReminders or {}
    character.minimap = type(character.minimap) == "table" and character.minimap or {}
    global.minimap = type(global.minimap) == "table" and global.minimap or {}
    local selected = setmetatable({}, { __index = function(_, key)
        local value = character.selected[key]
        if value ~= nil then return value end
        return global.selected[key]
    end })
    local early = setmetatable({}, { __index = function(_, key)
        return character.earlyReminders[key] or global.earlyReminders[key]
    end })
    local minimap = setmetatable({}, {
        __index = function(_, key)
            local value = character.minimap[key]
            if value ~= nil then return value end
            return global.minimap[key]
        end,
        __newindex = function(_, key, value)
            local target = addon:GetOptionsScope() == "character" and character.minimap or global.minimap
            target[key] = value
        end,
    })
    addon.db = setmetatable({}, {
        __index = function(_, key)
            if key == "selected" then return selected end
            if key == "earlyReminders" then return early end
            if key == "minimap" then return minimap end
            if settingKeys[key] and character[key] ~= nil then
                if (key == "notificationPosition" or key == "countdownHUDPosition") and character[key] == false then return nil end
                return character[key]
            end
            return global[key]
        end,
        __newindex = function(_, key, value)
            if settingKeys[key] then addon:SetOption(key, value) else global[key] = value end
        end,
    })
end

function addon:ResetRedundantReminderTimer()
    nextRedundantReminder = self.db.redundantReminders and
        (GetServerTime() + self.db.redundantInterval * 60) or nil
    self:QueueRefresh()
end

local function ShowInitialSetup()
    if ready and worldEntered and addon.db.showSetup and not InCombatLockdown() then
        addon:ShowOptions()
        addon.db.showSetup = nil
    end
end

function addon:Notify(message, details)
    self:ShowNotification(details or { title = "Event Notifier", message = message })
end

addon.testAlerts = {
    { key = "stormarionAssault", label = "Test Alert", startOffset = 300, upcoming = true },
    { key = "curseSurges", label = "Test Curse Surge", startOffset = 300, upcoming = true, areaPoiID = 8936 },
    { key = "timewalking", label = "Test Timewalking", startOffset = -3600, endOffset = 2 * 86400 },
    { key = "legendsOfTheHaranir", label = "Test Weekly Reminder", statusText = "Weekly visit reminder" },
    { key = "holiday", label = "Test Holiday", name = "Holiday Activity", category = "holidays", upcoming = true,
        icon = "Interface\\Icons\\INV_Misc_PocketWatch_01", startOffset = 300, endOffset = 900 },
}

function addon:TestAlert(key)
    if key == "all" then
        for _, sample in ipairs(self.testAlerts) do self:TestAlert(sample.key) end
        return
    end
    key = key or "stormarionAssault"
    for _, sample in ipairs(self.testAlerts) do
        if sample.key == key then
            local event = self.eventsByKey[key] or sample
            local now = GetServerTime()
            -- Samples use the normal banner queue without touching reminder history.
            self:Notify("Test alert: " .. event.name, {
                title = event.name .. " (Test)", icon = event.icon,
                eventKey = self.eventsByKey[key] and key or nil, category = event.category,
                startTime = sample.startOffset and now + sample.startOffset,
                endTime = sample.endOffset and now + sample.endOffset,
                upcoming = sample.upcoming, objectivePhase = sample.objectivePhase,
                areaPoiID = sample.areaPoiID, statusText = sample.statusText,
                isTest = true,
                reminder = event.reminder, group = event.reminder and "daily" or "recurring",
            })
            return
        end
    end
end

local function GetPOI(id, mapID)
    return C_AreaPoiInfo.GetAreaPOIInfo(mapID, id)
        or (mapID and C_AreaPoiInfo.GetAreaPOIInfo(nil, id))
end

local function ReadSchedule(now)
    if not C_EventScheduler or InCombatLockdown() then
        return
    end
    if not readRequested and now < nextRead then
        return
    end
    readRequested = false
    nextRead = now + 6 * 3600
    reading = true
    local events = C_EventScheduler.GetScheduledEvents()
    local current = C_EventScheduler.GetOngoingEvents()
    reading = false
    if events then
        scheduled = events
    else
        -- The API requests its data asynchronously; retry if no update arrives.
        nextRead = now + 15
    end
    if current then
        ongoing = current
    end
end

function addon:Refresh()
    if not ready then
        return
    end
    local now = GetServerTime()
    if manualReplay and now > manualReplay.expires then manualReplay = nil end
    local today = self:GetReminderDay()
    -- Keep the session's login day: staying online past midnight must not
    -- produce another all-day reminder. The next login can remind again.
    reminderDay = reminderDay or today
    if self.db.redundantReminders and not nextRedundantReminder then
        nextRedundantReminder = now + self.db.redundantInterval * 60
    elseif not self.db.redundantReminders then
        nextRedundantReminder = nil
    end
    local repeatDaily = nextRedundantReminder and now >= nextRedundantReminder
    if repeatDaily then nextRedundantReminder = now + self.db.redundantInterval * 60 end
    ReadSchedule(now)
    local active, hasSchedule = {}, {}
    local hudUpcoming = {}
    local nextChange = nextRead > now and nextRead or (now + 6 * 3600)
    if nextRedundantReminder then nextChange = math.min(nextChange, nextRedundantReminder) end

    local function ConsiderEarly(event, id, poi, startTime, endTime, occurrenceKey, mapID, estimated, waypoint)
        if not event.earlyReminder then return end
        if not self.db.selected[event.key]
            or not startTime or startTime <= now
            or (poi and (not self:Accessible(poi.isLocked) or poi.isLocked)) then
            return
        end
        local identity = tostring(id)
        local legacyKey = "early:" .. identity .. ":" .. tostring(occurrenceKey or startTime)
        local due = {}
        for _, lead in ipairs(self:GetEarlyReminderValues(event)) do
            local key = legacyKey .. ":" .. lead
            if not self.db.notified[key] then
                local reminderAt = startTime - lead * 60
                if reminderAt > now then
                    nextChange = math.min(nextChange, reminderAt)
                else
                    due[#due + 1] = key
                end
            end
        end
        if #due > 0 then
            -- A late login gets one catch-up banner, not a burst of missed leads.
            local minutes = math.ceil((startTime - now) / 60)
            local name = poi and poi.name or event.name
            self:Notify(name .. " starts in " .. minutes .. (minutes == 1 and " minute." or " minutes."), {
                title = name .. (estimated and " (Estimated)" or ""), icon = event.icon,
                startTime = startTime, endTime = endTime, upcoming = true,
                eventKey = event.key, areaPoiID = not estimated and id or nil,
                mapID = mapID or (not estimated and self:GetEventMap(id) or nil), waypoint = waypoint,
            })
            for _, key in ipairs(due) do self.db.notified[key] = endTime or startTime end
        end
    end

    local function Consider(id, poi, startTime, endTime, mapID)
        local event = self:MatchEvent(id, poi, mapID)
        if not event or (poi and (not self:Accessible(poi.isLocked) or poi.isLocked)) then
            return
        end
        if not self.db.selected[event.key] then
            return
        end
        local current = active[id]
        if not current or (startTime and not current.startTime) then
            active[id] = {
                event = event,
                poi = poi,
                startTime = startTime,
                endTime = endTime,
                mapID = mapID,
                areaPoiID = id,
                occurrenceKey = event.groupOccurrences and endTime and math.floor((endTime + 5) / 10) or nil,
            }
        end
    end

    local poiCache = {}
    local function CachedPOI(id)
        if poiCache[id] == nil then
            poiCache[id] = GetPOI(id, self:GetEventMap(id)) or false
        end
        return poiCache[id] or nil
    end

    for _, info in ipairs(scheduled) do
        local id = info.areaPoiID
        local mapID = self:GetEventMap(id)
        local poi = CachedPOI(id)
        local event = self:MatchEvent(id, poi, mapID)
        if event and self.db.selected[event.key] then
            -- Even an expired/future scheduled marker must not be promoted to
            -- active by a stale map marker between scheduler updates.
            hasSchedule[id] = true
            local startTime, endTime = self:GetWindow(event, info, now)
            if startTime then
                ConsiderEarly(event, id, poi, startTime, endTime, nil, mapID)
                if startTime > now then
                    local previous = hudUpcoming[event.key]
                    if not previous or startTime < previous.startTime then
                        hudUpcoming[event.key] = { startTime = startTime, endTime = endTime, areaPoiID = id, mapID = mapID }
                    end
                    nextChange = math.min(nextChange, startTime)
                else
                    Consider(id, poi, startTime, endTime, mapID)
                    nextChange = math.min(nextChange, endTime)
                end
            end
        end
    end

    local function ConsiderLive(id, poi, mapID)
        local event = self:MatchEvent(id, poi, mapID)
        if not event or not self.db.selected[event.key] then
            return
        end
        local endTime
        local seconds = C_AreaPoiInfo.GetAreaPOISecondsLeft(id)
        if hasSchedule[id] then return end
        if seconds and seconds <= 0 then
            return
        end
        if seconds and seconds > 0 then
            endTime = now + seconds
        end
        if not seconds or seconds > 0 then
            Consider(id, poi, nil, endTime, mapID)
            if endTime then
                nextChange = math.min(nextChange, endTime)
            end
        end
    end

    -- Ongoing events remain available from outside their zones. They have no
    -- scheduled start time, so only the game's current list can activate them.
    for _, info in ipairs(ongoing) do
        ConsiderLive(info.areaPoiID, CachedPOI(info.areaPoiID), self:GetEventMap(info.areaPoiID))
    end

    -- Event POIs have a separate API from ordinary area POIs. Inspect both;
    -- markers advertised in advance must not become active alerts.
    for _, mapID in ipairs(self.mapIDs) do
        local ids = {}
        for _, id in ipairs(C_AreaPoiInfo.GetEventsForMap(mapID) or {}) do
            ids[id] = true
        end
        for _, id in ipairs(C_AreaPoiInfo.GetAreaPOIForMap(mapID) or {}) do
            ids[id] = true
        end
        for id in pairs(ids) do
            local poi = GetPOI(id, mapID)
            if poi and poi.isCurrentEvent then
                ConsiderLive(id, poi, mapID)
            end
        end
    end

    self:AddVisitReminders(active, now, manualReplay ~= nil)
    local taskChange = self:ReadActivityTasks(now, active)
    if taskChange then nextChange = math.min(nextChange, taskChange) end
    self:ReadActivityVignettes(active)

    if C_TaskQuest and C_TaskQuest.IsActive and not InCombatLockdown() then
        for _, event in ipairs(self.legacyEvents) do
            if self.db.selected[event.key] and event.taskIDs then
                for _, questID in ipairs(event.taskIDs) do
                    if C_TaskQuest.IsActive(questID) then
                        local mapID = C_TaskQuest.GetQuestZoneID and C_TaskQuest.GetQuestZoneID(questID)
                        local seconds = C_TaskQuest.GetQuestTimeLeftSeconds and C_TaskQuest.GetQuestTimeLeftSeconds(questID)
                        active["legacyTask:" .. questID] = { event = event, questID = questID, mapID = mapID,
                            endTime = seconds and seconds > 0 and now + seconds or nil }
                    end
                end
            end
        end
    end

    -- Older expansions can lack scheduler data. Their fixed-cycle windows are
    -- explicitly estimates and never replace a live or scheduled observation.
    local region = GetCurrentRegion and GetCurrentRegion() or nil
    local reset = C_DateAndTime and C_DateAndTime.GetSecondsUntilWeeklyReset and C_DateAndTime.GetSecondsUntilWeeklyReset()
    local activeEvents = {}
    for _, entry in pairs(active) do activeEvents[entry.event.key] = true end
    for _, event in ipairs(self.legacyEvents) do
        if self.db.selected[event.key] and not event.taskIDs and not activeEvents[event.key] and not hudUpcoming[event.key]
            and region and region >= 1 and region <= 5 and (not event.euOnlyEstimate or region == 3) then
            local anchor = event.regionOffsets and event.regionOffsets[region]
            if not anchor and reset then anchor = now - (604800 - reset) + event.offset end
            if event.key == "dragonflightRares" and region == 3 and reset then
                anchor = now - (604800 - reset) + 14480
            end
            if anchor then
                local cycle = math.floor((now - anchor) / event.interval)
                local start = anchor + cycle * event.interval
                local slot = cycle % 5
                local isActive = now < start + event.duration and (not event.skipTrialSlots or slot >= 2)
                local function Rotation(index)
                    local choices = self.legacyRotations[event.key]
                    return choices and choices[index % #choices + 1]
                end
                if isActive then
                    local id = "estimate:" .. event.key
                    local rotation = Rotation(cycle)
                    active[id] = { event = event, startTime = start, endTime = start + event.duration,
                        estimated = true, message = event.name .. " may be active (estimated schedule).",
                        rotation = rotation, waypoint = rotation and rotation.mapID and rotation or nil,
                        title = (rotation and rotation.name or event.name) .. " (Estimated)" }
                    nextChange = math.min(nextChange, start + event.duration)
                else
                    local nextStart = start + event.interval
                    if event.skipTrialSlots then
                        local nextSlot = (cycle + 1) % 5
                        while nextSlot < 2 do nextStart = nextStart + event.interval; nextSlot = (nextSlot + 1) % 5 end
                    end
                    local rotation = Rotation(math.floor((nextStart - anchor) / event.interval))
                    ConsiderEarly(event, "legacy:" .. event.key, nil, nextStart, nextStart + event.duration,
                        nil, nil, true, rotation and rotation.mapID and rotation or nil)
                    hudUpcoming[event.key] = { startTime = nextStart, estimated = true,
                        rotation = rotation, waypoint = rotation and rotation.mapID and rotation or nil }
                    nextChange = math.min(nextChange, nextStart)
                end
            end
        end
    end

    local calendar, calendarChange, upcomingCalendar = self:GetCalendarActivities(now)
    for _, entry in ipairs(upcomingCalendar) do hudUpcoming[entry.event.key] = entry end
    self:NotifyUpcomingHolidays(now, upcomingCalendar, calendar, repeatDaily)
    for key, entry in pairs(calendar) do active[key] = entry end
    if calendarChange then
        nextChange = math.min(nextChange, calendarChange)
    end

    for key, expires in pairs(self.db.notified) do
        if expires <= now then
            self.db.notified[key] = nil
        end
    end

    self.active = active
    self.hudUpcoming = hudUpcoming
    if self.UpdateActivityCompletionSnapshots then self:UpdateActivityCompletionSnapshots() end
    if self.UpdateCountdownHUD then self:UpdateCountdownHUD() end
    local activeKeys, repeatedKeys = {}, {}
    for id, entry in pairs(active) do
        local daily = entry.event.reminder == "daily"
        local weekly = entry.event.reminder == "weekly"
        local allDay = daily or weekly
        local identity = (entry.event.key == "stormarionAssault" and "stormarion")
            or (entry.event.groupOccurrences and entry.event.key) or tostring(id)
        local occurrence = entry.occurrenceKey or entry.startTime or "live"
        local key = identity .. ":" .. tostring(occurrence)
        local replayKey = allDay and entry.event.key or key
        activeKeys[key] = true
        local previous = notified[id]
        if previous and previous.endTime and previous.endTime <= now then
            previous = nil
            notified[id] = nil
        end
        local alreadySeen = self.db.notified[key] or (previous and previous.key == key)
        if daily then
            local startDayReminder = entry.event.earlyReminderDays and entry.daysUntil == 0
                and #self:GetEarlyReminderValues(entry.event) > 0
            alreadySeen = not today or today ~= reminderDay and not startDayReminder
                or self.db.dailyNotified[entry.event.key] == today
        end
        local week
        if weekly then week, alreadySeen = self:GetWeeklyReminderState(entry.event, now, today, reminderDay) end
        -- Data may first arrive as a live marker, then acquire a schedule.
        if not allDay and previous and previous.live and previous.endTime and entry.endTime
            and math.abs(previous.endTime - entry.endTime) < 5 then
            alreadySeen = true
        end
        local replay = manualReplay and not manualReplay.shown[replayKey]
        local redundant = repeatDaily and (daily or entry.event.dailyUntilCompleted)
            and not repeatedKeys[entry.event.key]
        if not alreadySeen or replay or redundant then
            if redundant then repeatedKeys[entry.event.key] = true end
            if entry.message then
                self:Notify(entry.message, { title = entry.title or entry.event.name, icon = entry.icon or entry.event.icon,
                    startTime = entry.startTime, endTime = entry.endTime,
                    group = allDay and "daily" or "recurring", eventKey = entry.event.key,
                    areaPoiID = entry.areaPoiID, mapID = entry.mapID, reminder = entry.event.reminder,
                    waypoint = entry.waypoint,
                    calendar = entry.calendar, redundant = redundant and alreadySeen and not replay,
                    completedReminder = entry.completed,
                    statusText = entry.visitReminder and (entry.completed and "Completed this week"
                        or entry.event.dailyUntilCompleted and "Weekly quest not completed"
                        or weekly and "Weekly visit reminder" or "Visit any time") })
            else
                local zone = entry.areaPoiID and C_EventScheduler and C_EventScheduler.GetEventZoneName(entry.areaPoiID)
                if not zone and entry.mapID then
                    local map = C_Map.GetMapInfo(entry.mapID)
                    zone = map and map.name
                end
                local name = entry.poi and entry.poi.name or entry.event.name
                self:Notify(name .. " is available" .. (zone and " in " .. zone or "") .. ".", {
                    title = name, icon = entry.event.icon, zone = zone,
                    startTime = entry.startTime, endTime = entry.endTime,
                    group = allDay and "daily" or "recurring", eventKey = entry.event.key,
                    areaPoiID = entry.areaPoiID, mapID = entry.mapID, questID = entry.questID,
                    vignetteGUID = entry.vignetteGUID, objectivePhase = entry.objectivePhase,
                    reminder = entry.event.reminder, redundant = redundant and alreadySeen and not replay,
                })
            end
            if manualReplay then manualReplay.shown[replayKey] = true end
            alreadySeen = true
            if daily and today then
                self.db.dailyNotified[entry.event.key] = today
            end
            if weekly and week and (not entry.event.dailyUntilCompleted or today) then
                self:MarkWeeklyReminder(entry.event, week, today)
            end
        end
        -- A known schedule identifies every occurrence separately. For live
        -- markers, retain the last sighting briefly across missing map data.
        if alreadySeen and not allDay then
            self.db.notified[key] = entry.endTime or (now + 3600)
            if not entry.calendar then
                notified[id] = {
                    key = key, lastSeen = now, endTime = entry.endTime,
                    live = entry.startTime == nil,
                }
            end
        end
    end
    for id, entry in pairs(notified) do
        if entry.endTime and entry.endTime <= now then
            notified[id] = nil
        elseif not active[id] and now - entry.lastSeen >= 60 then
            notified[id] = nil
            if not activeKeys[entry.key] then
                self.db.notified[entry.key] = nil
            end
        elseif not active[id] then
            nextChange = math.min(nextChange, entry.lastSeen + 60)
        end
    end

    if self.UpdateOptions then
        self:UpdateOptions()
    end
    if boundaryTimer then
        boundaryTimer:Cancel()
    end
    boundaryTimer = C_Timer.NewTimer(math.max(1, nextChange - now), function()
        self:Refresh()
    end)
end

function addon:ShowActiveEvents()
    if not ready then return end
    -- Allow late scheduler/calendar responses to join this replay once, without
    -- resetting normal reminder history or queuing copies on repeated commands.
    manualReplay = { expires = GetServerTime() + 30, shown = {} }
    self:DismissEventNotifications()
    self:InvalidateCalendar()
    self:QueueRefresh(true)
end

function addon:QueueRefresh(requestRead)
    if requestRead then
        readRequested = true
    end
    if queued or not ready then
        return
    end
    queued = true
    C_Timer.After(0.2, function()
        queued = false
        self:Refresh()
    end)
end

frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("AREA_POIS_UPDATED")
frame:RegisterEvent("EVENT_SCHEDULER_UPDATE")
frame:RegisterEvent("CALENDAR_UPDATE_EVENT_LIST")
frame:RegisterEvent("PLAYER_REGEN_ENABLED")
frame:RegisterEvent("QUEST_LOG_UPDATE")
frame:RegisterEvent("QUEST_TURNED_IN")
frame:RegisterEvent("TASK_PROGRESS_UPDATE")
frame:RegisterEvent("VIGNETTES_UPDATED")
frame:SetScript("OnEvent", function(_, event, name)
    if event == "ADDON_LOADED" then
        if name ~= addonName then
            return
        end
        local freshInstall = type(EventNotifierDB) ~= "table"
            or type(EventNotifierDB.selected) ~= "table"
        EventNotifierDB = type(EventNotifierDB) == "table" and EventNotifierDB or {}
        addon.db = EventNotifierDB
        addon.db.redundantReminders = addon.db.redundantReminders == true
        addon.db.redundantInterval = math.max(1, math.min(1440, math.floor(tonumber(addon.db.redundantInterval) or 30)))
        addon.db.notificationDuration = math.max(1, math.min(300, math.floor(tonumber(addon.db.notificationDuration) or 8)))
        addon.db.notificationScale = math.max(50, math.min(150, math.floor(tonumber(addon.db.notificationScale) or 100)))
        addon.db.countdownHUDEnabled = addon.db.countdownHUDEnabled == true
        addon.db.countdownHUDScale = math.max(50, math.min(150, math.floor(tonumber(addon.db.countdownHUDScale) or 100)))
        addon.db.selected = type(addon.db.selected) == "table" and addon.db.selected or {}
        addon.db.notified = type(addon.db.notified) == "table" and addon.db.notified or {}
        addon.db.live = type(addon.db.live) == "table" and addon.db.live or {}
        addon.db.dailyNotified = type(addon.db.dailyNotified) == "table" and addon.db.dailyNotified or {}
        addon.db.weeklyNotified = type(addon.db.weeklyNotified) == "table" and addon.db.weeklyNotified or {}
        addon.db.weeklyDailyNotified = type(addon.db.weeklyDailyNotified) == "table" and addon.db.weeklyDailyNotified or {}
        addon.db.weeklyCompleted = type(addon.db.weeklyCompleted) == "table" and addon.db.weeklyCompleted or {}
        addon.db.earlyReminders = type(addon.db.earlyReminders) == "table" and addon.db.earlyReminders or {}
        addon.db.calendarEarlyNotified = type(addon.db.calendarEarlyNotified) == "table" and addon.db.calendarEarlyNotified or {}
        if freshInstall then
            addon.db.showSetup = true
        end
        notified = addon.db.live
        -- Alerts always run for selected events; discard the old master toggle.
        addon.db.enabled = nil
        local legacyLeads = {}
        for _, entry in ipairs(addon.events) do
            local early = addon.db.earlyReminders[entry.key]
            if type(early) ~= "table" then early = {} end
            local supported = entry.earlyReminder == true or entry.earlyReminderDays == true
            legacyLeads[entry.key] = addon:NormalizeEarlyMinutes(early.minutes)
            local saved = early.reminders
            if type(saved) ~= "table" then
                saved = {}
                -- The old disabled primary row was automatic, not user-added.
                if early.enabled == true then
                    saved[#saved + 1] = { enabled = true, minutes = early.minutes, days = early.days }
                end
                for _, setting in ipairs(type(early.additional) == "table" and early.additional or {}) do
                    saved[#saved + 1] = setting
                end
            end
            local reminders = {}
            for _, setting in ipairs(saved) do
                if type(setting) == "table" then
                    setting.enabled = supported and setting.enabled == true
                    setting.minutes = addon:NormalizeEarlyMinutes(setting.minutes)
                    setting.days = addon:NormalizeEarlyDays(setting.days)
                    reminders[#reminders + 1] = setting
                end
            end
            early.reminders = reminders
            early.enabled, early.minutes, early.days, early.additional = nil, nil, nil, nil
            addon.db.earlyReminders[entry.key] = early
            if addon.db.selected[entry.key] == nil then
                addon.db.selected[entry.key] = false
            end
        end
        -- Preserve already-sent legacy alerts at their original lead time.
        -- Editing that lead later must not suppress a different added alert.
        local migrated = {}
        for key, expires in pairs(addon.db.notified) do
            local identity = type(key) == "string" and key:match("^early:([^:]+):([^:]+)$")
            if identity then
                local entry = addon:MatchEvent(tonumber(identity) or 0)
                local lead = entry and legacyLeads[entry.key]
                if entry and entry.earlyReminder and lead then
                    migrated[#migrated + 1] = { old = key, key = key .. ":" .. lead, expires = expires }
                end
            end
        end
        for _, entry in ipairs(migrated) do
            addon.db.notified[entry.key] = addon.db.notified[entry.key] or entry.expires
            addon.db.notified[entry.old] = nil
        end
        InitializeScopedSettings()
        addon:InitializeMinimapButton()
        ready = true
    elseif event == "EVENT_SCHEDULER_UPDATE" then
        if not reading then
            addon:QueueRefresh(true)
        end
    else
        if event == "CALENDAR_UPDATE_EVENT_LIST" then addon:InvalidateCalendar() end
        if event == "QUEST_TURNED_IN" and ready then
            addon:RecordVisitQuestTurnIn(name)
        end
        if event == "PLAYER_ENTERING_WORLD" then
            worldEntered = true
        end
        ShowInitialSetup()
        addon:QueueRefresh(event == "PLAYER_ENTERING_WORLD")
    end
end)

SLASH_EVENTNOTIFIER1 = "/en"
SLASH_EVENTNOTIFIER2 = "/eventnotifier"
SlashCmdList.EVENTNOTIFIER = function(message)
    if not ready then
        return
    end
    if (message or ""):lower():match("^%s*test%s*$") then
        addon:TestAlert()
    elseif (message or ""):lower():match("^%s*move%s*$") then
        addon:ToggleNotificationMove()
    elseif (message or ""):lower():match("^%s*show%s*$") then
        addon:ShowActiveEvents()
    else
        addon:ToggleOptions()
    end
end
