local addonName, addon = ...

local frame = CreateFrame("Frame")
local scheduled = {}
local ongoing = {}
local ready, queued, reading
local boundaryTimer
local readRequested = true
local nextRead = 0
local worldEntered = false
local reminderDay
local manualReplay
local nextRedundantReminder
local queuedTimer, queuedFor, lastRefresh = nil, nil, -math.huge
local mapActivities, mapActivitiesDirty = {}, true
-- Quest/POI/vignette events can arrive continuously while playing. Merge them
-- at a bounded rate; scheduled boundaries and explicit actions stay immediate.
local backgroundEvents = {
    AREA_POIS_UPDATED = true, QUEST_LOG_UPDATE = true,
    TASK_PROGRESS_UPDATE = true, VIGNETTES_UPDATED = true,
}

local settingKeys = { redundantReminders = true, redundantInterval = true, notificationDuration = true,
    notificationScale = true, notificationPosition = true, countdownHUDEnabled = true, countdownHUDPosition = true,
    countdownHUDScale = true, countdownHUDIconsPerRow = true }

local function Copy(value)
    if type(value) ~= "table" then return value end
    local result = {}
    for key, item in pairs(value) do result[key] = Copy(item) end
    return result
end

function addon:GetOptionsScope()
    if EventNotifierDB and EventNotifierDB.perCharacterEnabled == false then return "global" end
    return self.optionsScope or "global"
end

function addon:GetOption(key)
    return EventNotifierDB[key]
end

function addon:SetOption(key, value)
    EventNotifierDB[key] = value
end

function addon:GetOptionEntry(key, entry, edit)
    local global = EventNotifierDB[key]
    if self:GetOptionsScope() == "global" then return global[entry] end
    local overrides = EventNotifierCharacterDB[key]
    if edit and overrides[entry] == nil then overrides[entry] = Copy(global[entry]) end
    if overrides[entry] ~= nil then return overrides[entry] end
    return global[entry]
end

function addon:GetDailyReminderHistory(eventKey)
    return EventNotifierCharacterDB.dailyNotified
end

local function InitializeScopedSettings()
    EventNotifierCharacterDB = type(EventNotifierCharacterDB) == "table" and EventNotifierCharacterDB or {}
    local character, global = EventNotifierCharacterDB, EventNotifierDB
    character.selected = type(character.selected) == "table" and character.selected or {}
    character.earlyReminders = type(character.earlyReminders) == "table" and character.earlyReminders or {}
    character.dailyNotified = type(character.dailyNotified) == "table" and character.dailyNotified or {}
    character.calendarEarlyNotified = type(character.calendarEarlyNotified) == "table" and character.calendarEarlyNotified or {}
    character.minimap = type(character.minimap) == "table" and character.minimap or {}
    global.minimap = type(global.minimap) == "table" and global.minimap or {}
    local selected = setmetatable({}, { __index = function(_, key)
        if global.perCharacterEnabled ~= false then
            local value = character.selected[key]
            if value ~= nil then return value end
        end
        return global.selected[key]
    end })
    local early = setmetatable({}, { __index = function(_, key)
        return global.perCharacterEnabled ~= false and character.earlyReminders[key] or global.earlyReminders[key]
    end })
    addon.db = setmetatable({}, {
        __index = function(_, key)
            if key == "selected" then return selected end
            if key == "earlyReminders" then return early end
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
    if not next(addon:GetSelectedScanMaps()) then return end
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
    if queuedTimer then queuedTimer:Cancel(); queuedTimer = nil end
    queuedFor = nil
    queued = false
    lastRefresh = GetTime()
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
    local active, hasSchedule, blockedEvents = {}, {}, {}
    local hudUpcoming = {}
    local nextChange = nextRead > now and nextRead or (now + 6 * 3600)
    if nextRedundantReminder then nextChange = math.min(nextChange, nextRedundantReminder) end

    local function ConsiderEarly(event, id, poi, startTime, endTime, occurrenceKey, mapID, timingSource, waypoint)
        if not event.earlyReminder then return end
        if not self.db.selected[event.key]
            or not startTime or startTime <= now
            or (poi and (not self:Accessible(poi.isLocked) or poi.isLocked)) then
            return
        end
        local identity = tostring(id)
        local legacyKey = "early:" .. identity .. ":" .. tostring(occurrenceKey or startTime)
        local sharedKey = "early:event:" .. event.key .. ":" .. math.floor(startTime / 60)
        local due = {}
        for _, lead in ipairs(self:GetEarlyReminderValues(event)) do
            local key = sharedKey .. ":" .. lead
            local seen = self.db.notified[key] or self.db.notified[legacyKey .. ":" .. lead]
                or self.db.notified["early:legacy:" .. event.key .. ":" .. startTime .. ":" .. lead]
                or self.db.notified["early:schedule:" .. event.key .. ":" .. startTime .. ":" .. lead]
            for _, poiID in ipairs(event.poiIDs or {}) do
                seen = seen or self.db.notified["early:" .. poiID .. ":" .. startTime .. ":" .. lead]
            end
            if not seen then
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
                title = name, icon = event.icon,
                startTime = startTime, endTime = endTime, upcoming = true,
                eventKey = event.key, areaPoiID = type(id) == "number" and id or nil,
                mapID = mapID or (type(id) == "number" and self:GetEventMap(id) or nil), waypoint = waypoint,
                timingSource = timingSource or "Game event schedule",
                notificationKey = due[1],
            })
            for _, key in ipairs(due) do self.db.notified[key] = endTime or startTime end
        end
    end

    local function Consider(id, poi, startTime, endTime, mapID)
        local event = self:MatchEvent(id, poi, mapID, true)
        if not event or (poi and (not self:Accessible(poi.isLocked) or poi.isLocked)) then
            if event then blockedEvents[event.key] = true end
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
                timingSource = startTime and "Game event schedule" or "Live game data",
                occurrenceKey = event.groupOccurrences and endTime and math.floor((endTime + 5) / 10) or nil,
            }
        end
    end

    local poiCache = {}
    local function CachedPOI(id)
        local known = self:MatchEvent(id)
        if known and not self.db.selected[known.key] then return end
        if poiCache[id] == nil then
            poiCache[id] = GetPOI(id, self:GetEventMap(id)) or false
        end
        return poiCache[id] or nil
    end

    for _, info in ipairs(scheduled) do
        local id = info.areaPoiID
        local mapID = self:GetEventMap(id)
        local poi = CachedPOI(id)
        local event = self:MatchEvent(id, poi, mapID, true)
        if event and self.db.selected[event.key] then
            -- Even an expired/future scheduled marker must not be promoted to
            -- active by a stale map marker between scheduler updates.
            hasSchedule[id] = true
            local startTime, endTime = self:GetWindow(event, info, now)
            if startTime then
                if poi and (not self:Accessible(poi.isLocked) or poi.isLocked) then
                    blockedEvents[event.key] = true
                else
                    self:ObserveEventStart(event, startTime, endTime, now)
                end
                ConsiderEarly(event, id, poi, startTime, endTime, nil, mapID)
                if startTime > now then
                    local previous = hudUpcoming[event.key]
                    if not previous or startTime < previous.startTime then
                        hudUpcoming[event.key] = { startTime = startTime, endTime = endTime,
                            areaPoiID = id, mapID = mapID, timingSource = "Game event schedule" }
                    end
                    nextChange = math.min(nextChange, startTime)
                else
                    Consider(id, poi, startTime, endTime, mapID)
                    nextChange = math.min(nextChange, endTime)
                end
            end
        end
    end

    local function ConsiderLive(id, poi, mapID, observedEnd)
        if observedEnd and observedEnd <= now then return end
        local event = self:MatchEvent(id, poi, mapID, true)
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
        if observedEnd then endTime = math.min(endTime or observedEnd, observedEnd) end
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
    if mapActivitiesDirty then
        -- Reuse observations on quest/calendar/scheduler-only updates. Expiry
        -- is still checked below; a cached marker cannot extend an event timer.
        mapActivitiesDirty = false
        mapActivities = {}
        for mapID in pairs(self:GetSelectedScanMaps()) do
            local ids = {}
            for _, id in ipairs(C_AreaPoiInfo.GetEventsForMap(mapID) or {}) do ids[id] = true end
            for _, id in ipairs(C_AreaPoiInfo.GetAreaPOIForMap(mapID) or {}) do ids[id] = true end
            for id in pairs(ids) do
                local known = self:MatchEvent(id)
                if not known or self.db.selected[known.key] then
                    local poi = GetPOI(id, mapID)
                    if poi and poi.isCurrentEvent and self:MatchEvent(id, poi, mapID, true) then
                        local seconds = C_AreaPoiInfo.GetAreaPOISecondsLeft(id)
                        mapActivities[#mapActivities + 1] = { id = id, poi = poi, mapID = mapID,
                            endTime = seconds and now + math.max(0, seconds) }
                    end
                end
            end
        end
    end
    for _, entry in ipairs(mapActivities) do ConsiderLive(entry.id, entry.poi, entry.mapID, entry.endTime) end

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

    -- Calculate documented starts, independently of live run completion. Never
    -- turn an imported duration or a rare's spawn slot into a claimed lifetime.
    local activeEvents = {}
    for _, entry in pairs(active) do activeEvents[entry.event.key] = true end
    for _, event in ipairs(self.events) do
        if self.db.selected[event.key] then
            local start, nextStart, cycle, source = self:GetFixedEventTimes(event, now)
            if nextStart then
                local actualUpcoming = hudUpcoming[event.key]
                if actualUpcoming then nextStart = actualUpcoming.startTime end
                if not hudUpcoming[event.key] then
                    local endTime = not activeEvents[event.key] and self:GetScheduledDisplayWindow(event, start, now)
                    if endTime then
                        hudUpcoming[event.key] = { startTime = start, endTime = endTime, nextStart = nextStart,
                            timingSource = source .. "; event activity unconfirmed", cycle = cycle,
                            scheduled = true, scheduledWindow = true, cachedActive = true, timerKind = event.schedule.kind }
                        nextChange = math.min(nextChange, endTime)
                    else
                        hudUpcoming[event.key] = { startTime = nextStart, timingSource = source, cycle = cycle,
                            scheduled = true, timerKind = event.schedule.kind }
                    end
                    if not blockedEvents[event.key] then
                        ConsiderEarly(event, "schedule:" .. event.key, nil, nextStart, nil, nil, nil, source)
                    end
                end
                nextChange = math.min(nextChange, nextStart)
                -- A brief scheduled-start notice has no fabricated end timer.
                -- Later logins need live data to establish an active run.
                if not blockedEvents[event.key] and not actualUpcoming and not activeEvents[event.key]
                    and not event.schedule.kind and now < start + 60 then
                    active["schedule:" .. event.key] = { event = event, startTime = start,
                        occurrenceKey = start, scheduled = true, expiresAt = start + 60,
                        timingSource = source, statusText = "Scheduled start",
                        message = event.name .. " has a scheduled start now." }
                    nextChange = math.min(nextChange, start + 60)
                end
                for _, entry in pairs(active) do
                    if entry.event == event then
                        entry.nextStart, entry.cycle = nextStart, cycle
                        entry.scheduleStart = entry.startTime or start
                        entry.timerKind = event.schedule.kind
                    end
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

    -- Shared POI windows are display-only; they do not prove this character can participate.
    local region = GetCurrentRegion and GetCurrentRegion()
    local realm = GetRealmName and GetRealmName()
    if type(region) == "number" and type(realm) == "string" and realm ~= "" then
        EventNotifierDB.observedWindows = type(EventNotifierDB.observedWindows) == "table"
            and EventNotifierDB.observedWindows or {}
        local realmKey = region .. ":" .. realm
        local windows = EventNotifierDB.observedWindows[realmKey]
        if type(windows) ~= "table" then windows = {}; EventNotifierDB.observedWindows[realmKey] = windows end
        local live = {}
        for _, entry in pairs(active) do
            local expires = entry.endTime
            if entry.areaPoiID and not entry.scheduled and self:Accessible(expires)
                and type(expires) == "number" and expires > now and expires <= now + 604800 then
                live[entry.event.key] = true
                windows[entry.event.key] = { endTime = expires }
            end
        end
        for key, saved in pairs(windows) do
            if type(saved) ~= "table" or type(saved.endTime) ~= "number" or saved.endTime <= now
                or saved.endTime > now + 604800 then
                windows[key] = nil
            elseif self.eventsByKey[key] and self.db.selected[key] and not activeEvents[key] and not live[key]
                and (not hudUpcoming[key] or hudUpcoming[key].scheduled) then
                hudUpcoming[key] = { endTime = saved.endTime, cachedActive = true,
                    timingSource = "Previously observed on this realm" }
                nextChange = math.min(nextChange, saved.endTime)
            end
        end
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
    self:CleanupOccurrences(now)
    local repeatedKeys = {}
    for id, entry in pairs(active) do
        local daily = entry.event.reminder == "daily"
        local weekly = entry.event.reminder == "weekly"
        local allDay = daily or weekly
        local identity = (entry.event.key == "stormarionAssault" and "stormarion")
            or (entry.event.groupOccurrences and entry.event.key) or tostring(id)
        local occurrence = entry.occurrenceKey or entry.startTime or "live"
        local key = identity .. ":" .. tostring(occurrence)
        local scheduleKey = entry.scheduleStart and not entry.event.schedule.kind
            and ("start:" .. entry.event.key .. ":" .. math.floor(entry.scheduleStart / 60))
        local record, occurrenceReason
        if not allDay then record, occurrenceReason = self:ResolveOccurrence(id, entry, now, key, scheduleKey) end
        local replayKey = allDay and entry.event.key or record.key
        local alreadySeen = record and record.notified
        if daily then
            local startDayReminder = entry.event.earlyReminderDays and entry.daysUntil == 0
                and #self:GetEarlyReminderValues(entry.event) > 0
            alreadySeen = not today or today ~= reminderDay and not startDayReminder
                or self:GetDailyReminderHistory(entry.event.key)[entry.event.key] == today
        end
        local week
        if weekly then week, alreadySeen = self:GetWeeklyReminderState(entry.event, now, today, reminderDay) end
        if record and alreadySeen and self.UpdateOccurrenceNotification then
            self:UpdateOccurrenceNotification(entry)
        end
        local replay = manualReplay and not manualReplay.shown[replayKey]
        local redundant = repeatDaily and (daily or entry.event.dailyUntilCompleted)
            and not repeatedKeys[entry.event.key]
        if record then
            self:TraceOccurrence(record, entry, id, replay and "replay" or not alreadySeen and "notify" or "suppress",
                occurrenceReason)
        end
        if not alreadySeen or replay or redundant then
            if redundant then repeatedKeys[entry.event.key] = true end
            if entry.message then
                self:Notify(entry.message, { title = entry.title or entry.event.name, icon = entry.icon or entry.event.icon,
                    startTime = entry.startTime, endTime = entry.endTime,
                    nextStart = entry.nextStart, timingSource = entry.timingSource,
                    scheduled = entry.scheduled,
                    notificationKey = entry.notificationKey,
                    group = allDay and "daily" or "recurring", eventKey = entry.event.key,
                    areaPoiID = entry.areaPoiID, mapID = entry.mapID, reminder = entry.event.reminder,
                    waypoint = entry.waypoint,
                    calendar = entry.calendar, redundant = redundant and alreadySeen and not replay,
                    completedReminder = entry.completed,
                    statusText = entry.statusText or entry.visitReminder and (entry.completed and "Completed this week"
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
                    nextStart = entry.nextStart, timingSource = entry.timingSource,
                    notificationKey = entry.notificationKey,
                    group = allDay and "daily" or "recurring", eventKey = entry.event.key,
                    areaPoiID = entry.areaPoiID, mapID = entry.mapID, questID = entry.questID,
                    vignetteGUID = entry.vignetteGUID, objectivePhase = entry.objectivePhase,
                    reminder = entry.event.reminder, redundant = redundant and alreadySeen and not replay,
                })
            end
            if manualReplay then manualReplay.shown[replayKey] = true end
            alreadySeen = true
            if daily and today then
                self:GetDailyReminderHistory(entry.event.key)[entry.event.key] = today
            end
            if weekly and week and (not entry.event.dailyUntilCompleted or today) then
                self:MarkWeeklyReminder(entry.event, week, today)
            end
        end
        if record then self:MarkOccurrenceNotified(record) end
    end

    if self.UpdateOptions then
        self:UpdateOptions()
    end
    if boundaryTimer then
        boundaryTimer:Cancel()
    end
    boundaryTimer = C_Timer.NewTimer(math.max(1, nextChange - now), function()
        self.refreshReason = "timer"
        self:Refresh()
    end)
end

function addon:ShowActiveEvents()
    if not ready then return end
    -- Allow late scheduler/calendar responses to join this replay once, without
    -- resetting normal reminder history or queuing copies on repeated commands.
    manualReplay = { expires = GetServerTime() + 30, shown = {} }
    self.refreshReason = "manual replay"
    self:DismissEventNotifications()
    self:InvalidateCalendar(true)
    self:QueueRefresh(true)
end

function addon:QueueRefresh(requestRead, sourceEvent)
    -- Calls from settings/manual replay invalidate all live observations.
    if not sourceEvent or sourceEvent == "AREA_POIS_UPDATED"
        or sourceEvent == "PLAYER_ENTERING_WORLD" or sourceEvent == "PLAYER_REGEN_ENABLED" then
        mapActivitiesDirty = true
    end
    if self.InvalidateActivitySources then self:InvalidateActivitySources(sourceEvent) end
    if requestRead then
        readRequested = true
    end
    if not ready then return end
    local background = backgroundEvents[sourceEvent]
    if queued then
        if background or queuedFor <= GetTime() + 0.2 then return end
        -- A background burst must not hold up a turn-in, settings or replay.
        if queuedTimer then queuedTimer:Cancel() end
    end
    queued = true
    local delay = background and math.max(0.2, lastRefresh + 5 - GetTime()) or 0.2
    queuedFor = GetTime() + delay
    queuedTimer = C_Timer.NewTimer(delay, function()
        queuedTimer = nil
        queuedFor = nil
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
    addon.refreshReason = event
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
        addon.db.countdownHUDIconsPerRow = math.max(1, math.min(30, math.floor(tonumber(addon.db.countdownHUDIconsPerRow) or 12)))
        addon.db.selected = type(addon.db.selected) == "table" and addon.db.selected or {}
        addon.db.notified = type(addon.db.notified) == "table" and addon.db.notified or {}
        addon.db.live = type(addon.db.live) == "table" and addon.db.live or {}
        addon.db.timingAnchors = type(addon.db.timingAnchors) == "table" and addon.db.timingAnchors or {}
        addon.db.dailyNotified = type(addon.db.dailyNotified) == "table" and addon.db.dailyNotified or {}
        addon.db.weeklyNotified = type(addon.db.weeklyNotified) == "table" and addon.db.weeklyNotified or {}
        addon.db.weeklyDailyNotified = type(addon.db.weeklyDailyNotified) == "table" and addon.db.weeklyDailyNotified or {}
        addon.db.weeklyCompleted = type(addon.db.weeklyCompleted) == "table" and addon.db.weeklyCompleted or {}
        addon.db.earlyReminders = type(addon.db.earlyReminders) == "table" and addon.db.earlyReminders or {}
        addon.db.calendarEarlyNotified = type(addon.db.calendarEarlyNotified) == "table" and addon.db.calendarEarlyNotified or {}
        if freshInstall then
            addon.db.showSetup = true
        end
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
            addon:QueueRefresh(true, event)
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
        addon:QueueRefresh(event == "PLAYER_ENTERING_WORLD", event)
    end
end)

SLASH_EVENTNOTIFIER1 = "/en"
SLASH_EVENTNOTIFIER2 = "/eventnotifier"
SlashCmdList.EVENTNOTIFIER = function(message)
    if not ready then
        return
    end
    local traceCommand = (message or ""):lower():match("^%s*trace%s*(.-)%s*$")
    if traceCommand then
        addon:OccurrenceTraceCommand(traceCommand)
    elseif (message or ""):lower():match("^%s*test%s*$") then
        addon:TestAlert()
    elseif (message or ""):lower():match("^%s*move%s*$") then
        addon:ToggleNotificationMove()
    elseif (message or ""):lower():match("^%s*show%s*$") then
        addon:ShowActiveEvents()
    else
        addon:ToggleOptions()
    end
end
