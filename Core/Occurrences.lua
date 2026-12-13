local _, addon = ...
local TIME_TOLERANCE = 10

local function Source(id, entry)
    if entry.vignetteGUID then return "vignette", entry.vignetteGUID end
    if entry.questID then return "task", tostring(entry.questID) end
    if entry.areaPoiID then return "poi", tostring(entry.areaPoiID) end
    return "schedule", tostring(id)
end

local function SingleCycle(event)
    local policy = event.schedule
    -- Storm locations are separate occurrences even when their windows coincide.
    return policy and policy.mode ~= "live" and not policy.kind and event.key ~= "elementalStorm"
end

local function Scope(self, entry)
    local event = entry.event
    if SingleCycle(event) or event.groupOccurrences then return event.key end
    return event.key .. ":" .. tostring(entry.mapID or "") .. ":"
        .. self:NormalizeEventText(entry.poi and entry.poi.name or event.name)
end

local function Compatible(record, entry, kind, sourceID, now)
    local grouped = entry.event.groupOccurrences
    local actualStart = not entry.scheduled and entry.startTime or nil
    if not record.startTime and not record.cycleStart and actualStart
        and actualStart > record.lastSeen + TIME_TOLERANCE then return false end
    if grouped and record.occurrence and entry.occurrenceKey
        and record.occurrence ~= entry.occurrenceKey then
        if not record.endTime or not entry.endTime
            or math.abs(record.endTime - entry.endTime) > TIME_TOLERANCE then return false end
    end
    if SingleCycle(entry.event) and record.cycleStart and entry.scheduleStart
        and math.abs(record.cycleStart - entry.scheduleStart) > TIME_TOLERANCE then
        -- Actual starts can differ from the clock. A later source losing that
        -- actual time must still refer to the run within the same clock slot.
        local clockToActual = not record.startTime and actualStart and record.nextStart
            and actualStart >= record.cycleStart and actualStart < record.nextStart
        local actualToClock = record.startTime and not actualStart and entry.nextStart
            and record.startTime >= entry.scheduleStart and record.startTime < entry.nextStart
        if not clockToActual and not actualToClock then return false end
    end
    if record.startTime and actualStart
        and math.abs(record.startTime - actualStart) > TIME_TOLERANCE then return false end
    if not SingleCycle(entry.event) and not grouped then
        -- A new task or creature GUID is evidence of a distinct objective. Do
        -- not merge concurrent POIs merely because their names/timers match.
        if record.sources[kind] and record.sources[kind] ~= sourceID then return false end
        if record.endTime and entry.endTime
            and math.abs(record.endTime - entry.endTime) > TIME_TOLERANCE
            and not (record.sources[kind] == sourceID and now < record.endTime
                and (not actualStart or not record.startTime
                    and actualStart <= record.lastSeen)) then return false end
    end
    return true
end

function addon:CleanupOccurrences(now)
    self.db.occurrences = type(self.db.occurrences) == "table" and self.db.occurrences or {}
    for key, record in pairs(self.db.occurrences) do
        if type(record) ~= "table" or record.expires and record.expires <= now then
            self.db.occurrences[key] = nil
        end
    end
    -- This is observation bookkeeping, not a reason to clear notified history.
    for id, previous in pairs(self.db.live) do
        local expires = previous.expires or previous.endTime
        if expires and expires <= now then self.db.live[id] = nil end
    end
end

function addon:ResolveOccurrence(id, entry, now, legacyKey, scheduleKey)
    local records = self.db.occurrences
    local scope = Scope(self, entry)
    local kind, sourceID = Source(id, entry)
    local record, matches, exact = nil, 0, false
    for _, candidate in pairs(records) do
        if candidate.eventKey == entry.event.key
            and (candidate.scope == scope or candidate.sources[kind] == sourceID)
            and Compatible(candidate, entry, kind, sourceID, now) then
            -- Prefer a known source identity over an ambiguous name-only handoff.
            if candidate.sources[kind] == sourceID then
                if not exact or candidate.lastSeen > record.lastSeen then record = candidate end
                exact, matches = true, 1
            elseif not exact then
                record, matches = candidate, matches + 1
            end
        end
    end
    if matches ~= 1 then record = nil end
    local reason = record and (record.sources[kind] == sourceID and "same source" or "source handoff")
        or "new occurrence"
    if not record then
        self.db.occurrenceSerial = (tonumber(self.db.occurrenceSerial) or 0) + 1
        local key = "occurrence:" .. self.db.occurrenceSerial
        record = { key = key, scope = scope, eventKey = entry.event.key, sources = {}, lastSeen = now }
        records[key] = record
        -- Upgrade surviving history lazily. Old records lack enough metadata
        -- for a safe arbitrary cross-source migration; never reset them all.
        local history, previous = self.db.notified, self.db.live[id]
        record.notified = history[legacyKey] ~= nil
            or SingleCycle(entry.event) and scheduleKey and history[scheduleKey] ~= nil or false
        if previous and history[previous.key] and (not previous.endTime or previous.endTime > now) then
            local oldStart = tonumber(previous.key:match(":([^:]+)$"))
            if (not oldStart or not entry.startTime or math.abs(oldStart - entry.startTime) <= TIME_TOLERANCE)
                and (not previous.endTime or not entry.endTime
                    or math.abs(previous.endTime - entry.endTime) <= TIME_TOLERANCE) then
                record.notified = true
            end
        end
        if record.notified then reason = "preserved history" end
    end
    record.sources[kind] = sourceID
    record.lastSeen = now
    record.startTime = not entry.scheduled and entry.startTime or record.startTime
    record.endTime = entry.endTime or record.endTime
    record.cycleStart = entry.scheduleStart or record.cycleStart
    record.nextStart = entry.nextStart or record.nextStart
    record.occurrence = entry.occurrenceKey or record.occurrence
    -- A scheduled-start card's short display window is not its history lifetime.
    -- Untimed instances retain history until new identity/timing evidence
    -- arrives. Marker disappearance never supplies an expiry, at any duration.
    record.expires = SingleCycle(entry.event) and record.nextStart or record.endTime
    if record.notified then self.db.notified[record.key] = record.expires end
    self.db.live[id] = { key = record.key, lastSeen = now, endTime = record.endTime, expires = record.expires }
    entry.notificationKey = "active:" .. record.key
    return record, reason
end

function addon:MarkOccurrenceNotified(record)
    record.notified = true
    self.db.notified[record.key] = record.expires
end

function addon:TraceOccurrence(record, entry, id, action, reason)
    if not self.traceOccurrences then return end
    local trace = self.db.occurrenceTrace
    if type(trace) ~= "table" then trace = {}; self.db.occurrenceTrace = trace end
    local kind, sourceID = Source(id, entry)
    if #trace >= 100 then table.remove(trace, 1) end
    trace[#trace + 1] = { time = GetServerTime(), event = entry.event.key, key = record.key,
        source = kind, sourceID = sourceID, mapID = entry.mapID, startTime = entry.startTime,
        endTime = entry.endTime, expires = record.expires, action = action, reason = reason,
        trigger = self.refreshReason }
end

function addon:OccurrenceTraceCommand(command)
    if command == "on" then
        self.traceOccurrences = true
        self.db.occurrenceTrace = {}
        print("Event Notifier: occurrence trace enabled (last 100 decisions).")
    elseif command == "off" then
        self.traceOccurrences = false
        print("Event Notifier: occurrence trace stopped; captured decisions are preserved.")
    elseif command == "show" then
        local trace = self.db.occurrenceTrace or {}
        for index = math.max(1, #trace - 19), #trace do
            local row = trace[index]
            print(string.format("EN %s %s %s %s:%s %s (%s; %s)", row.time, row.event, row.key,
                row.source, row.sourceID, row.action, row.reason, row.trigger or "refresh"))
        end
        if #trace == 0 then print("Event Notifier: no captured occurrence decisions.") end
    else
        print("Event Notifier: /en trace on, /en trace off, /en trace show")
    end
end
