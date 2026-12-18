local _, addon = ...
local loginWeek
local tasksDirty, taskObservations = true, {}

function addon:InvalidateActivitySources(event)
    if not event or event == "QUEST_LOG_UPDATE" or event == "QUEST_TURNED_IN"
        or event == "TASK_PROGRESS_UPDATE" or event == "AREA_POIS_UPDATED"
        or event == "PLAYER_ENTERING_WORLD" or event == "PLAYER_REGEN_ENABLED" then
        tasksDirty = true
    end
end

local function ReadTaskObservations(self, now)
    if not tasksDirty then return taskObservations end
    tasksDirty = false
    taskObservations = {}
    for mapID in pairs(self:GetSelectedScanMaps(true)) do
        for _, task in ipairs(C_TaskQuest.GetQuestsOnMap(mapID) or {}) do
            local id = task.questID
            if id and self:Accessible(id) and (not C_TaskQuest.IsActive or C_TaskQuest.IsActive(id)) then
                local name = C_TaskQuest.GetQuestInfoByQuestID(id)
                local event = self:MatchEvent(0, { name = name }, mapID, true)
                if event and not event.reminder then
                    local seconds = C_TaskQuest.GetQuestTimeLeftSeconds(id)
                    if self:Accessible(seconds) and (seconds == nil or type(seconds) == "number" and seconds > 0) then
                        taskObservations[#taskObservations + 1] = { id = id, name = name,
                            event = event, mapID = mapID, endTime = seconds and now + seconds }
                    end
                end
            end
        end
    end
    return taskObservations
end

local function Character()
    return UnitGUID and UnitGUID("player") or "player"
end

function addon:GetReminderWeek(now)
    if not C_DateAndTime or not C_DateAndTime.GetSecondsUntilWeeklyReset then return end
    local seconds = C_DateAndTime.GetSecondsUntilWeeklyReset()
    if self:Accessible(seconds) and type(seconds) == "number" and seconds > 0 then
        return tostring(math.floor((now + seconds + 30) / 60))
    end
end

function addon:GetWeeklyReminderState(event, now, today, loginDay)
    local week = self:GetReminderWeek(now)
    loginWeek = loginWeek or week
    local character = Character()
    if event.dailyUntilCompleted then
        local saved = (self.db.weeklyDailyNotified[character] or {})[event.key]
        return week, not week or week ~= loginWeek or not today or today ~= loginDay
            or (saved and saved.week == week and saved.day == today)
    end
    local saved = self.db.weeklyNotified[character] or {}
    return week, not week or week ~= loginWeek or saved[event.key] == week
end

function addon:MarkWeeklyReminder(event, week, today)
    local character = Character()
    if event.dailyUntilCompleted then
        self.db.weeklyDailyNotified[character] = self.db.weeklyDailyNotified[character] or {}
        self.db.weeklyDailyNotified[character][event.key] = { week = week, day = today }
        return
    end
    self.db.weeklyNotified[character] = self.db.weeklyNotified[character] or {}
    self.db.weeklyNotified[character][event.key] = week
end

function addon:IsVisitCompleted(event, now)
    local week = self:GetReminderWeek(now)
    local saved = self.db.weeklyCompleted[Character()] or {}
    if week and saved[event.key] == week then return true end
    if not C_QuestLog or not C_QuestLog.IsQuestFlaggedCompleted then return false end
    for _, id in ipairs(event.completionIDs or {}) do
        local completed = C_QuestLog.IsQuestFlaggedCompleted(id)
        if self:Accessible(completed) and completed then
            if week then
                self.db.weeklyCompleted[Character()] = saved
                saved[event.key] = week
            end
            return true
        end
    end
    return false
end

function addon:RecordVisitQuestTurnIn(questID)
    local week = self:GetReminderWeek(GetServerTime())
    if not week then return end
    for _, event in ipairs(self.events) do
        if event.dailyUntilCompleted then
            local completed = false
            for _, ids in ipairs({ event.completionIDs or {}, event.completionTurnInIDs or {} }) do
                for _, id in ipairs(ids) do
                    if id == questID then completed = true; break end
                end
            end
            if completed then
                local character = Character()
                self.db.weeklyCompleted[character] = self.db.weeklyCompleted[character] or {}
                self.db.weeklyCompleted[character][event.key] = week
                self:DismissEventNotifications(event.key)
            end
        end
    end
end

-- Visit reminders are explicitly opt-in and do not claim an NPC's quests are unlocked.
function addon:AddVisitReminders(active, now, includeCompleted)
    for _, event in ipairs(self.events) do
        if event.visitReminder and self.db.selected[event.key] then
            local completed = self:IsVisitCompleted(event, now)
            if completed then
                -- A scheduled/map marker must not bypass weekly completion.
                for id, entry in pairs(active) do
                    if entry.event == event then active[id] = nil end
                end
                if not includeCompleted then self:DismissEventNotifications(event.key) end
            end
            if self.db.selected[event.key] and (not completed or includeCompleted) then
                active["visit:" .. event.key] = {
                    event = event, mapID = event.waypoint.mapID, visitReminder = true,
                    completed = completed,
                    message = (event.reminder == "weekly" and "Weekly visit: " or "Visit: ") .. event.name,
                }
            end
        end
    end
end

-- Task quests expose live objectives that may have no scheduled area POI.
function addon:ReadActivityTasks(now, active)
    if InCombatLockdown() then
        -- A restricted read is not evidence that an objective disappeared.
        for id, entry in pairs(self.active or {}) do
            if self.db.selected[entry.event.key] and (entry.questID or entry.vignetteGUID)
                and (not entry.endTime or entry.endTime > now) then
                active[id] = entry
            end
        end
        return
    end
    if not C_TaskQuest or not C_TaskQuest.GetQuestsOnMap then return end
    local nextChange
    local patrolIDs = {}
    for _, task in ipairs(ReadTaskObservations(self, now)) do
        local id, name, event, mapID, endTime = task.id, task.name, task.event, task.mapID, task.endTime
        if self.db.selected[event.key] and (not endTime or endTime > now) then
            local key = "task:" .. id
            local entry = { event = event, poi = { name = name }, mapID = mapID,
                questID = id, endTime = endTime }
            if event.groupOccurrences then
                -- Same expiry identifies the rotation, without assuming an epoch anchor.
                entry.occurrenceKey = endTime and math.floor((endTime + 5) / 10)
                key = event.key
                patrolIDs[#patrolIDs + 1] = tostring(id)
            end
            local sameObjective
            for _, existing in pairs(active) do
                if existing.event == event and (event.groupOccurrences
                    or self:NormalizeEventText(existing.poi and existing.poi.name)
                        == self:NormalizeEventText(name)) then
                    sameObjective = true
                    break
                end
            end
            if not sameObjective and not active[key] then active[key] = entry end
            if endTime then nextChange = math.min(nextChange or endTime, endTime) end
        end
    end
    local patrol = active.templePatrols
    if patrol and not patrol.occurrenceKey then
        table.sort(patrolIDs)
        patrol.occurrenceKey = table.concat(patrolIDs, ",")
    end
    return nextChange
end

function addon:ReadActivityVignettes(active)
    if InCombatLockdown() or not C_VignetteInfo or not C_Map.GetBestMapForUnit then return end
    local mapID = C_Map.GetBestMapForUnit("player")
    if mapID ~= 2509 and mapID ~= 2395 and mapID ~= 2437 and mapID ~= 2215 and mapID ~= 2200 then return end
    if not self:GetSelectedScanMaps(true)[mapID] then return end
    for _, guid in ipairs(C_VignetteInfo.GetVignettes() or {}) do
        local info = C_VignetteInfo.GetVignetteInfo(guid)
        if info and self:Accessible(info.isDead) and not info.isDead then
            local vignetteID = type(guid) == "string" and tonumber(guid:match("^[^-]+%-[^-]+%-[^-]+%-[^-]+%-[^-]+%-(%d+)"))
            local legacyKey = vignetteID and self.legacyVignettes[vignetteID]
            local event = legacyKey and self.eventsByKey[legacyKey] or self:MatchEvent(0, info, mapID, true)
            if event and not event.reminder and self.db.selected[event.key] then
                local alreadyActive = false
                for _, entry in pairs(active) do
                    if entry.event == event then alreadyActive = true; break end
                end
                if not alreadyActive then
                    active["vignette:" .. guid] = { event = event, poi = info, mapID = mapID,
                        vignetteGUID = guid }
                end
            end
        end
    end
end
