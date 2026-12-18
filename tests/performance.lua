-- Run from the addon root with Lua 5.1: lua tests/performance.lua
-- Uses the real event catalogue, refresh path and occurrence tracking.
local function NewSession(selected)
    local clock, timers, frames = 0, {}, {}
    local state = { poiReads = 0, mapReads = 0, taskReads = 0, scheduleReads = 0,
        refreshes = 0, alerts = {}, tasks = {}, markers = {}, schedule = {}, combat = false }
    GetTime = function() return clock end
    GetServerTime = function() return 1800000000 + clock end
    InCombatLockdown = function() return state.combat end
    GetCurrentRegion = function() return 3 end
    GetRealmName = function() return "Test Realm" end
    C_DateAndTime = nil
    C_QuestLog = nil
    C_VignetteInfo = nil
    CreateFrame = function()
        local frame = { RegisterEvent = function() end }
        function frame:SetScript(_, handler) self.handler = handler end
        frames[#frames + 1] = frame
        return frame
    end
    C_Timer = { NewTimer = function(delay, callback)
        local timer = { due = clock + delay, callback = callback }
        function timer:Cancel() self.cancelled = true end
        timers[#timers + 1] = timer
        return timer
    end }
    C_Timer.After = C_Timer.NewTimer
    C_Map = { GetMapInfo = function() return { name = "Test Zone" } end }
    C_AreaPoiInfo = {
        GetEventsForMap = function(mapID)
            state.mapReads = state.mapReads + 1
            local ids = {}
            for id, marker in pairs(state.markers) do
                if marker.mapID == mapID then ids[#ids + 1] = id end
            end
            return ids
        end,
        GetAreaPOIForMap = function() state.mapReads = state.mapReads + 1; return {} end,
        GetAreaPOIInfo = function(_, id)
            state.poiReads = state.poiReads + 1
            return state.markers[id] and state.markers[id].poi
        end,
        GetAreaPOISecondsLeft = function(id)
            local marker = state.markers[id]
            return marker and marker.expires and math.max(0, marker.expires - GetServerTime())
        end,
    }
    C_TaskQuest = {
        GetQuestsOnMap = function(mapID)
            state.taskReads = state.taskReads + 1
            local tasks = {}
            for id, task in pairs(state.tasks) do
                if task.mapID == mapID then tasks[#tasks + 1] = { questID = id } end
            end
            return tasks
        end,
        IsActive = function(id) return state.tasks[id] ~= nil end,
        GetQuestInfoByQuestID = function(id) return state.tasks[id].name end,
        GetQuestTimeLeftSeconds = function(id)
            local task = state.tasks[id]
            return task.expires and task.expires - GetServerTime()
        end,
    }
    C_EventScheduler = {
        GetScheduledEvents = function() state.scheduleReads = state.scheduleReads + 1; return state.schedule end,
        GetOngoingEvents = function() return {} end,
        GetEventUiMapID = function(id) return id == 7267 and 2022 end,
        GetEventZoneName = function() return "Test Zone" end,
    }
    EventNotifierDB = { selected = selected or {} }
    EventNotifierCharacterDB = nil
    SlashCmdList = {}
    local addon = {}
    local function Load(path) assert(loadfile(path))("Event-Notifier", addon) end
    for _, path in ipairs({ "Data/Holidays.lua", "Data/LegacyRotations.lua", "Data/LegacyEvents.lua",
        "Data/Events.lua", "Core/Waypoints.lua", "Core/Timing.lua", "Core/Occurrences.lua", "Core/Activities.lua" }) do Load(path) end
    function addon:GetReminderDay() return "2027-01-15" end
    function addon:GetCalendarActivities() return {}, nil, {} end
    function addon:NotifyUpcomingHolidays() end
    function addon:InvalidateCalendar() end
    function addon:InitializeMinimapButton() end
    function addon:DismissEventNotifications() end
    function addon:ShowNotification(info) state.alerts[#state.alerts + 1] = { at = clock, info = info } end
    Load("Core/Core.lua")
    local refresh = addon.Refresh
    function addon:Refresh() state.refreshes = state.refreshes + 1; return refresh(self) end
    function state:Event(event, ...) frames[1].handler(frames[1], event, ...) end
    function state:Advance(target)
        while true do
            local nextTimer
            for _, timer in ipairs(timers) do
                if not timer.cancelled and timer.due <= target
                    and (not nextTimer or timer.due < nextTimer.due) then nextTimer = timer end
            end
            if not nextTimer then break end
            clock = nextTimer.due
            nextTimer.cancelled = true
            nextTimer.callback()
        end
        clock = target
    end
    state.addon = addon
    state:Event("ADDON_LOADED", "Event-Notifier")
    state:Event("PLAYER_ENTERING_WORLD")
    return state
end

local passed = 0
local function Test(name, run)
    run()
    passed = passed + 1
    print("PASS " .. name)
end

Test("nothing selected: no map, task or scheduler reads", function()
    local s = NewSession(); s:Advance(0.2)
    assert(s.mapReads == 0 and s.taskReads == 0 and s.scheduleReads == 0)
end)

Test("calendar-only selection does not scan live maps", function()
    local s = NewSession({ timewalking = true }); s:Advance(0.2)
    assert(s.mapReads == 0 and s.taskReads == 0 and s.scheduleReads == 0)
end)

Test("Superbloom scans only its selected map", function()
    local s = NewSession({ superbloom = true }); s:Advance(0.2)
    assert(s.mapReads == 2 and s.taskReads == 1)
end)

Test("every live catalogue event has a bounded scan scope", function()
    local s = NewSession()
    for _, event in ipairs(s.addon.events) do
        if not event.calendar and not event.visitReminder then
            assert(event.scanMaps and next(event.scanMaps), event.key)
        end
    end
end)

Test("vignette and scheduler updates reuse task and map observations", function()
    local s = NewSession({ superbloom = true }); s:Advance(0.2)
    s:Event("VIGNETTES_UPDATED"); s:Advance(5.2)
    s:Event("EVENT_SCHEDULER_UPDATE"); s:Advance(5.4)
    assert(s.mapReads == 2 and s.taskReads == 1)
end)

Test("quest updates refresh tasks without rescanning POIs", function()
    local s = NewSession({ superbloom = true }); s:Advance(0.2)
    s:Event("QUEST_LOG_UPDATE"); s:Advance(5.2)
    assert(s.mapReads == 2 and s.taskReads == 2)
end)

Test("map updates refresh both source caches", function()
    local s = NewSession({ superbloom = true }); s:Advance(0.2)
    s:Event("AREA_POIS_UPDATED"); s:Advance(5.2)
    assert(s.mapReads == 4 and s.taskReads == 2)
end)

Test("continuous 10 Hz background events are bounded", function()
    local s = NewSession({ superbloom = true }); s:Advance(0.2)
    for tick = 3, 602 do
        s:Advance(tick / 10)
        s:Event("QUEST_LOG_UPDATE"); s:Event("VIGNETTES_UPDATED"); s:Event("AREA_POIS_UPDATED")
    end
    s:Advance(60.21)
    assert(s.refreshes == 13, s.refreshes)
    assert(s.mapReads == 26 and s.taskReads == 13)
    print("  1800 background events / 60 seconds: " .. s.refreshes .. " refreshes, "
        .. s.mapReads .. " POI map calls, " .. s.taskReads .. " task map calls")
end)

Test("scheduled start bypasses pending background throttle", function()
    local s = NewSession({ dragonbaneKeep = true })
    s.schedule = { { areaPoiID = 7267, startTime = GetServerTime() + 3, endTime = GetServerTime() + 60 } }
    s:Advance(0.2); s:Event("QUEST_LOG_UPDATE"); s:Advance(3)
    assert(#s.alerts == 1 and math.abs(s.alerts[1].at - 3) < 0.00001)
    s:Advance(5.2)
    assert(s.refreshes == 2, "cancelled redundant background refresh")
end)

Test("turn-in and explicit settings refresh bypass background throttle", function()
    local s = NewSession({ superbloom = true }); s:Advance(0.2)
    s:Event("QUEST_LOG_UPDATE"); s:Event("QUEST_TURNED_IN", 123); s:Advance(0.4)
    assert(s.refreshes == 2)
    s:Event("QUEST_LOG_UPDATE"); s.addon:QueueRefresh(); s:Advance(0.61)
    assert(s.refreshes == 3 and s.mapReads == 4)
end)

Test("repeated urgent requests never postpone an already queued refresh", function()
    local s = NewSession({ superbloom = true }); s:Advance(0.2)
    s.addon:QueueRefresh(); s:Advance(0.3); s.addon:QueueRefresh(); s:Advance(0.4)
    assert(s.refreshes == 2)
end)

Test("cached tasks retain absolute expiry and suppress duplicate alerts", function()
    local s = NewSession({ superbloom = true })
    s.tasks[123] = { mapID = 2200, name = "Superbloom", expires = GetServerTime() + 8 }
    s:Advance(0.2)
    assert(s.addon.active["task:123"].endTime == 1800000008 and #s.alerts == 1)
    s:Event("VIGNETTES_UPDATED"); s:Advance(5.2)
    assert(s.taskReads == 1 and #s.alerts == 1)
    s:Advance(8)
    assert(not s.addon.active["task:123"] and s.taskReads == 1)
end)

Test("cached map markers expire without becoming untimed events", function()
    local s = NewSession({ superbloom = true })
    s.markers[999] = { mapID = 2200, poi = { name = "Superbloom", isCurrentEvent = true },
        expires = GetServerTime() + 8 }
    s:Advance(0.2)
    assert(s.addon.active[999] and #s.alerts == 1)
    s.markers[999].expires = nil -- API no longer supplies an expiry for the stale marker.
    s:Advance(8)
    assert(not s.addon.active[999] and #s.alerts == 1 and s.mapReads == 2)
end)

Test("selection changes invalidate caches and skip unselected known POIs", function()
    local s = NewSession({ superbloom = true })
    s.schedule = { { areaPoiID = 7267, startTime = GetServerTime(), endTime = GetServerTime() + 60 } }
    s:Advance(0.2)
    assert(s.poiReads == 0)
    s.addon.db.selected.superbloom = false
    s.addon.db.selected.curseSurges = true
    s.addon:QueueRefresh(); s:Advance(0.4)
    local maps = s.addon:GetSelectedScanMaps()
    assert(maps[2512] and not maps[2200] and s.mapReads == 4)
end)

Test("scan scopes follow character overrides and the global-only setting", function()
    local s = NewSession({ superbloom = true })
    EventNotifierCharacterDB.selected.superbloom = false
    EventNotifierCharacterDB.selected.curseSurges = true
    s:Advance(0.2)
    local maps = s.addon:GetSelectedScanMaps()
    assert(maps[2512] and not maps[2200] and s.mapReads == 2)
    EventNotifierDB.perCharacterEnabled = false
    s.addon:QueueRefresh(); s:Advance(0.4)
    maps = s.addon:GetSelectedScanMaps()
    assert(maps[2200] and not maps[2512] and s.mapReads == 4)
end)

Test("combat defers task reads and restores them on leaving combat", function()
    local s = NewSession({ superbloom = true }); s:Advance(0.2)
    s.combat = true; s:Event("QUEST_LOG_UPDATE"); s:Advance(5.2)
    assert(s.taskReads == 1)
    s.combat = false; s:Event("PLAYER_REGEN_ENABLED"); s:Advance(5.41)
    assert(s.taskReads == 2)
end)

print(passed .. " performance/behavior tests passed")
