local _, addon = ...
local catalogs = addon.rewardCatalogs

-- See docs/older-activity-rewards.md for evidence and coverage limits.
local function Item(id, name, group, source, note, cost, requirement)
    return { itemID = id, name = name, group = group, source = source, note = note,
        cost = cost, reputation = requirement, bundle = name:match("^Ensemble:") ~= nil }
end
local function Detail(name, description, source, note)
    return { group = "Event rewards", benefit = true, kind = "Activity", duration = "Varies",
        name = name, description = description, source = source, note = note }
end
local function Catalog(key, hint, description, source)
    local event = addon.eventsByKey[key]
    local destination
    if event.waypoint then
        destination = { name = event.name, location = "Event location", waypoint = event.waypoint }
    end
    catalogs[key] = { name = event.name, hint = hint, items = {}, destination = destination,
        benefitLabel = "reward details", benefits = { Detail("Activity rewards", description, source) } }
    return catalogs[key]
end
local function Add(key, item) table.insert(catalogs[key].items, item) end

Catalog("communityFeast", "Achievement reward; the weekly quest also gives a soup pot.",
    "The weekly Community Feast quest rewards a Supply-Laden Soup Pot and Iskaara Tuskarr reputation.",
    "Complete Pleeqi's five assigned tasks and turn in the weekly quest.")
Add("communityFeast", Item(200882, "Big Kinook's Spare Ladle", "Cosmetics", "Leftovers' Revenge achievement",
    "Reach Legendary soup quality and defeat Bisquius; the achievement grants the appearance."))

Catalog("researchersUnderFire", "Event bags have chance drops; reward tiers differ.",
    "Researcher bags can contain equipment, supplies and Loamm Niffen reputation.",
    "Complete Researchers Under Fire objectives in Zaralek Cavern; more completed objectives improve the bag tier.")
Add("researchersUnderFire", Item(205204, "Flaming Shalewing Subject 01", "Mounts", "Researchers Under Fire reward bags", "Teaches Cataloged Shalewing; a chance drop."))
Add("researchersUnderFire", Item(205026, "Devourer Lobstrok", "Pets", "Researchers Under Fire reward bags", "Chance drop; higher reward tiers can improve the opportunity."))

Catalog("dragonbaneKeep", "The siege strongbox is a repeatable reward source.",
    "Siege completion awards a strongbox with equipment, supplies and reputation items; first and repeat boxes differ.",
    "Join the Siege on Dragonbane Keep and help complete the event.")
Add("dragonbaneKeep", Item(200116, "Everlasting Horn of Lavaswimming", "Toys", "Siege on Dragonbane Keep strongbox", "Chance drop from siege rewards."))

local rift = Catalog("timeRift", "Timeline bosses can drop these; vendors offer alternate purchases. Faction restrictions apply.",
    "Time Rifts grant Paracausal Flakes and Soridormi reputation; the weekly quest awards a Contained Paracausality.",
    "Participate at Tyrhold Reservoir and defeat the boss in the active timeline.")
rift.currencyID, rift.currencyName, rift.currencyShort = 2594, "Paracausal Flakes", "Flakes"
rift.noTotal = true
rift.vendor = { name = "Time Rift vendors", location = "Thaldraszus, Tyrhold Reservoir, 51.0, 56.0",
    waypoint = { mapID = 2025, x = 0.510, y = 0.560 } }
for _, x in ipairs({
    {206680,"Scourgebound Vanquisher","Mounts","Baron Sliver / Azmourne",3000},
    {206679,"Perfected Juggernaut","Mounts","Gill the Drill / A.Z.E.R.O.T.H.",3000},
    {206676,"Felstorm Dragon","Mounts","Falara Nightsong / Azewrath",3000},
    {206678,"Sulfur Hound's Leash","Mounts","Provisioner Qorra / Azq'roth",3000},
    {206675,"Gold-Toed Albatross","Mounts","Sorotis / Ulderoth",3000},
    {206674,"Reins of the Ravenous Black Gryphon","Mounts","Warden Krizzik / Warlands",3000,"Alliance"},
    {206673,"Horn of the White War Wolf","Mounts","Warden Krizzik / Warlands",3000,"Horde"},
    {208138,"N'Ruby","Pets","Baron Sliver / Azmourne",2750},
    {208013,"Killbot 9000","Pets","Gill the Drill / A.Z.E.R.O.T.H.",2750},
    {208009,"Gill'dan","Pets","Sir Finley Mrrgglton / Azmerloth",2750},
    {208008,"Doomrubble","Pets","Falara Nightsong / Azewrath",2750},
    {208010,"Jeepers","Pets","Provisioner Qorra / Azq'roth",2750},
    {208011,"Obsidian Warwhelp","Pets","Warden Krizzik / Warlands",2750},
    {208012,"Briarhorn Hatchling","Pets","Sorotis / Ulderoth",2750},
}) do Add("timeRift", Item(x[1],x[2],x[3],x[4],"Also a possible Time Rift reward; check the corresponding timeline.",x[5],x[6])) end
Add("timeRift", Item(208186,"Boffins","Toys","Temporal Acquisitions Specialist achievement", "Collect the listed unusual items during Time Rifts."))

for _, x in ipairs({
    {206778,"Northern Ballista","Baron Sliver / Azmourne"},
    {206783,"Bonegale Greataxe","Baron Sliver / Azmourne"},
    {206784,"Blighted Greatbow","Baron Sliver / Azmourne"},
    {206786,"Scourge Victorious Tabard","Baron Sliver / Azmourne"},
    {206793,"Upraised Headstone","Baron Sliver / Azmourne"},
    {206797,"Frostspire","Baron Sliver / Azmourne"},
    {206802,"Plague-Touched Stave","Baron Sliver / Azmourne"},
    {206803,"Cursed Blade of the Scourge","Baron Sliver / Azmourne"},
    {206777,"Energy Projection Regulator","Gill the Drill / A.Z.E.R.O.T.H."},
    {206779,"Steel-Lined Locking System","Gill the Drill / A.Z.E.R.O.T.H."},
    {206780,"Overclocked Hand Cannon","Gill the Drill / A.Z.E.R.O.T.H."},
    {206785,"Defect Retirement Tool","Gill the Drill / A.Z.E.R.O.T.H."},
    {206796,"Energetic Power Knife","Gill the Drill / A.Z.E.R.O.T.H."},
    {206804,"Clockwork Mallet","Gill the Drill / A.Z.E.R.O.T.H."},
    {206807,"Order-Powered Mechblade","Gill the Drill / A.Z.E.R.O.T.H."},
    {206764,"Fel-Infused Polearm","Falara Nightsong / Azewrath"},
    {206766,"Jagged Treason","Falara Nightsong / Azewrath"},
    {206781,"Demonic Bone-Crusher","Falara Nightsong / Azewrath"},
    {206789,"Heart-Slicer","Falara Nightsong / Azewrath"},
    {206790,"Fel-Ridden Divider","Falara Nightsong / Azewrath"},
    {206791,"Branded Greatmaul","Falara Nightsong / Azewrath"},
    {206801,"Inferna Rod","Falara Nightsong / Azewrath"},
    {206765,"Its Focused Gaze","Provisioner Qorra / Azq'roth"},
    {206768,"Serrated Parasite","Provisioner Qorra / Azq'roth"},
    {206769,"Unknown Horror's Arm","Provisioner Qorra / Azq'roth"},
    {206770,"Consuming Claws","Provisioner Qorra / Azq'roth"},
    {206776,"Heretical Gavel","Provisioner Qorra / Azq'roth"},
    {206792,"Subjugator's Shield","Provisioner Qorra / Azq'roth"},
    {206799,"Pauldrons of the Fire Lord","Provisioner Qorra / Azq'roth"},
    {206767,"Valhalas Peacekeeper","Sorotis / Ulderoth"},
    {206782,"Titanic Hourglass","Sorotis / Ulderoth"},
    {206788,"Utopian Tabard","Sorotis / Ulderoth"},
    {206794,"Hand of Order","Sorotis / Ulderoth"},
    {206795,"Titan Watcher's Shortblade","Sorotis / Ulderoth"},
    {206798,"Valhalas Heartstriker","Sorotis / Ulderoth"},
    {207046,"Ensemble: Valhalas Ceremonial Armor","Sorotis / Ulderoth"},
    {207047,"Ensemble: Hauberk of Discipline","Sorotis / Ulderoth"},
    {207048,"Ensemble: Lifegiver's Garms","Sorotis / Ulderoth"},
    {207049,"Ensemble: Decorous Garments","Sorotis / Ulderoth"},
}) do
    Add("timeRift", Item(x[1],x[2],"Cosmetics",x[3], "Timeline vendor appearance; check the vendor for requirements and price."))
end

Catalog("dragonflightRares", "Different rares have different drops; a scheduled spawn does not establish that the rare is still alive.",
    "Individual Dragon Isles rares can drop equipment, crafting recipes and other rewards; loot depends on the named rare.",
    "Find and defeat the rare shown in the rotation. Its spawn and loot are not guaranteed by the timer.")

local dream = Catalog("dreamsurge", "Celestine sells rewards; the magmammoth is assembled from drops.",
    "Dreamsurge activities award Coalescence and equipment tokens; the weekly quest grants a gear token.",
    "Complete Waking Dream portals and objectives in the current Dreamsurge zone.")
dream.currencyItemID, dream.currencyName, dream.currencyShort = 207026, "Dreamsurge Coalescence", "Coalescence"
dream.vendor = { name = "Celestine of the Harvest", location = "Waking Shores, 58.4, 67.8; also at the active Dreamsurge",
    waypoint = { mapID = 2022, x = 0.584, y = 0.678 } }
Add("dreamsurge", Item(198824,"Duskwing Ohuna","Mounts","Celestine of the Harvest",nil,1000))
Add("dreamsurge", Item(192807,"Renewed Magmammoth","Mounts","Combine 20 Charred Elemental Remains", "Remains drop from Waking Dream portal lieutenants; the pieces must be combined."))
Add("dreamsurge", Item(205024,"Cheddar","Pets","Celestine of the Harvest",nil,250))
Add("dreamsurge", Item(205010,"Crimson Swoglet","Pets","Celestine of the Harvest",nil,250))
Add("dreamsurge", Item(209858,"Dreamsurge Remnant","Toys","Celestine of the Harvest",nil,500))
Add("dreamsurge", Item(209944,"Friendsurge Defenders","Toys","Celestine of the Harvest",nil,500))

local storm = Catalog("stormsFury", "Brendormi is inside the Primalist Future. Both currencies are required.",
    "The event awards Essence of the Storm, Elemental Overflow and Primalist caches.",
    "Take the Temporal Conflux portal, capture all portals and defeat the event boss.")
storm.currencyItemID, storm.currencyName, storm.currencyShort = 202039, "Essence of the Storm", "Essence"
storm.destination = { name = "Temporal Conflux portal", location = "Thaldraszus, 59.8, 82.3",
    waypoint = { mapID = 2025, x = 0.598, y = 0.823 } }
for _, x in ipairs({ {192800,"Skyskin Hornstrider","Mounts",150,3000}, {193855,"Time-Lost Vorquin Foal","Pets",105,1500}, {202020,"Chasing Storm","Toys",75,1200} }) do
    local item = Item(x[1],x[2],x[3],"Brendormi",nil,x[4]); item.extraCostText = x[5] .. " Elemental Overflow"; Add("stormsFury",item)
end
for _, x in ipairs({{201444,"Primal Revenant's Earthblade"},{201442,"Primal Revenant's Frostblade"},
    {201447,"Primal Revenant's Breezeblade"},{201445,"Primal Revenant's Emberblade"},
    {201446,"Primal Revenant's Firewall"},{201443,"Primal Revenant's Icewall"},{201448,"Primal Revenant's Windwall"}}) do
    Add("stormsFury",Item(x[1],x[2],"Cosmetics","Primalist cache chance drop"))
end

Catalog("trialElements", "The trial awards a chest; no complete collectible pool is confirmed here.",
    "The Chest of the Elements can contain equipment and profession-related rewards.",
    "Enter the Primalist Future cave, complete the trial and open the chest.")

local primal = Catalog("elementalStorm", "Overflow rewards are shared with other Primal Storm activities.",
    "Elemental Storm enemies award Elemental Overflow; particular storm types can drop pets and profession recipes.",
    "Fight enemies in an active Primal Storm and visit Mythressa in Valdrakken.")
primal.currencyID, primal.currencyName, primal.currencyShort = 2118, "Elemental Overflow", "Overflow"
primal.vendor = { name = "Mythressa", location = "Valdrakken", waypoint = { mapID = 2112, x = 0.384, y = 0.378 } }
Add("elementalStorm",Item(192775,"Stormhide Salamanther","Mounts","Mythressa",nil,2000))
Add("elementalStorm",Item(200173,"Ghostflame","Pets","Mythressa",nil,1000))
Add("elementalStorm",Item(200114,"Stormie","Pets","Mythressa",nil,1000))
for _, x in ipairs({{200263,"Echo of the Heights","Air"},{200260,"Echo of the Depths","Water"},
    {200255,"Echo of the Inferno","Fire"},{200183,"Echo of the Cave","Earth"}}) do
    Add("elementalStorm",Item(x[1],x[2],"Pets",x[3] .. " Primal Storm enemies", "Chance drop during the matching storm."))
end

Catalog("superbloom", "Seeds lead to separate Emerald Bounty rewards; they are not direct Superbloom drops.",
    "Superbloom awards Dreamseeds, Emerald Dewdrops, equipment and Dream Wardens reputation.",
    "Help Sprucecrown and defeat the final boss; complete Clarelle's weekly quest for its weekly reward.")
for _, x in ipairs({{210661,"Dreamcatcher's Crescent"},{210662,"Ochre Ornament of the Grove"},
    {210663,"Circlet of the Mother Tree"},{210664,"Frost Sapling's Adornment"},{210666,"Crest of the Seething Flamekeeper"}}) do
    Add("superbloom",Item(x[1],x[2],"Cosmetics","Superbloom event chance drop"))
end

local dig = Catalog("bigDig", "Tomes and Doomshadow have chance drops; fragments also fund the Archives vendor.",
    "Digging awards tomes, Azerothian Archives reputation and Mysterious Fragments; the weekly quest grants additional fragments.",
    "Complete The Big Dig and open earned tomes. Spend Mysterious Fragments at Provisioner Aristta.")
dig.currencyID, dig.currencyName, dig.currencyShort = 2657, "Mysterious Fragments", "Fragments"
dig.vendor = { name = "Provisioner Aristta", location = "Thaldraszus, 61.4, 31.4", waypoint = { mapID = 2025, x = 0.614, y = 0.314 } }
Add("bigDig",Item(212645,"Clayscale Hornstrider","Mounts","The Big Dig tomes / Doomshadow", "Chance drop, not a guaranteed quest reward."))
Add("bigDig",Item(192796,"Explorer's Stonehide Packbeast","Mounts","Provisioner Aristta", "Purchased with fragments earned across Azerothian Archives activities.",20000))
Add("bigDig",Item(213134,"Hap'he","Pets","Finally At Rest achievement", "Earned through repeated Big Dig weekly quest progress; not a direct drop."))
Add("bigDig",Item(213133,"Reese","Pets","Just One More Thing achievement", "Earned through related Archives research activities; not a Big Dig drop."))
for _, x in ipairs({{208450,"Coiled Archivist's Rope",10000},{208451,"Archivist's Buckled Cap",1},
    {208452,"Historian's Dapper Cap",15000},{208453,"Archivist's Super Scooper",10000},
    {208454,"Archivist's Mining Pick",10000},{208455,"Archivist's Sturdy Hook",10000},
    {208456,"Archivist's Elegant Bag",15000},{208457,"Archivist's Spelunking Torch",10000},
    {208458,"Archivist's Extravagant Lantern",10000},{208459,"Archivist's Improvised Cudgel",10000},
    {208546,"Archivist's Rose-Tinted Glasses",12000},{208547,"Archivist's Reading Spectacles",12000},
    {212633,"Historian's Fitted Vest",7000},{212634,"Historian's Fingerless Gloves",5000},
    {212635,"Historian's Utility Belt",5000},{212636,"Historian's Trousers",7000},
    {212637,"Historian's Striders",5000},{212794,"Historian's Hefty Habersack",15000},
    {212870,"Archivist's Stone Chisel",10000},{212941,"Archivist's Light Touch",10000},
    {213274,"Archivist's Pathfinder",10000},{213275,"Archivist's Rockpuller",10000},
    {213276,"Archivist's Magnifying Mace",10000}}) do
    Add("bigDig",Item(x[1],x[2],"Cosmetics","Provisioner Aristta", "Archives vendor; some purchases require quest progress.",x[3]))
end
for _, x in ipairs({{212638,"Excavator's Work Shirt"},{212639,"Excavator's Glovelettes"},
    {212640,"Excavator's Trusty Satchel"},{212641,"Excavator's Rugged Pants"},
    {212642,"Excavator's Boots"},{212692,"Excavator's Dusky Fedora"},{212793,"Pack of Findings"}}) do
    Add("bigDig",Item(x[1],x[2],"Cosmetics","The Big Dig tomes / Doomshadow", "Chance drop."))
end

Catalog("aylaagCamp", "The caravan offers different quests at each stop.",
    "Camp quests provide Maruuk Centaur reputation and ordinary quest rewards; offerings change by location.",
    "Unlock the camp, visit the active stop and complete the available quests.")

Catalog("grandHunts", "Mount chance is from the first weekly spoils; pets can appear in the first three.",
    "The first three weekly hunts grant Grand Hunt Spoils, with trophies and Dragon Isles Supplies.",
    "Join a Grand Hunt and complete its stages; the zone rotation is separate from individual hunt completions.")
Add("grandHunts",Item(192791,"Plainswalker Bearer","Mounts","First Grand Hunt Spoils of the week", "Chance drop."))
Add("grandHunts",Item(200290,"Bakar Companion","Pets","First three Grand Hunt Spoils of the week", "Chance drop."))
Add("grandHunts",Item(200276,"Ohuna Companion","Pets","First three Grand Hunt Spoils of the week", "Chance drop."))

Catalog("emeraldFrenzy", "Dreamseeds are used at the separate Emerald Bounty event.",
    "The bonus objective awards Emerald Dewdrops, a Plump Dreamseed and Slumbering Dream Fragments.",
    "Defeat frenzied wildlife and finish the Emerald Frenzy bonus objective.")

Catalog("theaterTroupe", "Audience approval changes the event bag; the weekly quest gives a separate trove.",
    "The weekly Theater Troupe quest awards a trove and Council of Dornogal reputation; event bags contain equipment and supplies.",
    "Pick up the weekly quest, help with the show and earn audience approval.")

Catalog("beledarsSpawn", "The rare can appear at multiple Hallowfall locations.",
    "The rare can drop equipment and its collectible mount; the location can change each spawn.",
    "Find and defeat Beledar's Spawn during Beledar's shadow phase.")
Add("beledarsSpawn",Item(223315,"Beledar's Spawn","Mounts","Beledar's Spawn rare", "Chance drop; a visible vignette provides the live position when available."))

Catalog("surgePricing", "The tip chest is based on the community delivery milestone.",
    "Surge Pricing rewards tip chests with gold and activity currencies. The related weekly delivery quests are separate.",
    "Complete Shipping and Handling jobs during Surge Pricing and collect the earned tip chest.")

local night = Catalog("nightfall", "Nightfall earns Flame's Radiance reputation; the vendor rewards also require Renown.",
    "Nightfall awards Flame's Radiance reputation and reward coffers; its weekly quest awards a Radiant Service Satchel.",
    "Participate in the scenario at Morgaen's Tears; buy unlocked reputation rewards from Lars Bronsmaelt.")
night.currencyID, night.currencyName, night.currencyShort = 2815, "Resonance Crystals", "Crystals"
night.vendor = { name = "Lars Bronsmaelt", location = "Hallowfall, 28.2, 56.1", waypoint = { mapID = 2215, x = 0.282, y = 0.561 } }
for _, x in ipairs({{238829,"Radiant Imperial Lynx","Mounts",8125,"Renown 9"},
    {238986,"Mister Mans","Pets",6500,"Renown 3"},{241188,"Swiftpaw","Pets",6500,"Renown 6"},
    {238850,"Arathi Entertainer's Flame","Toys",5000,"Renown 2"},{238852,"Flame's Radiance Banner","Toys",5000,"Renown 4"},
    {239693,"Radiant Lynx Whistle","Toys",5000,"Renown 6"},{238824,"Radiant Traveler's Backpack","Cosmetics",3250,"Renown 7"}}) do
    Add("nightfall",Item(x[1],x[2],x[3],"Lars Bronsmaelt",nil,x[4],"Flame's Radiance " .. x[5]))
end
Add("nightfall",Item(239563,"Shadowbound Leash","Mounts","Confiscated Cultist's Bag", "Void-Scarred Lynx; chance from related Flame's Radiance incursion daily bags, not the Nightfall boss."))

Catalog("backToDepths", "Achievement progress is indirect; the mount requires the full meta-achievement.",
    "Back to the Depths contributes to the Undersea Usurper meta-achievement in Nazjatar.",
    "Defeat the summoned enemies for the achievement; complete the other meta criteria for its mount.")

Catalog("factionAssaults", "Vol'dun assault rares provide components; medals also come from Warfront activities.",
    "Faction Assaults award faction reputation and service medals; reward pools and access depend on faction and zone.",
    "Complete the active assault world quests and finale; visit the service medal vendor for purchases.")
Add("factionAssaults",Item(166715,"Rebuilt Gorilla Bot","Pets","Dookthar the Destroyer components", "Combine components from the Vol'dun Faction Assault rare; multiple assaults may be needed."))
Add("factionAssaults",Item(166723,"Rebuilt Mechanical Spider","Pets","Arachni components", "Combine components from the Vol'dun Faction Assault rare; multiple assaults may be needed."))

Catalog("nzothMajor", "Black Empire assault rares and fishing provide collectibles; not direct cache rewards.",
    "Major assault caches award Uldum Accord or Rajani reputation and legacy assault resources.",
    "Complete the Black Empire assault and seek its active rares in the matching zone.")
Add("nzothMajor",Item(174641,"Reins of the Drake of the Four Winds","Mounts","Ishak of the Four Winds", "Rare spawn during the Uldum Black Empire assault; chance drop."))
Add("nzothMajor",Item(175140,"All-Seeing Eyes","Toys","Combine both All-Seeing Eyes", "Collect the two parts from Gaze of N'Zoth and Will of N'Zoth in the Black Empire assaults."))
Add("nzothMajor",Item(169303,"Hell-Bent Bracers","Toys","The Grand Executor", "Uldum Black Empire assault rare; chance drop."))
Add("nzothMajor",Item(174874,"Budget K'thir Disguise","Toys","Yiphrim the Will Ravager", "Uldum Black Empire assault rare; chance drop."))

Catalog("nzothMinor", "Aqir, Amathet and Mogu are older BfA assaults, distinct from the removed Midnight event.",
    "Minor assault caches grant Uldum Accord or Rajani reputation; collectible rares and quests vary with the assault.",
    "Visit the correct Uldum or Vale assault and find its rares or start the Shadowbarb questline.")
for _, x in ipairs({{174769,"Malevolent Drone","Mounts","Corpse Eater / Uldum Aqir assault"},
    {174753,"Waste Marauder","Mounts","Rotfeaster / Uldum Amathet assault"},
    {174840,"Xinlao","Mounts","Anh-De the Loyal / Vale Mogu assault"},
    {173887,"Clutch of Ha-Li","Mounts","Ha-Li / Vale Mogu assault"},
    {174841,"Ren's Stalwart Hound","Mounts","Houndlord Ren / Vale Mogu assault"},
    {174752,"Ivory Cloud Serpent","Mounts","Zan-Tien Lasso / Vale Mogu assault"},
    {174649,"Rajani Warserpent","Mounts","Pristine Cloud Serpent Scale from Rei Lun"},
    {174771,"Shadowbarb Drone","Mounts","Shadowbarb egg daily questline"},
    {175049,"Shadowbarb Hatchling","Pets","Shadowbarb egg daily questline"},
    {175063,"Aqir Egg Cluster","Toys","Shadowbarb egg daily questline"},
    {174873,"Trans-mogu-rifier","Toys","Tashara / Vale Mogu assault"}}) do
    Add("nzothMinor",Item(x[1],x[2],x[3],x[4], "Requires the stated assault, rare or questline; not a guaranteed assault cache reward."))
end

Catalog("tormentors", "The weekly cache has a chance at the mount.",
    "Defeating the Tormentor awards a weekly Tormentor's Cache and Shadowlands resources.",
    "Complete the Tormentors of Torghast event in the Maw and open the cache.")
Add("tormentors",Item(185973,"Chain of Bahmethra","Mounts","Tormentor's Cache", "Teaches Hand of Bahmethra; chance from the weekly cache."))

Catalog("covenantAssaults", "Chest contents depend on which Covenant leads the assault.",
    "Assault quests and their War Chest award reputation, Stygia and other Shadowlands resources.",
    "Complete the four quests and the final objective of the current Covenant Assault.")
for _, x in ipairs({{186103,"Undying Darkhound's Harness","Mounts","Necrolord War Chest"},
    {186000,"Legsplitter War Harness","Mounts","Night Fae War Chest"},
    {185996,"Harvester's Dredwing Saddle","Mounts","Venthyr War Chest"},
    {186546,"Copperback Etherwyrm","Pets","Kyrian War Chest"},
    {186557,"Fodder","Pets","Necrolord War Chest"},
    {186547,"Invasive Buzzer","Pets","Night Fae War Chest"},
    {187185,"Vesper of Faith","Toys","Kyrian War Chest"}}) do
    Add("covenantAssaults",Item(x[1],x[2],x[3],x[4], "Chance reward from the indicated assault's chest."))
end

Catalog("legionAssaults", "Broken Isles Legion Assaults are distinct from the retired Legion pre-expansion invasion.",
    "Assault world quests and the finale award Nethershards and other quest rewards; rewards vary by quest.",
    "Complete the active Broken Isles assault world quests and its finale.")
