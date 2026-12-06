local _, addon = ...

-- Fixed-cycle estimates from the installed EventsTracker catalogue. A live
-- scheduler/POI observation takes precedence; cycles are not proof of activity.
local rows = {
    { "communityFeast", "Community Feast", "Dragonflight", 5400, 900, 52, 2024, 13.4, 48.4, "communityfeast" },
    { "researchersUnderFire", "Researchers Under Fire", "Dragonflight", 3600, 1500, 1800, 2133, 47.6, 56.7, "researchersunderfire" },
    { "dragonbaneKeep", "Siege on Dragonbane Keep", "Dragonflight", 7200, 3600, 100, 2022, 30.48, 78.20, "siegeondragonbanekeep", { 7267 } },
    { "timeRift", "Time Rift", "Dragonflight", 3600, 900, 20, 2025, 51, 57, "timerift" },
    { "dragonflightRares", "Dragon Isles Rares", "Dragonflight", 1800, 60, 50, nil, nil, nil, "rarespawn" },
    { "dreamsurge", "Dreamsurge", "Dragonflight", 1800, 1800, 19, nil, nil, nil, "dreamsurge", { 7552, 7554, 7555, 7556, 7602, 7603, 7604, 7605 } },
    { "stormsFury", "Storm's Fury", "Dragonflight", 18000, 7200, nil, 2025, 59.84, 82.29, "stormsfury", nil, { 1670342460, 1670698860, 1674763260, 1670698860, 1670677260 } },
    { "trialElements", "Trial of the Elements", "Dragonflight", 3600, 600, nil, 2085, 27.91, 25.86, "trialoftheelements", nil, { 1670342460, 1670698860, 1674763260, 1670698860, 1670677260 }, true },
    { "elementalStorm", "Elemental Storm", "Dragonflight", 10800, 7200, 30, nil, nil, nil, "elementalstorm", { 7221, 7222, 7223, 7224, 7225, 7226, 7227, 7228, 7229, 7230, 7231, 7232, 7233, 7234, 7235, 7236, 7237, 7238, 7239, 7240, 7241, 7242, 7243, 7244, 7245, 7246, 7247, 7248, 7249, 7250, 7251, 7252, 7253, 7254, 7255, 7256, 7257, 7258, 7259, 7260, 7298, 7299, 7300, 7301 } },
    { "superbloom", "Superbloom", "Dragonflight", 3600, 960, 12, 2200, 51.39, 59.71, "superbloom" },
    { "bigDig", "The Big Dig", "Dragonflight", 3600, 552, 1836, 2024, 26.96, 46.46, "thebigdig" },
    { "aylaagCamp", "Aylaag Camp", "Dragonflight", 270000, 900, nil, nil, nil, nil, "aylaagcamp", nil, { 1675566000, 1677571200, 1675612800, 1677571200, 1677571200 } },
    { "grandHunts", "Grand Hunts", "Dragonflight", 7200, 7140, 10, nil, nil, nil, "grandhunt" },
    { "emeraldFrenzy", "Emerald Frenzy", "Dragonflight", 3600, 548, 1905, nil, nil, nil, "emeraldfrenzy" },
    { "theaterTroupe", "Theater Troupe", "The War Within", 3600, 540, 60, 2248, 56.44, 51.38, "theatertroupe" },
    { "beledarsSpawn", "Beledar's Spawn", "The War Within", 10800, 1800, 3630, nil, nil, nil, "beledarsspawn" },
    { "surgePricing", "Surge Pricing", "The War Within", 3600, 600, 1860, 2346, 37.09, 45.55, "surgepricing" },
    { "nightfall", "Nightfall", "The War Within", 3600, 705, 30, 2215, 28.26, 56.19, "nightfall" },
    { "backToDepths", "Back to the Depths", "Battle for Azeroth", 10800, 120, 0, 1355, 57.89, 27.74, "backtothedepths" },
    { "factionAssaults", "Faction Assaults", "Battle for Azeroth", 68400, 25200, nil, nil, nil, nil, "factionassault", { 5896, 5964, 5966, 5969, 5970, 5973 }, { 1775635250, 1775635250, 1775635250, 1775635250, 1775635250 }, nil, true },
    { "nzothMajor", "N'Zoth Assaults - Major", "Battle for Azeroth", 604800, 604740, 0, nil, nil, nil, "nzothassault" },
    { "nzothMinor", "N'Zoth Assaults - Minor", "Battle for Azeroth", 302400, 302340, 0, nil, nil, nil, "nzothassault" },
    { "tormentors", "Tormentors of Torghast", "Shadowlands", 7200, 3600, 0, 1543, 50, 50, "tormentorsoftorghast" },
    { "covenantAssaults", "Covenant Assaults", "Shadowlands", 302400, 302340, 0, nil, nil, nil, "covenantassault", { 6989, 6990, 6991, 6992 } },
    { "legionAssaults", "Legion Assaults", "Legion", 52200, 21600, nil, nil, nil, nil, "legionassault", { 5175, 5177, 5178, 5210 }, { 1780965032, 1780965032, 1780965032, 1780965032, 1780965032 }, nil, true },
}

addon.legacyEvents = {}
for _, row in ipairs(rows) do
    local event = {
        key = row[1], name = row[2], expansion = row[3], icon = "Interface\\Icons\\INV_Misc_PocketWatch_01",
        interval = row[4], duration = row[5], offset = row[6], regionOffsets = row[12],
        skipTrialSlots = row[13], euOnlyEstimate = row[14], patterns = { row[10] }, poiIDs = row[11],
        timing = "Estimated cycle: " .. (row[4] / 60) .. " min",
        description = row[3] .. " activity. Fixed-cycle countdowns are estimates; live event data takes priority.",
        legacy = true,
    }
    if row[7] then event.waypoint = { mapID = row[7], x = row[8] / 100, y = row[9] / 100 } end
    addon.legacyEvents[#addon.legacyEvents + 1] = event
end

local questActivities = {
    nzothMajor = { 57157, 56064 }, nzothMinor = { 55350, 56308, 57728, 57008 },
    covenantAssaults = { 63543, 63822, 63823, 63824 },
}
-- These are reward/completion quest flags, not proof the event is unavailable.
local completionQuests = {
    communityFeast = { 70893 }, researchersUnderFire = { 75627, 75628, 75629, 75630 },
    dragonbaneKeep = { 70866 }, timeRift = { 77836 }, dreamsurge = { 77251 },
    stormsFury = { 74378 }, trialElements = { 71995 }, superbloom = { 78319 },
    bigDig = { 79226 }, grandHunts = { 70906, 71136, 71137 }, theaterTroupe = { 83240 },
    beledarsSpawn = { 81763 }, surgePricing = { 86775, 85869 }, nightfall = { 91173 },
}
local achievements = {
    elementalStorm = { 16468, 16484, 16476, 16489 }, aylaagCamp = { 16462 },
    backToDepths = { 13763 }, factionAssaults = { 13283 }, nzothMajor = { 14153, 14154 },
    nzothMinor = { 14153, 14154 }, tormentors = { 15054 }, covenantAssaults = { 15000 },
    legionAssaults = { 11544 },
}
for _, event in ipairs(addon.legacyEvents) do
    event.taskIDs = questActivities[event.key]
    event.completionQuests = completionQuests[event.key]
    event.achievements = achievements[event.key]
    event.earlyReminder = not event.taskIDs
    if event.taskIDs then event.patterns = {} end
    if event.waypoint then event.maps = { [event.waypoint.mapID] = true } end
end

local unlockNotes = {
    dragonbaneKeep = "The source lists Valdrakken Accord Renown 5 as the event unlock.",
    aylaagCamp = "Requires Maruuk Centaur Renown 4 and Call of the Plains.",
    stormsFury = "Enter the Primalist Future through the Temporal Conflux portal; introductory quests may be required.",
    nzothMajor = "The Visions of N'Zoth introduction is required to see the assault quests.",
    nzothMinor = "The Visions of N'Zoth introduction is required to see the assault quests.",
    covenantAssaults = "The Maw campaign and A Unified Effort may be required to see these quests.",
    legionAssaults = "Legion world quest access may be required; fixed timing is estimated for EU only.",
    factionAssaults = "World quest access may be required; fixed timing is estimated for EU only.",
    grandHunts = "The two-hour cycle changes the hunt zone; hunts within that zone advance when players finish them. Requires Maruuk Centaur Renown 5 and Call of the Hunt.",
    dreamsurge = "The zone remains active while a major Waking Dream portal appears every 30 minutes.",
}
for _, event in ipairs(addon.legacyEvents) do
    if unlockNotes[event.key] then event.description = event.description .. " " .. unlockNotes[event.key] end
end

local icons = {
    communityFeast = "INV_Misc_Food_15", researchersUnderFire = "INV_Misc_Book_09",
    dragonbaneKeep = "Ability_Warrior_BattleShout", timeRift = "INV_Misc_PocketWatch_01",
    dragonflightRares = "INV_Misc_MonsterHead_02", dreamsurge = "INV_Misc_Herb_01",
    stormsFury = "Spell_Nature_Lightning", trialElements = "Spell_Fire_FlameBolt",
    elementalStorm = "Spell_Nature_StormReach", superbloom = "INV_Misc_Herb_01",
    bigDig = "INV_Pick_02", aylaagCamp = "Ability_Mount_RidingHorse", grandHunts = "Ability_Hunter_Pathfinding",
    emeraldFrenzy = "INV_Misc_Herb_01", theaterTroupe = "INV_Misc_Mask_01",
    beledarsSpawn = "INV_Misc_MonsterHead_02", surgePricing = "INV_Misc_Coin_01",
    nightfall = "Spell_Shadow_Shadowfury", backToDepths = "INV_Misc_Fish_01",
    factionAssaults = "Ability_Warrior_Charge", nzothMajor = "Spell_Shadow_Twilight",
    nzothMinor = "Spell_Shadow_Twilight", tormentors = "Spell_Shadow_RitualOfSacrifice",
    covenantAssaults = "Ability_Warrior_BattleShout", legionAssaults = "Spell_Shadow_SummonFelHunter",
}
for _, event in ipairs(addon.legacyEvents) do event.icon = "Interface\\Icons\\" .. icons[event.key] end

addon.legacyVignettes = { [6359] = "beledarsSpawn", [5859] = "emeraldFrenzy" }
