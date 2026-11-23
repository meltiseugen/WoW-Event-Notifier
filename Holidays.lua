local _, addon = ...

-- Retail calendar holiday IDs and published activity locations. Exact dates
-- always come from C_Calendar; see docs/holidays.md for sources and caveats.
addon.holidayEvents = {
    {
        key = "lunarFestival", name = "Lunar Festival", calendarIDs = { 327 },
        recurrence = "Annual; January or February",
        location = "Moonglade and Elder locations across Azeroth",
        description = "Honor Elders for Coins of Ancestry, launch fireworks, and join the Moonglade celebrations.",
        icon = 236704,
    },
    {
        key = "loveIsInTheAir", name = "Love is in the Air", calendarIDs = { 423 },
        recurrence = "Annual; February", location = "Gala of Gifts outside Stormwind and Orgrimmar",
        description = "Complete holiday quests for Love Tokens. Capital-city portals lead to the festivities; the Crown Chemical Co. encounter is available through the dungeon finder.",
        icon = 236709,
    },
    {
        key = "noblegarden", name = "Noblegarden", calendarIDs = { 181 },
        recurrence = "Annual; spring, dates vary", location = "Starting towns, Valdrakken, Dornogal, and Midnight Silvermoon",
        description = "Collect Brightly Colored Eggs and Noblegarden Chocolates. Daetan Swiftplume's activities begin around Goldshire or Razor Hill.",
        icon = 237000,
    },
    {
        key = "childrensWeek", name = "Children's Week", calendarIDs = { 201 },
        recurrence = "Annual; late April or May", location = "Orphan matrons in capital cities and expansion hubs",
        description = "Take an orphan on a sightseeing quest chain. Routes include Stormwind, Orgrimmar, Shattrath, Dalaran, Boralus, Dazar'alor, and Khaz Algar; Midnight also has Silvermoon festivities.",
        icon = 134508,
    },
    {
        key = "midsummerFireFestival", name = "Midsummer Fire Festival", calendarIDs = { 341 },
        recurrence = "Annual; June to July", location = "Bonfires across Azeroth; capital-city festival camps",
        description = "Honor or desecrate bonfires, collect Burning Blossoms, and queue for Frost Lord Ahune through the dungeon finder.",
        icon = 135268,
    },
    {
        key = "fireworksSpectacular", name = "Fireworks Spectacular", calendarIDs = { 62 },
        recurrence = "Annual; July, shows after sunset", location = "Capital cities and Booty Bay",
        description = "The Midsummer closing celebration has evening fireworks. This reminds you of the calendar holiday, not each individual fireworks show.",
        icon = "Interface\\Icons\\INV_Misc_MissileSmall_Red",
    },
    {
        key = "harvestFestival", name = "Harvest Festival", calendarIDs = { 321 },
        recurrence = "Annual; September, dates vary", location = "Outside Ironforge and Orgrimmar",
        description = "Share the harvest feast and honor Uther in the Western Plaguelands or Grommash in Ashenvale. Start at your faction's festival camp.",
        icon = "Interface\\Icons\\INV_Misc_Food_33",
    },
    {
        key = "piratesDay", name = "Pirates' Day", calendarIDs = { 398 },
        calendarAliases = { "Pirate's Day" }, recurrence = "Annual; September",
        location = "Booty Bay, Cape of Stranglethorn",
        description = "Meet Dread Captain DeMeza on the tavern roof for pirate celebrations, costumes, and holiday vendors.",
        waypoint = { mapID = 210, x = 0.402, y = 0.724 }, icon = 133168,
    },
    {
        key = "brewfest", name = "Brewfest", calendarIDs = { 372 },
        recurrence = "Annual; September to October", location = "Festival grounds outside Ironforge and Orgrimmar",
        description = "Ram racing, brewery activities, and Brewfest Prize Tokens. Queue for Coren Direbrew through the dungeon finder; other cities also host beer gardens.",
        icon = 236701,
    },
    {
        key = "hallowsEnd", name = "Hallow's End", calendarIDs = { 324 },
        recurrence = "Annual; October to November", location = "Inns across Azeroth and faction festival camps",
        description = "Collect Tricky Treats from candy buckets and holiday quests, and queue for the Headless Horseman through the dungeon finder.",
        icon = 236552,
    },
    {
        key = "dayOfTheDead", name = "Day of the Dead", calendarIDs = { 409 },
        recurrence = "Annual; early November", location = "Capital-city graveyards",
        description = "Celebrate with Catrina and the spirits in city graveyards. Some quests depend on your character's race or the graveyard you visit.",
        icon = 237272,
    },
    {
        key = "pilgrimsBounty", name = "Pilgrim's Bounty", calendarIDs = { 404 },
        recurrence = "Annual; November, dates vary", location = "Bountiful Tables outside capitals and in expansion hubs",
        description = "Share food, complete cooking quests, and hunt wild turkeys. The holiday offers food buffs, recipes, achievements, and collectibles.",
        icon = 250626,
    },
    {
        key = "wowAnniversary", name = "WoW's Anniversary", calendarIDs = { 590, 1808 },
        recurrence = "Annual; around November", location = "Check the anniversary invitation and current event quests",
        description = "Anniversary rewards and activities change between years. Check your mail and the current anniversary quests for this year's hub and rewards.",
        icon = "Interface\\Icons\\INV_Misc_CelebrationCake_01",
    },
    {
        key = "winterVeil", name = "Feast of Winter Veil", calendarIDs = { 141 },
        recurrence = "Annual; December to January", location = "Ironforge and Orgrimmar; festive activities across Azeroth",
        description = "Visit Greatfather Winter and the Smokywood Pastures stalls for seasonal quests, gifts, and collectibles. Gift availability follows the holiday's own schedule.",
        icon = 236705,
    },
    {
        key = "newYearFireworks", name = "Fireworks Celebration", calendarIDs = { 658 },
        calendarAliases = { "New Year's Eve", "New Year" },
        recurrence = "Annual; New Year's Eve", location = "Capital cities and Booty Bay",
        description = "Celebrate the new year with fireworks. The calendar provides the celebration window; this does not schedule alerts for every fireworks launch.",
        icon = "Interface\\Icons\\INV_Misc_MissileSmall_Red",
    },
    {
        key = "darkmoonFaire", name = "Darkmoon Faire", calendarIDs = { 479, 374 },
        holidayGroup = "Recurring celebrations", recurrence = "Monthly; first Sunday, one week",
        location = "Darkmoon Island; portals in Elwynn Forest and Mulgore",
        description = "Games, profession quests, collectibles, and reputation/experience buffs. The waypoint leads to your faction's outdoor portal, not an inaccessible point inside the island.",
        factionWaypoints = {
            Alliance = { mapID = 37, x = 0.4177, y = 0.6950 },
            Horde = { mapID = 7, x = 0.3684, y = 0.3587 },
        }, icon = 134481,
    },
    {
        key = "trialOfStyle", name = "Trial of Style", calendarIDs = { 691 },
        recurrence = "Several calendar runs per year", location = "Queue at a transmogrifier",
        description = "Enter the fashion competition for Trial of Style Tokens and appearances. Transmogrification and barbershop services are free during the event.",
        icon = "Interface\\Icons\\INV_Shirt_01",
    },
    {
        key = "callOfTheScarab", name = "Call of the Scarab", calendarIDs = { 638 },
        holidayGroup = "Micro-holidays", recurrence = "Annual; January",
        location = "Scarab Gong and Ahn'Qiraj gates, Silithus",
        description = "Help your faction commemorate the opening of Ahn'Qiraj. Speak to Rhonormu near the gong if you need the event's Silithus phase.",
        icon = "Interface\\Icons\\INV_Misc_AhnQirajTrinket_01",
    },
    {
        key = "hatchingOfTheHippogryphs", name = "Hatching of the Hippogryphs", calendarIDs = { 634 },
        recurrence = "Annual; February", location = "Frayfeather Highlands, Feralas",
        description = "Stand near a hippogryph egg to help it hatch and gain a temporary shoulder companion. The waypoint marks one published nesting area.",
        waypoint = { mapID = 69, x = 0.5477, y = 0.6582 },
        icon = "Interface\\Icons\\INV_Egg_03",
    },
    {
        key = "ungoroMadness", name = "Un'Goro Madness", calendarIDs = { 644 },
        recurrence = "Annual; March", location = "Un'Goro Crater",
        description = "Team up to defeat powerful dinosaurs around the crater and gain temporary evolution buffs. There is no single fixed boss location.",
        icon = "Interface\\Icons\\Ability_Hunter_Pet_Devilsaur",
    },
    {
        key = "marchOfTheTadpoles", name = "March of the Tadpoles", calendarIDs = { 647 },
        recurrence = "Annual; April", location = "Winterfin Retreat, Borean Tundra",
        description = "Adopt a Winterfin tadpole and help feed and protect it during its outing.",
        waypoint = { mapID = 114, x = 0.44, y = 0.14 },
        icon = "Interface\\Icons\\INV_Misc_Fish_02",
    },
    {
        key = "volunteerGuardDay", name = "Volunteer Guard Day", calendarIDs = { 635 },
        recurrence = "Annual; April", location = "Guards in major cities",
        description = "Salute a participating city guard to take on guard duty and repel City Invaders. No starting quest or unique destination is required.",
        icon = "Interface\\Icons\\INV_Shield_04",
    },
    {
        key = "springBalloonFestival", name = "Spring Balloon Festival", calendarIDs = { 645 },
        recurrence = "Annual; May", location = "Balloon launch sites marked on the world map",
        description = "Join other players for narrated balloon tours in the Broken Isles, Uldum, Pandaria, Crystalsong Forest, or Draenor. Check the world map for the launch sites.",
        icon = "Interface\\Icons\\INV_Misc_Toy_10",
    },
    {
        key = "glowcapFestival", name = "Glowcap Festival", calendarIDs = { 648 },
        recurrence = "Annual; May", location = "Sporeggar, Zangarmarsh (Outland)",
        description = "Collect healing mushrooms and keep Fshoo alive to earn Sporeggar reputation. The waypoint leads to the village.",
        waypoint = { mapID = 102, x = 0.19, y = 0.51 },
        icon = "Interface\\Icons\\INV_Mushroom_11",
    },
    {
        key = "thousandBoatBash", name = "Thousand Boat Bash", calendarIDs = { 642 },
        recurrence = "Annual; June", location = "Fizzik and Pozzik's Speedbarge, Thousand Needles",
        description = "Join the floating party and gather parts to build a temporary small boat.",
        icon = "Interface\\Icons\\INV_Misc_Fish_02",
    },
    {
        key = "darkspearDash", name = "Darkspear Dash", calendarIDs = { 1793 },
        recurrence = "Annual; late June, dates vary", location = "Echo Isles to Silvermoon; start with a Holiday Enthusiast",
        description = "A celebratory run inspired by Running of the Trolls. The quest route starts in the Echo Isles; faction access and city guards can affect participation.",
        icon = "Interface\\Icons\\Ability_Racial_Berserking",
    },
    {
        key = "luminousLuminaries", name = "Luminous Luminaries", calendarIDs = { 1054 },
        recurrence = "Annual; July", location = "GG Engineering submarine, Abyssal Depths (Vashj'ir)",
        description = "Bring luminous sea creatures to the submarine for study. Vashj'ir travel and underwater access may need unlocking first.",
        waypoint = { mapID = 204, x = 0.4436, y = 0.3610 },
        icon = "Interface\\Icons\\INV_Misc_Fish_02",
    },
    {
        key = "auctionHouseDanceParty", name = "Auction House Dance Party", calendarIDs = { 692 },
        recurrence = "Annual; July", location = "Main auction houses in Stormwind and Orgrimmar",
        description = "Dance with the auctioneers during the holiday. The participating auction houses become party venues.",
        icon = "Interface\\Icons\\INV_Misc_Coin_01",
    },
    {
        key = "freeTshirtDay", name = "Free T-Shirt Day", calendarIDs = { 1053 },
        calendarAliases = { "Free T Shirt Day", "Free T-Shirt Day!" },
        recurrence = "Annual; August", location = "T-shirt entertainers in capital cities and other towns",
        description = "Find the traveling entertainers and collect free shirts. Several locations participate, so there is no universal destination.",
        icon = "Interface\\Icons\\INV_Shirt_01",
    },
    {
        key = "greatGnomereganRun", name = "The Great Gnomeregan Run", calendarIDs = { 696 },
        calendarAliases = { "Great Gnomeregan Run" }, recurrence = "Annual; October, dates vary",
        location = "New Tinkertown, Dun Morogh; race to Booty Bay",
        description = "Join the charity-inspired footrace. Speak to the Holiday Enthusiast or head to the starting line in New Tinkertown.",
        icon = "Interface\\Icons\\Ability_Rogue_Sprint",
    },
    {
        key = "moonkinFestival", name = "Moonkin Festival", calendarIDs = { 694 },
        recurrence = "Annual; November", location = "Makkaw, Moonglade",
        description = "Observe the young moonkin and help them learn. Start Moonkin Monitoring with Makkaw.",
        waypoint = { mapID = 80, x = 0.454, y = 0.62 },
        icon = "Interface\\Icons\\Spell_Nature_ForceOfNature",
    },
    {
        key = "wanderersFestival", name = "Wanderer's Festival", calendarIDs = { 1052 },
        recurrence = "Weekly beach gatherings; separate calendar listing",
        timing = "Calendar listing only",
        location = "Turtle Beach, Krasarang Wilds",
        description = "Celebrate Liu Lang with lanterns and music. Weekly Sunday gatherings also occur outside the calendar's annual listing; this alert only follows the calendar and does not predict those gatherings.",
        waypoint = { mapID = 418, x = 0.7225, y = 0.3172 },
        icon = "Interface\\Icons\\INV_Misc_Lantern_01",
    },
    {
        key = "kirinTorTavernCrawl", name = "Kirin Tor Tavern Crawl", calendarIDs = { 646 },
        recurrence = "Historical; retired in 2021", location = "Tipsi Wobblerune (Alliance) / Anebria Sunwine (Horde), Legion Dalaran",
        description = "A historical portal tour of Azeroth's taverns, retired in patch 9.1. Its former temporary effects are documented under Rewards; alerts require an actual calendar listing, not a predicted return.",
        icon = "Interface\\Icons\\INV_Drink_05",
    },
    {
        key = "peonDay", name = "Peon Day", calendarIDs = {},
        holidayGroup = "Minor holidays", recurrence = "Historical September 30 observance; vendor availability varies",
        timing = "Calendar listing required; no predicted alert",
        location = "Firework vendors in capital cities, Ratchet, and Booty Bay",
        description = "A small observance originally associated with EU realms. Firework-vendor appearances can differ from the old regional schedule. Reminders are available only when the in-game calendar lists it; vendor availability may differ.",
        icon = "Interface\\Icons\\INV_Misc_MissileSmall_Red",
    },
}

local minor = { fireworksSpectacular = true, harvestFestival = true, piratesDay = true,
    dayOfTheDead = true, wowAnniversary = true, newYearFireworks = true, peonDay = true }
local groupOrder = { ["Major holidays"] = 1, ["Minor holidays"] = 2,
    ["Recurring celebrations"] = 3, ["Micro-holidays"] = 4 }
local group = "Major holidays"
for index, event in ipairs(addon.holidayEvents) do
    group = event.holidayGroup or group
    event.holidayGroup = minor[event.key] and "Minor holidays" or group
    event.catalogOrder = index
    event.category, event.reminder, event.calendar = "holidays", "daily", true
    event.earlyReminderDays = true
    event.timing = event.timing or (group == "Micro-holidays" and "Annual micro-holiday"
        or group == "Recurring celebrations" and "Recurring celebration"
        or "Annual holiday")
    event.patterns = {} -- Calendar holidays must never match ordinary map markers.
end
table.sort(addon.holidayEvents, function(a, b)
    if a.holidayGroup ~= b.holidayGroup then return groupOrder[a.holidayGroup] < groupOrder[b.holidayGroup] end
    return a.catalogOrder < b.catalogOrder
end)
