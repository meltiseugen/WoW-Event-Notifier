local _, addon = ...
local VERSION = 1

local function Number(value)
    return (not canaccessvalue or canaccessvalue(value)) and type(value) == "number"
        and value == value and value > -math.huge and value < math.huge
end

local function Region()
    local region = GetCurrentRegion and GetCurrentRegion()
    if Number(region) and region >= 1 and region <= 5 then return region end
end

-- Only actual scheduled starts establish a regional anchor. Neither a generic
-- map marker's disappearance nor a player-completed run is a start observation.
function addon:ObserveEventStart(event, startTime, endTime, now)
    local policy, region = event.schedule, Region()
    if not policy or (policy.mode ~= "observed" and not policy.learn) or not region or not Number(startTime)
        or not Number(endTime) or endTime <= startTime or endTime <= now
        or endTime - startTime < (policy.minDuration or 1)
        or endTime - startTime > (policy.maxDuration or policy.interval) + 5 then return end
    self.db.timingAnchors = self.db.timingAnchors or {}
    local anchors = self.db.timingAnchors
    anchors[region] = type(anchors[region]) == "table" and anchors[region] or {}
    local reset = C_DateAndTime and C_DateAndTime.GetSecondsUntilWeeklyReset
        and C_DateAndTime.GetSecondsUntilWeeklyReset()
    -- Keep observations across reloads, but re-establish them after maintenance.
    anchors[region][event.key] = { startTime = startTime, interval = policy.interval,
        expires = now + (Number(reset) and reset > 0 and math.min(reset, 604800) or 86400), version = VERSION }
end

function addon:GetFixedEventTimes(event, now)
    local policy = event.schedule
    if not policy then return end
    local anchor, interval = nil, policy.interval
    local saved = self.db and self.db.timingAnchors
    saved = type(saved) == "table" and saved[Region()]
    saved = type(saved) == "table" and saved[event.key]
    local learned = (policy.mode == "observed" or policy.learn) and type(saved) == "table"
        and saved.version == VERSION and saved.interval == interval and Number(saved.startTime)
        and Number(saved.expires) and saved.expires > now
    if learned then
        local previous = saved.startTime + math.floor((now - saved.startTime) / interval) * interval
        return previous, previous + interval, interval, "Game-anchored schedule"
    end
    if policy.mode == "clock" then
        local current = C_DateAndTime and C_DateAndTime.GetCurrentCalendarTime()
        if not current or not Number(current.minute) then return end
        -- CalendarTime has minute precision; realm dates never pass through the
        -- user's OS timezone. Hour boundaries remain exact in fractional zones.
        local hour = now - now % 60 - current.minute * 60
        local previous, upcoming
        for _, minute in ipairs(policy.minutes) do
            local stamp = hour + minute * 60
            local before = stamp > now and stamp - 3600 or stamp
            local after = stamp > now and stamp or stamp + 3600
            previous = math.max(previous or before, before)
            upcoming = math.min(upcoming or after, after)
        end
        return previous, upcoming, upcoming - previous, "Fixed schedule"
    elseif policy.mode == "slots" then
        local anchor = policy.anchors[Region()]
        if not Number(anchor) then return end
        local base = anchor + math.floor((now - anchor) / interval) * interval
        local previous, upcoming
        for _, slot in ipairs(policy.slots) do
            local stamp = base + slot
            local before = stamp > now and stamp - interval or stamp
            local after = stamp > now and stamp or stamp + interval
            previous = math.max(previous or before, before)
            upcoming = math.min(upcoming or after, after)
        end
        if not previous or not upcoming then return end
        return previous, upcoming, upcoming - previous, "Tracker schedule (shard-dependent)"
    elseif policy.mode == "daily" then
        local seconds = C_DateAndTime and C_DateAndTime.GetSecondsUntilDailyReset
            and C_DateAndTime.GetSecondsUntilDailyReset()
        if not Number(seconds) or seconds < 0 or seconds > 86400 then return end
        anchor = now + seconds - 86400 + policy.offset
    elseif policy.mode == "reset" then
        local seconds = C_DateAndTime and C_DateAndTime.GetSecondsUntilWeeklyReset
            and C_DateAndTime.GetSecondsUntilWeeklyReset()
        if not Number(seconds) or seconds < 0 or seconds > 604800 then return end
        local region = Region()
        local offset = policy.offsets and policy.offsets[region] or policy.offset
        if policy.offsets and not Number(offset) then return end
        offset = offset or 0
        anchor = now + seconds - 604800 + offset
    elseif policy.mode == "utc" then
        local region = Region()
        anchor = policy.anchors and policy.anchors[region]
            or policy.regions and policy.regions[region] and policy.anchor
        if not Number(anchor) then return end
    elseif policy.mode == "observed" then
        return
    else
        return
    end
    local previous = anchor + math.floor((now - anchor) / interval) * interval
    return previous, previous + interval, interval, policy.source or "Fixed schedule"
end

function addon:GetTimingText(info, event)
    if info and info.timingSource then return info.timingSource end
    if info and info.calendar then return "In-game calendar" end
    if info and (info.areaPoiID or info.questID or info.vignetteGUID) then return "Live game data" end
    local policy = event and event.schedule
    if policy and policy.mode == "observed" then return "Waiting for a game schedule anchor" end
    if policy and policy.mode == "live" then return "Live event data required" end
end

function addon:GetScheduledDisplayWindow(event, startTime, now)
    local duration = event.schedule and event.schedule.displayDuration
    if not Number(startTime) or not Number(now) or not Number(duration) or duration <= 0
        or now < startTime or now >= startTime + duration then return end
    return startTime + duration
end

function addon:GetNextTimerLabel(event)
    local kind = event.schedule and event.schedule.kind
    return kind == "rotation" and "Next rotation in " or kind == "portal" and "Next portal in "
        or kind == "spawn" and "Next spawn in " or kind == "shadow" and "Next shadow in " or "Next start in "
end
