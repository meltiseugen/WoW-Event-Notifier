# Midnight event research

Researched **21 November 2026** for Event Notifier. This reference now backs the fourteen Midnight selections and native banner waypoints. Coverage includes the launch activities and the outdoor activities introduced in 12.0.5, 12.1, and 12.1.5. Research uncertainties below still apply; offline checks do not establish live game behavior.

Blizzard announcements and hotfixes take priority over older guides. Coordinates below are published or installed-addon references, not measurements verified in a running WoW client. A reward's weekly/daily lockout is separate from how often its event occurs.

## Existing selections, one by one

### 1. Void Assaults

- **Recurrence:** completion-driven, not an hourly clock. Void Strikes move to another location after completion. Completing enough Strikes fills shared progress toward a larger Void Incursion.
- **Rotation:** Eversong Woods and Zul'Aman alternate on a weekly basis. That describes the active zone, not the frequency of individual Strikes.
- **Location:** moving objectives in map `2395` (Eversong Woods) or `2437` (Zul'Aman). There is no single permanent event waypoint.
- **Notification recommendation:** announce a newly active Strike/Incursion and suppress repeated updates for that occurrence. Do not derive a future start from a fixed interval. The two-minute preparation phase described for Incursions is a phase of an already triggered event.
- **Waypoint:** retain the active POI's map and position. Refresh the target if the objective moves. Numeric POI coverage still needs a live capture; the addon currently falls back to English names/atlas text here.

Sources: [Blizzard's 12.0.5 preview](https://news.blizzard.com/en-gb/article/24267938/take-a-look-ahead-at-the-12-0-5-content-update), [Wowhead's Void Assault research](https://www.wowhead.com/guide/midnight/void-assaults-strikes-incursions-rewards).

### 2. Aqir Invasions

- **Recurrence:** every hour at **:00**. The active zone alternates weekly between Eversong Woods and Zul'Aman.
- **Phases:** ten minutes of public objectives, followed by an Aqir Monstrosity. Objectives appear sequentially around the zone; the boss has its own location.
- **Unresolved duration:** Method describes a five-minute boss window; Icy Veins describes ten minutes. Blizzard confirms the objective phase followed by the boss, without specifying the boss timeout in the checked announcement. Read the current boss timer rather than choosing an unverified total duration.
- **Notification recommendation:** retain the hourly start and the existing opt-in 1–10 minute early reminder. A weekly scheduler entry is the zone's availability window, not a week-long invasion.
- **Waypoint:** use the current objective's live pin, then the boss pin when it appears. A broad zone/continent marker is not necessarily a precise objective. Do not invent coordinates before the next objective is exposed.
- **Known aliases:** `8812`, `8813`, `9026`, `9027`, `9045`; deduplicate them as one hourly occurrence.

Sources: [Blizzard's 12.1.5 announcement](https://news.blizzard.com/en-us/article/24307306/midnight-s-12-1-5-content-update-is-now-live), [Method's observed event flow](https://www.method.gg/guides/aqir-invasions-midnight-world-event-overview-patch-12-1-5), [Icy Veins' live guide](https://www.icy-veins.com/wow/aqir-invasions-guide). The installed HandyNotes reference also confirms the hourly start and weekly zone rotation, but describes only the ten-minute objective phase.

**Implementation:** synthesized **:00–:10** windows now describe the objective phase explicitly. Live short boss timers, task objectives, and boss vignettes can represent the subsequent phase. Both phases share hourly duplicate suppression. The code does not guess a five- or ten-minute boss lifetime when no boss data is present.

### 3. Stormarion Assault

- **Recurrence:** every **30 minutes**. A run lasts approximately 15 minutes, including an initial five-minute preparation period and three enemy waves.
- **Location:** Stormarion Citadel, Voidstorm, map `2405`, approximately **26.4, 67.6**.
- **Reward cadence:** the weekly reward does not mean the assault happens only once a week.
- **Notification recommendation:** once per assault occurrence, with optional user-added 1–10 minute early reminders using its actual start from the scheduler. The checked sources establish the interval, not a region-independent clock anchor, so do not assume specific minute offsets. No early reminder is added by default.
- **Waypoint:** the live event pin first; the citadel coordinate is a useful fixed fallback.
- **Known POIs:** `8419`, `8421`, `8422`; verify whether these represent aliases or distinct phases before using each as a separate notification identity.

Sources: [Blizzard's Voidstorm overview](https://worldofwarcraft.blizzard.com/en-us/news/24259138), [Wowhead's event guide and location](https://www.wowhead.com/guide/midnight/world-and-zone-events-locations-rewards), [observed assault phases](https://www.wowhead.com/news/push-back-the-void-in-the-stormarion-assault-world-event-380643?page=3).

### 4. Abundance: Abundant Harvest

- **Recurrence:** the empowered location changes every **8 hours**, across four caves. Ordinary Abundance is repeatable and started by speaking to Dundun; its three-minute run timer is not a global recurrence timer.
- **Participation:** Abundant Harvest requires a Shard of Dundun. Its weekly resource/reward limits are separate from the eight-hour location rotation.
- **Notification recommendation:** once per empowered-location window. Do not announce the always-present ordinary cave entrances as new events. Use the actual scheduler window to identify the empowered cave.
- **Waypoint references:**

| Cave | Map | X | Y | Harvest POI |
| --- | --- | --- | --- | --- |
| Watha'nan Crypts, Eversong Woods | 2395 | 56.78 | 65.79 | 8528 |
| Loaknit Den, Zul'Aman | 2437 | 31.62 | 26.14 | 8525 |
| Floaret Grotto, Harandar | 2413 | 66.14 | 61.69 | 8527 |
| Abundant Voidburrow, Voidstorm | 2405 | 38.82 | 53.31 | 8526 |

Source for cadence, activation, and coordinates: [Method's Abundance field guide](https://www.method.gg/guides/abundance-midnight-event-and-vendor-rewards-guide). The POI-to-zone mapping comes from installed HandyNotes: Midnight v173, `zones/abundance.lua:100–112`. Normal entrance POIs `8415–8418` remain excluded. Prefer a matching live pin to a fallback coordinate.

### 5. Curse Surges

- **Recurrence:** every **30 minutes** after the **15 September 2026** hotfix. Older 45-minute guides are outdated.
- **Location:** five event sites on the Coiled Isle, map `2512`. Read which site is next from the scheduler; do not infer a permanent site order or clock anchor from the interval alone.
- **Notification recommendation:** once per scheduled Surge, retaining the existing optional 1–10 minute early reminder. Daily loot eligibility is separate from the event's recurrence.
- **Waypoint references:** these are boss locations recorded by installed HandyNotes: Midnight v173, not guaranteed gathering points for the opening objective.

| Boss/site | POI | NPC | X | Y |
| --- | --- | --- | --- | --- |
| Looming Mutagenitor | 8936 | 255088 | 26.40 | 64.80 |
| Venom Lancer Ori'kassi | 8937 | 255927 | 67.20 | 77.40 |
| Vassti, the Exalted Broodmother | 8938 | 257863 | 45.20 | 28.40 |
| Ss'akrithos | 8939 | 258254 | 71.20 | 31.30 |
| Malformed Leviathan | 8940 | 255087 | 46.90 | 62.20 |

Sources: [Blizzard hotfixes, September 15 entry](https://news.blizzard.com/en-us/article/24296142/hotfixes-october-6-2026), [Blizzard's Coiled Isle overview](https://news.blizzard.com/en-gb/article/24293963/follow-the-snakes-to-the-coiled-isle-for-new-adventures). Boss/POI/coordinate mapping: installed `HandyNotes_Midnight/zones/coiled_isles.lua:229–296`. Nearby staging coordinates in [player observations](https://www.wowhead.com/ptr/quest%3D96935/curse-surge) differ, especially at the Broodmother site; use live event coordinates when available.

## Other Midnight activities missing from the selection

### Saltheril's Soiree / runestone defenses

**Type:** weekly faction activity with player-triggered public defenses, not a scheduled hourly start. Charging a runestone with Latent Arcana triggers its defense. A weekly quest reminder and a live defense alert would be different features.

The hub is Saltheril's Haven, Eversong Woods, approximately `2395:42.6,47.2`. Published runestone references from Method are:

| Runestone | Map | X | Y |
| --- | --- | --- | --- |
| Elrendar River | 2395 | 47.36 | 58.61 |
| Ath'ran | 2395 | 38.36 | 55.54 |
| Dawnstar Spire | 2395 | 61.77 | 61.77 |
| Sanctum of the Moon | 2395 | 41.13 | 73.83 |
| Sunstrider Isle | 2395 | 40.48 | 13.61 |

**Uncertainty:** other published guides disagree on Elrendar River and Ath'ran coordinates. Keep these as research references until live pins confirm them. Do not send a defense notification to the quest/vendor hub.

Sources: [Blizzard's launch activity list](https://news.blizzard.com/en-us/article/24223312/midnight-new-activities-for-everyone), [Method's runestone observations](https://www.method.gg/guides/forever-song-eversong-woods-zone-achievement-guide), [alternate coordinates and activation observations](https://gamesfuze.com/guides/wow-midnight-defend-a-runestone-at-saltherils-soiree-in-eversong/).

### Legends of the Haranir

**Type:** weekly quest/scenario started by the player, not a timed public spawn. The questgiver is Zur'ashar Kassameh in the Den's reliquary, Harandar, approximately `2413:54.2,53.0`.

**Lockout nuance:** March's once-per-account rule is not a complete description of the current system. Later Blizzard hotfixes permit repeatable versions on multiple characters after the Warband has completed the first-time versions. Completion tracking therefore uses the current character's weekly story flags and observed first-time story turn-ins, rather than account-wide or renown-reward completion.

Implemented as a daily login reminder until the character completes the story quest for the current weekly reset, with a waypoint to the questgiver. No early countdown.

Sources: [questgiver and weekly structure](https://www.wowhead.com/guide/midnight/world-and-zone-events-locations-rewards), [Blizzard's later repeatable-quest hotfix](https://news.blizzard.com/en-us/article/24276957/hotfixes-june-12-2026). The latter supersedes blanket account-wide claims in launch-era guides.

### Ritual Sites

**Type:** repeatable 1–5 player instances; the available site rotates weekly between Daggerspine Point and Broken Throne. No public hourly start.

Installed HandyNotes v173 records the outdoor entry obelisks at `2395:37.58,67.50` (Daggerspine Point, POI `8615`) and `2437:29.56,79.30` (Broken Throne, POI `8614`). The interior maps are `2594` and `2585` respectively. Older guides give different outdoor entrance coordinates, so live entrance pins should resolve the destination.

Implemented as a weekly rotation/availability reminder pointing to the outdoor entrance. Interior-map coordinates are not reused for an outdoor waypoint.

Sources: [Blizzard's description](https://news.blizzard.com/en-gb/article/24267938/take-a-look-ahead-at-the-12-0-5-content-update), [observed weekly rotation](https://www.wowhead.com/news/ritual-sites-overview-in-midnight-patch-12-0-5-381321). Local entry references: `zones/daggerspine_point.lua:96–109` and `zones/broken_throne.lua:92–105` in installed HandyNotes.

### Abyss Anglers

**Type:** repeatable activity started at Depthdiver Jeju. The checked sources establish player activation, not a fixed public spawn schedule or an hourly countdown. There is no associated weekly quest in the checked guide.

**Location:** offshore Zul'Aman, approximately `2437:68.2,20.0`, at the NPC who starts the dive. This is an entry waypoint, not an underwater objective location.

Implemented as an optional daily login visit reminder. It does not fabricate a public start timer.

Sources: [Blizzard's 12.0.5 notes](https://news.blizzard.com/en-gb/article/24271855/12-0-5-content-update-notes), [location and activation guide](https://www.icy-veins.com/wow/abyss-anglers-guide).

### Vaults of Atal'Utek: Temple activities and Ancient Foes

**Type:** a genuinely missing public-event family in the Vaults, map `2509`, beneath the Coiled Isle (`2512`). These should not be bundled into Curse Surges.

| Activity | Recurrence/trigger | Suggested alert |
| --- | --- | --- |
| Temple Patrols | Active tasks change every 10 minutes | Optional rotation alert, grouped to avoid one banner per task |
| Temple Strikes | Completion-driven; another starts elsewhere | New active objective |
| Temple Incursions | After two Strikes, according to Method | New Incursion; no fixed advance countdown |
| Ancient Foes | Successful Incursion completion | Boss available |

All use live objective locations. A published **access** reference is the Western Fang entrance at `2509:31.10,64.94`; this is on the Vaults map and is not a coordinate on the surface map. Warleader Abdumati is reported at `2509:47.23,60.97`. Neither is the location of every event. No reliable complete numeric POI mapping was established in this research; current detection uses English names on live POIs, task quests, and vignettes. Numeric identifiers can extend language coverage after an in-game capture.

Sources: [Blizzard's public-event family overview](https://news.blizzard.com/en-gb/article/24293963/follow-the-snakes-to-the-coiled-isle-for-new-adventures), [Method's observed phases and triggers](https://www.method.gg/guides/vaults-of-atal-utek-wow-midnight-world-activity-overview), [access reference](https://www.method.gg/guides/mounts/assault-the-vault-meta-achievement-venomous-coiler-mount-guide). Alert choices are implementation recommendations, not Blizzard rules.

### Related activities to keep separate

Lairs such as The Tidebound Grotto are instanced boss encounters with a weekly lockout; Prey is a player-directed hunt system. Decor Duels is entered through the PvP Group Finder, and the Labyrinth of Kindo'jan is an instanced challenge. These do not establish another shared outdoor start timer. See [Blizzard's Season 2 overview](https://news.blizzard.com/en-gb/article/24294369/midnight-season-2-is-now-live), [Lair lockout details](https://news.blizzard.com/en-gb/article/24295090/midnight-curse-of-ula-tek-pre-season-details), and [12.1.5 overview](https://news.blizzard.com/en-us/article/24307306/midnight-s-12-1-5-content-update-is-now-live).

## Waypoint implementation reference

**Implemented without TomTom:** Blizzard exposes event maps, POI coordinates, user waypoints, and navigation tracking. `Core/Waypoints.lua` handles the destinations below and the banner's left-click sets the native waypoint; right-click still dismisses.

1. Identify an occurrence with its event key, POI ID, and actual start/end. `C_EventScheduler.GetEventUiMapID(areaPoiID)` can resolve an event map. Scheduled entries themselves have no coordinate pair. Source: [Blizzard-generated scheduler API](https://raw.githubusercontent.com/Gethe/wow-ui-source/live/Interface/AddOns/Blizzard_APIDocumentationGenerated/EventSchedulerUIDocumentation.lua).
2. Read `C_AreaPoiInfo.GetAreaPOIInfo(uiMapID, areaPoiID)`. Its `position` belongs to the map used for that lookup. Store that map and normalized X/Y together. `linkedUiMapID` can point to another map; it is not permission to reuse the same coordinates on that map. Source: [Blizzard-generated POI API](https://raw.githubusercontent.com/Gethe/wow-ui-source/live/Interface/AddOns/Blizzard_APIDocumentationGenerated/AreaPoiInfoDocumentation.lua) and [Blizzard's map-specific POI lookup](https://raw.githubusercontent.com/Gethe/wow-ui-source/live/Interface/AddOns/Blizzard_SharedMapDataProviders/AreaPOIDataProvider.lua).
3. `Core/Core.lua` carries the event key, map ID, and applicable POI, task quest, or vignette identifier into the queued banner. The waypoint module resolves coordinates when clicked, avoiding a stale saved coordinate for a moving objective.
4. A banner left-click resolves its live destination or a matching fixed fallback above. Right-click dismisses. Waypoints are set by the click, not automatically replaced when several banners arrive together.
5. Check `C_Map.CanSetUserWaypointOnMap(mapID)`, create a `UiMapPoint`, and call `C_Map.SetUserWaypoint(point)`. Respect its boolean result. Then `C_SuperTrack.SetSuperTrackedUserWaypoint(true)` can request the navigation arrow. Sources: [map API](https://raw.githubusercontent.com/Gethe/wow-ui-source/live/Interface/AddOns/Blizzard_APIDocumentationGenerated/MapDocumentation.lua), [tracking API](https://raw.githubusercontent.com/Gethe/wow-ui-source/live/Interface/AddOns/Blizzard_APIDocumentationGenerated/SuperTrackManagerDocumentation.lua), and the installed Krowi guide's existing `Gui/Guide/Waypoint.lua` implementation.

Published coordinates in the tables use **0–100**; the game waypoint uses **0–1**. For example, Stormarion's `26.4,67.6` becomes `0.264,0.676`. A map name or a weekly zone banner alone is insufficient to locate a moving objective. Availability and map support must be checked in-game, especially underground, in locked phases, and before an upcoming event exposes its pin.

## Implementation priorities

The implementation includes Aqir phase wording and live boss detection, destination propagation, left-click waypoints, Vaults/runestone name-based live detection, character-specific weekly visit reminders, daily Abyss Anglers reminders, and a scrollable grouped checklist. Expansion early reminders support **Aqir, Stormarion Assault, and Curse Surges**, with multiple independent 1–10 minute settings added through + and removed through -. Holidays separately support daily early reminder windows in days; see [holiday research](holidays.md).

Soiree completion checks use the four Fortify the Runestones quests `90573–90576` ([Farstriders reference](https://www.wowhead.com/quest%3D90575/fortify-the-runestones-farstriders)). Legends checks the seven weekly story reward quests `92716, 92719, 92720, 92721, 92722, 92724, 92725` ([weekly storyline](https://www.wowhead.com/storyline/legends-of-the-haranir-6209), [Wey'nan's Ward](https://www.wowhead.com/quest=92716/the-story-of-weynans-ward)). Neither `89268` (Lost Legends, selecting a relic) nor `93932` (Legendary Prosperity, a renown reward) proves the weekly story was completed. First-time story reward turn-ins `88993–88999` also count when observed by the addon; their permanent completion flags alone cannot establish the reset in which they were finished ([first-time storyline](https://www.wowhead.com/quest=88996/the-echoless-flame)).

For these two selected activities, reminder history is keyed by character GUID, weekly reset, and realm calendar day. Remind on login/selection once each day until a reward quest is turned in, and suppress further reminders for that character until the next weekly reset. Completion clears matching live and queued banners, including while hovered or positioning notifications; labeled test samples remain available. Completing quests while the selection is off is still recorded. Staying online across midnight or reset does not create another login reminder. Existing once-per-week Ritual Sites and General's daily Timewalking cadence are unchanged. A first-time Legends story completed before the addon was running cannot be dated retroactively from its permanent flag.

The visit reminders do not infer that an NPC has unlocked quests. Completion checks use Blizzard's character-specific [quest API](https://raw.githubusercontent.com/Gethe/wow-ui-source/live/Interface/AddOns/Blizzard_APIDocumentationGenerated/QuestLogDocumentation.lua). Task and vignette reads use Blizzard's generated [task API](https://raw.githubusercontent.com/Gethe/wow-ui-source/live/Interface/AddOns/Blizzard_APIDocumentationGenerated/QuestTaskInfoDocumentation.lua) and [vignette API](https://raw.githubusercontent.com/Gethe/wow-ui-source/live/Interface/AddOns/Blizzard_APIDocumentationGenerated/VignetteInfoDocumentation.lua). Weekly identities use [Blizzard's reset API](https://raw.githubusercontent.com/Gethe/wow-ui-source/live/Interface/AddOns/Blizzard_APIDocumentationGenerated/DateAndTimeDocumentation.lua).

No in-game schedule, map-pin, or waypoint behavior was validated during this research. Remaining checks are exact phase/alias identities, Aqir boss lifetime, contested entrance/runestone coordinates, and live identifiers for newly identified activities.
