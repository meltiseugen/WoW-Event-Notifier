local _, addon = ...

-- Locations and identifiers retained from the existing catalogue. All timing
-- rules are reviewed separately in Data/Timing.lua; no imported epoch offsets.
local rows = {
    { "communityFeast", "Community Feast", "Dragonflight", 2024, 0.134, 0.484, "communityfeast", nil },
    { "researchersUnderFire", "Researchers Under Fire", "Dragonflight", 2133, 0.476, 0.567, "researchersunderfire", nil },
    { "dragonbaneKeep", "Siege on Dragonbane Keep", "Dragonflight", 2022, 0.3048, 0.782, "siegeondragonbanekeep", { 7267 } },
    { "timeRift", "Time Rift", "Dragonflight", 2025, 0.51, 0.57, "timerift", nil },
    { "dragonflightRares", "Dragon Isles Rares", "Dragonflight", nil, nil, nil, "rarespawn", nil },
    { "dreamsurge", "Dreamsurge", "Dragonflight", nil, nil, nil, "dreamsurge", { 7552, 7554, 7555, 7556, 7602, 7603, 7604, 7605 } },
    { "stormsFury", "Storm's Fury", "Dragonflight", 2025, 0.5984, 0.8229, "stormsfury", nil },
    { "trialElements", "Trial of the Elements", "Dragonflight", 2085, 0.2791, 0.2586, "trialoftheelements", nil },
    { "elementalStorm", "Elemental Storm", "Dragonflight", nil, nil, nil, "elementalstorm", { 7221, 7222, 7223, 7224, 7225, 7226, 7227, 7228, 7229, 7230, 7231, 7232, 7233, 7234, 7235, 7236, 7237, 7238, 7239, 7240, 7241, 7242, 7243, 7244, 7245, 7246, 7247, 7248, 7249, 7250, 7251, 7252, 7253, 7254, 7255, 7256, 7257, 7258, 7259, 7260, 7298, 7299, 7300, 7301 } },
    { "superbloom", "Superbloom", "Dragonflight", 2200, 0.5139, 0.5971, "superbloom", nil },
    { "bigDig", "The Big Dig", "Dragonflight", 2024, 0.2696, 0.4646, "thebigdig", nil },
    { "aylaagCamp", "Aylaag Camp", "Dragonflight", nil, nil, nil, "aylaagcamp", nil },
    { "grandHunts", "Grand Hunts", "Dragonflight", nil, nil, nil, "grandhunt", nil },
    { "emeraldFrenzy", "Emerald Frenzy", "Dragonflight", nil, nil, nil, "emeraldfrenzy", nil },
    { "theaterTroupe", "Theater Troupe", "The War Within", 2248, 0.5644, 0.5138, "theatertroupe", nil },
    { "beledarsSpawn", "Beledar's Spawn", "The War Within", nil, nil, nil, "beledarsspawn", nil },
    { "surgePricing", "Surge Pricing", "The War Within", 2346, 0.3709, 0.4555, "surgepricing", nil },
    { "nightfall", "Nightfall", "The War Within", 2215, 0.2826, 0.5619, "nightfall", nil },
    { "backToDepths", "Back to the Depths", "Battle for Azeroth", 1355, 0.5789, 0.2774, "backtothedepths", nil },
    { "factionAssaults", "Faction Assaults", "Battle for Azeroth", nil, nil, nil, "factionassault", { 5896, 5964, 5966, 5969, 5970, 5973 } },
    { "nzothMajor", "N'Zoth Assaults - Major", "Battle for Azeroth", nil, nil, nil, nil, nil },
    { "nzothMinor", "N'Zoth Assaults - Minor", "Battle for Azeroth", nil, nil, nil, nil, nil },
    { "tormentors", "Tormentors of Torghast", "Shadowlands", 1543, 0.5, 0.5, "tormentorsoftorghast", nil },
    { "covenantAssaults", "Covenant Assaults", "Shadowlands", nil, nil, nil, nil, { 6989, 6990, 6991, 6992 } },
    { "legionAssaults", "Legion Assaults", "Legion", nil, nil, nil, "legionassault", { 5175, 5177, 5178, 5210 } },
}

addon.legacyEvents = {}
for _, row in ipairs(rows) do
    local event = {
        key = row[1], name = row[2], expansion = row[3], icon = "Interface\\Icons\\INV_Misc_PocketWatch_01",
        patterns = { row[7] }, poiIDs = row[8],
        description = row[3] .. " activity. Scheduled starts and live completion timers are tracked separately.",
        legacy = true,
    }
    if row[4] then event.waypoint = { mapID = row[4], x = row[5], y = row[6] } end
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
    legionAssaults = "Legion world quest access may be required; published cycles conflict, so the active timer comes from the game.",
    factionAssaults = "World quest access may be required; the active assault is read from the game.",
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
