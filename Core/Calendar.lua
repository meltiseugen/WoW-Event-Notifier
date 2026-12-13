local _, addon = ...
local windows = {}
local requestAt = 0
local dirty, scannedDay, scannedHorizon, scanAt, retries = true, nil, 0, 0, 0
local cacheLoaded, cacheKey = false, nil

function addon:InvalidateCalendar(force)
    -- Calendar notifications can also be emitted while navigating its months.
    -- Keep a fresh saved scan until it is due for refresh unless explicitly forced.
    if not force and cacheLoaded and GetServerTime() < scanAt then return end
    dirty = true
    retries = 0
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

local function ReadDay(current, offset)
    local count = C_Calendar.GetNumDayEvents(offset, current.monthDay)
    if not Accessible(count) or type(count) ~= "number" then
        return nil
    end
    local result, complete = {}, true
    for index = 1, count do
        local info = C_Calendar.GetDayEvent(offset, current.monthDay, index)
        if not info or not Accessible(info.calendarType) then
            complete = false
        elseif info.calendarType == "HOLIDAY" then
            if not Accessible(info.eventID) then
                complete = false
            else
                local event = MatchCalendarEvent(info)
                if event then
                    local startTime = CalendarSeconds(info.startTime)
                    local endTime = CalendarSeconds(info.endTime)
                    if (not startTime or not endTime) and C_Calendar.GetHolidayInfo then
                        local details = C_Calendar.GetHolidayInfo(offset, current.monthDay, index)
                        if Accessible(details) and type(details) == "table" then
                            startTime = startTime or CalendarSeconds(details.startTime)
                            endTime = endTime or CalendarSeconds(details.endTime)
                        end
                    end
                    if startTime and endTime and endTime > startTime then
                        result[#result + 1] = {
                            eventKey = event.key,
                            title = Accessible(info.title) and info.title or event.name,
                            icon = Accessible(info.iconTexture) and info.iconTexture or event.icon,
                            startTime = startTime,
                            endTime = endTime,
                            key = tostring(info.eventID) .. ":" .. tostring(startTime),
                        }
                    else
                        complete = false
                    end
                end
            end
        end
    end
    return result, complete
end

local function ReadUpcoming(current, horizon)
    local result, seen, complete = {}, {}, true
    local viewed = C_Calendar.GetMonthInfo(0)
    if not Accessible(viewed) or not viewed or not Accessible(viewed.year) or not Accessible(viewed.month)
        or type(viewed.year) ~= "number" or type(viewed.month) ~= "number" then
        return result, false
    end
    local originalMonth, originalYear = viewed.month, viewed.year
    local navigate = type(C_Calendar.SetAbsMonth) == "function"
    local selectedMonth, selectedYear = originalMonth, originalYear
    local ok = pcall(function()
        for days = 0, horizon do
            local day = days == 0 and current or C_DateAndTime.AdjustTimeByDays(current, days)
            if not CalendarSeconds(day) then complete = false; break end
            if navigate and (day.month ~= selectedMonth or day.year ~= selectedYear) then
                C_Calendar.SetAbsMonth(day.month, day.year)
                selectedMonth, selectedYear = day.month, day.year
            end
            local offset = navigate and 0 or (day.year - originalYear) * 12 + day.month - originalMonth
            local entries, dayComplete = ReadDay(day, offset)
            if not entries then complete = false; break end
            if not dayComplete then complete = false end
            for _, entry in ipairs(entries) do
                -- Multi-day entries may advertise the same occurrence on every scanned day.
                local key = entry.eventKey .. ":" .. entry.startTime
                if not seen[key] then result[#result + 1] = entry; seen[key] = true end
            end
        end
    end)
    if navigate then
        if not pcall(C_Calendar.SetAbsMonth, originalMonth, originalYear) then complete = false end
    end
    if not ok then complete = false end
    table.sort(result, function(a, b)
        if a.startTime ~= b.startTime then return a.startTime < b.startTime end
        return a.eventKey < b.eventKey
    end)
    return result, complete
end

function addon:GetCalendarActivities(now)
    local selected, horizon = false, self.db.countdownHUDEnabled and 365 or 1
    for _, event in ipairs(self.events) do
        if event.calendar and self.db.selected[event.key] then
            selected = true
            if event.earlyReminderDays then
                horizon = math.max(horizon, self:GetEarlyReminderValues(event)[1] or 1)
            end
        end
    end
    if not selected or not C_DateAndTime then
        return {}, nil, {}
    end
    local current = C_DateAndTime.GetCurrentCalendarTime()
    local currentSeconds = CalendarSeconds(current)
    if not currentSeconds then
        return {}, nil, {}
    end
    local day = math.floor(currentSeconds / 86400)
    if not cacheLoaded then
        cacheLoaded = true
        local region = GetCurrentRegion and GetCurrentRegion()
        local realm = GetRealmName and GetRealmName()
        if type(region) == "number" and type(realm) == "string" and realm ~= "" then
            cacheKey = region .. ":" .. realm
            local cache = type(EventNotifierDB.calendarCache) == "table" and EventNotifierDB.calendarCache[cacheKey]
            if type(cache) == "table" and cache.version == 1 and type(cache.windows) == "table"
                and type(cache.refreshAt) == "number" and type(cache.horizon) == "number" then
                for _, entry in ipairs(cache.windows) do
                    if type(entry) == "table" and self.eventsByKey[entry.eventKey]
                        and type(entry.startTime) == "number" and type(entry.endTime) == "number"
                        and entry.endTime > currentSeconds and entry.endTime > entry.startTime then
                        windows[#windows + 1] = entry
                    end
                end
                if #windows > 0 then
                    scannedDay, scannedHorizon, scanAt = day, cache.horizon, cache.refreshAt
                    dirty = now >= scanAt
                end
            end
        end
    end
    if C_Calendar and not InCombatLockdown() and (dirty or horizon > scannedHorizon or now >= scanAt) then
        if horizon > scannedHorizon then retries = 0 end
        if now >= requestAt then
            requestAt = now + 6 * 3600
            C_Calendar.OpenCalendar() -- Request data; this does not show CalendarFrame.
        end
        local entries, complete = ReadUpcoming(current, horizon)
        -- The calendar request can initially return an empty result before its
        -- data arrives; retry briefly even if all day reads appeared successful.
        if #entries == 0 then complete = false end
        if not complete then
            local seen = {}
            for _, entry in ipairs(entries) do seen[entry.eventKey .. ":" .. entry.startTime] = true end
            for _, entry in ipairs(windows) do
                local key = entry.eventKey .. ":" .. entry.startTime
                if entry.endTime > currentSeconds and not seen[key] then
                    entries[#entries + 1] = entry
                end
            end
            table.sort(entries, function(a, b)
                if a.startTime ~= b.startTime then return a.startTime < b.startTime end
                return a.eventKey < b.eventKey
            end)
        end
        windows = entries
        if complete then retries = 0 else retries = retries + 1 end
        dirty, scannedDay, scannedHorizon = false, day, horizon
        scanAt = now + (not complete and retries <= 3 and 30 or complete and 86400 or 6 * 3600)
        if cacheKey and #windows > 0 then
            EventNotifierDB.calendarCache = type(EventNotifierDB.calendarCache) == "table" and EventNotifierDB.calendarCache or {}
            EventNotifierDB.calendarCache[cacheKey] = { version = 1, horizon = horizon, refreshAt = scanAt, windows = windows }
        end
    end

    local minuteNow = now - now % 60
    local nextChange = minuteNow + 86400 - current.hour * 3600 - current.minute * 60
    if scanAt > now then nextChange = math.min(nextChange, scanAt) end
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
                    calendar = true,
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
            local saved = EventNotifierCharacterDB.calendarEarlyNotified[event.key]
            if not repeated[event.key]
                and (repeatDaily or not (entry.daysUntil == 0 and self:GetDailyReminderHistory(event.key)[event.key] == today))
                and (repeatDaily or not saved or saved.day ~= today or saved.occurrence ~= entry.occurrenceKey) then
                local when = entry.daysUntil == 0 and "today"
                    or ("in " .. entry.daysUntil .. (entry.daysUntil == 1 and " day" or " days"))
                self:Notify(entry.title .. " starts " .. when .. ".", {
                    title = entry.title, icon = entry.icon or event.icon, eventKey = event.key,
                    startTime = entry.startTime, endTime = entry.endTime, upcoming = true,
                    group = "daily", reminder = "daily", calendar = true,
                    redundant = repeatDaily and saved and saved.day == today and saved.occurrence == entry.occurrenceKey,
                })
                EventNotifierCharacterDB.calendarEarlyNotified[event.key] = { day = today, occurrence = entry.occurrenceKey }
                repeated[event.key] = true
                -- The start-day advance notice is that day's holiday reminder.
                if entry.daysUntil == 0 then self:GetDailyReminderHistory(event.key)[event.key] = today end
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
