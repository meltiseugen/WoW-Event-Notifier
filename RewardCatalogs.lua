local _, addon = ...

-- Researched 2026-11-23. Sources, shared pools and price caveats:
-- docs/midnight-rewards.md and docs/aqir-rewards.md.
-- A missing cost means a quest, achievement, drop or crafting source, not free.
local function Reward(id, name, group, cost, requirement, source, note)
    return { itemID = id, name = name, group = group, cost = cost,
        reputation = requirement, source = source, note = note,
        bundle = name:match("^Ensemble:") ~= nil or name:match("^Arsenal:") ~= nil,
        container = name:match("^Cache of") ~= nil }
end

-- Some guides link the decor record instead of its granting item. Resolve the
-- real item through Blizzard's housing catalog; never treat a decor ID as an item.
local function Decor(id, name, cost, requirement, source, note)
    local reward = Reward(nil, name, "Decor", cost, requirement, source, note)
    reward.decorID = id
    return reward
end

local catalogs = {}
addon.rewardCatalogs = catalogs

catalogs.aqirInvasions = {
    name = "Aqir Invasions", priceVersion = "12.1.5", currencyID = 3316,
    currencyName = "Voidlight Marl", currencyShort = "Marl",
    hint = "Aqir Research Enclave reputation. Decor counts include placed copies.",
    vendor = { name = "Estelia Archtender", location = "Silvermoon City, 39.4, 80.3",
        waypoint = { mapID = 2393, x = 0.394, y = 0.803 } },
    items = {
        Reward(276926, "Corrupted Swarmer", "Mounts", 2500, "Exalted"),
        Reward(274927, "Aqir Wingreaver", "Pets", 1000, "Friendly"),
        Reward(274923, "Aqir Scuttler", "Pets", 1000, "Honored"),
        Reward(276927, "Aqir Razorwing", "Pets", 2000, "Revered"),
        Reward(275039, "Curse of the Aqir", "Toys", 2500, "Exalted"),
        Reward(275873, "Dormant Brood Egg", "Decor", 250, "Friendly"),
        Reward(275869, "Nourished Brood Eggs", "Decor", 250, "Friendly"),
        Reward(275879, "Dormant Brood Egg Cluster", "Decor", 250, "Honored"),
        Reward(275867, "Nourished Brood Egg Cluster", "Decor", 250, "Honored"),
        Reward(275871, "Dormant Clutch of Brood Eggs", "Decor", 350, "Revered"),
        Reward(275865, "Nourished Clutch of Brood Eggs", "Decor", 350, "Revered"),
        Reward(280050, "Aqir Hunter's Trophy", "Decor", 1000, "Exalted"),
    },
}

catalogs.stormarionAssault = {
    name = "Stormarion Assault",
    hint = "Chance drops from Victorious Stormarion caches, including repeat completions.",
    destination = { name = "Stormarion Citadel", location = "Voidstorm, 26.4, 67.6",
        waypoint = { mapID = 2405, x = 0.264, y = 0.676 } },
    items = {
        Reward(257180, "Contained Stormarion Defender", "Mounts", nil, nil, "Stormarion cache drop"),
        Reward(265030, "Kai", "Pets", nil, nil, "Stormarion cache drop"),
        Decor(15747, "Cosmic Void Campfire", nil, nil, "Stormarion cache drop"),
        Reward(264343, "Cosmic Void Gravitational Orb", "Decor", nil, nil, "Stormarion cache drop"),
        Reward(262608, "Void Elf Stool", "Decor", nil, nil, "Stormarion cache drop"),
    },
}

catalogs.abundance = {
    name = "Abundance", currencyID = 3377, currencyName = "Unalloyed Abundance", currencyShort = "Abundance",
    hint = "Chel the Chip sells these at every Abundance entrance. Hover for requirements.",
    vendor = { name = "Chel the Chip", location = "Eversong Woods, 56.8, 65.8 (one of four locations)",
        waypoint = { mapID = 2395, x = 0.5678, y = 0.6579 } },
    items = {
        Reward(250782, "Amani Sunfeather", "Mounts", 6400),
        Reward(257197, "Blessed Amani Burrower", "Mounts", 6400),
        Reward(266370, "Dundun's Abundant Travel Method", "Toys", 3200, "Abundance: Azeroth Runs on Dundun"),
        Reward(251633, "Bursting Bounty Bundle", "Toys", 6400),
        Reward(262582, "Amani Gem Clamps", "Cosmetics", 800),
        Reward(262579, "Amani Hide Cutter", "Cosmetics", 800),
        Reward(262580, "Amani Log Splitter", "Cosmetics", 800),
        Reward(262581, "Amani Rock Hammer", "Cosmetics", 800),
        Reward(262578, "Amani Stonework Chisel", "Cosmetics", 800),
        Reward(266970, "Ensemble: Abundant Raiment", "Cosmetics", 3200),
        Reward(264249, "Woodblock Stool", "Decor", 1600),
        Reward(256923, "Amani Crafter's Tool Rack", "Decor", 3200),
        Reward(264655, "Amani Slate Bench", "Decor", 3200),
        Reward(264254, "Three-Tier Zul'Aman Shelf", "Decor", 3200),
    },
}

catalogs.saltherilsSoiree = {
    name = "Saltheril's Soiree", currencyID = 3379, currencyName = "Brimming Arcana", currencyShort = "Arcana",
    hint = "Also earned through runestone defenses. Each vendor has its own faction rank.",
    vendor = { name = "Soiree faction vendors", location = "Eversong Woods, 43.4, 47.5",
        waypoint = { mapID = 2395, x = 0.434, y = 0.475 } },
    items = {
        Reward(257144, "Umbral Dragonhawk", "Mounts", nil, "Life of the Party", "Achievement reward",
            "Reach maximum standing with all four Soiree factions."),
        Reward(264909, "Flicker", "Pets", 200, "Magisters: Luminary", "Apprentice Diell"),
        Reward(259027, "Ensemble: Blood Knight's Elegant Regalia", "Cosmetics", 100, "Blood Knights: Guest", "Armorer Goldcrest"),
        Reward(259081, "Ensemble: Blood Knight Dignitary's Trappings", "Cosmetics", 100, "Blood Knights: Trendsetter", "Armorer Goldcrest"),
        Reward(259088, "Ensemble: Blood Knight Socialite's Attire", "Cosmetics", 100, "Blood Knights: Luminary", "Armorer Goldcrest"),
        Reward(265997, "Blood Knight Champion's Tabard", "Cosmetics", 100, "Blood Knights: Host", "Armorer Goldcrest"),
        Reward(264907, "Blood Knight Recruit's Shield", "Cosmetics", 200, "Blood Knights: Luminary", "Armorer Goldcrest"),
        Reward(259076, "Ensemble: Farstrider's Elegant Regalia", "Cosmetics", 100, "Farstriders: Guest", "Ranger Allorn"),
        Reward(259079, "Ensemble: Farstrider Dignitary's Trappings", "Cosmetics", 100, "Farstriders: Trendsetter", "Ranger Allorn"),
        Reward(259090, "Ensemble: Farstrider Socialite's Attire", "Cosmetics", 100, "Farstriders: Luminary", "Ranger Allorn"),
        Reward(264997, "Farstriders Quiver", "Cosmetics", 200, "Farstriders: Luminary", "Ranger Allorn"),
        Reward(259074, "Ensemble: Magister's Elegant Regalia", "Cosmetics", 100, "Magisters: Guest", "Apprentice Diell"),
        Reward(259080, "Ensemble: Magister Dignitary's Trappings", "Cosmetics", 100, "Magisters: Trendsetter", "Apprentice Diell"),
        Reward(259089, "Ensemble: Magister Socialite's Attire", "Cosmetics", 100, "Magisters: Luminary", "Apprentice Diell"),
        Reward(259075, "Ensemble: Pilfered Elegant Regalia", "Cosmetics", 100, "Shades of the Row: Guest", "Neriv"),
        Reward(259083, "Ensemble: Pilfered Dignitary's Trappings", "Cosmetics", 100, "Shades of the Row: Trendsetter", "Neriv"),
        Reward(259087, "Ensemble: Pilfered Socialite's Attire", "Cosmetics", 100, "Shades of the Row: Luminary", "Neriv"),
        Reward(264996, "Gilded Sunlance", "Cosmetics", 200, "Shades of the Row: Luminary", "Neriv"),
        Decor(14970, "Rack of Silvermoon Arms", 150, "Blood Knights: Socialite", "Armorer Goldcrest"),
        Decor(14978, "Farstrider's Comfy Cushion", 150, "Farstriders: Socialite", "Ranger Allorn"),
        Decor(14979, "Gilded Lightwood Wardrobe", 150, "Farstriders: Host", "Ranger Allorn"),
        Decor(15013, "Sunlit Glass Mirror", 150, "Magisters: Socialite", "Apprentice Diell"),
        Decor(14995, "Gentle Floating Planter", 150, "Magisters: Host", "Apprentice Diell"),
        Decor(7782, "Crimson Lightwood Privacy Screen", 150, "Shades of the Row: Socialite", "Neriv"),
        Decor(2459, "Murder Row Wine Decanter", 150, "Shades of the Row: Host", "Neriv"),
        Decor(8872, "Eversong Feast Platter", nil, "The Party Must Go On", "Achievement reward"),
        Reward(262459, "Animated Sin'dorei Hammer", "Decor", nil, "Blood Knights: Host", "Crafting: Armorer Goldcrest's formula",
            "Formula costs 200 Brimming Arcana + 150 Artisan Enchanter's Moxie. Requires Enchanting and crafting materials."),
        Decor(14640, "Sin'dorei Phoenix Quill", nil, "Farstriders: Host", "Crafting: Ranger Allorn's technique",
            "Technique costs 200 Brimming Arcana + 150 Artisan Scribe's Moxie. Requires Inscription and crafting materials."),
        Decor(14588, "Animated Sin'dorei Pick", nil, "Magisters: Host", "Crafting: Apprentice Diell's formula",
            "Formula costs 200 Brimming Arcana + 150 Artisan Enchanter's Moxie. Requires Enchanting and crafting materials."),
        Decor(2460, "Self-Pouring Thalassian Sunwine", nil, "Shades of the Row: Host", "Crafting: Neriv's formula",
            "Formula costs 200 Brimming Arcana + 150 Artisan Enchanter's Moxie. Requires Enchanting and crafting materials."),
    },
}
catalogs.runestoneDefenses = catalogs.saltherilsSoiree

catalogs.legendsOfTheHaranir = {
    name = "Legends of the Haranir", currencyID = 3316, currencyName = "Voidlight Marl", currencyShort = "Marl",
    hint = "Relic stories grant decor. Maku sells extra copies after their unlocks.",
    -- Maku's 62.6,34.4 coordinates are on the Den interior map, not Harandar.
    vendor = { name = "Maku (inside the Den)", location = "Harandar, the Den; interior 62.6, 34.4",
        waypoint = { mapID = 2413, x = 0.531, y = 0.509 } },
    items = {
        Reward(263037, "Replica Wey'nan's Ward", "Decor", 150, "Wey'nan's Ward", "Quest reward; extra copies: Maku"),
        Reward(263315, "Bubbling Haranir Cauldron", "Decor", 250, "The Traveling Flowers (vendor unlock)", "Relic story reward; extra copies: Maku"),
        Reward(262614, "Harandar Runestone", "Decor", 150, "The Cauldron of Echoes", "Maku; Cauldron of Echoes storyline"),
        Reward(264262, "Haranir Whistling Arrow", "Decor", 150, "The Echoless Flame", "Quest reward; extra copies: Maku"),
        Reward(262906, "Harandar Anvil", "Decor", 250, "Russula's Outreach", "Quest reward; extra copies: Maku"),
        Reward(263196, "Harandar Glowvine Lantern", "Decor", 250, "Aln'hara's Bloom", "Quest reward; extra copies: Maku"),
        Reward(263041, "Replica Root of the World", "Decor", 150, "Root of the World", "Quest reward; extra copies: Maku"),
        Reward(253443, "Replica Sky's Hope", "Decor", 250, "Sky's Hope", "Quest reward; extra copies: Maku"),
        Reward(264259, "On'ohia's Call", "Decor", nil, "Legends Never Die", "Achievement unlock; buy from Maku",
            "Published vendor prices disagree; check Maku for the current price."),
    },
}

catalogs.abyssAnglers = {
    name = "Abyss Anglers", currencyID = 3373, currencyName = "Angler Pearls", currencyShort = "Pearls",
    hint = "Depthdiver Tu'nakit sells these beside Jeju. Hover for unlock requirements.",
    vendor = { name = "Depthdiver Tu'nakit", location = "Zul'Aman, 68.2, 20.2",
        waypoint = { mapID = 2437, x = 0.682, y = 0.202 } },
    items = {
        Reward(274266, "Ka'bubb", "Pets", 2500, "Abyss Anglers: All Blue Angler", nil,
            "Older pet-journal sources quote 2,400; current vendor tables quote 2,500 Pearls."),
        Reward(253582, "Fangfin Flailer", "Cosmetics", 2250),
        Reward(266969, "Ensemble: Depthdiver Vestments", "Cosmetics", 3000),
        Reward(223245, "Ensemble: Abyss Angler", "Cosmetics", nil, nil, "Depthdiver Tu'nakit",
            "Published prices differ (3,000 / 4,500 Pearls); check the vendor."),
        Decor(12141, "Windmark Tribal Charm", 750),
        Decor(12142, "Amani Dreamer's Charm", 750),
        Decor(12143, "Barebone Rope Charm", 750),
        Decor(12140, "Simple Bone-Tied Charm", 750),
        Decor(15486, "Depthdiver's Cooking Spit", 1000),
        Decor(15487, "Zul'Aman Forest Hammock", 1000),
    },
}

catalogs.curseSurges = {
    name = "Curse Surges",
    hint = "Shared rare mounts, a satchel pet, boss appearances and a key-fragment toy.",
    destination = { name = "Mlurkkr Massacre (Ss'akrithos)", location = "The Coiled Isle, 71.2, 31.3",
        waypoint = { mapID = 2512, x = 0.712, y = 0.313 } },
    items = {
        Reward(276803, "Ruby Writhe", "Mounts", nil, nil, "Chance drop: Coiled Isle rares / Surge bosses",
            "Shared zone drop, not exclusive to Curse Surges. No guaranteed drop rate."),
        Reward(276549, "Topaz Skyfang", "Mounts", nil, nil, "Chance drop: Coiled Isle rares / Surge bosses",
            "Shared zone drop, not exclusive to Curse Surges. No guaranteed drop rate."),
        Reward(276234, "Vibrant Venomfang", "Pets", nil, nil, "Wriggling Venom-Soaked Satchel",
            "Rare replacement for the repeatable Curse Surge reward satchel."),
        Reward(279052, "Ancient Amani Mask", "Toys", nil, "3 Diver's Key Fragments", "Sunken Diver's Chest",
            "Ss'akrithos can drop key fragments. Glittering Grouper Brinetails near the chest are another reported source. Combine 3, then open the chest at Coiled Isle 65.4, 5.6."),
        Reward(276172, "Headdress of Mutagenesis", "Cosmetics", nil, nil, "Looming Mutagenitor: armor appearance"),
        Reward(276166, "Twin-Headed Twinblade", "Cosmetics", nil, nil, "Looming Mutagenitor: weapon drop"),
        Reward(276173, "Clutchguard Sandals", "Cosmetics", nil, nil, "Vassti: armor appearance"),
        Reward(276175, "Broodmother's Embrace", "Cosmetics", nil, nil, "Vassti: cloak appearance"),
        Reward(276168, "Fang of Ss'akrithos", "Cosmetics", nil, nil, "Ss'akrithos: off-hand drop"),
        Reward(276178, "Venom Lancer's Gauntlets", "Cosmetics", nil, nil, "Venom Lancer Ori'kassi: armor appearance"),
        Reward(276167, "Ori'kassi's Lance", "Cosmetics", nil, nil, "Venom Lancer Ori'kassi: weapon drop"),
        Reward(276174, "Leviathan's Oozing Scalemail", "Cosmetics", nil, nil, "Malformed Leviathan: armor appearance"),
        Reward(276169, "Malformed Barrier", "Cosmetics", nil, nil, "Malformed Leviathan: shield drop"),
    },
}

local vaults = {
    name = "Vaults of Atal'Utek", currencyID = 3448, currencyName = "Corrosive Coin", currencyShort = "Coins",
    hint = "Shared rewards from Patrols, Strikes, Incursions and Ancient Foes. Vendor unlock required.",
    vendor = { name = "Skull of Er'inye", location = "Vaults of Atal'Utek, 51.1, 62.4",
        waypoint = { mapID = 2509, x = 0.5113, y = 0.6237 } },
    items = {
        Reward(275654, "Caustic Venomfang", "Mounts", 10000),
        Reward(276553, "Emerald Skyfang", "Mounts", nil, "Pro Poison Patroller", "Achievement: complete 250 Temple Patrols"),
        Reward(276801, "Venomous Coiler", "Mounts", nil, "Assault the Vault", "Vaults meta-achievement"),
        Reward(275631, "Corrosive Writhling", "Pets", 5000),
        Reward(275632, "Volatile Venomfang", "Pets", 5000),
        Reward(279358, "Arsenal: Venom-Cursed Arms", "Cosmetics", 25000),
        Reward(279224, "Ensemble: Venom-Cursed Dragonhawk's Raiment", "Cosmetics", 10000),
        Reward(279227, "Ensemble: Venom-Cursed Lynx's Garb", "Cosmetics", 10000),
        Reward(279228, "Ensemble: Venom-Cursed Eagle's Scales", "Cosmetics", 10000),
        Reward(279230, "Ensemble: Venom-Cursed Bear's Guard", "Cosmetics", 10000),
        Reward(271604, "Egg of Ula'tek", "Decor", 750),
        Reward(271358, "Clutch of Ula'tek", "Decor", 1000),
        Reward(275628, "Cauldron of Ula'tek", "Decor", 1000),
        Reward(281620, "Corrosive Cache", "Decor", 2500),
        Reward(269637, "Serpent-Caller Spike", "Decor", 1000),
        Reward(266169, "Soulcoiler Canopy", "Decor", 1000),
        Reward(279919, "Soulcoiler Jaw", "Decor", 2500),
        Reward(275578, "Soulcoiler Sconce", "Decor", 750),
        Reward(279917, "Soulcoiler Skull", "Decor", 2500),
        Reward(253473, "Unearthed Amani Sarcophagus Base", "Decor", 1000),
        Reward(253455, "Unearthed Amani Sarcophagus Lid", "Decor", 750),
        Reward(272362, "Venombound Ropes", "Decor", 1000),
        Reward(280764, "Venomous Defender's Barricade", "Decor", 1000),
        Reward(281577, "Venomous Globule", "Decor", 750),
        Reward(271850, "Venomous Tendril", "Decor", 750),
        Reward(281573, "Venomous Thread", "Decor", 750),
        Reward(267378, "Venom Scholar's Focus", "Decor", 750),
        Reward(279922, "Altar of Corrosion", "Decor", 2500, "Fully Corroded"),
    },
}
for _, key in ipairs({ "templePatrols", "templeStrikes", "templeIncursions", "ancientFoes" }) do catalogs[key] = vaults end

local sharedVoid = {
    Reward(264348, "Unbound Manawyrm", "Mounts", 6000, "Void Response Team + Ritual Site Disruptor", "Sergeant Vornin"),
    Reward(268578, "Void-Touched Hawkstrider", "Mounts", 4500, "Ritual Sites Renown 8", "Sergeant Vornin"),
    Reward(270331, "Void-Infused Mindbreaker Fry", "Pets", 1800, "Ritual Sites Renown 6", "Sergeant Vornin"),
    Reward(270330, "Rescued Dragonhawk Chick", "Pets", 1800, "Ritual Sites Renown 6", "Sergeant Vornin"),
    Reward(270989, "Cappy", "Pets", 1800, "Cosmic Exterminator", "Sergeant Vornin"),
    Decor(22143, "Void Elf Scribe's Desk", 250, "Ritual Sites Renown 3", "Rae'ana"),
    Decor(22181, "Void Elf Floating Desk", 150, "Ritual Sites Renown 3", "Rae'ana"),
    Decor(22182, "Runic Parchment", 150, "Ritual Sites Renown 3", "Rae'ana"),
    Decor(22183, "Voidflame Candle", 150, "Ritual Sites Renown 3", "Rae'ana"),
    Decor(22388, "Void Inkwell", 150, "Ritual Sites Renown 3", "Rae'ana"),
    Decor(21598, "Dark Obelisk", 500, "Ritual Sites Renown 7", "Rae'ana"),
}
-- These caches unlock a random missing appearance, rather than being one
-- appearance themselves. Do not report a cache as a collected transmog.
for index, slot in ipairs({ "Headgear", "Shoulderwear", "Cloaks", "Chestpieces", "Bracers", "Gloves", "Belts", "Legwear", "Boots", "Weapons" }) do
    local reward = Reward(264313 + index, "Cache of Void-Touched " .. slot, "Cosmetics", slot == "Weapons" and 200 or 150,
        nil, "Triam Dawnsetter", "Contains a random missing Void-Touched appearance. Multiple purchases may be needed.")
    reward.extraCostText = slot == "Weapons" and "10 Field Accolades" or "5 Field Accolades"
    sharedVoid[#sharedVoid + 1] = reward
end

local function VoidCatalog(name, hint)
    local catalog = { name = name, hint = hint, currencyID = 3316, currencyName = "Voidlight Marl", currencyShort = "Marl",
        vendor = { name = "Vornin / Triam / Rae'ana", location = "Silvermoon City, Bazaar balcony, 48.3, 49.6",
            waypoint = { mapID = 2393, x = 0.4833, y = 0.496 } }, items = {} }
    for _, reward in ipairs(sharedVoid) do catalog.items[#catalog.items + 1] = reward end
    return catalog
end
catalogs.voidAssaults = VoidCatalog("Void Assaults", "Shared vendors with Ritual Sites; assault cache pets and Lost Armaments below.")
catalogs.voidAssaults.items[#catalogs.voidAssaults.items + 1] = Reward(270990, "Curious Lynx Kitten", "Pets", nil, nil, "Chance from Void Assault reward pouches")
catalogs.voidAssaults.items[#catalogs.voidAssaults.items + 1] = Reward(270988, "Wriggling Capybara", "Pets", nil, nil, "Chance from Void Assault reward pouches")

catalogs.ritualSites = VoidCatalog("Ritual Sites", "Shared vendors with Void Assaults; hidden Ritual Site collectibles below.")
for _, reward in ipairs({
    Reward(257225, "Witherbark Warbear Mother", "Mounts", nil, "Broken Throne Tier 2+", "Hidden encounter",
        "Feed Practically Pork to the Lost Bear Cub to learn Chubs. Summon Chubs at the meat piles with 5 more Practically Pork to summon the mother."),
    Reward(269828, "Void-Corrupted Hex Eagle", "Mounts", nil, "Broken Throne Tier 2+", "Hidden ritual",
        "Carry the Misplaced Ritual Candle (51.5, 47.8) to the Ritual Circle (50.6, 47.3)."),
    Reward(270041, "Void-Touched Snapdragon", "Mounts", nil, nil, "Daggerspine Point: Washed Up Kelp"),
    Reward(270058, "Void-Corrupted Lynx", "Mounts", nil, nil, "Crafting: Rope Lynx Harness",
        "The Leatherworking pattern and Broken Lynx Leash come from Ritual Sites; crafting materials are also required."),
    Reward(269836, "Chubs", "Pets", nil, "Broken Throne Tier 2+", "Feed 1 Practically Pork to the Lost Bear Cub (55.8, 49.6)"),
    Reward(270062, "Void-Touched Chick", "Pets", nil, nil, "Daggerspine Point: drifting egg near the waterfall"),
    Reward(270061, "Void-Corrupted Snapdragon", "Pets", nil, nil, "Daggerspine Point: Soggy Nest",
        "Bring Soggy Lynx Toy from Washed Up Kelp / Disturbed Kelpslinger. This item is not a Toy Box collectible."),
    Reward(269829, "Void-Scarred Eaglet", "Pets", nil, "Learn Void-Corrupted Hex Eagle", "Broken Throne: Void-Tainted Nest",
        "Ride the Hex Eagle into the updraft (49.5, 78.3) to reach the nest."),
    Reward(270063, "Void-Touched Lynx Kitten", "Pets", nil, "Ritual Site Tier 3+", "Rustling Bush / Rustling Fern",
        "Follow and click the fleeing kitten until it can be collected."),
    Reward(269999, "Overloaded Manaling", "Pets", nil, "Ritual Sites Renown 8", "Daggerspine Point: Mana-Gorged Greatwyrm"),
}) do catalogs.ritualSites.items[#catalogs.ritualSites.items + 1] = reward end

-- Individual Lost Armaments, with the researched item identities from TODO-Planner.
local lostArmaments = {
    Reward(270997, "Blood Oath Tome", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271024, "Diseased Piranha Fetish", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(270998, "Fetish of the Vanquished Foe", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(270995, "Sin'dorei Crystal Focus", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271048, "Wriggling Tentacle Fetish", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(270992, "Amani Hex Crest", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(270994, "Deepsea Behemoth Scale", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(270996, "Hex-Horn Buckler", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(270991, "Sunfury Great Bulwark", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(270993, "Twilight Blade Barrier", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271013, "Adherent's Wriggling Backstabber", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271008, "Cultist's Sacrificial Kris", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271009, "Daggerspine Trident Tine", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271012, "Forest Tiki Twinblade", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271011, "Frostdeep Spider's Fang", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271010, "Glistening Sin'dorei Twinblade", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271007, "Twilight Ritualist's Stiletto", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271014, "Twilight Scout's Sticher", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271015, "Deep Fathom Claw", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271016, "Golden Phoenix's Beak", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(270999, "Forest Berserker's Hatchet", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271000, "Twilight Gut Ripper", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271018, "Deepcrawler Pincher", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271021, "Loa Battle Font", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271020, "Phoenix Wing Basher", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271022, "Ritual Overseer's Mace", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271019, "Sin'dorei Magister's Gavel", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271023, "Swingable Piranha", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271041, "Blade of the Deeplurk Honorguard", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271039, "Curved Blade of the Drained Loa", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271042, "Myrmidon's Cutlass", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271038, "Ornate Blade of the Royal Guard", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271040, "Twilight Captain's Short Sword", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271043, "Twilight Assassin's Glaive", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271028, "Amani War Spear", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271027, "Deeplurk Battle Trident", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271026, "Deeplurk Myrmidon's Trident", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(272144, "Onyx Bloodknight Bladestaff", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271034, "Ritual Overseer's Polestaff", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271037, "Battle Shaman's Ritual Staff", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271035, "Deeplurk Sorceress' Stave", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271029, "Fathom-Coral Lightstaff", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271036, "Forest Shaman's Voodoo Staff", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271030, "Living Stave of the Deepdweller", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271031, "Onyx Bloodknight Stave", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271033, "Skull-Bearer's Ritual Stave", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271032, "Tiki-Bearer's Ritual Staff", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271001, "Greataxe of the Forest Tribe", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271002, "Twilight Berserker's Cleaver", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271025, "Twilight Guardian's Maul", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271004, "Deepcrawler Recurve Bow", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271006, "Forest Stalker's Bow", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271003, "Sunfury Phoenix Bow", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271005, "Violet Thalassian Greatbow", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271017, "Twilight Slug Belcher", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271045, "Crystal Focus Spellslinger", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271044, "Deeplurk Shock Wand", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271046, "Voodoo Hex Stick", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271047, "Spell-Infused Wriggling Tentacles", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
    Reward(271049, "Ritual Weaver's Spellstick", "Cosmetics", nil, nil, "Lost Armaments: event reward drop"),
}
for _, reward in ipairs(lostArmaments) do
    catalogs.voidAssaults.items[#catalogs.voidAssaults.items + 1] = reward
    catalogs.ritualSites.items[#catalogs.ritualSites.items + 1] = reward
end

-- Species IDs are independent of granting item IDs (eg. dragonhawk egg).
local species = {
    [274927] = 5068, [274923] = 5066, [276927] = 5100, [265030] = 4983,
    [264909] = 4982, [274266] = 5065, [276234] = 5092,
    [275631] = 5071, [275632] = 5072, [270331] = 5037, [270330] = 5036,
    [270989] = 5039, [270990] = 5040, [270988] = 5038, [269836] = 5019,
    [270062] = 5022, [270061] = 5021, [269829] = 5017, [270063] = 5023, [269999] = 5020,
}
for _, catalog in pairs(catalogs) do
    for _, item in ipairs(catalog.items) do item.speciesID = species[item.itemID] end
end
