local _, addon = ...
local windows = {}
local requestAt = 0
local dirty, scannedDay, scannedHorizon, scanAt = true, nil, 0, 0

function addon:InvalidateCalendar()
    dirty = true
end

local function Accessible(value)
    return not canaccessvalue or canaccessvalue(value)
end

-- A civil-date value for differences between realm calendar times. This avoids
-- interpreting a realm date in the computer's timezone or daylight-saving time.
local function CalendarSeconds(value)
    if not Accessible(value) or not value then
        return nil
    end
    for _, key in ipairs({ "year", "month", "monthDay", "hour", "minute" }) do
        local field = value[key]
        if not Accessible(field) or type(field) ~= "number" then
            return nil
        end
    end
    local year, month, day = value.year, value.month, value.monthDay
    local hour, minute = value.hour, value.minute
    if month <= 2 then
        year, month = year - 1, month + 12
    end
    local days = 365 * year + math.floor(year / 4) - math.floor(year / 100)
        + math.floor(year / 400) + math.floor((153 * (month - 3) + 2) / 5) + day
    return days * 86400 + hour * 3600 + minute * 60
end

local function IsTimewalking(title)
    if not Accessible(title) or type(title) ~= "string" then
        return false
    end
    title = title:lower()
    local localized = PLAYER_DIFFICULTY_TIMEWALKER
    return title:find("timewalking", 1, true)
        or (type(localized) == "string" and localized ~= ""
            and title:find(localized:lower(), 1, true))
end

local holidaysByID, holidaysByName = {}, {}
for _, event in ipairs(addon.holidayEvents) do
    for _, id in ipairs(event.calendarIDs) do holidaysByID[id] = event end
    holidaysByName[addon:NormalizeEventText(event.name)] = event
    for _, title in ipairs(event.calendarAliases or {}) do
        holidaysByName[addon:NormalizeEventText(title)] = event
    end
end

local function MatchCalendarEvent(info)
    local event = holidaysByID[tonumber(info.eventID)]
    if event then return event end
    if IsTimewalking(info.title) then return addon.timewalkingEvent end
    local name = addon:NormalizeEventText(info.title)
    -- Numbered anniversary IDs change each year, but represent one selection.
    if name:match("^wows%d+%a*anniversary$") then return addon.eventsByKey.wowAnniversary end
    return holidaysByName[name]
end

function addon:GetReminderDay()
    if not C_DateAndTime then
        return nil
    end
    local current = C_DateAndTime.GetCurrentCalendarTime()
    if CalendarSeconds(current) then
        return string.format("%04d-%02d-%02d", current.year, current.month, current.monthDay)
    end
end

local function ReadDay(current)
    local viewed = C_Calendar.GetMonthInfo(0)
    if not Accessible(viewed) or not viewed or not Accessible(viewed.year) or not Accessible(viewed.month)
        or type(viewed.year) ~= "number" or type(viewed.month) ~= "number" then
        return nil
    end
    -- Calendar offsets are relative to its viewed month, which the user may
    -- have changed. Read today without changing that view or opening its UI.
    local offset = (current.year - viewed.year) * 12 + current.month - viewed.month
    local count = C_Calendar.GetNumDayEvents(offset, current.monthDay)
    if not Accessible(count) or type(count) ~= "number" then
        return nil
    end
    local result = {}
    for index = 1, count do
        local info = C_Calendar.GetDayEvent(offset, current.monthDay, index)
        if not info or not Accessible(info.calendarType) then
            return nil -- Keep known windows while calendar data is unavailable/restricted.
        end
        if info.calendarType == "HOLIDAY" then
            if not Accessible(info.eventID) then
                return nil
            end
            local event = MatchCalendarEvent(info)
            if event then
                local startTime = CalendarSeconds(info.startTime)
                local endTime = CalendarSeconds(info.endTime)
                if not startTime or not endTime then return nil end
                result[#result + 1] = {
                    eventKey = event.key,
                    title = Accessible(info.title) and info.title or event.name,
                    icon = Accessible(info.iconTexture) and info.iconTexture or event.icon,
                    startTime = startTime,
                    endTime = endTime,
                    key = tostring(info.eventID) .. ":" .. tostring(startTime),
                }
            end
        end
    end
    return result
end

local function ReadUpcoming(current, horizon)
    local result, seen = {}, {}
    for days = 0, horizon do
        local day = days == 0 and current or C_DateAndTime.AdjustTimeByDays(current, days)
        if not CalendarSeconds(day) then return nil end
        local entries = ReadDay(day)
        if not entries then return nil end
        for _, entry in ipairs(entries) do
            -- Multi-day entries and numbered/generic anniversary listings may
            -- advertise the same occurrence on every scanned day.
            local key = entry.eventKey .. ":" .. entry.startTime
            if not seen[key] then result[#result + 1] = entry; seen[key] = true end
        end
    end
    table.sort(result, function(a, b)
        if a.startTime ~= b.startTime then return a.startTime < b.startTime end
        return a.eventKey < b.eventKey
    end)
    return result
end

function addon:GetCalendarActivities(now)
    local selected, horizon = false, 1
    for _, event in ipairs(self.events) do
        if event.calendar and self.db.selected[event.key] then
            selected = true
            if event.earlyReminderDays then
                horizon = math.max(horizon, self:GetEarlyReminderValues(event)[1] or 1)
            end
        end
    end
    if not selected or not C_Calendar or not C_DateAndTime then
        return {}, nil, {}
    end
    if not InCombatLockdown() and now >= requestAt then
        requestAt = now + 6 * 3600
        C_Calendar.OpenCalendar() -- Request data; this does not show CalendarFrame.
    end
    local current = C_DateAndTime.GetCurrentCalendarTime()
    local currentSeconds = CalendarSeconds(current)
    if not currentSeconds then
        return {}, nil, {}
    end
    local day = math.floor(currentSeconds / 86400)
    if not InCombatLockdown() and (horizon == 1 or dirty or day ~= scannedDay
        or horizon ~= scannedHorizon or now >= scanAt) then
        local entries = ReadUpcoming(current, horizon)
        if entries then
            windows = entries
            dirty, scannedDay, scannedHorizon, scanAt = false, day, horizon, now + 6 * 3600
        end
    end

    local minuteNow = now - now % 60
    local nextChange = minuteNow + 86400 - current.hour * 3600 - current.minute * 60
    local active = {}
    local upcoming, upcomingByEvent = {}, {}
    for _, window in ipairs(windows) do
        local event = self.eventsByKey[window.eventKey]
        local startTime = minuteNow + window.startTime - currentSeconds
        local endTime = minuteNow + window.endTime - currentSeconds
        if self.db.selected[event.key] and startTime > now then
            nextChange = math.min(nextChange, startTime)
            if not upcomingByEvent[event.key] then
                local entry = { title = window.title, key = window.key, event = event, icon = window.icon,
                    startTime = startTime, endTime = endTime,
                    daysUntil = math.floor(window.startTime / 86400) - day,
                    occurrenceKey = event.key .. ":" .. window.startTime }
                upcoming[#upcoming + 1] = entry
                upcomingByEvent[event.key] = entry
            end
        elseif self.db.selected[event.key] and endTime > now then
            nextChange = math.min(nextChange, endTime)
            active[event.key] = {
                event = event, title = event == self.timewalkingEvent and event.name or window.title, icon = window.icon,
                startTime = startTime,
                endTime = endTime,
                occurrenceKey = window.key,
                daysUntil = math.floor(window.startTime / 86400) - day,
                calendar = true,
                message = window.title .. " is active.",
            }
        end
    end
    return active, nextChange, upcoming
end

function addon:NotifyUpcomingHolidays(now, upcoming, active, repeatDaily)
    local today = self:GetReminderDay()
    if not today then return end
    local repeated = {}
    for _, entry in ipairs(upcoming or {}) do
        local event = entry.event
        local lead = event.earlyReminderDays and self:GetEarlyReminderValues(event)[1]
        if lead and self.db.selected[event.key] and not active[event.key]
            and entry.startTime > now and entry.daysUntil >= 0 and entry.daysUntil <= lead then
            local saved = self.db.calendarEarlyNotified[event.key]
            if not repeated[event.key]
                and (repeatDaily or not (entry.daysUntil == 0 and self.db.dailyNotified[event.key] == today))
                and (repeatDaily or not saved or saved.day ~= today or saved.occurrence ~= entry.occurrenceKey) then
                local when = entry.daysUntil == 0 and "today"
                    or ("in " .. entry.daysUntil .. (entry.daysUntil == 1 and " day" or " days"))
                self:Notify(entry.title .. " starts " .. when .. ".", {
                    title = entry.title, icon = entry.icon or event.icon, eventKey = event.key,
                    startTime = entry.startTime, endTime = entry.endTime, upcoming = true,
                    group = "daily", reminder = "daily", calendar = true,
                    redundant = repeatDaily and saved and saved.day == today and saved.occurrence == entry.occurrenceKey,
                })
                self.db.calendarEarlyNotified[event.key] = { day = today, occurrence = entry.occurrenceKey }
                repeated[event.key] = true
                -- The start-day advance notice is that day's holiday reminder.
                if entry.daysUntil == 0 then self.db.dailyNotified[event.key] = today end
            end
        end
    end
end

-- Retained for callers that only need Timewalking; all calendar reads share a cache.
function addon:GetTimewalking(now)
    local active, nextChange, upcoming = self:GetCalendarActivities(now)
    local timewalkingUpcoming = {}
    for _, entry in ipairs(upcoming) do
        if entry.event == self.timewalkingEvent then timewalkingUpcoming[#timewalkingUpcoming + 1] = entry end
    end
    return active.timewalking, nextChange, timewalkingUpcoming
end
