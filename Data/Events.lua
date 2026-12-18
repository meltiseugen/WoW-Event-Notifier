local _, addon = ...

addon.events = {
    {
        key = "voidAssaults",
        icon = "Interface\\Icons\\Spell_Shadow_Twilight",
        name = "Void Assaults",
        timing = "Each Void Strike or Void Incursion",
        description = "Void Strikes and Void Incursions in Eversong Woods and Zul'Aman.",
        patterns = { "voidassault", "voidstrike", "voidincursion" },
    },
    {
        key = "stormarionAssault",
        icon = "Interface\\Icons\\Spell_Shadow_Shadowfury",
        earlyReminder = true,
        name = "Stormarion Assault",
        timing = "Every 30 minutes; once per assault",
        waypoint = { mapID = 2405, x = 0.264, y = 0.676 },
        description = "Defend Stormarion Citadel in Voidstorm.",
        poiIDs = { 8419, 8421, 8422 },
        patterns = { "stormarionassault" },
    },
    {
        key = "abundance",
        icon = "Interface\\Icons\\INV_Misc_Herb_01",
        name = "Abundance: Abundant Harvest",
        timing = "Empowered cave rotates every 8 hours",
        description = "The empowered Abundance cave as its location rotates.",
        poiIDs = { 8525, 8526, 8527, 8528 },
        patterns = { "abundantharvest" },
    },
    {
        key = "curseSurges",
        icon = "Interface\\Icons\\Spell_Shadow_CurseOfSargeras",
        earlyReminder = true,
        name = "Curse Surges",
        timing = "Every 30 minutes; rotating sites",
        description = "Rotating public events on the Coiled Isle.",
        poiIDs = { 8936, 8937, 8938, 8939, 8940 },
        patterns = { "cursesurge" },
    },
    {
        key = "runestoneDefenses", name = "Runestone Defenses",
        icon = "Interface\\Icons\\INV_Misc_Rune_01",
        timing = "When players charge and defend a runestone",
        description = "Live defenses in Eversong Woods. Charging markers alone do not trigger an alert.",
        maps = { [2395] = true },
        patterns = { "runestonedefense", "defendtherunestone", "defendingtherunestone" },
    },
    {
        key = "templePatrols", name = "Vaults: Temple Patrols",
        icon = "Interface\\Icons\\Ability_Hunter_Pathfinding",
        timing = "Tasks rotate every 10 minutes; one grouped alert",
        description = "Rotating solo objectives in the Vaults of Atal'Utek.",
        maps = { [2509] = true }, groupOccurrences = true,
        patterns = { "templepatrol" },
    },
    {
        key = "templeStrikes", name = "Vaults: Temple Strikes",
        icon = "Interface\\Icons\\Ability_Warrior_Charge",
        timing = "A new Strike follows the previous completion",
        description = "Completion-driven public objectives in the Vaults of Atal'Utek.",
        maps = { [2509] = true }, patterns = { "templestrike" },
    },
    {
        key = "templeIncursions", name = "Vaults: Temple Incursions",
        icon = "Interface\\Icons\\Ability_Warrior_BattleShout",
        timing = "Triggered by completing Temple Strikes",
        description = "Timed group objectives in the Vaults of Atal'Utek. No fixed start clock.",
        maps = { [2509] = true }, patterns = { "templeincursion" },
    },
    {
        key = "ancientFoes", name = "Vaults: Ancient Foes",
        icon = "Interface\\Icons\\INV_Misc_MonsterHead_02",
        timing = "After a successful Temple Incursion",
        description = "Bosses in the Vaults of Atal'Utek, detected from live event, quest, or vignette markers.",
        maps = { [2509] = true },
        patterns = { "ancientfoe", "congealedmalice", "khutulak", "susarikk" },
    },
    {
        key = "saltherilsSoiree", name = "Saltheril's Soiree",
        icon = "Interface\\Icons\\INV_Drink_05", reminder = "weekly", visitReminder = true,
        dailyUntilCompleted = true,
        timing = "Daily login reminder until this week's quest is completed",
        description = "Visit Saltheril's Haven for weekly quests. Unlocks and your chosen faction determine the quests offered.",
        waypoint = { mapID = 2395, x = 0.426, y = 0.472 },
        completionIDs = { 90573, 90574, 90575, 90576 },
        patterns = { "saltherilssoiree", "fortifytherunestones", "favorofthecourt" },
    },
    {
        key = "legendsOfTheHaranir", name = "Legends of the Haranir",
        icon = "Interface\\Icons\\INV_Misc_Book_09", reminder = "weekly", visitReminder = true,
        dailyUntilCompleted = true,
        timing = "Daily login reminder until this week's quest is completed",
        description = "Visit the Den's reliquary for available legends. First-time and repeatable quests depend on your progression.",
        waypoint = { mapID = 2413, x = 0.542, y = 0.530 },
        -- Weekly story rewards, not Lost Legends (relic selection) or the renown reward.
        completionIDs = { 92716, 92719, 92720, 92721, 92722, 92724, 92725 },
        -- First-time story flags are permanent; only a turn-in observed this reset counts.
        completionTurnInIDs = { 88993, 88994, 88995, 88996, 88997, 88998, 88999 },
        patterns = { "lostlegends", "legendaryprosperity", "legendsoftheharanir" },
    },
    {
        key = "ritualSites", name = "Ritual Sites",
        icon = "Interface\\Icons\\Spell_Shadow_RitualOfSacrifice", reminder = "weekly",
        timing = "Weekly site rotation; reminder on login",
        description = "Repeatable instances. Only the active site's marker triggers a reminder; click to find its outdoor entrance.",
        poiIDs = { 8614, 8615 }, patterns = { "ritualsite" },
    },
    {
        key = "abyssAnglers", name = "Abyss Anglers",
        icon = "Interface\\Icons\\INV_Fishingpole_02", reminder = "daily", visitReminder = true,
        timing = "Start a dive any time; login reminder once per day",
        description = "Visit Depthdiver Jeju off Zul'Aman to start a dive. This is a visit reminder, not a scheduled spawn.",
        waypoint = { mapID = 2437, x = 0.682, y = 0.200 },
        patterns = { "abyssanglers" },
    },
}

-- Retain their source records and saved selections, but do not expose or track
-- these activities in the active event catalogue.
local excludedEvents = {
    runestoneDefenses = true, templePatrols = true, templeStrikes = true,
    templeIncursions = true, ancientFoes = true, saltherilsSoiree = true,
    legendsOfTheHaranir = true, ritualSites = true, abyssAnglers = true,
}
for index = #addon.events, 1, -1 do
    if excludedEvents[addon.events[index].key] then table.remove(addon.events, index) end
end

addon.timewalkingEvent = {
    key = "timewalking",
    icon = "Interface\\Icons\\INV_Misc_PocketWatch_01",
    category = "general",
    calendar = true,
    name = "Timewalking",
    reminder = "daily",
    timing = "All-day event: login reminder, once per realm day",
    description = "Notify when a Timewalking dungeon event is active on the calendar. Rewards lists expansion vendors, collectibles, reputation bonuses and weekly benefits.",
    patterns = {},
}
for _, event in ipairs(addon.legacyEvents) do table.insert(addon.events, event) end
table.insert(addon.events, addon.timewalkingEvent)
for _, event in ipairs(addon.holidayEvents) do table.insert(addon.events, event) end

local eventCompletionQuests = { abundance = { 89507 }, stormarionAssault = { 90962 }, curseSurges = { 96995 } }
for _, event in ipairs(addon.events) do
    if eventCompletionQuests[event.key] then event.completionQuests = eventCompletionQuests[event.key] end
end

addon.mapIDs = { 2395, 2437, 2405, 2413, 2512, 2509 }
for _, mapID in ipairs({ 2022, 2023, 2024, 2025, 2085, 2133, 2200, 2248, 2215, 2346,
    1978, 619, 875, 876, 862, 863, 864, 895, 896, 942, 1527, 1530, 1543, 1355 }) do
    table.insert(addon.mapIDs, mapID)
end
addon.eventsByKey = {}

-- Search scope for moving events without a single authored destination.
-- These scopes only limit live discovery; they never predict a location.
local scanMaps = {
    voidAssaults = { 2395, 2437 }, stormarionAssault = { 2405 },
    abundance = { 2395, 2437, 2405, 2413 }, curseSurges = { 2512 },
    dragonflightRares = { 1978, 2022, 2023, 2024, 2025 },
    dreamsurge = { 1978, 2022, 2023, 2024, 2025 },
    elementalStorm = { 1978, 2022, 2023, 2024, 2025 },
    aylaagCamp = { 2023 }, grandHunts = { 1978, 2022, 2023, 2024, 2025 },
    emeraldFrenzy = { 2200 }, beledarsSpawn = { 2215 },
    factionAssaults = { 875, 876, 862, 863, 864, 895, 896, 942 },
    nzothMajor = { 1527, 1530 }, nzothMinor = { 1527, 1530 },
    covenantAssaults = { 1543 }, legionAssaults = { 619 },
}
for _, event in ipairs(addon.events) do
    if scanMaps[event.key] then
        event.scanMaps = {}
        for _, mapID in ipairs(scanMaps[event.key]) do event.scanMaps[mapID] = true end
    else
        event.scanMaps = event.maps
    end
end

function addon:GetSelectedScanMaps(tasksOnly)
    local maps = {}
    for _, event in ipairs(self.events) do
        if self.db.selected[event.key] and not event.calendar and not event.visitReminder
            and (not tasksOnly or not event.reminder and #event.patterns > 0) then
            for _, mapID in ipairs(self.mapIDs) do
                if not event.scanMaps or event.scanMaps[mapID] then maps[mapID] = true end
            end
        end
    end
    return maps
end

function addon:NormalizeEarlyMinutes(value)
    value = tonumber(value)
    if not value or value ~= value then return nil end
    return math.max(1, math.min(10, math.floor(value)))
end

function addon:NormalizeEarlyDays(value)
    value = tonumber(value)
    if not value or value ~= value then return nil end
    return math.max(1, math.min(365, math.floor(value)))
end

function addon:GetEarlyReminderValues(event)
    if not event.earlyReminder and not event.earlyReminderDays then return {} end
    local settings = self.db.earlyReminders[event.key] or {}
    local values, seen = {}, {}
    local function Add(setting)
        if type(setting) ~= "table" or not setting.enabled then return end
        local value
        if event.earlyReminderDays then value = self:NormalizeEarlyDays(setting.days)
        else value = self:NormalizeEarlyMinutes(setting.minutes) end
        if value and not seen[value] then values[#values + 1] = value; seen[value] = true end
    end
    for _, setting in ipairs(settings.reminders or {}) do Add(setting) end
    table.sort(values, function(a, b) return a > b end)
    return values
end

local byID = {}
for _, event in ipairs(addon.events) do
    addon.eventsByKey[event.key] = event
    for _, id in ipairs(event.poiIDs or {}) do
        byID[id] = event
    end
end

function addon:NormalizeEventText(text)
    if canaccessvalue and not canaccessvalue(text) then return "" end
    return type(text) == "string" and text:lower():gsub("[^%w]", "") or ""
end

function addon:MatchEvent(id, poi, mapID, selectedOnly)
    -- Ordinary Abundance entrances are always present; only notify for the harvest.
    if id >= 8415 and id <= 8418 then
        return nil
    end
    if byID[id] then
        if selectedOnly and not self.db.selected[byID[id].key] then return end
        return byID[id]
    end
    local name = self:NormalizeEventText(poi and poi.name)
    local atlas = self:NormalizeEventText(poi and poi.atlasName)
    if name == "" and atlas == "" then return end
    for _, event in ipairs(self.events) do
        if (not selectedOnly or self.db.selected[event.key]) and (not event.maps or event.maps[mapID]) then
            for _, pattern in ipairs(event.patterns) do
                if name:find(pattern, 1, true) or atlas:find(pattern, 1, true) then
                    return event
                end
            end
        end
    end
end

function addon:GetWindow(event, info, now)
    local startTime, endTime = info.startTime, info.endTime
    if not startTime or not endTime or endTime <= now or endTime <= startTime then
        return nil
    end

    if endTime <= startTime then
        return nil
    end
    return startTime, endTime
end
