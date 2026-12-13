local _, addon = ...

-- Tracker anchors and regional limitations are summarized in README.md.
-- A recurrence is separate from a run's duration, a zone rotation, and a
-- character's reward lockout.
local policies = {
    communityFeast = { mode = "utc", anchors = { [1] = 0, [2] = 1800, [3] = 3600, [4] = 1800, [5] = 1800 }, interval = 5400, maxDuration = 900, displayDuration = 900, estimateEnd = true,
        label = "Cooking every 90 minutes; 15-minute cooking phase" },
    researchersUnderFire = { mode = "clock", minutes = { 30 }, interval = 3600, displayDuration = 1500, estimateEnd = true,
        label = "Every hour at :30; completion time varies" },
    dragonbaneKeep = { mode = "utc", anchors = { [1] = 3600, [2] = 3600, [3] = 0, [4] = 3600, [5] = 3600 }, interval = 7200, displayDuration = 3600,
        label = "Every 2 hours; regional start from the game" },
    timeRift = { mode = "clock", minutes = { 0 }, interval = 3600, displayDuration = 900, estimateEnd = true,
        label = "Every hour at :00" },
    dragonflightRares = { mode = "reset", offsets = { [1] = 50, [2] = 50, [3] = 14480, [4] = 50, [5] = 50 }, interval = 1800, kind = "spawn",
        label = "One scheduled spawn every 30 minutes; current rare requires live data" },
    dreamsurge = { mode = "clock", minutes = { 0, 30 }, interval = 1800, kind = "portal",
        label = "Major portal at :00 and :30; zone rotates weekly" },
    stormsFury = { mode = "utc", anchors = { [1] = 1670342460, [2] = 1670698860, [3] = 1674763260,
        [4] = 1670698860, [5] = 1670677260 }, interval = 18000, minDuration = 7140, maxDuration = 7200, learn = true,
        source = "Tracker schedule (verify in game)",
        label = "2-hour availability window every 5 hours" },
    trialElements = { mode = "slots", interval = 18000, kind = "spawn",
        anchors = { [1] = 1670342460, [2] = 1670698860, [3] = 1674763260,
            [4] = 1670698860, [5] = 1670677260 }, slots = { 7200, 10800, 14400 },
        label = "Tracker spawn windows; actual respawn can differ by shard" },
    elementalStorm = { mode = "reset", offset = 30, interval = 10800, minDuration = 7140, maxDuration = 7200, learn = true, displayDuration = 7200, estimateEnd = true,
        label = "2-hour storm window every 3 hours; locations from live data" },
    superbloom = { mode = "clock", minutes = { 0 }, interval = 3600, displayDuration = 1320, estimateEnd = true,
        label = "Every hour at :00; completion time varies" },
    bigDig = { mode = "clock", minutes = { 30 }, interval = 3600, displayDuration = 552, estimateEnd = true,
        label = "Every hour at :30; completion time from the game" },
    -- Regional anchors from EventsTracker 12.1.0.1; live observations take precedence.
    aylaagCamp = { mode = "utc", interval = 270000, kind = "rotation",
        anchors = { [1] = 1675566000, [2] = 1677571200, [3] = 1675612800,
            [4] = 1677571200, [5] = 1677571200 },
        label = "Camp movement every 75 hours; regional schedule" },
    grandHunts = { mode = "reset", offset = 10, interval = 7200, kind = "rotation",
        label = "Zone rotates every 2 hours; individual hunts advance on completion" },
    emeraldFrenzy = { mode = "clock", minutes = { 30, 50 },
        label = "Twice per hour, at :30 and :50" },
    theaterTroupe = { mode = "clock", minutes = { 0 }, interval = 3600, displayDuration = 540, estimateEnd = true,
        label = "Every hour at :00; live performance timer" },
    beledarsSpawn = { mode = "daily", offset = 3600, interval = 10800, kind = "shadow",
        label = "Beledar darkens 1 hour after daily reset, then every 3 hours" },
    surgePricing = { mode = "clock", minutes = { 30 }, interval = 3600, displayDuration = 600, estimateEnd = true,
        label = "Every hour at :30; 10-minute Surge Pricing window" },
    nightfall = { mode = "clock", minutes = { 0 }, interval = 3600, displayDuration = 705, estimateEnd = true,
        label = "Every hour at :00; final phase depends on progress" },
    backToDepths = { mode = "reset", interval = 10800, minDuration = 60, maxDuration = 600, learn = true,
        label = "Every 3 hours; reset-based fallback" },
    factionAssaults = { mode = "utc", anchors = { [3] = 1775635250 }, interval = 68400,
        minDuration = 25140, maxDuration = 25200, learn = true, source = "EU tracker schedule (verify in game)",
        label = "7-hour assault every 19 hours; EU tracker anchor" },
    nzothMajor = { mode = "reset", interval = 604800, kind = "rotation",
        label = "Weekly reset; active assault from live quests" },
    nzothMinor = { mode = "reset", interval = 302400, kind = "rotation",
        label = "Weekly reset and 3 days 12 hours later; active assault from live quests" },
    tormentors = { mode = "utc", anchor = 3600, regions = { [1] = true, [3] = true },
        interval = 7200, displayDuration = 3600, label = "Every 2 hours at odd UTC hours (NA/EU); live boss status" },
    covenantAssaults = { mode = "reset", interval = 302400, kind = "rotation",
        label = "Weekly reset and 3 days 12 hours later; active assault from live quests" },
    -- EventsTracker's anchor is explicitly EU-only; published cycles conflict.
    legionAssaults = { mode = "utc", anchors = { [3] = 1780965032 }, interval = 52200,
        minDuration = 21540, maxDuration = 21600, learn = true, source = "EU tracker schedule (verify in game)",
        label = "EU tracker: 14.5-hour cycle; live times may differ" },
    voidAssaults = { mode = "reset", interval = 604800, kind = "rotation",
        label = "Zone rotates weekly; Strikes and Incursions follow player progress" },
    stormarionAssault = { mode = "clock", minutes = { 0, 30 }, interval = 1800, maxDuration = 1800, displayDuration = 787, estimateEnd = true,
        label = "Every 30 minutes; actual start and phases from the game" },
    abundance = { mode = "reset", offset = 80, interval = 28800, minDuration = 28740, kind = "rotation", learn = true,
        label = "Empowered cave rotates every 8 hours; runs are player-started" },
    -- Thirty-minute cadence: September 2026 hotfix. EU :00/:30 phase is
    -- corroborated by the saved actual POI start 1797166800 (2026-12-13).
    curseSurges = { mode = "utc", anchors = { [3] = 0 }, interval = 1800, maxDuration = 1800,
        label = "Every 30 minutes; EU at :00 and :30; live site from the game" },
    runestoneDefenses = { mode = "live", label = "Starts when players charge a runestone" },
    templePatrols = { mode = "live", interval = 600, kind = "rotation",
        label = "10-minute objective windows; current expiry from live tasks" },
    templeStrikes = { mode = "live", label = "Next Strike follows completion; no fixed start clock" },
    templeIncursions = { mode = "live", label = "After two Temple Strikes; live Incursion timer" },
    ancientFoes = { mode = "live", label = "Boss appears after a successful Temple Incursion" },
    saltherilsSoiree = { mode = "visit", label = "Daily login reminder until this week's quest is completed" },
    legendsOfTheHaranir = { mode = "visit", label = "Daily login reminder until this week's quest is completed" },
    ritualSites = { mode = "reset", interval = 604800, kind = "rotation",
        label = "Weekly site rotation; login reminder for the live site" },
    abyssAnglers = { mode = "visit", label = "Player-started dives; daily login visit reminder" },
}

for _, event in ipairs(addon.events) do
    local policy = event.calendar and { mode = "calendar", label = event.timing } or policies[event.key]
    assert(policy, "Missing timing policy: " .. event.key)
    event.schedule = policy
    event.interval = policy.interval
    event.timing = policy.label
end
