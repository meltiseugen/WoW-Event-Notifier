# Aqir reward prototype

Implemented 23 November 2026. One reward popup is shared by the Aqir selection's Rewards button and the gift icon on its banners, including Test All samples. This is a vendor collectible catalog, not a drop-chance list. Existing banner clicks still set the event waypoint or dismiss the banner. The separate Vendor waypoint button sends the player to Estelia Archtender at approximately `2393:39.4,80.3` in Silvermoon.

## Catalog and price baseline

All twelve vendor collectibles are included. Costs below are **12.1.5 Voidlight Marl** prices, with **Aqir Research Enclave** reputation requirements. The popup labels that baseline and totals one copy of each at **11,700 Marl**. Multiple decor copies are not included in that total.

| Reward | Item ID | Type | Marl | Reputation |
| --- | --- | --- | ---: | --- |
| Corrupted Swarmer | [276926](https://www.wowhead.com/item=276926) | Mount | 2,500 | Exalted |
| Aqir Wingreaver | [274927](https://www.wowhead.com/item=274927) | Pet, species 5068 | 1,000 | Friendly |
| Aqir Scuttler | [274923](https://www.wowhead.com/item=274923) | Pet, species 5066 | 1,000 | Honored |
| Aqir Razorwing | [276927](https://www.wowhead.com/item=276927) | Pet, species 5100 | 2,000 | Revered |
| Curse of the Aqir | [275039](https://www.wowhead.com/item=275039) | Toy | 2,500 | Exalted |
| Dormant Brood Egg | [275873](https://www.wowhead.com/item=275873) | Decor | 250 | Friendly |
| Nourished Brood Eggs | [275869](https://www.wowhead.com/item=275869) | Decor | 250 | Friendly |
| Dormant Brood Egg Cluster | [275879](https://www.wowhead.com/item=275879) | Decor | 250 | Honored |
| Nourished Brood Egg Cluster | [275867](https://www.wowhead.com/item=275867) | Decor | 250 | Honored |
| Dormant Clutch of Brood Eggs | [275871](https://www.wowhead.com/item=275871) | Decor | 350 | Revered |
| Nourished Clutch of Brood Eggs | [275865](https://www.wowhead.com/item=275865) | Decor | 350 | Revered |
| Aqir Hunter's Trophy | [280050](https://www.wowhead.com/item=280050) | Decor | 1,000 | Exalted |

Inventory, costs, and rank gates were cross-checked against [Wowhead's event guide](https://www.wowhead.com/guide/midnight/aqir-invasions-locations-reputation-rewards), its linked individual item records, and [Icy Veins' reward table](https://www.icy-veins.com/wow/aqir-invasions-guide). The vendor is [Estelia Archtender, NPC 266188](https://www.wowhead.com/npc=266188/estelia-archtender). Pet species IDs were also cross-checked with the installed TODO-Planner's reviewed Midnight 12.1.5 collection entries; its code is not imported or required.

The event also has the [Bane of the Swarm achievement/title](https://www.wowhead.com/achievement=63659/bane-of-the-swarm), separate from these twelve vendor items. No additional transmog set was found in the researched collectible vendor inventory. The weekly research satchel's equipment and reputation-catch-up vouchers are not included in this cosmetic popup.

[12.1.7 PTR reporting](https://www.wowhead.com/news/complete-aqir-invasions-before-their-removal-in-12-1-7-for-cheaper-rewards-383693) describes removal of invasions, increased cosmetic prices, and removal of reputation gates. The prototype does not silently apply PTR prices to the 12.1.5 catalog. It does not remotely inspect the merchant's current stock, discounts, or affordability, and ownership does not imply the player currently meets a purchase requirement. Review the price baseline when changing target patches.

## Ownership and item display

- Mount: resolve the journal mount ID from the item with `C_MountJournal.GetMountFromItem`, then read the `isCollected` return from `GetMountInfoByID`. No journal filters are changed. Source: [Blizzard-generated mount API](https://raw.githubusercontent.com/Gethe/wow-ui-source/live/Interface/AddOns/Blizzard_APIDocumentationGenerated/MountJournalDocumentation.lua).
- Pets: `C_PetJournal.GetNumCollectedInfo(speciesID)` gives the count for that species; a positive count displays Collected. This matches the existing direct species lookup used by the sibling TODO-Planner collection scanner and avoids walking or filtering the entire journal.
- Toy: `PlayerHasToy(itemID)` supplies collected status. Source: [Blizzard's Toy Box implementation](https://raw.githubusercontent.com/Gethe/wow-ui-source/live/Interface/AddOns/Blizzard_Collections/Mainline/Blizzard_ToyBox.lua).
- Decor: `C_HousingCatalog.GetCatalogEntryInfoByItem(itemID)` supplies `totalNumStored`, `remainingRedeemable`, and `totalNumPlaced`. Add all three: stored excludes unredeemed entries, while placed copies exist outside storage. A zero count displays Owned: 0; this is current catalog ownership, not a permanent record of past purchases or unlearned items in bags. Source: [Blizzard-generated housing catalog API](https://raw.githubusercontent.com/Gethe/wow-ui-source/live/Interface/AddOns/Blizzard_APIDocumentationGenerated/HousingCatalogUIDocumentation.lua).
- Names/icons: cached `C_Item.GetItemInfo` and `GetItemIconByID`, with a curated English name and question-mark icon until data arrives. `RequestLoadItemDataByID` is requested once per uncached item per popup opening. Source: [Blizzard-generated item API](https://raw.githubusercontent.com/Gethe/wow-ui-source/live/Interface/AddOns/Blizzard_APIDocumentationGenerated/ItemDocumentation.lua). Hover uses the ordinary `GameTooltip:SetItemByID` item tooltip.
- The current Marl balance comes from `C_CurrencyInfo.GetCurrencyInfo(3316)`. No purchases are made by this addon.

Missing APIs, unavailable records, inaccessible values, and failed reads yield Unknown, not Missing. Reads run on popup opening and coalesced item/collection/housing/currency updates. Hidden windows do no collection work and there is no update-loop polling. Combat state updates the vendor button; the shared waypoint helper also rejects combat, unsupported maps, and failed native waypoint calls.

## Interaction and validation

The options Rewards button has its own click area beside the Aqir label and does not change the checkbox. The notification gift uses a separate mouse target; its left-click opens rewards, its right-click dismisses the parent banner, and its hover participates in the existing global fade pause. Hover ownership tracks the card and mouse target separately so late parent/child leave events cannot release the wrong pause. Preview cards remain mouse-transparent and do not gain gift controls. Pooled frames update gift visibility when reused or when leaving positioning mode.

Focused mocked checks cover the existing addon behavior plus reward totals and grouping, popup reuse, ownership states, all three decor quantity sources, nil/restricted/failing API reads, asynchronous localized item names/icons, standard tooltips, coalesced updates, idle hidden windows, vendor navigation, combat restrictions, and gift/hover/dismiss/pool/preview interactions. Mock checks establish neither native WoW rendering nor live ownership or arrival accuracy.

In-game acceptance: `/reload`; open `/en` > Expansions > Midnight > Rewards beside Aqir Invasions; scroll all four reward groups; compare known collected/uncollected items and placed decor against the Collections/Housing UI; hover rows; set the vendor waypoint; close with Escape. Under Settings, use Test All and click the Aqir banner gift. Verify hover pause, right-click dismissal, the banner's ordinary waypoint click, and reopening the same popup from either entry point. Confirm that learning a collectible or changing currency while the window is open refreshes its state.
