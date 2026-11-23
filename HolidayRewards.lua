local _, addon = ...

-- Retail holiday collectibles researched 2026-11-23.
-- Sources, availability and exclusions: docs/holiday-rewards.md.
-- Temporary rewards and activities: docs/micro-holiday-benefits.md.
-- Inventory-item currencies are not C_CurrencyInfo currency IDs.
local catalogs = addon.rewardCatalogs

local function Reward(id, name, group, cost, source, extra)
    local item = { itemID = id, name = name, group = group, cost = cost, source = source,
        bundle = name:match("^Ensemble:") ~= nil or name:match("^Arsenal:") ~= nil }
    for key, entry in pairs(extra or {}) do item[key] = entry end
    return item
end

-- Calendar reminders and saved selections are untouched.
for _, event in ipairs(addon.holidayEvents) do
    catalogs[event.key] = { name = event.name, items = {},
        hint = "Permanent collection rewards",
        emptyText = "No permanent collectible rewards have been verified for this event.",
        destination = { name = event.name, location = event.location,
            waypoint = event.waypoint, factionWaypoints = event.factionWaypoints } }
end

do
    local catalog = catalogs.lunarFestival
    catalog.currencyName = "Coins of Ancestry"
    catalog.currencyShort = "Coins"
    catalog.currencyItemID = 21100
    catalog.hint = "Honor Elders; vendors in Moonglade. Some appearances require holiday dates."
    catalog.vendor = { name = "Fariel Starsong / Valadar Starsong", location = "Nighthaven, Moonglade, 53.8, 35.3", waypoint = { mapID = 80, x = 0.538, y = 0.353 } }
    catalog.items = {
        -- Mounts
        Reward(232901, "Lunar Launcher", "Mounts", 75, "Fariel Starsong / Valadar Starsong, Moonglade"),
        -- Pets
        Reward(74610, "Lunar Lantern", "Pets", 50, "Fariel Starsong / Valadar Starsong, Moonglade", { note = "Alliance vendor; pet can be caged and traded." }),
        Reward(74611, "Festival Lantern", "Pets", 50, "Fariel Starsong / Valadar Starsong, Moonglade", { note = "Horde vendor; pet can be caged and traded." }),
        -- Toys
        Reward(21540, "Elune's Lantern", "Toys", nil, "Quest: Elune's Blessing"),
        Reward(89999, "Everlasting Alliance Firework", "Toys", 25, "Fariel Starsong / Valadar Starsong, Moonglade"),
        Reward(90000, "Everlasting Horde Firework", "Toys", 25, "Fariel Starsong / Valadar Starsong, Moonglade"),
        Reward(165669, "Lunar Elder's Hearthstone", "Toys", 30, "Fariel Starsong / Valadar Starsong, Moonglade"),
        Reward(143828, "Red Dragon Body Costume", "Toys", 10, "Fariel Starsong / Valadar Starsong, Moonglade"),
        Reward(165672, "Blue Dragon Body Costume", "Toys", 10, "Fariel Starsong / Valadar Starsong, Moonglade"),
        Reward(165675, "Green Dragon Body Costume", "Toys", 10, "Fariel Starsong / Valadar Starsong, Moonglade"),
        Reward(143827, "Red Dragon Head Costume", "Toys", 25, "Fariel Starsong / Valadar Starsong, Moonglade"),
        Reward(143829, "Red Dragon Tail Costume", "Toys", 25, "Fariel Starsong / Valadar Starsong, Moonglade"),
        Reward(165671, "Blue Dragon Head Costume", "Toys", 25, "Fariel Starsong / Valadar Starsong, Moonglade"),
        Reward(165673, "Blue Dragon Tail Costume", "Toys", 25, "Fariel Starsong / Valadar Starsong, Moonglade"),
        Reward(165674, "Green Dragon Head Costume", "Toys", 25, "Fariel Starsong / Valadar Starsong, Moonglade"),
        Reward(165676, "Green Dragon Tail Costume", "Toys", 25, "Fariel Starsong / Valadar Starsong, Moonglade"),
        -- Cosmetics
        Reward(234059, "Ensemble: Ornate Violet Lunar Festival Attire", "Cosmetics", 75, "Fariel Starsong / Valadar Starsong, Moonglade"),
        Reward(233239, "Sunny Pack of Lunar Explosives", "Cosmetics", nil, "Fariel Starsong / Valadar Starsong, Moonglade", { costText = "Vendor price: check merchant" }),
        Reward(233224, "Obsidian Lunar Blade", "Cosmetics", nil, "Fariel Starsong / Valadar Starsong, Moonglade", { costText = "Vendor price: check merchant" }),
        Reward(233221, "Violet Lunar Lantern", "Cosmetics", nil, "Fariel Starsong / Valadar Starsong, Moonglade", { costText = "Vendor price: check merchant" }),
        Reward(233235, "Violet Lunar Firewhacker", "Cosmetics", nil, "Fariel Starsong / Valadar Starsong, Moonglade", { costText = "Vendor price: check merchant" }),
        Reward(233231, "Steel Lunar Polearm", "Cosmetics", nil, "Fariel Starsong / Valadar Starsong, Moonglade", { costText = "Vendor price: check merchant" }),
        Reward(21157, "Festive Green Dress", "Cosmetics", 5, "Fariel Starsong / Valadar Starsong, Moonglade"),
        Reward(21538, "Festive Pink Dress", "Cosmetics", 5, "Fariel Starsong / Valadar Starsong, Moonglade"),
        Reward(21539, "Festive Purple Dress", "Cosmetics", 5, "Fariel Starsong / Valadar Starsong, Moonglade"),
        Reward(21541, "Festive Black Pant Suit", "Cosmetics", 5, "Fariel Starsong / Valadar Starsong, Moonglade"),
        Reward(21543, "Festive Teal Pant Suit", "Cosmetics", 5, "Fariel Starsong / Valadar Starsong, Moonglade"),
        Reward(21544, "Festive Blue Pant Suit", "Cosmetics", 5, "Fariel Starsong / Valadar Starsong, Moonglade"),
        Reward(151353, "Crown of Dark Blossoms", "Cosmetics", 25, "Fariel Starsong / Valadar Starsong, Moonglade"),
        Reward(151354, "Crown of Prosperity", "Cosmetics", 25, "Fariel Starsong / Valadar Starsong, Moonglade"),
        Reward(151355, "Crown of Courage", "Cosmetics", 25, "Fariel Starsong / Valadar Starsong, Moonglade"),
        Reward(151352, "Crown of Good Fortune", "Cosmetics", 25, "Fariel Starsong / Valadar Starsong, Moonglade"),
        Reward(211868, "Winding Slitherdrake: Lunar Festival Armor", "Cosmetics", 50000, "Fariel Starsong / Valadar Starsong, Moonglade", { currencyName = "gold", customization = true, note = "Unlocks armor for the Winding Slitherdrake; collection status is unavailable." }),
        Reward(170207, "Crown of Eternal Memorial", "Cosmetics", nil, "Myrael Lunarbloom: Lunar Preservation and crown follow-up quests", { note = "Requires the matching original crown. The upgraded appearance works throughout the year." }),
        Reward(170206, "Crown of Infinite Prosperity", "Cosmetics", nil, "Myrael Lunarbloom: Lunar Preservation and crown follow-up quests", { note = "Requires the matching original crown. The upgraded appearance works throughout the year." }),
        Reward(170205, "Crown of Boundless Courage", "Cosmetics", nil, "Myrael Lunarbloom: Lunar Preservation and crown follow-up quests", { note = "Requires the matching original crown. The upgraded appearance works throughout the year." }),
        Reward(169208, "Crown of Everlasting Fortune", "Cosmetics", nil, "Myrael Lunarbloom: Lunar Preservation and crown follow-up quests", { note = "Requires the matching original crown. The upgraded appearance works throughout the year." }),
    }
end

do
    local catalog = catalogs.loveIsInTheAir
    catalog.currencyName = "Love Tokens"
    catalog.currencyShort = "Love Tokens"
    catalog.currencyItemID = 49927
    catalog.hint = "Gala of Gifts and Crown Chemical Co. drops; first daily account attempt matters."
    catalog.destination = { name = "Gala of Gifts vendors", location = "Outside Stormwind / Orgrimmar" }
    catalog.items = {
        -- Mounts
        Reward(50250, "X-45 Heartbreaker", "Mounts", nil, "Crown Chemical Co. / Heart-Shaped Box", { note = "Random dungeon reward; not guaranteed." }),
        Reward(232926, "Love Witch's Sweeper", "Mounts", nil, "Crown Chemical Co. / Heart-Shaped Box", { note = "Chance only on the first eligible daily attempt across your account." }),
        Reward(235658, "Spring Butterfly", "Mounts", nil, "Crown Chemical Co. / Heart-Shaped Box", { note = "Chance only on the first eligible daily attempt across your account." }),
        Reward(72146, "Swift Lovebird", "Mounts", 270, "Gala of Gifts vendors"),
        Reward(210973, "Heartseeker Mana Ray", "Mounts", 270, "Gala of Gifts vendors"),
        -- Pets
        Reward(205156, "Heartseeker Moth", "Pets", 40, "Gala of Gifts vendors"),
        Reward(116155, "Lovebird Hatchling", "Pets", 40, "Gala of Gifts vendors"),
        Reward(22235, "Truesilver Shafted Arrow", "Pets", 40, "Gala of Gifts vendors"),
        Reward(232923, "Living Rose", "Pets", 40, "Gala of Gifts vendors"),
        Reward(50446, "Toxic Wasteling", "Pets", nil, "Crown Chemical Co. / Heart-Shaped Box"),
        -- Toys
        Reward(50471, "The Heartbreaker", "Toys", nil, "Crown Chemical Co. / Heart-Shaped Box", { note = "Random dungeon reward; not guaranteed." }),
        Reward(116651, "True Love Prism", "Toys", nil, "Achievement: They Really Love Me!"),
        Reward(34480, "Romantic Picnic Basket", "Toys", 10, "Gala of Gifts vendors"),
        Reward(210974, "Eyes For You Only", "Toys", 40, "Gala of Gifts vendors"),
        Reward(210975, "Date Simulation Modulator", "Toys", 100, "Gala of Gifts vendors"),
        Reward(165670, "Peddlefeet's Lovely Hearthstone", "Toys", 150, "Gala of Gifts vendors"),
        Reward(211864, "Exquisite Love Boat", "Toys", 270, "Gala of Gifts vendors"),
        Reward(142341, "Love Boat", "Toys", 270, "Gala of Gifts vendors"),
        Reward(144339, "Sturdy Love Fool", "Toys", 200, "Gala of Gifts vendors"),
        -- Cosmetics
        Reward(232925, "Ensemble: Truly Heartfelt Shoulders", "Cosmetics", 40, "Gala of Gifts vendors"),
        Reward(235227, "Ensemble: Ornaments of the Spring Butterfly", "Cosmetics", 100, "Gala of Gifts vendors"),
        Reward(235289, "Spring Butterfly Sword", "Cosmetics", 30, "Gala of Gifts vendors"),
        Reward(235653, "Spring Butterfly Longbow", "Cosmetics", 30, "Gala of Gifts vendors"),
        Reward(235293, "Spring Butterfly Wand", "Cosmetics", 30, "Gala of Gifts vendors"),
        Reward(235269, "Spring Butterfly Mace", "Cosmetics", 30, "Gala of Gifts vendors"),
        Reward(235399, "Spring Butterfly Polearm", "Cosmetics", 30, "Gala of Gifts vendors"),
        Reward(49715, "Forever-Lovely Rose", "Cosmetics", nil, "Crown Chemical Co. / Heart-Shaped Box", { note = "Random dungeon reward; not guaranteed." }),
        Reward(50741, "Vile Fumigator's Mask", "Cosmetics", nil, "Crown Chemical Co. / Heart-Shaped Box", { note = "Random dungeon reward; not guaranteed." }),
        Reward(211359, "Eternal Black Rose", "Cosmetics", 20, "Sylandra Silverbreeze / Hana Breezeheart"),
        Reward(211358, "Eternal Blue Rose", "Cosmetics", 20, "Sylandra Silverbreeze / Hana Breezeheart"),
        Reward(211357, "Eternal Orange Rose", "Cosmetics", 20, "Sylandra Silverbreeze / Hana Breezeheart"),
        Reward(211355, "Eternal Pink Rose", "Cosmetics", 20, "Sylandra Silverbreeze / Hana Breezeheart"),
        Reward(211354, "Eternal White Rose", "Cosmetics", 20, "Sylandra Silverbreeze / Hana Breezeheart"),
        Reward(211352, "Eternal Yellow Rose", "Cosmetics", 20, "Sylandra Silverbreeze / Hana Breezeheart"),
        Reward(151770, "Lovely Black Dress", "Cosmetics", nil, "Chance from Lovely Dress Box", { note = "The purchase buys a random box, not a guaranteed individual appearance." }),
        Reward(151769, "Lovely Red Dress", "Cosmetics", nil, "Chance from Lovely Dress Box", { note = "The purchase buys a random box, not a guaranteed individual appearance." }),
        Reward(151768, "Lovely Blue Dress", "Cosmetics", nil, "Chance from Lovely Dress Box", { note = "The purchase buys a random box, not a guaranteed individual appearance." }),
        Reward(151767, "Lovely Purple Dress", "Cosmetics", nil, "Chance from Lovely Dress Box", { note = "The purchase buys a random box, not a guaranteed individual appearance." }),
        Reward(151766, "Red Dinner Suit", "Cosmetics", nil, "Chance from Dinner Suit Box", { note = "The purchase buys a random box, not a guaranteed individual appearance." }),
        Reward(151765, "Blue Dinner Suit", "Cosmetics", nil, "Chance from Dinner Suit Box", { note = "The purchase buys a random box, not a guaranteed individual appearance." }),
        Reward(151764, "Purple Dinner Suit", "Cosmetics", nil, "Chance from Dinner Suit Box", { note = "The purchase buys a random box, not a guaranteed individual appearance." }),
        Reward(211812, "Renewed Proto-Drake: Love Armor", "Cosmetics", nil, "Crown Chemical Co. / Heart-Shaped Box", { note = "Random dungeon reward; not guaranteed.", customization = true }),
    }
end

do
    local catalog = catalogs.noblegarden
    catalog.currencyName = "Noblegarden Chocolates"
    catalog.currencyShort = "Chocolate"
    catalog.currencyItemID = 44791
    catalog.hint = "Collect eggs; first daily Daetan reward offers a chance at the Noble Flying Carpet."
    catalog.items = {
        -- Mounts
        Reward(212599, "Noble Flying Carpet", "Mounts", nil, "Daetan Swiftplume's daily reward", { note = "Rare reward from the first eligible daily account attempt; not guaranteed." }),
        Reward(72145, "Swift Springstrider", "Mounts", 500, "Noblegarden merchants / vendors"),
        -- Pets
        Reward(44794, "Spring Rabbit's Foot", "Pets", 100, "Noblegarden merchants / vendors"),
        Reward(116258, "Mystical Spring Bouquet", "Pets", 100, "Noblegarden merchants / vendors"),
        Reward(141532, "Noblegarden Bunny", "Pets", 200, "Noblegarden merchants / vendors"),
        Reward(212786, "Lovely Duckling", "Pets", 250, "Noblegarden merchants / vendors"),
        -- Toys
        Reward(188694, "Spring Florist's Pouch", "Toys", 50, "Noblegarden merchants / vendors"),
        Reward(165802, "Noble Gardener's Hearthstone", "Toys", 250, "Noblegarden merchants / vendors"),
        Reward(204675, "A Drake's Big Basket of Eggs", "Toys", 200, "Noblegarden merchants / vendors"),
        Reward(188698, "Eagger Basket", "Toys", nil, "Quest: A Tisket, a Tasket, a Noblegarden Basket"),
        Reward(216881, "Duck Disguiser", "Toys", nil, "Quest: Just a Waddle Away"),
        -- Cosmetics
        Reward(44800, "Spring Robes", "Cosmetics", 50, "Noblegarden merchants / vendors"),
        Reward(6833, "White Tuxedo Shirt", "Cosmetics", 25, "Noblegarden merchants / vendors"),
        Reward(151804, "Black Tuxedo Pants", "Cosmetics", 25, "Noblegarden merchants / vendors"),
        Reward(151806, "Elegant Dress", "Cosmetics", 50, "Noblegarden merchants / vendors"),
        Reward(44803, "Spring Circlet", "Cosmetics", 50, "Noblegarden merchants / vendors"),
        Reward(74282, "Black Spring Circlet", "Cosmetics", 50, "Noblegarden merchants / vendors"),
        Reward(74283, "Pink Spring Circlet", "Cosmetics", 50, "Noblegarden merchants / vendors"),
        Reward(164924, "Yellow Spring Circlet", "Cosmetics", 50, "Noblegarden merchants / vendors"),
        Reward(164923, "Brown Spring Circlet", "Cosmetics", 50, "Noblegarden merchants / vendors"),
        Reward(164922, "Blue Spring Circlet", "Cosmetics", 50, "Noblegarden merchants / vendors"),
        Reward(213073, "Faded Floral Staff", "Cosmetics", 100, "Noblegarden merchants / vendors"),
        Reward(213076, "Orchid Bow-quet", "Cosmetics", 100, "Noblegarden merchants / vendors"),
        Reward(213064, "Paradise's Violet Axe", "Cosmetics", 100, "Noblegarden merchants / vendors"),
        Reward(213070, "Pristine Floral Stalk", "Cosmetics", 100, "Noblegarden merchants / vendors"),
        Reward(213067, "Violet Floral Edge", "Cosmetics", 100, "Noblegarden merchants / vendors"),
        Reward(45073, "Spring Flowers", "Cosmetics", 50, "Noblegarden merchants / vendors"),
        Reward(212711, "Spring Reveler's Turquoise Dress", "Cosmetics", nil, "Daetan Swiftplume / Loot-Filled Basket", { note = "Random individual appearance; the basket does not guarantee a specific piece." }),
        Reward(212715, "Spring Reveler's Turquoise Sun Hat", "Cosmetics", nil, "Daetan Swiftplume / Loot-Filled Basket", { note = "Random individual appearance; the basket does not guarantee a specific piece." }),
        Reward(212717, "Spring Reveler's Cornsilk Sun Hat", "Cosmetics", nil, "Daetan Swiftplume / Loot-Filled Basket", { note = "Random individual appearance; the basket does not guarantee a specific piece." }),
        Reward(212698, "Spring Reveler's Turquoise Attire", "Cosmetics", nil, "Daetan Swiftplume / Loot-Filled Basket", { note = "Random individual appearance; the basket does not guarantee a specific piece." }),
        Reward(212705, "Spring Reveler's Cornsilk Attire", "Cosmetics", nil, "Daetan Swiftplume / Loot-Filled Basket", { note = "Random individual appearance; the basket does not guarantee a specific piece." }),
        Reward(212985, "Spring Reveler's Turquoise Pants", "Cosmetics", nil, "Daetan Swiftplume / Loot-Filled Basket", { note = "Random individual appearance; the basket does not guarantee a specific piece." }),
        Reward(212987, "Spring Reveler's Cornsilk Pants", "Cosmetics", nil, "Daetan Swiftplume / Loot-Filled Basket", { note = "Random individual appearance; the basket does not guarantee a specific piece." }),
        Reward(212699, "Spring Reveler's Turquoise Belt", "Cosmetics", nil, "Daetan Swiftplume / Loot-Filled Basket", { note = "Random individual appearance; the basket does not guarantee a specific piece." }),
        Reward(212706, "Spring Reveler's Cornsilk Belt", "Cosmetics", nil, "Daetan Swiftplume / Loot-Filled Basket", { note = "Random individual appearance; the basket does not guarantee a specific piece." }),
        Reward(212701, "Spring Reveler's Turquoise Boots", "Cosmetics", nil, "Daetan Swiftplume / Loot-Filled Basket", { note = "Random individual appearance; the basket does not guarantee a specific piece." }),
        Reward(212707, "Spring Reveler's Cornsilk Boots", "Cosmetics", nil, "Daetan Swiftplume / Loot-Filled Basket", { note = "Random individual appearance; the basket does not guarantee a specific piece." }),
        Reward(212713, "Spring Reveler's Cornsilk Dress", "Cosmetics", nil, "Daetan Swiftplume / Loot-Filled Basket"),
        Reward(45067, "Egg Basket", "Cosmetics", nil, "Quest: A Tisket, a Tasket, a Noblegarden Basket"),
        Reward(216898, "Mallard Duck Disguise", "Cosmetics", nil, "Just a Waddle Away / Daetan's daily reward", { customization = true, note = "Unlocks a Duck Disguiser color; not a separate Toy Box entry." }),
        Reward(216901, "White Duck Disguise", "Cosmetics", nil, "Just a Waddle Away / Daetan's daily reward", { customization = true, note = "Unlocks a Duck Disguiser color; not a separate Toy Box entry." }),
        Reward(216890, "Black Duck Disguise", "Cosmetics", nil, "Just a Waddle Away / Daetan's daily reward", { customization = true, note = "Unlocks a Duck Disguiser color; not a separate Toy Box entry." }),
        Reward(216897, "Brown Duck Disguise", "Cosmetics", nil, "Just a Waddle Away / Daetan's daily reward", { customization = true, note = "Unlocks a Duck Disguiser color; not a separate Toy Box entry." }),
        Reward(216902, "Yellow Duck Disguise", "Cosmetics", nil, "Just a Waddle Away / Daetan's daily reward", { customization = true, note = "Unlocks a Duck Disguiser color; not a separate Toy Box entry." }),
        Reward(216900, "Pink Duck Disguise", "Cosmetics", nil, "Just a Waddle Away / Daetan's daily reward", { customization = true, note = "Unlocks a Duck Disguiser color; not a separate Toy Box entry." }),
    }
end

do
    local catalog = catalogs.childrensWeek
    catalog.currencyName = "Well-loved Figurines"
    catalog.currencyShort = "Figurines"
    catalog.currencyItemID = 241215
    catalog.hint = "Orphan adventures reward figurines; vendors offer pets, weapons, balloons and a Nap Mat."
    catalog.destination = { name = "Jepetto Joybuzz", location = "Silvermoon City, 51.2, 76.2", waypoint = { mapID = 2393, x = 0.512, y = 0.762 } }
    catalog.items = {
        -- Pets
        Reward(221851, "Argos's Bell", "Pets", 1, "Children's Week vendors", { note = "Pets also come from the corresponding orphan quest lines. Balloons have a gold vendor alternative." }),
        Reward(232857, "Goggles's Favorite Chew-Wrench", "Pets", 1, "Children's Week vendors", { note = "Pets also come from the corresponding orphan quest lines. Balloons have a gold vendor alternative." }),
        Reward(241193, "Threadis's Workshop Bot 2.0", "Pets", 1, "Children's Week vendors", { note = "Pets also come from the corresponding orphan quest lines. Balloons have a gold vendor alternative." }),
        Reward(167010, "Beakbert", "Pets", 1, "Children's Week vendors", { note = "Pets also come from the corresponding orphan quest lines. Balloons have a gold vendor alternative." }),
        Reward(167011, "Slimy Pouch", "Pets", 1, "Children's Week vendors", { note = "Pets also come from the corresponding orphan quest lines. Balloons have a gold vendor alternative." }),
        Reward(167009, "Enchanted Saurolisk Scale", "Pets", 1, "Children's Week vendors", { note = "Pets also come from the corresponding orphan quest lines. Balloons have a gold vendor alternative." }),
        Reward(167008, "Sandy Hermit Crab Shell", "Pets", 1, "Children's Week vendors", { note = "Pets also come from the corresponding orphan quest lines. Balloons have a gold vendor alternative." }),
        Reward(46545, "Curious Oracle Hatchling", "Pets", 1, "Children's Week vendors", { note = "Pets also come from the corresponding orphan quest lines. Balloons have a gold vendor alternative." }),
        Reward(46544, "Curious Wolvar Pup", "Pets", 1, "Children's Week vendors", { note = "Pets also come from the corresponding orphan quest lines. Balloons have a gold vendor alternative." }),
        Reward(32622, "Elekk Training Collar", "Pets", 1, "Children's Week vendors", { note = "Pets also come from the corresponding orphan quest lines. Balloons have a gold vendor alternative." }),
        Reward(32617, "Sleepy Willy", "Pets", 1, "Children's Week vendors", { note = "Pets also come from the corresponding orphan quest lines. Balloons have a gold vendor alternative." }),
        Reward(32616, "Egbert's Egg", "Pets", 1, "Children's Week vendors", { note = "Pets also come from the corresponding orphan quest lines. Balloons have a gold vendor alternative." }),
        Reward(23007, "Piglet's Collar", "Pets", 1, "Children's Week vendors", { note = "Pets also come from the corresponding orphan quest lines. Balloons have a gold vendor alternative." }),
        Reward(23015, "Rat Cage", "Pets", 1, "Children's Week vendors", { note = "Pets also come from the corresponding orphan quest lines. Balloons have a gold vendor alternative." }),
        Reward(23002, "Turtle Box", "Pets", 1, "Children's Week vendors", { note = "Pets also come from the corresponding orphan quest lines. Balloons have a gold vendor alternative." }),
        Reward(69648, "Legs", "Pets", 1, "Children's Week vendors", { note = "Pets also come from the corresponding orphan quest lines. Balloons have a gold vendor alternative." }),
        Reward(66073, "Snail Shell", "Pets", 1, "Children's Week vendors", { note = "Pets also come from the corresponding orphan quest lines. Balloons have a gold vendor alternative." }),
        -- Toys
        Reward(69896, "Yellow Balloon", "Toys", 1, "Children's Week vendors"),
        Reward(69895, "Green Balloon", "Toys", 1, "Children's Week vendors"),
        Reward(272287, "Nap Mat", "Toys", 1, "Children's Week vendors"),
        -- Cosmetics
        Reward(242260, "Arsenal: Children's Stormwind Guard Weapon Set", "Cosmetics", 1, "Children's Week vendors"),
        Reward(242265, "Arsenal: Children's Orgrimmar Guard Weapon Set", "Cosmetics", 1, "Children's Week vendors"),
    }
end

do
    local catalog = catalogs.midsummerFireFestival
    catalog.currencyName = "Burning Blossoms"
    catalog.currencyShort = "Blossoms"
    catalog.currencyItemID = 23247
    catalog.hint = "Bonfires, festival vendors and Ahune. New Sun Festival gear has vendor and drop sources."
    catalog.items = {
        -- Mounts
        Reward(275464, "Sun Festival's Painted Roc", "Mounts", nil, "Ahune / Satchel of Chilled Goods", { note = "Chance on the first eligible daily account attempt; not guaranteed." }),
        -- Pets
        Reward(23083, "Captured Flame", "Pets", 350, "Midsummer Supplier / Merchant"),
        Reward(116439, "Blazing Cindercrawler", "Pets", 350, "Midsummer Supplier / Merchant"),
        Reward(141714, "Igneous Flameling", "Pets", 350, "Midsummer Supplier / Merchant"),
        Reward(53641, "Ice Chip", "Pets", nil, "Ahune / Satchel of Chilled Goods"),
        -- Toys
        Reward(188701, "Fire Festival Batons", "Toys", 50, "Midsummer Supplier / Merchant"),
        Reward(188699, "Insulated Dancing Insoles", "Toys", 100, "Midsummer Supplier / Merchant"),
        Reward(188695, "Summer Cranial Skillet", "Toys", 150, "Midsummer Supplier / Merchant"),
        Reward(166746, "Fire Eater's Hearthstone", "Toys", 300, "Midsummer Supplier / Merchant"),
        Reward(34686, "Brazier of Dancing Flames", "Toys", 350, "Midsummer Supplier / Merchant"),
        Reward(116435, "Cozy Bonfire", "Toys", 350, "Midsummer Supplier / Merchant"),
        Reward(116440, "Burning Defender's Medallion", "Toys", 500, "Midsummer Supplier / Merchant"),
        Reward(141649, "Set of Matches", "Toys", 500, "Midsummer Supplier / Merchant"),
        Reward(206038, "Flamin' Ring of Flashiness", "Toys", 500, "Midsummer Supplier / Merchant"),
        -- Cosmetics
        Reward(23324, "Mantle of the Fire Festival", "Cosmetics", 100, "Midsummer Supplier / Merchant"),
        Reward(34685, "Vestment of Summer", "Cosmetics", 100, "Midsummer Supplier / Merchant"),
        Reward(34683, "Sandals of Summer", "Cosmetics", 200, "Midsummer Supplier / Merchant"),
        Reward(74278, "Helm of the Fire Festival", "Cosmetics", 350, "Midsummer Supplier / Merchant"),
        Reward(220787, "Mantle of Midsummer", "Cosmetics", 350, "Midsummer Supplier / Merchant"),
        Reward(242740, "Grand Helm of the Fire Festival", "Cosmetics", 350, "Midsummer Supplier / Merchant"),
        Reward(242741, "Grand Mantle of the Fire Festival", "Cosmetics", nil, "Midsummer Supplier / Merchant", { costText = "Vendor price: check merchant" }),
        Reward(242742, "Grand Belt of the Fire Festival", "Cosmetics", nil, "Midsummer Supplier / Merchant", { costText = "Vendor price: check merchant" }),
        Reward(220785, "Midsummer Safeguard", "Cosmetics", 350, "Midsummer Supplier / Merchant"),
        Reward(276546, "Illusion: Summer Sun Blossom", "Cosmetics", 250, "Midsummer Supplier / Merchant", { customization = true }),
        Reward(275457, "Sun Festival's Totemic Edge", "Cosmetics", 150, "Midsummer Supplier / Merchant"),
        Reward(275458, "Sun Festival's Totemic Greataxe", "Cosmetics", 150, "Midsummer Supplier / Merchant"),
        Reward(275459, "Sun Festival's Torchblade", "Cosmetics", 150, "Midsummer Supplier / Merchant"),
        Reward(275460, "Sun Festival's Flamebrand", "Cosmetics", 150, "Midsummer Supplier / Merchant"),
        Reward(275461, "Ensemble: Sun Festival's Flame Totems", "Cosmetics", 300, "Midsummer Supplier / Merchant"),
        Reward(275466, "Sun Festival's Painted Mask", "Cosmetics", 100, "Midsummer Supplier / Merchant", { note = "Also has a chance to drop from Ahune's reward satchel." }),
        Reward(275467, "Sun Festival's Painted Wings", "Cosmetics", 150, "Midsummer Supplier / Merchant", { note = "Also has a chance to drop from Ahune's reward satchel." }),
        Reward(275468, "Sun Festival's Painted Mantle", "Cosmetics", 150, "Midsummer Supplier / Merchant", { note = "Also has a chance to drop from Ahune's reward satchel." }),
        Reward(275475, "Sun Festival's Painted Wrap", "Cosmetics", 50, "Midsummer Supplier / Merchant", { note = "Also has a chance to drop from Ahune's reward satchel." }),
        Reward(275476, "Sun Festival's Painted Hauberk", "Cosmetics", 100, "Midsummer Supplier / Merchant", { note = "Also has a chance to drop from Ahune's reward satchel." }),
        Reward(275465, "Sun Festival's Painted Tunic", "Cosmetics", 50, "Midsummer Supplier / Merchant", { note = "Also has a chance to drop from Ahune's reward satchel." }),
        Reward(275474, "Sun Festival's Painted Gauntlets", "Cosmetics", 75, "Midsummer Supplier / Merchant", { note = "Also has a chance to drop from Ahune's reward satchel." }),
        Reward(275470, "Sun Festival's Painted Sash", "Cosmetics", 75, "Midsummer Supplier / Merchant", { note = "Also has a chance to drop from Ahune's reward satchel." }),
        Reward(275469, "Sun Festival's Painted Girdle", "Cosmetics", 50, "Midsummer Supplier / Merchant", { note = "Also has a chance to drop from Ahune's reward satchel." }),
        Reward(275472, "Sun Festival's Painted Greaves", "Cosmetics", 100, "Midsummer Supplier / Merchant", { note = "Also has a chance to drop from Ahune's reward satchel." }),
        Reward(275471, "Sun Festival's Painted Leggings", "Cosmetics", 75, "Midsummer Supplier / Merchant", { note = "Also has a chance to drop from Ahune's reward satchel." }),
        Reward(275473, "Sun Festival's Painted Striders", "Cosmetics", 75, "Midsummer Supplier / Merchant", { note = "Also has a chance to drop from Ahune's reward satchel." }),
        Reward(224163, "Cliffside Wylderdrake: Midsummer Fire Festival Armor", "Cosmetics", nil, "Ahune / Satchel of Chilled Goods", { customization = true }),
        Reward(246570, "Rethfuras, Scorched Stave of Cinders", "Cosmetics", nil, "Ahune / Satchel of Chilled Goods"),
        Reward(244423, "Rethfuras, Scorched Scythe of Cinders", "Cosmetics", nil, "Ahune / Satchel of Chilled Goods"),
        Reward(117377, "The Frost Lord's War Cloak", "Cosmetics", nil, "Ahune's loot chest"),
        Reward(117376, "The Frost Lord's Battle Shroud", "Cosmetics", nil, "Ahune's loot chest"),
        Reward(117375, "JavaScript is disabled", "Cosmetics", nil, "Ahune's loot chest"),
        Reward(117374, "Icebound Cloak", "Cosmetics", nil, "Ahune's loot chest"),
        Reward(117372, "Cloak of the Frigid Winds", "Cosmetics", nil, "Ahune's loot chest"),
        Reward(23323, "Crown of the Fire Festival", "Cosmetics", nil, "Quest: A Thief's Reward"),
        Reward(138838, "Illusion: Deathfrost", "Cosmetics", nil, "Ahune / Satchel of Chilled Goods", { customization = true, note = "Weapon enchant illusion; collection status unavailable." }),
        Reward(35279, "Tabard of Summer Skies", "Cosmetics", nil, "Quest: Shards of Ahune"),
        Reward(35280, "Tabard of Summer Flames", "Cosmetics", nil, "Quest: Shards of Ahune"),
        Reward(117373, "Frostscythe of Lord Ahune", "Cosmetics", nil, "Ahune / Satchel of Chilled Goods"),
        Reward(246571, "Glazfuris, Spire of the Deep Chill", "Cosmetics", nil, "Ahune / Satchel of Chilled Goods", { note = "Chance only on the first eligible daily account attempt; not guaranteed." }),
        Reward(244422, "Glazfuris, Scythe of the Deep Chill", "Cosmetics", nil, "Ahune / Satchel of Chilled Goods", { note = "Chance only on the first eligible daily account attempt; not guaranteed." }),
        Reward(244356, "Crown of the Frost Lord", "Cosmetics", nil, "Ahune / Satchel of Chilled Goods", { note = "Chance only on the first eligible daily account attempt; not guaranteed." }),
    }
end

do
    local catalog = catalogs.brewfest
    catalog.currencyName = "Brewfest Prize Tokens"
    catalog.currencyShort = "Tokens"
    catalog.currencyItemID = 37829
    catalog.hint = "Festival vendors and Coren Direbrew; neighborhood decor has separate seasonal and gold vendors."
    catalog.destination = { name = "Brewfest festival grounds", location = "Alliance: Dun Morogh / Horde: Durotar", factionWaypoints = { Alliance = { mapID = 27, x = 0.5612, y = 0.3667 }, Horde = { mapID = 1, x = 0.4031, y = 0.1726 } } }
    catalog.items = {
        -- Mounts
        Reward(248761, "Brewfest Bomber", "Mounts", nil, "Coren Direbrew / Keg-Shaped Treasure Chest", { note = "Chance on the first eligible daily account attempt; not guaranteed." }),
        Reward(33977, "Swift Brewfest Ram", "Mounts", nil, "Coren Direbrew / Keg-Shaped Treasure Chest"),
        Reward(37828, "Great Brewfest Kodo", "Mounts", nil, "Coren Direbrew / Keg-Shaped Treasure Chest"),
        -- Pets
        Reward(32233, "Wolpertinger's Tankard", "Pets", nil, "Catch the Wild Wolpertinger! / Creature Collector", { note = "Quest availability and the vendor alternative differ by region. Check your local vendor." }),
        Reward(46707, "Pint-Sized Pink Pachyderm", "Pets", 100, "Brewfest Creature Collector"),
        Reward(116756, "Stout Alemental", "Pets", 200, "Brewfest Creature Collector"),
        -- Toys
        Reward(138900, "Gravil Goldbraid's Famous Sausage Hat", "Toys", 100, "Brewfest sausage vendors", { currencyName = "gold" }),
        Reward(116758, "Brewfest Banner", "Toys", 100, "Brewfest ensemble / toy vendors"),
        Reward(71137, "Brewfest Keg Pony", "Toys", 200, "Brewfest ensemble / toy vendors"),
        Reward(33927, "Brewfest Pony Keg", "Toys", 100, "Brewfest ensemble / toy vendors"),
        Reward(90427, "Pandaren Brewpack", "Toys", 100, "Brewfest ensemble / toy vendors"),
        Reward(116757, "Steamworks Sausage Grill", "Toys", 200, "Brewfest ensemble / toy vendors"),
        Reward(166747, "Brewfest Reveler's Hearthstone", "Toys", 200, "Brewfest ensemble / toy vendors"),
        Reward(245946, "Brewer's Balloon", "Toys", 200, "Brewfest ensemble / toy vendors"),
        Reward(169865, "Brewfest Chowdown Trophy", "Toys", 5, "Brewfest Chowdown organizer", { currencyName = "Chowdown Champion Tokens", note = "Win Brewfest Chowdown five times." }),
        Reward(209052, "Brew Barrel", "Toys", 200, "Brewfest toy vendors"),
        -- Cosmetics
        Reward(169461, "Garland of Grain", "Cosmetics", 150, "Brewfest ensemble / toy vendors"),
        Reward(33969, "Purple Brewfest Hat", "Cosmetics", 50, "Brewfest ensemble / toy vendors"),
        Reward(33967, "Green Brewfest Hat", "Cosmetics", 50, "Brewfest ensemble / toy vendors"),
        Reward(33864, "Brown Brewfest Hat", "Cosmetics", 50, "Brewfest ensemble / toy vendors"),
        Reward(33968, "Blue Brewfest Hat", "Cosmetics", 50, "Brewfest ensemble / toy vendors"),
        Reward(168915, "Tabard of Brew", "Cosmetics", 200, "Brewfest ensemble / toy vendors"),
        Reward(34008, "Blix's Eyesight Enhancing Romance Goggles", "Cosmetics", 100, "Brewfest ensemble / toy vendors"),
        Reward(33047, "Belbi's Eyesight Enhancing Romance Goggles", "Cosmetics", 100, "Brewfest ensemble / toy vendors"),
        Reward(46735, "Synthebrew Goggles", "Cosmetics", 0, "Goldark Snipehunter / Glodrak Huntsniper"),
        Reward(138730, "Synthebrew Goggles XL", "Cosmetics", 200, "Brewfest ensemble / toy vendors"),
        Reward(169448, "Bottomless Brewfest Stein", "Cosmetics", 10, "Brewfest ensemble / toy vendors"),
        Reward(56836, "Overflowing Purple Brewfest Stein", "Cosmetics", nil, "Quest: A New Supplier of Souvenirs"),
        Reward(33863, "Brewfest Dress", "Cosmetics", 200, "Brewfest ensemble / toy vendors"),
        Reward(33966, "Brewfest Slippers", "Cosmetics", 100, "Brewfest ensemble / toy vendors"),
        Reward(33868, "Brewfest Boots", "Cosmetics", 100, "Brewfest ensemble / toy vendors"),
        Reward(241344, "Brewer's Black Beret", "Cosmetics", 200, "Brewfest ensemble / toy vendors"),
        Reward(241266, "Brewer's Black Shoulder Cape", "Cosmetics", 200, "Brewfest ensemble / toy vendors"),
        Reward(249860, "Brewer's Black Belt", "Cosmetics", 150, "Brewfest ensemble / toy vendors"),
        Reward(241348, "Brewer's Black Kilt", "Cosmetics", 200, "Brewfest ensemble / toy vendors"),
        Reward(241346, "Brewer's Green Beret", "Cosmetics", 200, "Brewfest ensemble / toy vendors"),
        Reward(241342, "Brewer's Green Shoulder Cape", "Cosmetics", 200, "Brewfest ensemble / toy vendors"),
        Reward(249859, "Brewer's Green Belt", "Cosmetics", 150, "Brewfest ensemble / toy vendors"),
        Reward(241351, "Brewer's Green Kilt", "Cosmetics", 200, "Brewfest ensemble / toy vendors"),
        Reward(248319, "Dark Iron's Ceremonial Crown", "Cosmetics", 250, "Brewfest ensemble / toy vendors"),
        Reward(248320, "Dark Iron's Draping Mantle", "Cosmetics", 200, "Brewfest ensemble / toy vendors"),
        Reward(248394, "Dark Iron's Crystal Mantle", "Cosmetics", 200, "Brewfest ensemble / toy vendors"),
        Reward(248322, "Dark Iron's Ceremonial Belt", "Cosmetics", 50, "Brewfest ensemble / toy vendors"),
        Reward(248321, "Dark Iron's Ceremonial Chestplate", "Cosmetics", 150, "Brewfest ensemble / toy vendors"),
        Reward(248324, "Patch 10.1.7", "Cosmetics", 150, "Brewfest ensemble / toy vendors"),
        Reward(248325, "Dark Iron's Ceremonial Gauntlets", "Cosmetics", 150, "Brewfest ensemble / toy vendors"),
        Reward(248326, "Dark Iron's Ceremonial Cloak", "Cosmetics", 50, "Brewfest ensemble / toy vendors"),
        Reward(248323, "Dark Iron's Ceremonial Boots", "Cosmetics", 100, "Brewfest ensemble / toy vendors"),
        Reward(209044, "Orange Brewfest Bulwark", "Cosmetics", 200, "Brewfest ensemble / toy vendors"),
        Reward(246784, "Dark Iron's Ancient Crusher", "Cosmetics", nil, "Brewfest Banquet / Bag of Brewfest Merchandise", { note = "Random banquet reward; not a guaranteed vendor purchase." }),
        Reward(246801, "Dark Iron's Mighty Crossbow", "Cosmetics", nil, "Brewfest Banquet / Bag of Brewfest Merchandise", { note = "Random banquet reward; not a guaranteed vendor purchase." }),
        Reward(245955, "Dark Iron's Ceremonial Mace", "Cosmetics", nil, "Brewfest Banquet / Bag of Brewfest Merchandise", { note = "Random banquet reward; not a guaranteed vendor purchase." }),
        Reward(245959, "Dark Iron's Crystal Ward", "Cosmetics", nil, "Brewfest Banquet / Bag of Brewfest Merchandise", { note = "Random banquet reward; not a guaranteed vendor purchase." }),
        Reward(245950, "Dark Iron Portable Forge", "Cosmetics", nil, "Brewfest Banquet / Bag of Brewfest Merchandise", { note = "Random banquet reward; not a guaranteed vendor purchase." }),
        Reward(279531, "Brewer's Purple Beret", "Cosmetics", nil, "Brewfest Banquet", { note = "Random banquet reward; not a guaranteed purchase." }),
        Reward(279529, "Brewer's Purple Shoulder Cape", "Cosmetics", nil, "Brewfest Banquet", { note = "Random banquet reward; not a guaranteed purchase." }),
        Reward(279530, "Brewer's Purple Belt", "Cosmetics", nil, "Brewfest Banquet", { note = "Random banquet reward; not a guaranteed purchase." }),
        Reward(279524, "Brewer's Purple Kilt", "Cosmetics", nil, "Brewfest Banquet", { note = "Random banquet reward; not a guaranteed purchase." }),
        Reward(245947, "Barrel Helm", "Cosmetics", 200, "Brewfest ensemble / toy vendors"),
        Reward(227795, "Homebrewer's Sampling Mantle", "Cosmetics", 200, "Brewfest ensemble / toy vendors"),
        Reward(33862, "Brewfest Regalia", "Cosmetics", 200, "Brewfest ensemble / toy vendors"),
        Reward(279532, "Brewer's Red Beret", "Cosmetics", nil, "Brewfest Banquet", { note = "Random banquet reward; not a guaranteed purchase." }),
        Reward(279533, "Brewer's Red Shoulder Cape", "Cosmetics", nil, "Brewfest Banquet", { note = "Random banquet reward; not a guaranteed purchase." }),
        Reward(279535, "Brewer's Red Belt", "Cosmetics", nil, "Brewfest Banquet", { note = "Random banquet reward; not a guaranteed purchase." }),
        Reward(279534, "Brewer's Red Kilt", "Cosmetics", nil, "Brewfest Banquet", { note = "Random banquet reward; not a guaranteed purchase." }),
        Reward(241343, "Brewer's Basic Beret", "Cosmetics", nil, "Brewfest Banquet", { note = "Random banquet reward; not a guaranteed purchase." }),
        Reward(241232, "Brewer's Basic Shoulder Cape", "Cosmetics", nil, "Brewfest Banquet", { note = "Random banquet reward; not a guaranteed purchase." }),
        Reward(249858, "Brewer's Basic Belt", "Cosmetics", nil, "Brewfest Banquet", { note = "Random banquet reward; not a guaranteed purchase." }),
        Reward(241347, "Brewer's Basic Kilt", "Cosmetics", nil, "Brewfest Banquet", { note = "Random banquet reward; not a guaranteed purchase." }),
        Reward(241345, "Brewer's Blue Beret", "Cosmetics", nil, "Brewfest Banquet", { note = "Random banquet reward; not a guaranteed purchase." }),
        Reward(241341, "Brewer's Blue Shoulder Cape", "Cosmetics", nil, "Brewfest Banquet", { note = "Random banquet reward; not a guaranteed purchase." }),
        Reward(249857, "Brewer's Blue Belt", "Cosmetics", nil, "Brewfest Banquet", { note = "Random banquet reward; not a guaranteed purchase." }),
        Reward(241350, "Brewer's Blue Kilt", "Cosmetics", nil, "Brewfest Banquet", { note = "Random banquet reward; not a guaranteed purchase." }),
        Reward(208742, "Renewed Proto-Drake: Brewfest Armor", "Cosmetics", nil, "Coren Direbrew / Keg-Shaped Treasure Chest", { customization = true, note = "Drake armor manuscript; collection status unavailable." }),
        Reward(117379, "Tremendous Tankard O' Terror", "Cosmetics", nil, "Coren Direbrew / Keg-Shaped Treasure Chest"),
        Reward(150922, "Terrific Tankard O' Terror", "Cosmetics", nil, "Coren Direbrew / Keg-Shaped Treasure Chest"),
        Reward(117378, "Direbrew's Bloodied Shanker", "Cosmetics", nil, "Coren Direbrew / Keg-Shaped Treasure Chest"),
        -- Decor
        Reward(nil, "Traditional Brewfest Stein", "Decor", 100, "Holly Twinklebright / Jolli Maxiboom", { decorID = 4157, currencyName = "gold", note = "Gold shop stock is available outside Brewfest too." }),
        Reward(nil, "Brewfest Crate", "Decor", 100, "Holly Twinklebright / Jolli Maxiboom", { decorID = 25675, currencyName = "gold", note = "Gold shop stock is available outside Brewfest too." }),
        Reward(nil, "Hanging Brewfest Wreath", "Decor", 75, "Kay Stouthammer / Fizz Alechux", { decorID = 25674, note = "Seasonal Brewfest stock; also sold at faction festival grounds." }),
        Reward(nil, "Brewfest Fence", "Decor", 50, "Kay Stouthammer / Fizz Alechux", { decorID = 25672, note = "Seasonal Brewfest stock; also sold at faction festival grounds." }),
        Reward(nil, "Brewfest Fencepost", "Decor", 50, "Kay Stouthammer / Fizz Alechux", { decorID = 25673, note = "Seasonal Brewfest stock; also sold at faction festival grounds." }),
        Reward(nil, "Traditional Brewfest Banner", "Decor", 125, "Kay Stouthammer / Fizz Alechux", { decorID = 25666, note = "Seasonal Brewfest stock; also sold at faction festival grounds." }),
    }
end

do
    local catalog = catalogs.hallowsEnd
    catalog.currencyName = "Tricky Treats"
    catalog.currencyShort = "Treats"
    catalog.currencyItemID = 33226
    catalog.hint = "Candy buckets, holiday vendors and Horseman drops. Decor includes crafting and achievements."
    catalog.items = {
        -- Mounts
        Reward(37012, "The Horseman's Reins", "Mounts", nil, "Headless Horseman / Loot-Filled Pumpkin", { note = "Higher chance on the first eligible daily account attempt; additional curses improve that chance." }),
        Reward(247721, "The Headless Horseman's Ghoulish Charger", "Mounts", nil, "Headless Horseman / Loot-Filled Pumpkin", { note = "Rare dungeon reward; first daily account attempt restrictions apply to Arfus, the Ghoulish Charger and drake armor." }),
        -- Pets
        Reward(211271, "Arfus", "Pets", nil, "Headless Horseman / Loot-Filled Pumpkin", { note = "Rare dungeon reward; first daily account attempt restrictions apply to Arfus, the Ghoulish Charger and drake armor." }),
        Reward(33154, "Sinister Squashling", "Pets", 150, "Hallow's End vendors"),
        Reward(71076, "Creepy Crate", "Pets", nil, "Creepy Crate quest line"),
        Reward(70908, "Feline Familiar", "Pets", 150, "Hallow's End vendors"),
        Reward(116801, "Cursed Birman", "Pets", 150, "Hallow's End vendors"),
        Reward(116804, "Widget the Departed", "Pets", 150, "Hallow's End vendors"),
        Reward(151269, "Naxxy", "Pets", 150, "Hallow's End vendors"),
        -- Toys
        Reward(151271, "Horse Head Costume", "Toys", 150, "Hallow's End vendors"),
        Reward(151270, "Horse Tail Costume", "Toys", 150, "Hallow's End vendors"),
        Reward(70722, "Little Wickerman", "Toys", 150, "Hallow's End vendors"),
        Reward(163045, "Headless Horseman's Hearthstone", "Toys", 150, "Hallow's End vendors"),
        Reward(128807, "Coin of Many Faces", "Toys", nil, "Shadowmoon Valley: Isle of Shadows enemies"),
        Reward(128794, "Sack of Spectral Spiders", "Toys", nil, "Arachnis, level 3 Garrison mine", { note = "Enable the Creepy Crawlers Garrison decoration." }),
        -- Cosmetics
        Reward(208680, "Windborne Velocidrake: Hallow's End Armor", "Cosmetics", nil, "Headless Horseman / Loot-Filled Pumpkin", { note = "Rare dungeon reward; first daily account attempt restrictions apply to Arfus, the Ghoulish Charger and drake armor.", customization = true }),
        Reward(33292, "Hallowed Helm", "Cosmetics", 150, "Hallow's End vendors"),
        Reward(208735, "Bucket of Morbid Treats", "Cosmetics", 150, "Hallow's End vendors"),
        Reward(226427, "Patched Harvester's Claw", "Cosmetics", 100, "Hallow's End vendors"),
        Reward(226453, "Patched Harvest Golem's Post", "Cosmetics", 100, "Hallow's End vendors"),
        Reward(226461, "Patched Harvest Golem's Belt", "Cosmetics", nil, "Hallow's End vendors", { costText = "Vendor price: check merchant" }),
        Reward(226458, "Patched Harvest Golem's Boots", "Cosmetics", nil, "Hallow's End vendors", { costText = "Vendor price: check merchant" }),
        Reward(226457, "Patched Harvest Golem's Chest", "Cosmetics", nil, "Hallow's End vendors", { costText = "Vendor price: check merchant" }),
        Reward(226456, "Patched Harvest Golem's Gloves", "Cosmetics", nil, "Hallow's End vendors", { costText = "Vendor price: check merchant" }),
        Reward(226690, "Patched Harvest Golem's Head", "Cosmetics", nil, "Hallow's End vendors", { costText = "Vendor price: check merchant" }),
        Reward(226455, "Patched Harvest Golem's Pants", "Cosmetics", nil, "Hallow's End vendors", { costText = "Vendor price: check merchant" }),
        Reward(226454, "Patched Harvest Golem's Pauldrons", "Cosmetics", nil, "Hallow's End vendors", { costText = "Vendor price: check merchant" }),
        Reward(247715, "The Horseman's Ghoulish Bulwark", "Cosmetics", 100, "Hallow's End vendors"),
        Reward(247706, "The Horseman's Ghoulish Blade", "Cosmetics", 100, "Hallow's End vendors"),
        Reward(247710, "The Horseman's Ghoulish Great Blade", "Cosmetics", 100, "Hallow's End vendors"),
        Reward(230173, "Ensemble: Prowler's Faded Headgear", "Cosmetics", 150, "Hallow's End vendors"),
        Reward(230042, "Prowler's Faded Shoulder Cape", "Cosmetics", 50, "Hallow's End vendors"),
        Reward(139133, "Hat of the First Sister", "Cosmetics", nil, "Under the Crooked Tree / Hag's Belongings"),
        Reward(139134, "Hat of the Second Sister", "Cosmetics", nil, "Under the Crooked Tree / Hag's Belongings"),
        Reward(139135, "Hat of the Third Sister", "Cosmetics", nil, "Under the Crooked Tree / Hag's Belongings"),
        Reward(139136, "Hat of the Youngest Sister", "Cosmetics", nil, "Under the Crooked Tree / Hag's Belongings"),
        Reward(117356, "The Horseman's Sinister Slicer", "Cosmetics", nil, "Headless Horseman / Loot-Filled Pumpkin", { note = "Rare dungeon reward; first daily account attempt restrictions apply to Arfus, the Ghoulish Charger and drake armor." }),
        Reward(117355, "The Horseman's Horrific Hood", "Cosmetics", nil, "Headless Horseman / Loot-Filled Pumpkin", { note = "Rare dungeon reward; first daily account attempt restrictions apply to Arfus, the Ghoulish Charger and drake armor." }),
        Reward(247964, "The Horseman's Ghoulish Helm", "Cosmetics", nil, "Headless Horseman / Loot-Filled Pumpkin", { note = "The collection drops as individual pieces, not a guaranteed ensemble." }),
        Reward(247965, "The Horseman's Ghoulish Mantle", "Cosmetics", nil, "Headless Horseman / Loot-Filled Pumpkin", { note = "The collection drops as individual pieces, not a guaranteed ensemble." }),
        Reward(247972, "The Horseman's Ghoulish Cloak", "Cosmetics", nil, "Headless Horseman / Loot-Filled Pumpkin", { note = "The collection drops as individual pieces, not a guaranteed ensemble." }),
        Reward(247966, "The Horseman's Ghoulish Breastplate", "Cosmetics", nil, "Headless Horseman / Loot-Filled Pumpkin", { note = "The collection drops as individual pieces, not a guaranteed ensemble." }),
        Reward(247967, "The Horseman's Ghoulish Cinch", "Cosmetics", nil, "Headless Horseman / Loot-Filled Pumpkin", { note = "The collection drops as individual pieces, not a guaranteed ensemble." }),
        Reward(247968, "The Horseman's Ghoulish Greaves", "Cosmetics", nil, "Headless Horseman / Loot-Filled Pumpkin", { note = "The collection drops as individual pieces, not a guaranteed ensemble." }),
        Reward(250708, "The Horseman's Ghoulish Cowl", "Cosmetics", nil, "Headless Horseman / Loot-Filled Pumpkin", { note = "The collection drops as individual pieces, not a guaranteed ensemble." }),
        Reward(247971, "The Horseman's Ghoulish Grips", "Cosmetics", nil, "Headless Horseman / Loot-Filled Pumpkin", { note = "The collection drops as individual pieces, not a guaranteed ensemble." }),
        Reward(247969, "The Horseman's Ghoulish Treads", "Cosmetics", nil, "Headless Horseman / Loot-Filled Pumpkin", { note = "The collection drops as individual pieces, not a guaranteed ensemble." }),
        -- Decor
        Reward(nil, "Apple Bobbing Bucket", "Decor", nil, "Crafting: Technique: Apple Bobbing Bucket", { note = "Commission from an Inscription crafter; recipe is seasonal.", decorID = 26015 }),
        Reward(nil, "Spidery Witch Hat", "Decor", nil, "Crafting: Pattern: Spidery Witch Hat", { note = "Commission from a Tailor; recipe is seasonal.", decorID = 26017 }),
        Reward(nil, "Scarecrow Pepe", "Decor", nil, "Achievement: A Frightening Friend", { decorID = 26013 }),
        Reward(nil, "Horrific Head of the Horseman", "Decor", nil, "First daily Horseman reward / holiday decor vendor", { decorID = 26054 }),
        Reward(nil, "Buckled Witch Hat", "Decor", nil, "Holly Twinklebright / Jolli Maxiboom", { currencyName = "gold", note = "Permanent neighborhood gold shops; check merchant price.", decorID = 26020 }),
        Reward(nil, "Candlelit Smiling Jack-o'-Lantern", "Decor", nil, "Holly Twinklebright / Jolli Maxiboom", { currencyName = "gold", note = "Permanent neighborhood gold shops; check merchant price.", decorID = 26010 }),
        Reward(nil, "Elaborate Heartsbane Doom Catcher", "Decor", nil, "Holly Twinklebright / Jolli Maxiboom", { currencyName = "gold", note = "Permanent neighborhood gold shops; check merchant price.", decorID = 26887 }),
        Reward(nil, "Enchanted Hallow's End Candle", "Decor", nil, "Holly Twinklebright / Jolli Maxiboom", { currencyName = "gold", note = "Permanent neighborhood gold shops; check merchant price.", decorID = 26050 }),
        Reward(nil, "Eternally Powered Glowskull", "Decor", nil, "Holly Twinklebright / Jolli Maxiboom", { currencyName = "gold", note = "Permanent neighborhood gold shops; check merchant price.", decorID = 26018 }),
        Reward(nil, "Heartsbane Candle", "Decor", nil, "Holly Twinklebright / Jolli Maxiboom", { currencyName = "gold", note = "Permanent neighborhood gold shops; check merchant price.", decorID = 26889 }),
        Reward(nil, "Heartsbane Doom Catcher", "Decor", nil, "Holly Twinklebright / Jolli Maxiboom", { currencyName = "gold", note = "Permanent neighborhood gold shops; check merchant price.", decorID = 26888 }),
        Reward(nil, "Heartsbane Ritual Markings", "Decor", nil, "Holly Twinklebright / Jolli Maxiboom", { currencyName = "gold", note = "Permanent neighborhood gold shops; check merchant price.", decorID = 26882 }),
        Reward(nil, "Ominous Heartsbane Banner", "Decor", nil, "Holly Twinklebright / Jolli Maxiboom", { currencyName = "gold", note = "Permanent neighborhood gold shops; check merchant price.", decorID = 26886 }),
        Reward(nil, "Unlit Smiling Jack-o'-Lantern", "Decor", nil, "Holly Twinklebright / Jolli Maxiboom", { currencyName = "gold", note = "Permanent neighborhood gold shops; check merchant price.", decorID = 26051 }),
        Reward(nil, "Ominous Heartsbane Shrine", "Decor", nil, "Holly Twinklebright / Jolli Maxiboom", { currencyName = "gold", note = "Permanent neighborhood gold shops; check merchant price.", decorID = 26885 }),
        Reward(nil, "Simple Hallow's End Candle", "Decor", nil, "Holly Twinklebright / Jolli Maxiboom", { currencyName = "gold", note = "Permanent neighborhood gold shops; check merchant price.", decorID = 26009 }),
        Reward(nil, "Candlelit Ogre Jack-o'-Lantern", "Decor", nil, "Cordula Wolfgang / Spew Gutstout", { note = "Seasonal neighborhood stock; check the current Tricky Treat price.", decorID = 26012 }),
        Reward(nil, "Candlelit Shrieking Jack-o'-Lantern", "Decor", nil, "Cordula Wolfgang / Spew Gutstout", { note = "Seasonal neighborhood stock; check the current Tricky Treat price.", decorID = 26011 }),
        Reward(nil, "Elaborate Heartsbane Ritual Markings", "Decor", nil, "Cordula Wolfgang / Spew Gutstout", { note = "Seasonal neighborhood stock; check the current Tricky Treat price.", decorID = 26881 }),
        Reward(nil, "Filled Candy Bucket", "Decor", nil, "Cordula Wolfgang / Spew Gutstout", { note = "Seasonal neighborhood stock; check the current Tricky Treat price.", decorID = 26016 }),
        Reward(nil, "Heartsbane Banner", "Decor", nil, "Cordula Wolfgang / Spew Gutstout", { note = "Seasonal neighborhood stock; check the current Tricky Treat price.", decorID = 26884 }),
        Reward(nil, "Heartsbane Stone Circle", "Decor", nil, "Cordula Wolfgang / Spew Gutstout", { note = "Seasonal neighborhood stock; check the current Tricky Treat price.", decorID = 26883 }),
        Reward(nil, "Looming Heartsbane Effigy", "Decor", nil, "Cordula Wolfgang / Spew Gutstout", { note = "Seasonal neighborhood stock; check the current Tricky Treat price.", decorID = 26880 }),
        Reward(nil, "Spooky Scarecrow", "Decor", nil, "Cordula Wolfgang / Spew Gutstout", { note = "Seasonal neighborhood stock; check the current Tricky Treat price.", decorID = 26019 }),
        Reward(nil, "Unlit Ogre Jack-o'-Lantern", "Decor", nil, "Cordula Wolfgang / Spew Gutstout", { note = "Seasonal neighborhood stock; check the current Tricky Treat price.", decorID = 26053 }),
        Reward(nil, "Unlit Shrieking Jack-o'-Lantern", "Decor", nil, "Cordula Wolfgang / Spew Gutstout", { note = "Seasonal neighborhood stock; check the current Tricky Treat price.", decorID = 26052 }),
    }
end

do
    local catalog = catalogs.pilgrimsBounty
    catalog.hint = "Cooking quests and achievements; backpacks, pets and the permanent Turkey Shooter are collectible."
    catalog.items = {
        -- Pets
        Reward(nil, "Plump Turkey", "Pets", nil, "Achievement: Pilgrim", { creatureID = 32818, icon = "Interface\\Icons\\INV_Box_PetCarrier_01" }),
        Reward(116403, "Frightened Bush Chicken", "Pets", nil, "Pilgrim's Bounty cooking dailies / reward satchel", { note = "Daily clothing rewards and random satchel rewards; no guaranteed rare drop." }),
        -- Toys
        Reward(116400, "Silver-Plated Turkey Shooter", "Toys", nil, "Pilgrim's Bounty cooking dailies / reward satchel", { note = "Daily clothing rewards and random satchel rewards; no guaranteed rare drop." }),
        -- Cosmetics
        Reward(46723, "Pilgrim's Hat", "Cosmetics", nil, "Pilgrim's Bounty cooking dailies / reward satchel", { note = "Daily clothing rewards and random satchel rewards; no guaranteed rare drop." }),
        Reward(116401, "Fine Pilgrim's Hat", "Cosmetics", nil, "Pilgrim's Bounty cooking dailies / reward satchel", { note = "Daily clothing rewards and random satchel rewards; no guaranteed rare drop." }),
        Reward(46800, "Pilgrim's Attire", "Cosmetics", nil, "Pilgrim's Bounty cooking dailies / reward satchel", { note = "Daily clothing rewards and random satchel rewards; no guaranteed rare drop." }),
        Reward(44785, "Pilgrim's Dress", "Cosmetics", nil, "Pilgrim's Bounty cooking dailies / reward satchel", { note = "Daily clothing rewards and random satchel rewards; no guaranteed rare drop." }),
        Reward(46824, "Pilgrim's Robe", "Cosmetics", nil, "Pilgrim's Bounty cooking dailies / reward satchel", { note = "Daily clothing rewards and random satchel rewards; no guaranteed rare drop." }),
        Reward(44788, "Pilgrim's Boots", "Cosmetics", nil, "Pilgrim's Bounty cooking dailies / reward satchel", { note = "Daily clothing rewards and random satchel rewards; no guaranteed rare drop." }),
        Reward(248716, "Green Bountiful Backpack", "Cosmetics", nil, "Pilgrim's Bounty cooking dailies / reward satchel", { note = "Daily clothing rewards and random satchel rewards; no guaranteed rare drop." }),
        Reward(248718, "Purple Bountiful Backpack", "Cosmetics", nil, "Pilgrim's Bounty cooking dailies / reward satchel", { note = "Daily clothing rewards and random satchel rewards; no guaranteed rare drop." }),
        Reward(248717, "Orange Bountiful Backpack", "Cosmetics", nil, "Pilgrim's Bounty cooking dailies / reward satchel", { note = "Daily clothing rewards and random satchel rewards; no guaranteed rare drop." }),
        Reward(248719, "White Bountiful Backpack", "Cosmetics", nil, "Pilgrim's Bounty cooking dailies / reward satchel", { note = "Daily clothing rewards and random satchel rewards; no guaranteed rare drop." }),
        Reward(189705, "Turkey Soul", "Cosmetics", nil, "Night Fae: Spirit of Sharing, then one more helping of every dish", { customization = true, note = "Permanent Night Fae Crittershape unlock; status unavailable." }),
    }
end

do
    local catalog = catalogs.winterVeil
    catalog.hint = "Gifts open December 25; older gifts, vendors, Greench dailies and Draenor activities have distinct sources."
    catalog.items = {
        -- Mounts
        Reward(128671, "Minion of Grumpus", "Mounts", nil, "Savage Gift, Izzy Hollyfizzle (Draenor Garrison)", { note = "A 5 Merry Supplies gift has a rare mount chance; the purchase does not guarantee the mount." }),
        -- Pets
        Reward(34425, "Clockwork Rocket Bot", "Pets", nil, "Greench daily / Stolen Present"),
        Reward(178533, "Shaking Pet Carrier", "Pets", nil, "Greench daily / Stolen Present"),
        Reward(245544, "Tiny Snow Buddy", "Pets", nil, "Greench daily / Stolen Present", { note = "Introduced in 2025; check 2026 gift / Stolen Present availability when Winter Veil begins." }),
        Reward(21301, "Green Helper Box", "Pets", nil, "Gaily Wrapped Present under the tree", { note = "Available from December 25; random pet inside. The learned pet remains collected." }),
        Reward(21308, "Jingling Bell", "Pets", nil, "Gaily Wrapped Present under the tree", { note = "Available from December 25; random pet inside. The learned pet remains collected." }),
        Reward(nil, "Grumpling", "Pets", nil, "Snow piles in the Draenor Winter Veil daily area", { creatureID = 97229, icon = "Interface\\Icons\\INV_Box_PetCarrier_01" }),
        Reward(73797, "Lump of Coal", "Pets", nil, "Greench daily / Stolen Present"),
        Reward(nil, "Grunch", "Pets", nil, "Greench daily / Stolen Present", { creatureID = 233564, icon = "Interface\\Icons\\INV_Box_PetCarrier_01" }),
        Reward(21309, "Snowman Kit", "Pets", nil, "Gaily Wrapped Present under the tree", { note = "Available from December 25; random pet inside. The learned pet remains collected." }),
        Reward(nil, "Globe Yeti", "Pets", nil, "Wild capture inside capital-city snow globes", { creatureID = 128156, icon = "Interface\\Icons\\INV_Box_PetCarrier_01" }),
        Reward(nil, "Portentous Present", "Pets", nil, "Greench daily / Stolen Present", { creatureID = 233965, icon = "Interface\\Icons\\INV_Box_PetCarrier_01" }),
        Reward(21305, "Red Helper Box", "Pets", nil, "Gaily Wrapped Present under the tree", { note = "Available from December 25; random pet inside. The learned pet remains collected." }),
        Reward(nil, "Rotten Little Helper", "Pets", nil, "Greench daily / Stolen Present", { creatureID = 73741, icon = "Interface\\Icons\\INV_Box_PetCarrier_01" }),
        -- Toys
        Reward(46725, "Red Rider Air Rifle", "Toys", nil, "Toy vendors; some also drop from Stolen Present", { note = "Vendor and original gift footballs have different Toy Box entries." }),
        Reward(104324, "Foot Ball", "Toys", nil, "Toy vendors; some also drop from Stolen Present", { note = "Vendor and original gift footballs have different Toy Box entries." }),
        Reward(104323, "The Swineskin", "Toys", nil, "Toy vendors; some also drop from Stolen Present", { note = "Vendor and original gift footballs have different Toy Box entries." }),
        Reward(37710, "Crashin' Thrashin' Racer Controller", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(46709, "MiniZep Controller", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(104318, "Crashin' Thrashin' Flyer Controller", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(116763, "Crashin' Thrashin' Shredder Controller", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(108632, "Crashin' Thrashin' Flamer Controller", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(128636, "Endothermic Blaster", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(151349, "Toy Weapon Set", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(151348, "Toy Weapon Set", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(162643, "Toy Armor Set", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(162642, "Toy Armor Set", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(187422, "Rockin' Rollin' Racer Customizer 19.9.3", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(191925, "Falling Star Flinger", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(191937, "Falling Star Catcher", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(210656, "Winter Veil Socks", "Toys", nil, "Greench daily / Stolen Present", { note = "Reusable Winter Veil gift toy, not an equipped transmog item." }),
        Reward(218310, "Box of Puntables", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(218308, "Winter Veil Cracker", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(162973, "Greatfather Winter's Hearthstone", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(151343, "Hearthstation", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(151344, "Hearthstation", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(139337, "Disposable Winter Veil Suits", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(128776, "Red Wooden Sled", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(54438, "Tiny Blue Ragdoll", "Toys", nil, "Toy vendors; some also drop from Stolen Present", { note = "Vendor and original gift footballs have different Toy Box entries." }),
        Reward(54437, "Tiny Green Ragdoll", "Toys", nil, "Toy vendors; some also drop from Stolen Present", { note = "Vendor and original gift footballs have different Toy Box entries." }),
        Reward(54343, "Blue Crashin' Thrashin' Racer Controller", "Toys", nil, "Toy vendors; some also drop from Stolen Present", { note = "Vendor and original gift footballs have different Toy Box entries." }),
        Reward(45057, "Wind-Up Train Wrecker", "Toys", nil, "Toy vendors; some also drop from Stolen Present", { note = "Vendor and original gift footballs have different Toy Box entries." }),
        Reward(44606, "Toy Train Set", "Toys", nil, "Toy vendors; some also drop from Stolen Present", { note = "Vendor and original gift footballs have different Toy Box entries." }),
        Reward(116692, "Fuzzy Green Lounge Cushion", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(116689, "Pineapple Lounge Cushion", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(116456, "Scroll of Storytelling", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(209859, "Festive Trans-Dimensional Bird Whistle", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(108635, "Crashin' Thrashin' Killdozer Controller", "Toys", 5, "Izzy Hollyfizzle (Draenor Garrison)", { currencyName = "Merry Supplies" }),
        Reward(172219, "Wild Holly", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(17712, "Winter Veil Disguise Kit", "Toys", nil, "Mailed after the Greench holiday quest line"),
        Reward(90888, "Special Edition Foot Ball", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(188680, "Winter Veil Chorus Book", "Toys", nil, "Smokywood Pastures vendors; check gold price", { costText = "Vendor price: check merchant" }),
        Reward(172223, "Crashin' Thrashin' Battleship", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(172222, "Crashin' Thrashin' Juggernaught", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(178530, "Wreath-A-Rang", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(208825, "Junior Timekeeper's Racing Belt", "Toys", nil, "Greench daily / Stolen Present", { note = "Reusable Winter Veil gift toy, not an equipped transmog item." }),
        Reward(116691, "Zhevra Lounge Cushion", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(116690, "Safari Lounge Cushion", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(90883, "The Pigskin", "Toys", nil, "Greench daily / Stolen Present"),
        Reward(243304, "Jubilant Snowman Costume", "Toys", nil, "Greench daily / Stolen Present", { note = "Introduced in 2025; check 2026 gift / Stolen Present availability when Winter Veil begins." }),
        Reward(245580, "Rolling Snowball", "Toys", nil, "Greench daily / Stolen Present", { note = "Introduced in 2025; check 2026 gift / Stolen Present availability when Winter Veil begins." }),
        -- Cosmetics
        Reward(70923, "Gaudy Winter Veil Sweater", "Cosmetics", nil, "Smokywood Pastures vendors; check gold price", { costText = "Vendor price: check merchant" }),
        Reward(210432, "Highland Drake: Winter Veil Armor", "Cosmetics", nil, "Greench daily / Stolen Present", { customization = true }),
        Reward(139300, "Finely-Tailored Green Holiday Hat", "Cosmetics", nil, "Holiday hat drops from eligible dungeon / raid bosses"),
        Reward(139299, "Finely-Tailored Red Holiday Hat", "Cosmetics", nil, "Holiday hat drops from eligible dungeon / raid bosses"),
        Reward(21525, "Green Winter Hat", "Cosmetics", nil, "Holiday hat drops from eligible dungeon / raid bosses"),
        Reward(21524, "Red Winter Hat", "Cosmetics", nil, "Holiday hat drops from eligible dungeon / raid bosses"),
        Reward(234399, "Festive Red Holiday Belt", "Cosmetics", nil, "Smokywood Pastures vendors; check gold price", { costText = "Vendor price: check merchant" }),
        Reward(174865, "A Tiny Winter Hat", "Cosmetics", nil, "Pepe by the Ironforge or Orgrimmar holiday tree", { customization = true }),
        Reward(116448, "Warm Red Woolen Socks", "Cosmetics", nil, "Carefully Wrapped Present under the tree"),
        Reward(116451, "Warm Blue Woolen Socks", "Cosmetics", nil, "Carefully Wrapped Present under the tree"),
        Reward(116450, "Warm Green Woolen Socks", "Cosmetics", nil, "Carefully Wrapped Present under the tree"),
        Reward(234400, "Festive Red Holiday Coat", "Cosmetics", nil, "Smokywood Pastures vendors; check gold price", { costText = "Vendor price: check merchant" }),
        Reward(234402, "Festive Red Holiday Pants", "Cosmetics", nil, "Smokywood Pastures vendors; check gold price", { costText = "Vendor price: check merchant" }),
        Reward(234404, "Festive Red Holiday Shorts", "Cosmetics", nil, "Smokywood Pastures vendors; check gold price", { costText = "Vendor price: check merchant" }),
        Reward(234406, "Festive Red Holiday Boots", "Cosmetics", nil, "Smokywood Pastures vendors; check gold price", { costText = "Vendor price: check merchant" }),
        Reward(234401, "Festive Green Holiday Coat", "Cosmetics", nil, "Smokywood Pastures vendors; check gold price", { costText = "Vendor price: check merchant" }),
        Reward(234398, "Festive Green Holiday Belt", "Cosmetics", nil, "Smokywood Pastures vendors; check gold price", { costText = "Vendor price: check merchant" }),
        Reward(234403, "Festive Green Holiday Pants", "Cosmetics", nil, "Smokywood Pastures vendors; check gold price", { costText = "Vendor price: check merchant" }),
        Reward(234405, "Festive Green Holiday Shorts", "Cosmetics", nil, "Smokywood Pastures vendors; check gold price", { costText = "Vendor price: check merchant" }),
        Reward(234407, "Festive Green Holiday Boots", "Cosmetics", nil, "Smokywood Pastures vendors; check gold price", { costText = "Vendor price: check merchant" }),
        Reward(234593, "Festive Green Holiday Vest", "Cosmetics", nil, "Smokywood Pastures vendors; check gold price", { costText = "Vendor price: check merchant" }),
        Reward(234594, "Festive Red Holiday Vest", "Cosmetics", nil, "Smokywood Pastures vendors; check gold price", { costText = "Vendor price: check merchant" }),
        Reward(234597, "Festive Green Holiday Shirt", "Cosmetics", nil, "Smokywood Pastures vendors; check gold price", { costText = "Vendor price: check merchant" }),
        Reward(234596, "Festive Green Holiday Sweater", "Cosmetics", nil, "Smokywood Pastures vendors; check gold price", { costText = "Vendor price: check merchant" }),
        Reward(234598, "Festive Red Holiday Shirt", "Cosmetics", nil, "Smokywood Pastures vendors; check gold price", { costText = "Vendor price: check merchant" }),
        Reward(234595, "Festive Red Holiday Sweater", "Cosmetics", nil, "Smokywood Pastures vendors; check gold price", { costText = "Vendor price: check merchant" }),
        Reward(151790, "Red Winter Clothes", "Cosmetics", nil, "Tailoring: holiday clothing recipes"),
        Reward(151792, "Green Winter Clothes", "Cosmetics", nil, "Tailoring: holiday clothing recipes"),
        Reward(187560, "Rockin' Rollin' Racer Pack", "Cosmetics", nil, "Winter Veil gifts / Stolen Present", { customization = true, note = "Unlocks the Dirt Devil and Havac racer models for the existing racer toy; not another toy." }),
        Reward(34086, "Winter Boots", "Cosmetics", nil, "Leatherworking: Pattern: Winter Boots"),
        Reward(17721, "Gloves of the Greatfather", "Cosmetics", nil, "Leatherworking: seasonal pattern"),
        Reward(17723, "Green Holiday Shirt", "Cosmetics", nil, "Tailoring: seasonal pattern"),
        Reward(118572, "Illusion: Flames of Ragnaros", "Cosmetics", nil, "Greench daily / Stolen Present", { customization = true, note = "Weapon enchant illusion; collection status unavailable." }),
        Reward(128649, "Illusion: Winter's Grasp", "Cosmetics", nil, "Smokywood Pastures Special Gift / Stolen Present", { customization = true, note = "Weapon enchant illusion; collection status unavailable." }),
    }
end

do
    local catalog = catalogs.dayOfTheDead
    catalog.currencyName = "gold"
    catalog.currencyShort = "gold"
    catalog.hint = "Chapman at capital graveyards; The Grateful Dead rewards the Macabre Marionette."
    catalog.gold = true
    catalog.destination = { name = "Chapman / neutral graveyard", location = "Northrend Dalaran graveyard, 34.6, 38.6", waypoint = { mapID = 125, x = 0.346, y = 0.386 } }
    catalog.items = {
        -- Pets
        Reward(46831, "Macabre Marionette", "Pets", nil, "Quest: The Grateful Dead", { note = "Bring Simple Flour and Ice Cold Milk to craft Bread of the Dead. Newer races can use a neutral graveyard." }),
        -- Toys
        Reward(116856, "\"Blooming Rose\" Contender's Costume", "Toys", 100, "Chapman at capital-city graveyards"),
        Reward(116888, "\"Night Demon\" Contender's Costume", "Toys", 100, "Chapman at capital-city graveyards"),
        Reward(116889, "\"Purple Phantom\" Contender's Costume", "Toys", 100, "Chapman at capital-city graveyards"),
        Reward(116890, "\"Santo's Sun\" Contender's Costume", "Toys", 100, "Chapman at capital-city graveyards"),
        Reward(116891, "\"Snowy Owl\" Contender's Costume", "Toys", 100, "Chapman at capital-city graveyards"),
        -- Cosmetics
        Reward(208859, "Cliffside Wylderdrake: Day of the Dead Armor", "Cosmetics", 50000, "Chapman at capital-city graveyards", { customization = true }),
        Reward(46861, "Bouquet of Orange Marigolds", "Cosmetics", 1, "Chapman at capital-city graveyards"),
        Reward(46860, "Whimsical Skull Mask", "Cosmetics", 100, "Chapman at capital-city graveyards"),
        Reward(246184, "Heartblossom Crown of the Dead", "Cosmetics", 100, "Chapman at capital-city graveyards"),
        Reward(246186, "Lotus Crown of the Dead", "Cosmetics", 100, "Chapman at capital-city graveyards"),
        Reward(246188, "Marigold Crown of the Dead", "Cosmetics", 100, "Chapman at capital-city graveyards"),
        Reward(246185, "Orchid Crown of the Dead", "Cosmetics", 100, "Chapman at capital-city graveyards"),
        Reward(246187, "Starflower Crown of the Dead", "Cosmetics", 100, "Chapman at capital-city graveyards"),
        Reward(246183, "Heartblossom Deathmask", "Cosmetics", 100, "Chapman at capital-city graveyards"),
        Reward(246179, "Lotus Deathmask", "Cosmetics", 100, "Chapman at capital-city graveyards"),
        Reward(246180, "Marigold Deathmask", "Cosmetics", 100, "Chapman at capital-city graveyards"),
        Reward(246182, "Orchid Deathmask", "Cosmetics", 100, "Chapman at capital-city graveyards"),
        Reward(246181, "Starflower Deathmask", "Cosmetics", 100, "Chapman at capital-city graveyards"),
        Reward(246158, "Heartblossom Remembrance Veil", "Cosmetics", 100, "Chapman at capital-city graveyards"),
        Reward(246156, "Lotus Remembrance Veil", "Cosmetics", 100, "Chapman at capital-city graveyards"),
        Reward(246154, "Marigold Remembrance Veil", "Cosmetics", 100, "Chapman at capital-city graveyards"),
        Reward(246157, "Orchid Remembrance Veil", "Cosmetics", 100, "Chapman at capital-city graveyards"),
        Reward(246155, "Starflower Remembrance Veil", "Cosmetics", 100, "Chapman at capital-city graveyards"),
    }
end

do
    local catalog = catalogs.piratesDay
    catalog.currencyName = "gold"
    catalog.currencyShort = "gold"
    catalog.hint = "Booty Bay: DeMeza, Edward Techt and Ol' Eary. Pirate disguises are temporary."
    catalog.gold = true
    catalog.items = {
        -- Toys
        Reward(138415, "Slightly-Chewed Insult Book", "Toys", nil, "Guaranteed drop: Ol' Eary"),
        Reward(150547, "Jolly Roger", "Toys", 10, "Edward Techt, Wild Shore", { reputation = "Avast Ye, Admiral! achievement" }),
        -- Cosmetics
        Reward(217373, "Frenzied Hat of the Dark Depths", "Cosmetics", 1000, "Dread Captain DeMeza"),
        Reward(280333, "Pirate's Eyepatch", "Cosmetics", 1000, "Dread Captain DeMeza"),
        Reward(208858, "Highland Drake: Pirates' Day Armor", "Cosmetics", 50000, "Dread Captain DeMeza", { customization = true }),
    }
end

do
    local catalog = catalogs.trialOfStyle
    catalog.currencyName = "Trial of Style Tokens"
    catalog.currencyShort = "Tokens"
    catalog.currencyItemID = 151134
    catalog.hint = "Queue with a city transmogrifier. Armor restrictions and the winner-only shirt apply."
    catalog.destination = { name = "Diveera, transmogrifier", location = "Silvermoon City, 52.8, 57.5", waypoint = { mapID = 2393, x = 0.528, y = 0.575 } }
    catalog.items = {
        -- Cosmetics
        Reward(262821, "Sepia Dunecloth Skirt", "Cosmetics", 25, "Trial of Style merchant / city transmogrifier"),
        Reward(262839, "Sepia Dunecloth Belt", "Cosmetics", 15, "Trial of Style merchant / city transmogrifier"),
        Reward(262857, "Sepia Dunecloth Vest", "Cosmetics", 25, "Trial of Style merchant / city transmogrifier"),
        Reward(260415, "Silver Chainkini", "Cosmetics", 50, "Trial of Style merchant / city transmogrifier"),
        Reward(242457, "Ensemble: Sepia Sweatsuit", "Cosmetics", 60, "Trial of Style merchant / city transmogrifier"),
        Reward(151116, "Fashionable Undershirt", "Cosmetics", 1, "Trial of Style merchant / city transmogrifier", { reputation = "Stylish! buff from winning first place" }),
        Reward(190686, "Anetheron's Edge", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(202301, "Focalized Mana Accelerator", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(202295, "Anointed Crusader's Claymore", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(202297, "Jade Arcus", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(202300, "Zealot's Prayer Staff", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(202308, "Alley Skulker's Bandana", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(202303, "Crimson Beanie", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(202306, "Dread Captain's Chapeau", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(202305, "Stevedore's Skullcap", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(202298, "Trader's Bicorne", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(202307, "Well-Worn Tricorne", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(230166, "Ensemble: Prowler's Sepia Headgear", "Cosmetics", 60, "Trial of Style merchant / city transmogrifier"),
        Reward(189870, "Arcanofire Wrap", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(190429, "Clasp of Ursine Rage", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(190544, "Ultramafic Girdle", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(190858, "Girdle of Chilled Embers", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(190673, "Waistguard of the Infernal Eye", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(190064, "Ymirjar Berserker's Girdle", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(190803, "Lost Acolyte's Boots", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(188237, "Conjuror's Slippers", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(188249, "Freezing Footguards", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(188236, "Patroller's Footwear", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(188248, "Searing Stompers", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(188243, "Shadow-Stitched Stalkers", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(190202, "Scoundrel's Missing Boots", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(190697, "Boots of a Broken World", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(190167, "Vault Stalker's Greaves", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(237257, "Banded Grassy War Legwraps", "Cosmetics", 15, "Trial of Style merchant / city transmogrifier"),
        Reward(237256, "Banded Crimson War Legwraps", "Cosmetics", 15, "Trial of Style merchant / city transmogrifier"),
        Reward(237255, "Banded Midnight War Legwraps", "Cosmetics", 15, "Trial of Style merchant / city transmogrifier"),
        Reward(237252, "Banded Deep War Legwraps", "Cosmetics", 15, "Trial of Style merchant / city transmogrifier"),
        Reward(237251, "Banded Camo War Legwraps", "Cosmetics", 15, "Trial of Style merchant / city transmogrifier"),
        Reward(237249, "Banded Lively War Legwraps", "Cosmetics", 15, "Trial of Style merchant / city transmogrifier"),
        Reward(237242, "Banded Snowy War Legwraps", "Cosmetics", 15, "Trial of Style merchant / city transmogrifier"),
        Reward(233154, "Banded Sepia War Wraps", "Cosmetics", 25, "Trial of Style merchant / city transmogrifier"),
        Reward(213437, "Duelist's Marble Doublet", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(213434, "Duelist's Royal Doublet", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(213432, "Duelist's Cedar Doublet", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(213433, "Duelist's Ivy Doublet", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(213435, "Duelist's Crimson Doublet", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(213430, "Duelist's Midnight Doublet", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(213431, "Duelist's Navy Doublet", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(213441, "Earth Mother's Sepia Gloves", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(213518, "Classic Sepia Tabard", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(212626, "Dueler's Sepia Shoulder Cape", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(230035, "Prowler's Sepia Shoulder Cape", "Cosmetics", 25, "Trial of Style merchant / city transmogrifier"),
        Reward(252712, "Sepia Winter Toque", "Cosmetics", 25, "Trial of Style merchant / city transmogrifier"),
        Reward(257972, "Ensemble: Sorcerer's Sepia Garb", "Cosmetics", 60, "Trial of Style merchant / city transmogrifier"),
        Reward(202296, "Deathmantle Ripper", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(202304, "Green Beanie", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(235021, "Vigilante's Sepia Mask", "Cosmetics", 25, "Trial of Style merchant / city transmogrifier"),
        Reward(190888, "Embrace of the Great Dark Beyond", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(188244, "Virulent Gravetreaders", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(190830, "Mad Thief's Boots", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(237254, "Banded Azure War Legwraps", "Cosmetics", 15, "Trial of Style merchant / city transmogrifier"),
        Reward(237253, "Banded Cloudy War Legwraps", "Cosmetics", 15, "Trial of Style merchant / city transmogrifier"),
        Reward(237250, "Banded Brick War Legwraps", "Cosmetics", 15, "Trial of Style merchant / city transmogrifier"),
        Reward(237248, "Banded Faded War Legwraps", "Cosmetics", 15, "Trial of Style merchant / city transmogrifier"),
        Reward(237247, "Banded Carrot War Legwraps", "Cosmetics", 15, "Trial of Style merchant / city transmogrifier"),
        Reward(237246, "Banded Rosy War Legwraps", "Cosmetics", 15, "Trial of Style merchant / city transmogrifier"),
        Reward(237245, "Banded Plum War Legwraps", "Cosmetics", 15, "Trial of Style merchant / city transmogrifier"),
        Reward(237244, "Banded Violet War Legwraps", "Cosmetics", 15, "Trial of Style merchant / city transmogrifier"),
        Reward(237243, "Banded Aquatic War Legwraps", "Cosmetics", 15, "Trial of Style merchant / city transmogrifier"),
        Reward(237241, "Banded Sunny War Legwraps", "Cosmetics", 15, "Trial of Style merchant / city transmogrifier"),
        Reward(237240, "Banded Sepia War Legwraps", "Cosmetics", 15, "Trial of Style merchant / city transmogrifier"),
        Reward(233171, "Banded Sepia War Slippers", "Cosmetics", 15, "Trial of Style merchant / city transmogrifier"),
        Reward(210850, "Trader's Sepia Sarong", "Cosmetics", nil, "Trial of Style merchant / city transmogrifier", { costText = "Vendor price: check merchant" }),
        Reward(233137, "Long Sepia War Skirt and Leg Wraps", "Cosmetics", 50, "Trial of Style merchant / city transmogrifier"),
        Reward(233120, "Short Sepia War Skirt and Leg Wraps", "Cosmetics", 50, "Trial of Style merchant / city transmogrifier"),
        Reward(233098, "Long Sepia War Skirt", "Cosmetics", 25, "Trial of Style merchant / city transmogrifier"),
        Reward(233081, "Short Sepia War Skirt", "Cosmetics", 25, "Trial of Style merchant / city transmogrifier"),
        Reward(151117, "Ensemble: Mana-Etched Regalia", "Cosmetics", 60, "Trial of Style merchant / city transmogrifier", { note = "Requires a character able to learn the ensemble's armor type." }),
        Reward(157573, "Ensemble: Mindwrack Raiment", "Cosmetics", 60, "Trial of Style merchant / city transmogrifier", { note = "Requires a character able to learn the ensemble's armor type." }),
        Reward(168058, "Ensemble: Tranquil Spiritbind Regalia", "Cosmetics", 60, "Trial of Style merchant / city transmogrifier", { note = "Requires a character able to learn the ensemble's armor type." }),
        Reward(151118, "Ensemble: Obsidian Prowler's Garb", "Cosmetics", 60, "Trial of Style merchant / city transmogrifier", { note = "Requires a character able to learn the ensemble's armor type." }),
        Reward(168059, "Ensemble: Restless Dreambound Battlegear", "Cosmetics", 60, "Trial of Style merchant / city transmogrifier", { note = "Requires a character able to learn the ensemble's armor type." }),
        Reward(157574, "Ensemble: Tundraspite Armor", "Cosmetics", 60, "Trial of Style merchant / city transmogrifier", { note = "Requires a character able to learn the ensemble's armor type." }),
        Reward(168060, "Ensemble: Chainmail of the Timeless Hunt", "Cosmetics", 60, "Trial of Style merchant / city transmogrifier", { note = "Requires a character able to learn the ensemble's armor type." }),
        Reward(157576, "Ensemble: Crimson Sentinel Garb", "Cosmetics", 60, "Trial of Style merchant / city transmogrifier", { note = "Requires a character able to learn the ensemble's armor type." }),
        Reward(151119, "Ensemble: Der'izu Armor", "Cosmetics", 60, "Trial of Style merchant / city transmogrifier", { note = "Requires a character able to learn the ensemble's armor type." }),
        Reward(168061, "Ensemble: Amaranthine Path Armor", "Cosmetics", 60, "Trial of Style merchant / city transmogrifier", { note = "Requires a character able to learn the ensemble's armor type." }),
        Reward(157577, "Ensemble: Goldspine Plate", "Cosmetics", 60, "Trial of Style merchant / city transmogrifier", { note = "Requires a character able to learn the ensemble's armor type." }),
        Reward(151120, "Ensemble: Righteous Battleplate", "Cosmetics", 60, "Trial of Style merchant / city transmogrifier", { note = "Requires a character able to learn the ensemble's armor type." }),
    }
end

do
    local catalog = catalogs.darkmoonFaire
    catalog.currencyID = 515
    catalog.currencyName = "Darkmoon Prize Tickets"
    catalog.currencyShort = "Tickets"
    catalog.hint = "Island vendors, games, achievements, pet battles and fishing have separate reward sources."
    catalog.items = {
        -- Mounts
        Reward(142398, "Darkwater Skate", "Mounts", 500, "Galissa Sundew", { currencyName = "Darkmoon Daggermaw" }),
        Reward(153485, "Darkmoon Dirigible", "Mounts", 1000, "Lhara"),
        Reward(73766, "Darkmoon Dancing Bear", "Mounts", 180, "Lhara"),
        Reward(72140, "Swift Forest Strider", "Mounts", 180, "Lhara"),
        -- Pets
        Reward(73764, "Darkmoon Monkey", "Pets", 90, "Lhara"),
        Reward(74981, "Darkmoon Cub", "Pets", 90, "Lhara"),
        Reward(91003, "Darkmoon Hatchling", "Pets", 90, "Lhara"),
        Reward(73765, "Darkmoon Turtle", "Pets", 90, "Lhara"),
        Reward(73762, "Darkmoon Balloon", "Pets", 90, "Lhara"),
        Reward(73903, "Darkmoon Tonk", "Pets", 90, "Lhara"),
        Reward(73905, "Darkmoon Zeppelin", "Pets", 90, "Lhara"),
        Reward(nil, "Horse Balloon", "Pets", 90, "Carl Goodup", { creatureID = 145946, icon = "Interface\\Icons\\INV_Box_PetCarrier_01" }),
        Reward(nil, "Murloc Balloon", "Pets", 90, "Carl Goodup", { creatureID = 145947, icon = "Interface\\Icons\\INV_Box_PetCarrier_01" }),
        Reward(nil, "Wolf Balloon", "Pets", 90, "Carl Goodup", { creatureID = 145948, icon = "Interface\\Icons\\INV_Box_PetCarrier_01" }),
        Reward(91040, "Darkmoon Eye", "Pets", nil, "Jeremy Feasel / Darkmoon Pet Supplies"),
        Reward(122125, "Race MiniZep Controller", "Pets", nil, "Achievement: Big Rocketeer: Gold"),
        Reward(80008, "Darkmoon Rabbit", "Pets", nil, "Darkmoon Rabbit world boss"),
        Reward(19450, "A Jubling's Tiny Home", "Pets", nil, "Quest: Spawn of Jubjub; wait for the egg to hatch"),
        Reward(101570, "Moon Moon", "Pets", nil, "Moonfang world boss"),
        Reward(73953, "Sea Pony", "Pets", nil, "Fishing around Darkmoon Island"),
        Reward(116064, "Syd the Squid", "Pets", nil, "Christoph VonFeasel / Greater Darkmoon Pet Supplies"),
        Reward(nil, "Crow", "Pets", nil, "Wild capture as a secondary pet in Darkmoon Glowfly battles", { speciesID = 1068, creatureID = 67443, icon = "Interface\\Icons\\INV_Box_PetCarrier_01" }),
        Reward(nil, "Darkmoon Glowfly", "Pets", nil, "Wild capture in Darkmoon Island's woods", { speciesID = 1062, creatureID = 67329, icon = "Interface\\Icons\\INV_Box_PetCarrier_01" }),
        Reward(nil, "Hogs", "Pets", nil, "Achievement: That's Whack!", { creatureID = 76873, icon = "Interface\\Icons\\INV_Box_PetCarrier_01" }),
        Reward(nil, "Blorp", "Pets", 50, "Galissa Sundew", { currencyName = "Darkmoon Daggermaw", creatureID = 93814, icon = "Interface\\Icons\\INV_Box_PetCarrier_01" }),
        Reward(nil, "Ghostshell Crab", "Pets", 100, "Galissa Sundew", { currencyName = "Darkmoon Daggermaw", creatureID = 93808, icon = "Interface\\Icons\\INV_Box_PetCarrier_01" }),
        -- Toys
        Reward(138202, "Sparklepony XL", "Toys", 150, "Boomie Sparks"),
        Reward(116115, "Blazing Wings", "Toys", nil, "Achievement: Brood of Alysrazor"),
        Reward(122123, "Darkmoon Ring-Flinger", "Toys", nil, "Achievement: Triumphant Turtle Tossing"),
        Reward(122122, "Darkmoon Tonk Controller", "Toys", nil, "Achievement: Ace Tonk Commander"),
        Reward(90899, "Darkmoon Whistle", "Toys", 90, "Gelvas Grimegate"),
        Reward(116139, "Haunting Memento", "Toys", 90, "Chester"),
        Reward(97994, "Darkmoon Seesaw", "Toys", 50, "Gelvas Grimegate"),
        Reward(75042, "Flimsy Yellow Balloon", "Toys", 0.1, "Carl Goodup", { currencyName = "gold" }),
        Reward(122129, "Fire-Eater's Vial", "Toys", nil, "Achievement: Darkmoon Racer Roadhog"),
        Reward(122119, "Everlasting Darkmoon Firework", "Toys", nil, "Achievement: Rocketeer: Gold"),
        Reward(122121, "Darkmoon Gazer", "Toys", nil, "Achievement: Big Wanderluster: Gold"),
        Reward(122126, "Attraction Sign", "Toys", nil, "Achievement: Wanderluster: Gold"),
        Reward(122120, "Gaze of the Darkmoon", "Toys", nil, "Achievement: Powermonger: Gold"),
        Reward(105898, "Moonfang's Paw", "Toys", nil, "Moonfang world boss"),
        Reward(101571, "Moonfang Shroud", "Toys", nil, "Moonfang world boss"),
        Reward(116067, "Ring of Broken Promises", "Toys", nil, "Quest: Broken Promises, underwater cave at 74, 38"),
        Reward(126931, "Seafarer's Slidewhistle", "Toys", 25, "Galissa Sundew", { currencyName = "Darkmoon Daggermaw" }),
        Reward(162539, "Hot Buttered Popcorn", "Toys", 50, "Stamp Thunderhorn"),
        -- Cosmetics
        Reward(78340, "Cloak of the Darkmoon Faire", "Cosmetics", 90, "Darkmoon Island vendors"),
        Reward(77256, "Darkmoon \"Sword\"", "Cosmetics", 20, "Darkmoon Island vendors"),
        Reward(116137, "Noblewoman's Finery", "Cosmetics", 75, "Chester"),
        Reward(116136, "Noblewoman's Skirt", "Cosmetics", 75, "Chester"),
        Reward(116134, "Noble's Fancy Boots", "Cosmetics", 55, "Chester"),
        Reward(116133, "Nobleman's Pantaloons", "Cosmetics", 75, "Chester"),
        Reward(116052, "Nobleman's Coat", "Cosmetics", 75, "Chester"),
        Reward(78341, "Darkmoon Hammer", "Cosmetics", 160, "Darkmoon Island vendors"),
        Reward(19295, "Darkmoon Flower", "Cosmetics", 1, "Darkmoon Island vendors"),
        Reward(138431, "Ensemble: Scale of the Scarlet Crusade", "Cosmetics", nil, "Scarlet Quartermaster", { reputation = "Equip the actual Tabard of the Scarlet Crusade", note = "The tabard appearance alone does not unlock the vendor. Check the gold price." }),
        Reward(138430, "Ensemble: Chain of the Scarlet Crusade", "Cosmetics", nil, "Scarlet Quartermaster", { reputation = "Equip the actual Tabard of the Scarlet Crusade", note = "The tabard appearance alone does not unlock the vendor. Check the gold price." }),
        Reward(138429, "Cropped Tabard of the Scarlet Crusade", "Cosmetics", nil, "Scarlet Quartermaster", { reputation = "Equip the actual Tabard of the Scarlet Crusade", note = "The tabard appearance alone does not unlock the vendor. Check the gold price." }),
        Reward(19292, "Last Month's Mutton", "Cosmetics", 1, "Darkmoon Island vendors"),
        Reward(19293, "Last Year's Mutton", "Cosmetics", 1, "Darkmoon Island vendors"),
        Reward(nil, "Replica: Wildheart Raiment", "Cosmetics", 520, "Barum / Baruma, Darkmoon Island", { pieceCount = 8, icon = "Interface\\Icons\\INV_Chest_Cloth_13", note = "Eight separate armor pieces, not a learnable ensemble item. Chest, head, legs and shoulders cost 75 tickets each; hands, feet, waist and wrists cost 55 each. Inspect individual pieces at the vendor." }),
        Reward(nil, "Replica: Feralheart Raiment", "Cosmetics", 520, "Barum / Baruma, Darkmoon Island", { pieceCount = 8, icon = "Interface\\Icons\\INV_Chest_Cloth_13", note = "Eight separate armor pieces, not a learnable ensemble item. Chest, head, legs and shoulders cost 75 tickets each; hands, feet, waist and wrists cost 55 each. Inspect individual pieces at the vendor." }),
        Reward(nil, "Replica: Beaststalker Armor", "Cosmetics", 520, "Barum / Baruma, Darkmoon Island", { pieceCount = 8, icon = "Interface\\Icons\\INV_Chest_Cloth_13", note = "Eight separate armor pieces, not a learnable ensemble item. Chest, head, legs and shoulders cost 75 tickets each; hands, feet, waist and wrists cost 55 each. Inspect individual pieces at the vendor." }),
        Reward(nil, "Replica: Beastmaster Armor", "Cosmetics", 520, "Barum / Baruma, Darkmoon Island", { pieceCount = 8, icon = "Interface\\Icons\\INV_Chest_Cloth_13", note = "Eight separate armor pieces, not a learnable ensemble item. Chest, head, legs and shoulders cost 75 tickets each; hands, feet, waist and wrists cost 55 each. Inspect individual pieces at the vendor." }),
        Reward(nil, "Replica: Magister's Regalia", "Cosmetics", 520, "Barum / Baruma, Darkmoon Island", { pieceCount = 8, icon = "Interface\\Icons\\INV_Chest_Cloth_13", note = "Eight separate armor pieces, not a learnable ensemble item. Chest, head, legs and shoulders cost 75 tickets each; hands, feet, waist and wrists cost 55 each. Inspect individual pieces at the vendor." }),
        Reward(nil, "Replica: Sorcerer's Regalia", "Cosmetics", 520, "Barum / Baruma, Darkmoon Island", { pieceCount = 8, icon = "Interface\\Icons\\INV_Chest_Cloth_13", note = "Eight separate armor pieces, not a learnable ensemble item. Chest, head, legs and shoulders cost 75 tickets each; hands, feet, waist and wrists cost 55 each. Inspect individual pieces at the vendor." }),
        Reward(nil, "Replica: Lightforge Armor", "Cosmetics", 520, "Barum / Baruma, Darkmoon Island", { pieceCount = 8, icon = "Interface\\Icons\\INV_Chest_Cloth_13", note = "Eight separate armor pieces, not a learnable ensemble item. Chest, head, legs and shoulders cost 75 tickets each; hands, feet, waist and wrists cost 55 each. Inspect individual pieces at the vendor." }),
        Reward(nil, "Replica: Soulforge Armor", "Cosmetics", 520, "Barum / Baruma, Darkmoon Island", { pieceCount = 8, icon = "Interface\\Icons\\INV_Chest_Cloth_13", note = "Eight separate armor pieces, not a learnable ensemble item. Chest, head, legs and shoulders cost 75 tickets each; hands, feet, waist and wrists cost 55 each. Inspect individual pieces at the vendor." }),
        Reward(nil, "Replica: Vestments of the Devout", "Cosmetics", 520, "Barum / Baruma, Darkmoon Island", { pieceCount = 8, icon = "Interface\\Icons\\INV_Chest_Cloth_13", note = "Eight separate armor pieces, not a learnable ensemble item. Chest, head, legs and shoulders cost 75 tickets each; hands, feet, waist and wrists cost 55 each. Inspect individual pieces at the vendor." }),
        Reward(nil, "Replica: Vestments of the Virtuous", "Cosmetics", 520, "Barum / Baruma, Darkmoon Island", { pieceCount = 8, icon = "Interface\\Icons\\INV_Chest_Cloth_13", note = "Eight separate armor pieces, not a learnable ensemble item. Chest, head, legs and shoulders cost 75 tickets each; hands, feet, waist and wrists cost 55 each. Inspect individual pieces at the vendor." }),
        Reward(nil, "Replica: Shadowcraft Armor", "Cosmetics", 520, "Barum / Baruma, Darkmoon Island", { pieceCount = 8, icon = "Interface\\Icons\\INV_Chest_Cloth_13", note = "Eight separate armor pieces, not a learnable ensemble item. Chest, head, legs and shoulders cost 75 tickets each; hands, feet, waist and wrists cost 55 each. Inspect individual pieces at the vendor." }),
        Reward(nil, "Replica: Darkmantle Armor", "Cosmetics", 520, "Barum / Baruma, Darkmoon Island", { pieceCount = 8, icon = "Interface\\Icons\\INV_Chest_Cloth_13", note = "Eight separate armor pieces, not a learnable ensemble item. Chest, head, legs and shoulders cost 75 tickets each; hands, feet, waist and wrists cost 55 each. Inspect individual pieces at the vendor." }),
        Reward(nil, "Replica: The Elements", "Cosmetics", 520, "Barum / Baruma, Darkmoon Island", { pieceCount = 8, icon = "Interface\\Icons\\INV_Chest_Cloth_13", note = "Eight separate armor pieces, not a learnable ensemble item. Chest, head, legs and shoulders cost 75 tickets each; hands, feet, waist and wrists cost 55 each. Inspect individual pieces at the vendor." }),
        Reward(nil, "Replica: The Five Thunders", "Cosmetics", 520, "Barum / Baruma, Darkmoon Island", { pieceCount = 8, icon = "Interface\\Icons\\INV_Chest_Cloth_13", note = "Eight separate armor pieces, not a learnable ensemble item. Chest, head, legs and shoulders cost 75 tickets each; hands, feet, waist and wrists cost 55 each. Inspect individual pieces at the vendor." }),
        Reward(nil, "Replica: Dreadmist Raiment", "Cosmetics", 520, "Barum / Baruma, Darkmoon Island", { pieceCount = 8, icon = "Interface\\Icons\\INV_Chest_Cloth_13", note = "Eight separate armor pieces, not a learnable ensemble item. Chest, head, legs and shoulders cost 75 tickets each; hands, feet, waist and wrists cost 55 each. Inspect individual pieces at the vendor." }),
        Reward(nil, "Replica: Deathmist Raiment", "Cosmetics", 520, "Barum / Baruma, Darkmoon Island", { pieceCount = 8, icon = "Interface\\Icons\\INV_Chest_Cloth_13", note = "Eight separate armor pieces, not a learnable ensemble item. Chest, head, legs and shoulders cost 75 tickets each; hands, feet, waist and wrists cost 55 each. Inspect individual pieces at the vendor." }),
        Reward(nil, "Replica: Battlegear of Valor", "Cosmetics", 520, "Barum / Baruma, Darkmoon Island", { pieceCount = 8, icon = "Interface\\Icons\\INV_Chest_Cloth_13", note = "Eight separate armor pieces, not a learnable ensemble item. Chest, head, legs and shoulders cost 75 tickets each; hands, feet, waist and wrists cost 55 each. Inspect individual pieces at the vendor." }),
        Reward(nil, "Replica: Battlegear of Heroism", "Cosmetics", 520, "Barum / Baruma, Darkmoon Island", { pieceCount = 8, icon = "Interface\\Icons\\INV_Chest_Cloth_13", note = "Eight separate armor pieces, not a learnable ensemble item. Chest, head, legs and shoulders cost 75 tickets each; hands, feet, waist and wrists cost 55 each. Inspect individual pieces at the vendor." }),
    }
end

do
    local catalog = catalogs.wowAnniversary
    catalog.currencyID = 1166
    catalog.currencyName = "Timewarped Badges"
    catalog.currencyShort = "Badges"
    catalog.hint = "Current annual vendors; milestone-only rewards are not assumed to return every year."
    catalog.destination = { name = "Anniversary camp / Traeya", location = "Tanaris, Caverns of Time, 63.0, 50.8", waypoint = { mapID = 71, x = 0.63, y = 0.508 } }
    catalog.items = {
        -- Mounts
        Reward(208572, "Azure Worldchiller", "Mounts", 5000, "Historian Ma'di"),
        Reward(186469, "Illidari Doomhawk", "Mounts", 5000, "Historian Ma'di"),
        Reward(172022, "Stormpike Battle Ram", "Mounts", nil, "Achievement: Alterac Valley of Olde (Korrak's Revenge)", { note = "Both faction versions are awarded; riding restrictions follow your faction. Earn the badges inside Korrak's Revenge." }),
        Reward(172023, "Frostwolf Snarler", "Mounts", nil, "Achievement: Alterac Valley of Olde (Korrak's Revenge)", { note = "Both faction versions are awarded; riding restrictions follow your faction. Earn the badges inside Korrak's Revenge." }),
        -- Pets
        Reward(136925, "Corgi Pup", "Pets", 200, "Historian Ma'di"),
        Reward(186556, "Timeless Mechanical Dragonling", "Pets", 200, "Historian Ma'di"),
        Reward(228781, "Lil'Doomy's Hilt", "Pets", 100, "Historian Ma'di"),
        -- Toys
        Reward(229828, "20th Anniversary Balloon Chest", "Toys", 100, "Historian Ma'di"),
        Reward(228789, "Coldflame Ring", "Toys", 100, "Historian Ma'di"),
        Reward(158149, "Overtuned Corgi Goggles", "Toys", 200, "Historian Ma'di"),
        -- Cosmetics
        Reward(228205, "Patch for Holiday Items", "Cosmetics", 400, "Traeya", { reputation = "Death Knight" }),
        Reward(228206, "Bronze-Tinted Sunglasses", "Cosmetics", 400, "Traeya", { reputation = "Demon Hunter" }),
        Reward(228207, "Historian Ma'di", "Cosmetics", 400, "Traeya", { reputation = "Evoker" }),
        Reward(228199, "Caverns of Time", "Cosmetics", 400, "Traeya", { reputation = "Druid" }),
        Reward(228200, "Timewarped Badge", "Cosmetics", 400, "Traeya", { reputation = "Hunter" }),
        Reward(228201, "Illidari Doomhawk", "Cosmetics", 400, "Traeya", { reputation = "Mage" }),
        Reward(228208, "Timeless Mechanical Dragonling", "Cosmetics", 400, "Traeya", { reputation = "Monk" }),
        Reward(228198, "Crafted Cloak of War", "Cosmetics", 400, "Traeya", { reputation = "Paladin" }),
        Reward(228204, "Shopping Squee!", "Cosmetics", 400, "Traeya", { reputation = "Priest" }),
        Reward(228202, "Satchel of Timewarped Badges", "Cosmetics", 400, "Traeya", { reputation = "Rogue" }),
        Reward(228203, "Box of Timewarped Badges", "Cosmetics", 400, "Traeya", { reputation = "Shaman" }),
        Reward(228209, "Bronze Celebration Token", "Cosmetics", 400, "Traeya", { reputation = "Warlock" }),
        Reward(228197, "Box of Timewarped Badges", "Cosmetics", 400, "Traeya", { reputation = "Warrior" }),
        Reward(253154, "Loyal Watchman's Gauntlets", "Cosmetics", 20, "Traeya"),
        Reward(253155, "Loyal Watchman's Belt", "Cosmetics", 20, "Traeya"),
        Reward(253156, "Loyal Watchman's Boots", "Cosmetics", 30, "Traeya"),
        Reward(253157, "Loyal Watchman's Trousers", "Cosmetics", 30, "Traeya"),
        Reward(253158, "Loyal Watchman's Cuirass", "Cosmetics", 30, "Traeya"),
        Reward(253159, "Loyal Watchman's Spaulders", "Cosmetics", 50, "Traeya"),
        Reward(253160, "Loyal Watchman's Helm", "Cosmetics", 50, "Traeya"),
        Reward(147885, "Bronze-Tinted Sunglasses", "Cosmetics", 200, "Historian Ma'di"),
        Reward(178514, "Crafted Cloak of War", "Cosmetics", 200, "Historian Ma'di"),
    }
end

do
    local catalog = catalogs.darkspearDash
    catalog.currencyName = "gold"
    catalog.currencyShort = "gold"
    catalog.gold = true
    catalog.hint = "The tabard is purchasable; the rainbow toy requires completing the Horde race."
    catalog.items = {
        -- Toys
        Reward(267323, "Troll Scroll of Rainbow Roll", "Toys", nil, "Complete all 42 Darkspear Dash gates", { reputation = "Horde race quest" }),
        -- Cosmetics
        Reward(267280, "Darkspear Dash Tabard", "Cosmetics", 30, "Naz'do, Echo Isles / Taz'do, Silvermoon"),
    }
end

do
    local catalog = catalogs.freeTshirtDay
    catalog.hint = "Eight new shirts from city entertainers plus the seven unique traveling-vendor shirts."
    catalog.items = {
        -- Cosmetics
        Reward(279539, "Junior Artificer's Work Vest", "Cosmetics", nil, "Stormwind / Orgrimmar Entertainers: loot shirts from the ground", { note = "Random shirt drops can repeat. Learn each appearance before continuing." }),
        Reward(279528, "Mag'har Laborer's Tunic", "Cosmetics", nil, "Stormwind / Orgrimmar Entertainers: loot shirts from the ground", { note = "Random shirt drops can repeat. Learn each appearance before continuing." }),
        Reward(279536, "Painted Raptor-Tooth Shirt", "Cosmetics", nil, "Stormwind / Orgrimmar Entertainers: loot shirts from the ground", { note = "Random shirt drops can repeat. Learn each appearance before continuing." }),
        Reward(279209, "Plainsrunner's Sun Tunic", "Cosmetics", nil, "Stormwind / Orgrimmar Entertainers: loot shirts from the ground", { note = "Random shirt drops can repeat. Learn each appearance before continuing." }),
        Reward(279541, "Priestess' Moon Tunic", "Cosmetics", nil, "Stormwind / Orgrimmar Entertainers: loot shirts from the ground", { note = "Random shirt drops can repeat. Learn each appearance before continuing." }),
        Reward(279542, "Runecloth Clergy Coat", "Cosmetics", nil, "Stormwind / Orgrimmar Entertainers: loot shirts from the ground", { note = "Random shirt drops can repeat. Learn each appearance before continuing." }),
        Reward(279538, "Spore-Pocked Lab Coat", "Cosmetics", nil, "Stormwind / Orgrimmar Entertainers: loot shirts from the ground", { note = "Random shirt drops can repeat. Learn each appearance before continuing." }),
        Reward(279540, "Tinker's Padded Vest", "Cosmetics", nil, "Stormwind / Orgrimmar Entertainers: loot shirts from the ground", { note = "Random shirt drops can repeat. Learn each appearance before continuing." }),
        Reward(167229, "Shirtsi's Cloth Shirt", "Cosmetics", nil, "Shirtsi Clothpatch, Winterspring 59.6, 50.3", { note = "Unique holiday vendor shirt; also sold outside the event by Dibblefur in Booty Bay." }),
        Reward(167220, "Threads of Tirion", "Cosmetics", nil, "Melvin Shirtson, Eastern Plaguelands 74.3, 53.0", { note = "Unique holiday vendor shirt; also sold outside the event by Dibblefur in Booty Bay." }),
        Reward(167222, "Selis' Silk Shirt", "Cosmetics", nil, "Selis Silksong, Shattrath 67.8, 27.7", { note = "Unique holiday vendor shirt; also sold outside the event by Dibblefur in Booty Bay." }),
        Reward(167212, "Shuurt's Precious", "Cosmetics", nil, "Shuurt the Clothripper, Grizzly Hills 49.8, 51.6", { note = "Unique holiday vendor shirt; also sold outside the event by Dibblefur in Booty Bay." }),
        Reward(167207, "Jade's Lovely Shirt", "Cosmetics", nil, "Jade Lovelyshirts, Valley of the Four Winds 61.9, 58.8", { note = "Unique holiday vendor shirt; also sold outside the event by Dibblefur in Booty Bay." }),
        Reward(167215, "Tia Shortsleeve's Short Sleeve Shirt", "Cosmetics", nil, "Tia Shortsleeve, Talador 85, 31", { note = "Unique holiday vendor shirt; also sold outside the event by Dibblefur in Booty Bay." }),
        Reward(167226, "Gild's Crewneck", "Cosmetics", nil, "Gild Crewneck, Stormheim 60.3, 52.5", { note = "Unique holiday vendor shirt; also sold outside the event by Dibblefur in Booty Bay." }),
    }
end

do
    local catalog = catalogs.wanderersFestival
    catalog.hint = "Capture the hatchling after the festival fireworks; ask the Wandering Herald about local ceremonies."
    catalog.items = {
        -- Pets
        Reward(nil, "Wanderer's Festival Hatchling", "Pets", nil, "Wild capture at Turtle Beach, Krasarang Wilds", { speciesID = 1013, creatureID = 67022, note = "Appears after the opening fireworks during the short festival ceremonies. Cannot be caged." }),
    }
end

do
    local catalog = catalogs.fireworksSpectacular
    catalog.hint = "Three permanent sparkler appearances are sold by holiday firework vendors during this celebration."
    catalog.destination = { name = "Holiday Fireworks Vendor", location = "Stormwind Trade District / Orgrimmar, The Drag", factionWaypoints = { Alliance = { mapID = 84, x = 0.6241, y = 0.702 }, Horde = { mapID = 85, x = 0.5779, y = 0.5654 } } }
    catalog.items = {
        -- Cosmetics
        Reward(8624, "Red Sparkler", "Cosmetics", nil, "Holiday Fireworks Vendors in capital cities, Ratchet and Booty Bay", { costText = "10 copper (before discounts)", note = "Equip or learn the off-hand appearance. The sparkler is not a consumable firework." }),
        Reward(8625, "White Sparkler", "Cosmetics", nil, "Holiday Fireworks Vendors in capital cities, Ratchet and Booty Bay", { costText = "10 copper (before discounts)", note = "Equip or learn the off-hand appearance. The sparkler is not a consumable firework." }),
        Reward(8626, "Blue Sparkler", "Cosmetics", nil, "Holiday Fireworks Vendors in capital cities, Ratchet and Booty Bay", { costText = "10 copper (before discounts)", note = "Equip or learn the off-hand appearance. The sparkler is not a consumable firework." }),
    }
end

catalogs.harvestFestival.emptyText = "Honoring a Hero rewards a lore book and later Bounty of the Harvest. Feasts and Spiritshards provide food or temporary effects; none is a verified permanent collection unlock."
catalogs.newYearFireworks.emptyText = "Enjoy the city fireworks and celebrations. No permanent collectible rewards have been verified for this observance."
catalogs.peonDay.emptyText = "This historical regional observance has no verified current Retail calendar ID or permanent collectible reward. Availability is left to Blizzard's calendar."
catalogs.callOfTheScarab.emptyText = "Faction competition, supplies and temporary Qiraji mounts. Those mounts expire and do not provide permanent Mount Journal unlocks."
catalogs.hatchingOfTheHippogryphs.emptyText = "The shoulder hatchling is a temporary companion effect, not a permanent Pet Journal collectible."
catalogs.ungoroMadness.emptyText = "Dinosaur encounters award temporary adaptation effects. Year-round Un'Goro quest rewards and pets are separate activities."
catalogs.marchOfTheTadpoles.emptyText = "Adopt and protect a tadpole for the day. The adopted tadpole is not a permanent battle pet."
catalogs.volunteerGuardDay.emptyText = "Salute a city guard to receive a temporary guard transformation. No permanent appearance unlock is awarded."
catalogs.springBalloonFestival.emptyText = "Join guided balloon rides and enjoy their dialogue. The ride does not teach a permanent balloon mount or pet."
catalogs.glowcapFestival.emptyText = "Helping Fshoo earns Sporeggar reputation. The year-round reputation vendor is separate; the holiday itself has no verified exclusive permanent collectible."
catalogs.thousandBoatBash.emptyText = "The Small Boat lasts seven days. It is a temporary inventory item, not a permanent Toy Box or Mount Journal unlock."
catalogs.luminousLuminaries.emptyText = "Underwater research uses temporary diving equipment and consumables. No permanent collectible reward has been verified."
catalogs.auctionHouseDanceParty.emptyText = "Dance when your race is called to extend the temporary Happy Feet buff. No permanent collectible reward has been verified."
catalogs.greatGnomereganRun.emptyText = "Complete the checkpoint race for its temporary Runner of the Gnomes effect. No permanent mount, pet, toy, appearance or housing reward has been verified."
catalogs.moonkinFestival.emptyText = "The moonkin followers, costume and title are temporary effects, not permanent pets or appearance unlocks."
catalogs.kirinTorTavernCrawl.emptyText = "The tavern crawl provides drinks and temporary effects; no permanent collectible rewards are verified. The event has not returned regularly in current Retail calendars."

-- Benefits are descriptive, not collection unlocks or live aura tracking.
-- Keep them out of item purchase totals and collection-cache loading retries.
local function Benefit(name, kind, duration, description, source, extra)
    local entry = { name = name, group = "Buffs & activities", benefit = true,
        kind = kind, duration = duration, description = description, source = source }
    for key, value in pairs(extra or {}) do entry[key] = value end
    return entry
end

catalogs.callOfTheScarab.benefits = {
    Benefit("Sapphire Qiraji War Tank", "Mount", "Item expires after 7 days",
        "Temporary blue Qiraji mount for Alliance; costs 1 Abyssal Crest.",
        "Field Marshal Snowfall at the Ahn'Qiraj gates, Silithus; earn crests from event elementals.",
        { itemID = 151626, note = "Event-restricted riding; the crystal's lifetime is not a permanent mount unlock. Speak to Rhonormu if the event phase is missing." }),
    Benefit("Ruby Qiraji War Tank", "Mount", "Item expires after 7 days",
        "Temporary red Qiraji mount for Horde; costs 1 Abyssal Crest.",
        "Warlord Gorchuk at the Ahn'Qiraj gates, Silithus; earn crests from event elementals.",
        { itemID = 151625, note = "Event-restricted riding; the crystal's lifetime is not a permanent mount unlock." }),
    Benefit("Winning faction's banner", "Activity", "Until the next Call of the Scarab",
        "The winning faction's flag flies over the gates of Ahn'Qiraj.",
        "Complete faction supply turn-ins and event activities in Silithus.",
        { note = "A shared faction result, not a personal title, item or appearance." }),
}

catalogs.hatchingOfTheHippogryphs.benefits = {
    Benefit("Frayfeather Hatchling", "Companion", "24 hours",
        "A hippogryph hatchling rides on your shoulder and accompanies you.",
        "Stand beside an unoccupied egg in the Frayfeather Highlands, Feralas, until it hatches.",
        { spellID = 237356, note = "Persists through death. Temporary companion; does not unlock a battle pet." }),
    Benefit("Spectral Feather extension", "Companion", "Extends the hatchling to 5 days",
        "Keep your shoulder hatchling longer by using Lorthalium's feather.",
        "With a hatchling active, defeat Lorthalium in Feralas and use the Spectral Feather.",
        { itemID = 142259, note = "Five real days, not five days of played time. Use the conjured feather promptly." }),
}

catalogs.ungoroMadness.benefits = {
    Benefit("Dino Mojo: Adaptation", "Buff", "Up to 3 days; event restrictions apply",
        "Random stacking adaptations improve damage, movement, protection or size.",
        "Defeat event dinosaurs in Un'Goro Crater. Throw their Dino Mojo at another player to buff both of you.",
        { itemID = 144228, spellID = 234756,
            note = "Sharp Claws: +3% damage per stack; Lightning Speed: +3% movement per stack; Massive: +4% size per stack. Individual effects stack up to five times. Restricted in PvP and instances." }),
    Benefit("Awesome adaptation", "Cosmetic", "During the Adaptation effect",
        "Additional Mojo adds a cosmetic effect after reaching 20 adaptation stacks.",
        "Continue sharing Dino Mojo after building up 20 total adaptation stacks.",
        { note = "Temporary visual effect; no permanent appearance or collectible is learned." }),
}

catalogs.marchOfTheTadpoles.benefits = {
    Benefit("Adopt a tadpole", "Companion", "During the Winterfin outing",
        "An adopted tadpole follows you while you feed and protect it.",
        "Accept Adopt a Tadpole from King Mrgl-Mrgl at Winterfin Retreat, Borean Tundra, and choose a tadpole.",
        { note = "Collect 10 Winterfin Clams for A Tadpole's Request, then defeat Mrrga for The Ways of the World. The tadpole stays in the Winterfin area, not in your Pet Journal." }),
    Benefit("A Gift From Your Tadpole", "Memento", "Quest reward",
        "Receive a small keepsake such as a Wet Rock, Winterfin Pearl or Clamshell Heart.",
        "After protecting your tadpole from Mrrga, accept and complete A Gift From Your Tadpole.",
        { note = "Flavor/junk items, not permanent collectible pets or toys. No fixed stat buff is verified." }),
}

catalogs.volunteerGuardDay.benefits = {
    Benefit("Volunteer City Guard", "Transformation", "24 hours",
        "Take on a friendly city guard's appearance and defend the city from invaders.",
        "Target a participating friendly city guard and use /salute.",
        { spellID = 231163, note = "Persists through death, but entering an instance can remove the disguise. It does not teach a transmog appearance." }),
    Benefit("Defender of your city", "Title", "Temporary; tied to the guard effect",
        "10 invaders: Defender; 50: Heroic Defender; 250: Mythic Defender of your city.",
        "Defeat City Invaders while volunteering as a city guard.",
        { note = "These are temporary city-specific titles, not permanent title unlocks." }),
}

catalogs.springBalloonFestival.benefits = {
    Benefit("Guided balloon tours", "Activity", "About 4 minutes per ride",
        "Queue with two other players for a narrated sightseeing balloon ride.",
        "Speak to a launch-site pilot marked on the world map during the festival.",
        { note = "Sites are in Azsuna, Highmountain, Stormheim, Suramar, Uldum, Valley of the Four Winds, Crystalsong Forest and Draenor's Nagrand. No lasting stat buff or permanent balloon mount is verified." }),
}

catalogs.glowcapFestival.benefits = {
    Benefit("Sporeggar reputation", "Reputation", "Permanent reputation progress",
        "Earn 50 base reputation per Fshoo Grow stack when the mushroom withers.",
        "Heal Fshoo in Sporeggar, Zangarmarsh, and keep the mushroom alive as long as possible.",
        { note = "Fshoo Grow is the mushroom's effect, not a buff granted to you. Reputation bonuses can change the final amount. Year-round Sporeggar vendor rewards are separate." }),
    Benefit("Sporeggium", "Buff", "While participating in Sporeggar",
        "Increase healing by 2% per stack while in Sporeggar, up to 100 stacks.",
        "Collect Sporeggium around Sporeggar during the festival and use it before healing Fshoo.",
        { itemID = 144261, note = "A local event healing bonus; no verified portable duration is promised." }),
    Benefit("Fshoo healing tools", "Activity", "During the mushroom encounter",
        "Use Healing Spores, Fungal Lifestalks and Rimecaps to help Fshoo survive.",
        "Collect the festival's consumables around Sporeggar and use them on Fshoo.",
        { note = "Healing Spores channel healing; Fungal Lifestalks heal the mushroom; Rimecaps briefly freeze it. These are event tools, not Toy Box unlocks." }),
}

catalogs.thousandBoatBash.benefits = {
    Benefit("Small Boat", "Boat", "Item: 7 days; each ride: 10 minutes",
        "A personal water-going boat with +330% movement speed on water.",
        "Complete the Thousand Boat Bash activities around the Speedbarge in Thousand Needles to assemble it.",
        { itemID = 143931, note = "Assembly uses Mainsail, Waxy Reeds, Rigging Rope, Ship Mast and 20 Submarine Tar from event activities. Seven days is the item's real-time lifetime, not the duration of one ride. No permanent mount or toy is learned." }),
}

catalogs.darkspearDash.benefits = {
    Benefit("Darkspear Dasher", "Buff", "24 hours",
        "Increase outdoor movement speed by 30% after completing the race.",
        "Complete the Horde race through all 42 gates from the Echo Isles to Silvermoon.",
        { spellID = 1280078, note = "This temporary speed buff is separate from the permanent rainbow toy and vendor tabard listed above." }),
    Benefit("Darkspear Dasher title", "Title", "24 hours",
        "Display the temporary Darkspear Dasher title and celebratory rainbow effect.",
        "Finish the full Darkspear Dash race.",
        { note = "The title and race effect expire; they are not permanent collection unlocks." }),
}

catalogs.luminousLuminaries.benefits = {
    Benefit("Jelly Jam", "Cosmetic", "Up to 5 days; can end on death",
        "Attract cosmetic jellyfish while swimming. Costs 100 Luminescent Research Notes.",
        "Collect luminous sea creatures in the Abyssal Depths, scan them at the G.G. Engineering submarine, and buy Jelly Jam.",
        { itemID = 168011, note = "Temporary visual effect, not a collectible pet. Turn off your research headlamp when the patrolling whale shark approaches." }),
    Benefit("Submersible Propulsion Device", "Buff", "Up to 5 days; can end on death",
        "Increase swimming speed by 200%. Costs 200 Luminescent Research Notes.",
        "Scan luminous creatures at the G.G. Engineering submarine in the Abyssal Depths and buy the device.",
        { itemID = 168010, note = "Temporary underwater mobility effect; no permanent Toy Box unlock." }),
    Benefit("Damaged Diving Helmet", "Buff", "Temporary; reported up to 5 days",
        "Breathe underwater. Costs 300 Luminescent Research Notes.",
        "Buy the helmet at the G.G. Engineering submarine in the Abyssal Depths during Luminous Luminaries.",
        { itemID = 167872, spellID = 293934, note = "Can end on death. This is the event helmet, not the unrelated short-duration Broken Shore diving-helmet effect. The spell data does not publish a fixed duration." }),
}

catalogs.auctionHouseDanceParty.benefits = {
    Benefit("Happy Feet", "Buff", "24 hours per invitation; up to 7 days",
        "Spontaneous dancing restores 5% health and mana per second while dancing.",
        "Attend the Stormwind or Orgrimmar auction house party and join the stage when your race is called.",
        { spellID = 243138, note = "Further invitations extend the duration. Stand still and wait for automatic dancing: manually using /dance does not trigger the healing." }),
}

catalogs.freeTshirtDay.benefits = {
    Benefit("The T-Shirt Enthusiast", "Title", "Effect: 5 days; unused item: 1 day",
        "Temporarily show off your shirt and display the T-Shirt Enthusiast title.",
        "Loot the Free T-Shirt consumable from a city entertainer's shirt drops and use it before it expires.",
        { itemID = 165657, spellID = 285357, note = "The item expires after one real day; using it grants the longer temporary effect. Removing the effect also removes its title. The permanent shirt appearances are listed separately above." }),
}

catalogs.greatGnomereganRun.benefits = {
    Benefit("Runner of the Gnomes", "Buff", "24 hours",
        "Increase outdoor movement speed by 30% after finishing the run.",
        "Complete The Great Gnomeregan Run checkpoints from New Tinkertown, Dun Morogh, to Booty Bay.",
        { spellID = 1283454, note = "Temporary speed buff, not a permanent title. Persists through death." }),
}

catalogs.moonkinFestival.benefits = {
    Benefit("Moonkin Hatchling", "Companion", "24 hours initially",
        "A moonkin hatchling follows you, dances and accompanies your adventures.",
        "Speak to Makkaw in Moonglade and complete Moonkin Monitoring.",
        { spellID = 243333, note = "Temporary followers, not Pet Journal unlocks. Follow the optional steps below for more hatchlings and a longer duration." }),
    Benefit("Up to five Moonkin Hatchlings", "Companion", "Up to 5 days",
        "Extend the effect and grow your group from one hatchling to five.",
        "Feed five Moonberries, make Moonkissed Antidote, cure Clookle, then defeat Xavinox and use Beanie Boomie.",
        { spellID = 244158, note = "Progression: Moonberries give 2 hatchlings / 2 days; antidote gives 3 / 3 days; curing Clookle gives 4 / 4 days; Beanie Boomie gives 5 / 5 days. Antidote ingredients: Brilliant Vial, Moonglow Water and Constellas Corruption." }),
    Benefit("Adventuring Instructor", "Title", "While the hatchling effect lasts",
        "Display a temporary title while teaching your moonkin companions.",
        "Obtain the Moonkin Hatchling companion effect during Moonkin Festival.",
        { note = "Expires with the companion effect; no permanent title is awarded." }),
}

catalogs.wanderersFestival.benefits = {
    Benefit("Wanderers, Dreamers, and You", "Achievement", "Permanent achievement",
        "Attend an opening or closing ceremony at Turtle Beach in Krasarang Wilds.",
        "Be present for the Wanderer's Festival opening or closing ceremony; ask the Wandering Herald about timing.",
        { note = "Achievement 7518. Includes lanterns, music and storytelling. The wild-capture hatchling is listed above; this does not add a weekly ceremony alert schedule." }),
}

catalogs.kirinTorTavernCrawl.benefits = {
    Benefit("Tavern Finery", "Historical", "4 hours; retired event",
        "A temporary festive hat appearance from the historical tavern crawl.",
        "Historically obtained from a Discarded Package during the Kirin Tor Tavern Crawl.",
        { spellID = 235773, note = "The crawl was retired in patch 9.1 (2021). This documents its former reward, not a currently available unlock or a predicted return." }),
    Benefit("Portal tavern tour and refreshments", "Historical", "Retired event",
        "A guided portal tour with tavern food, drinks and temporary food effects.",
        "Historically started with Tipsi Wobblerune (Alliance) or Anebria Sunwine (Horde), Legion Dalaran.",
        { note = "Old food stat values are not advertised as current Retail bonuses. The addon only alerts if Blizzard actually lists the event in the calendar." }),
}

for _, event in ipairs(addon.holidayEvents) do
    local catalog = catalogs[event.key]
    if catalog.benefits then
        catalog.benefitIcon = event.icon
        if #catalog.items == 0 then
            catalog.hint = "Effects, durations and activities; hover for how to get them."
        end
    end
end

