# Midnight event rewards

Researched November 23, 2026. Implemented in `Data/RewardCatalogs.lua`; displayed by `UI/Rewards.lua`. All fourteen existing Midnight event selections have a reward list. This covers activity collectibles and the vendors / achievements directly associated with those activities, rather than every reward from their parent zone's Renown faction. Ordinary gear upgrades, currency payouts, profession knowledge, and consumables are excluded; collectible boss gear appearances are included.

## Coverage

| Selection | Reward pool | Currency / acquisition |
| --- | --- | --- |
| Aqir Invasions | Existing 12 vendor collectibles | Voidlight Marl; Aqir Research Enclave standing |
| Void Assaults | Shared vendors, appearance caches, 60 individual Lost Armaments, two assault pets | Voidlight Marl, Field Accolades; reward pouches |
| Stormarion Assault | Mount, pet, three decorations | Random drops from Victorious Stormarion caches |
| Abundance | Two mounts, two toys, six cosmetics, four decorations | Unalloyed Abundance; Chel the Chip |
| Curse Surges | Two shared rare mounts, satchel pet, key-fragment toy, nine boss appearances | Random drops; Sunken Diver's Chest |
| Runestone Defenses | Shared Soiree catalog | Contributes to Soiree progression and Brimming Arcana |
| Temple Patrols | Shared Vaults catalog, including Patrol achievement mount | Corrosive Coin and achievements |
| Temple Strikes | Shared Vaults catalog | Corrosive Coin and achievements |
| Temple Incursions | Shared Vaults catalog | Corrosive Coin and achievements |
| Ancient Foes | Shared Vaults catalog | Corrosive Coin and achievements |
| Saltheril's Soiree | Four faction vendors, achievement mount/decor, crafted decor from faction recipes | Brimming Arcana; separate faction standings |
| Legends of the Haranir | Relic decor, related vendor unlocks, meta-achievement decor | Story rewards; extra copies from Maku |
| Ritual Sites | Shared vendors/caches/Lost Armaments plus hidden mounts and pets | Voidlight Marl, Field Accolades, discoveries and crafting |
| Abyss Anglers | Pet, three cosmetics, six decorations | Angler Pearls; Depthdiver Tu'nakit |

Shared lists describe progression rewards, not guaranteed loot from each individual completion. For example, Emerald Skyfang requires the Patrol achievement; it is not an Ancient Foe drop merely because the shared Vaults list is accessible from that alert. Caches that grant random missing appearances are purchase options, not individual collected appearances. Their names and hover text make this distinction explicit.

## Abundance

The collectible vendor list uses currency **3377**. Chel the Chip is present at all four entrances; the waypoint uses the Eversong entrance (`2395:56.78,65.79`). The two mount prices are 6,400 each. Weapon appearances cost 800 each, the ensemble 3,200, and the four decor pieces 1,600 / 3,200 / 3,200 / 3,200. Dundun's travel toy requires **Abundance: Azeroth Runs on Dundun**. Profession supplies and the consumable beacon are not treated as collectibles.

Sources: [Method's vendor inventory and prices](https://www.method.gg/guides/abundance-midnight-event-and-vendor-rewards-guide), [Wowhead's world-event inventory and achievement requirement](https://www.wowhead.com/guide/midnight/world-and-zone-events-locations-rewards). Granting-item links from these guides were checked for the mounts, toys, decor and cosmetics; the matching existing TODO-Planner catalogue also supplied cosmetic item identities.

## Stormarion Assault

The event's mount, Kai, and three decor pieces are cache drops. Both the repeatable cache and pinnacle cache have collectible loot; no percentage or guaranteed number of runs is advertised. Its button is **Event waypoint**, pointing at the assault arena, rather than a fictitious vendor.

Sources: [Victorious Stormarion Cache contents and repeat-run observation](https://www.wowhead.com/ptr-2/item=260979/victorious-stormarion-cache), [Stormarion decor sources](https://www.wowhead.com/guide/player-housing/midnight-decor-drops), [event mount/pet overview](https://www.mmo-champion.com/content/14058-Stormarion-Assault-World-Event-Overview). Item/species IDs also match installed HandyNotes Midnight's Stormarion reward list. The campfire uses decor record **15747**, resolved through Blizzard's housing API; the orb and stool use granting items **264343** and **262608**.

## Saltheril's Soiree and runestones

Currency **3379** is Brimming Arcana. The vendor destination is the pavilion at `2395:43.4,47.5`. Each faction has its own rank requirement and named vendor; a rank with one faction does not unlock the others' rewards. The list contains the collectible outputs of four decor crafting recipes. These are labeled **Crafting**, with the recipe price and profession requirement in the tooltip; purchasing a formula is not presented as receiving finished decor.

Sources: [Blood Knight inventory](https://warcraft.wiki.gg/wiki/Template:Blood_Knights_rewards), [Farstrider inventory](https://warcraft.wiki.gg/wiki/Farstriders_(faction)), [Magister inventory](https://warcraft.wiki.gg/wiki/Apprentice_Diell), [Shades of the Row inventory and Soiree achievement rewards](https://www.wowhead.com/guide/midnight/world-and-zone-events-locations-rewards), [Silvermoon Court faction vendors](https://www.icy-veins.com/wow/silvermoon-court-renown-guide), [hammer formula requirements](https://warcraft.wiki.gg/wiki/Formula:Animated_Sin'dorei_Hammer).

The twelve ensemble identities and individual faction appearances match TODO-Planner's existing `Data/Expansions/Midnight/12.0/Cosmetics.lua`. Decor links resolve decor records through the housing catalog, avoiding the accidental use of a decor record number as an item ID. The Umbral Dragonhawk and feast platter are achievement rewards, not Brimming Arcana purchases.

## Legends of the Haranir

The seven relic stories award decor; Maku sells additional copies after story unlocks. The catalog also records the Runestone unlock associated with the Cauldron storyline, and On'ohia's Call from **Legends Never Die**. The source text distinguishes a quest reward from an extra-copy purchase.

The Cauldron naming is inconsistent across published data: the world-event guide lists **Bubbling Haranir Cauldron**, while another overview and Maku's vendor table list **Harandar Runestone** for the Cauldron of Echoes unlock. The cauldron's own item tooltip names **The Traveling Flowers** as its vendor requirement. Both real items are retained with their respective published sources; the list does not promise that a single turn-in grants both. On'ohia's Call's published price also disagrees (150 versus 750), so its numeric price is omitted and the tooltip directs the player to Maku.

Sources: [relic reward table](https://www.wowhead.com/guide/player-housing/midnight-decor-quests), [alternative Runestone mapping](https://www.icy-veins.com/wow/news/midnights-weekly-event-gives-players-free-housing-decor-and-a-new-title/), [Maku's live vendor table](https://warcraft.wiki.gg/wiki/Maku), [cauldron item and vendor requirement](https://www.wowhead.com/item=263315/bubbling-haranir-cauldron), [On'ohia's Call](https://www.wowhead.com/item=264259/onohias-call).

Maku is underground. His `62.6,34.4` reference is on the Den interior map; it must not be reused as Harandar coordinates. The waypoint uses the published Harandar location `2413:53.1,50.9`, with the interior location shown in the popup. Sources: [Maku location report](https://www.wowhead.com/npc=255114/maku), [Harandar world-map location](https://umbralmarket.com/housing-hub/replica-root-of-the-world).

## Void Assaults and Ritual Sites

Shared Silvermoon vendors sell mounts/pets and Renown-gated decor for Marl. Triam's cosmetic caches also require Field Accolades (**3405**): armor cache prices are 150 Marl + 5 Accolades; the weapon cache is 200 Marl + 10 Accolades. The popup does not sum these into a misleading single-currency total. Vornin, Triam and Rae'ana are on the Bazaar balcony, around `2393:48.3,49.6`.

Void Assaults additionally list the two reward-pouch pets. Ritual Sites additionally list the hidden encounters, discovered pets, and the crafted lynx mount. Their instructions distinguish Tier 2/3 requirements, the Hex Eagle prerequisite, and a Renown 8 rare. **Soggy Lynx Toy is an inventory quest/puzzle item, not a Toy Box collectible**, so it appears only in the snapdragon instructions.

Sources: [shared vendor prices and unlocks](https://www.icy-veins.com/wow/field-accolade-guide/), [Void Assault pet/drop sources](https://www.wowhead.com/guide/midnight/void-assaults-strikes-incursions-rewards), [Ritual Site discoveries and Lost Armaments](https://www.wowhead.com/guide/midnight/ritual-sites-challenges-locations-rewards), [Method's reward overview](https://www.method.gg/guides/ritual-sites-overview-guide).

All 60 individual Lost Armaments use the existing researched identities in TODO-Planner's `Data/Expansions/Midnight/12.0.5/Cosmetics.lua` (only `detailKey = "lostArmament"` records). This preserves that existing dataset and adds individual collection checks here. Hidden pet/mount item and species IDs were cross-checked against installed HandyNotes Midnight's `daggerspine_point.lua` / `broken_throne.lua` and TODO-Planner's 12.0.5 catalogues. Showdown-only vendors and the separately unlocked Omnium Folio reward are outside these event lists.

## Curse Surges

Vibrant Venomfang comes from the rare **Wriggling Venom-Soaked Satchel** replacement reward. Ruby Writhe and Topaz Skyfang are shared Coiled Isle rare drops, not exclusive Surge rewards. The mask requires a key assembled from three fragments and then opening a separate chest; it is not a direct guaranteed boss drop. The tooltip also records the later report that nearby Glittering Grouper Brinetails can provide fragments, avoiding an incorrect claim that Ss'akrithos is the exclusive source.

Sources: [Curse Surge boss rewards and key chain](https://www.wowhead.com/guide/midnight/cursed-surges-fishing-captain-tokka-reputation-patch-12-1), [Vibrant Venomfang observations](https://www.wowhead.com/ptr/item=276234/vibrant-venomfang). Individual boss armor/weapon appearance identities come from the installed HandyNotes Midnight `zones/coiled_isles.lua` Curse Surge entries (POIs 8936–8940). These are appearances from gear drops, labeled as such. The waypoint leads to the northeastern Surge site, not to every rotating boss simultaneously.

Captain Tokka's independent fishing reputation/vendor progression is outside this direct Surge list. Clearing a Surge enables fishing pools, but it does not directly award those separate reputation purchases. The Cursebreaker title is not in the requested collectible categories.

## Vaults of Atal'Utek

All four event selections expose one shared catalog: the Skull of Er'inye's collectible inventory plus the two event achievement mounts. Currency is **3448**, Corrosive Coin. The vendor location is `2509:51.13,62.37`, with access unlocked through the Vaults introduction. **Altar of Corrosion** requires **Fully Corroded** in addition to its price. Emerald Skyfang requires **Pro Poison Patroller**; Venomous Coiler requires the broader **Assault the Vault** meta.

Sources: [Skull vendor unlock, location and full price table](https://www.method.gg/guides/skull-of-er-inye-corrosive-coins-vendor-location-and-rewards-in-wow-midnight), [Wowhead's collectible inventory and achievement context](https://www.wowhead.com/guide/midnight/vaults-of-atalutek-patch-12-1-zone-activities-rewards-player-power), [Vaults activities and achievement rewards](https://www.icy-veins.com/wow/vaults-of-atalutek-guide), [Altar purchase requirement](https://www.wowhead.com/ptr-2/achievement=63636/fully-corroded). The currency and granting-item links were followed to verify identifiers; mount, pet, and ensemble identities also match TODO-Planner's existing 12.1 catalogues.

## Abyss Anglers

Currency **3373** is Angler Pearls. Depthdiver Tu'nakit's destination is `2437:68.2,20.2`. The six decor pieces and two ensembles are separate purchases. Ka'bubb requires **All Blue Angler**. The current vendor/guide tables quote 2,500 Pearls; older pet-journal sources quote 2,400, recorded in its tooltip. **Ensemble: Abyss Angler** has conflicting published prices (3,000 / 4,500), so its price is left unspecified. Dive suit upgrades, Fused Vitality, and the Idol quest item are not mislabeled as collectible toys.

Sources: [reward identities and unlock requirements](https://www.wowhead.com/guide/midnight/abyss-anglers-location-dives-rewards), [vendor prices](https://www.icy-veins.com/wow/abyss-anglers-guide), [alternative vendor table](https://warcraft.wiki.gg/wiki/Depthdiver_Tu%27nakit), [older pet-journal price/location](https://www.wow-petguide.com/News/600/Patch_12.0.5_Datamining_2026-03-13).

## Collection data and display

Mounts use the mount journal; pets use their species IDs; toys use the Toy Box. Single appearances use Blizzard's transmog collection. Ensembles/arsenals resolve their learned item set, then check every listed appearance; partial sets show a count. Missing or restricted API results remain **Unknown**, never an assumed missing item. Random appearance caches are labeled **Random unlock** rather than assigned a false collected tick.

Housing decor is looked up by granting item or by its separate decor record, then uses the live name/icon/item ID and stored + unredeemed + placed quantities. API definitions: [item-to-set lookup](https://raw.githubusercontent.com/Gethe/wow-ui-source/live/Interface/AddOns/Blizzard_APIDocumentationGenerated/ItemDocumentation.lua), [set contents](https://raw.githubusercontent.com/Gethe/wow-ui-source/live/Interface/AddOns/Blizzard_APIDocumentationGenerated/TransmogDocumentation.lua), [housing catalog lookups and quantity fields](https://raw.githubusercontent.com/Gethe/wow-ui-source/live/Interface/AddOns/Blizzard_APIDocumentationGenerated/HousingCatalogUIDocumentation.lua).

The existing popup and banner gift action are reused. Rows/headings are reused and hidden when switching events; scroll position resets. Refreshes are event-driven while the popup is open. Prices are curated snapshots, not remote vendor queries or drop-rate estimates. No automatic early reminders or event selections are added by reward catalogs.
