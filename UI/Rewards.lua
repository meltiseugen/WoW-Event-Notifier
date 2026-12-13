local _, addon = ...
local window, queued, hoveredRow
local requestedItems = {}
local visibleItems = {}
local loadingTimer, loadingAttempt
local loadingDelays = { 0.2, 0.5, 1, 2, 4 }

local function CurrentCatalog()
    return window and window.catalog
end

local function Call(func, ...)
    if type(func) ~= "function" then return end
    local ok, a, b, c, d, e, f, g, h, i, j, k, l, m = pcall(func, ...)
    if ok then return a, b, c, d, e, f, g, h, i, j, k, l, m end
end

local function Number(value)
    return addon:Accessible(value) and type(value) == "number" and value == value and value >= 0
end

local function Amount(value)
    return BreakUpLargeNumbers and BreakUpLargeNumbers(value) or tostring(value)
end

function addon:HasEventRewards(eventKey)
    return self.rewardCatalogs[eventKey] ~= nil
end

local function DecorInfo(item)
    if item.decorID and Enum and Enum.HousingCatalogEntryType then
        return Call(C_HousingCatalog and C_HousingCatalog.GetCatalogEntryInfoByRecordID,
            Enum.HousingCatalogEntryType.Decor, item.decorID)
    elseif item.itemID then
        return Call(C_HousingCatalog and C_HousingCatalog.GetCatalogEntryInfoByItem, item.itemID)
    end
end

-- nil means unavailable/restricted, never an inferred missing collectible.
function addon:GetRewardOwnership(item)
    if item.benefit or item.customization or item.pieceCount then return end
    if item.group == "Mounts" then
        local mountID = Call(C_MountJournal and C_MountJournal.GetMountFromItem, item.itemID)
        if not Number(mountID) or mountID == 0 then return end
        local collected = select(11, Call(C_MountJournal and C_MountJournal.GetMountInfoByID, mountID))
        if self:Accessible(collected) and type(collected) == "boolean" then return collected and 1 or 0 end
    elseif item.group == "Pets" then
        if item.creatureID then
            local count = select(2, Call(C_PetJournal and C_PetJournal.GetNumPetsInJournal, item.creatureID))
            if Number(count) then return count end
        end
        local speciesID = item.speciesID
        if not speciesID and item.itemID then
            speciesID = select(13, Call(C_PetJournal and C_PetJournal.GetPetInfoByItemID, item.itemID))
        end
        if not Number(speciesID) or speciesID == 0 then return end
        local count = Call(C_PetJournal and C_PetJournal.GetNumCollectedInfo, speciesID)
        if Number(count) then return count end
    elseif item.group == "Toys" then
        local collected = Call(PlayerHasToy, item.itemID)
        if self:Accessible(collected) and type(collected) == "boolean" then return collected and 1 or 0 end
    elseif item.group == "Decor" then
        local info = DecorInfo(item)
        if self:Accessible(info) and type(info) == "table"
            and Number(info.totalNumStored) and Number(info.remainingRedeemable) and Number(info.totalNumPlaced) then
            return info.totalNumStored + info.remainingRedeemable + info.totalNumPlaced
        end
    elseif item.group == "Cosmetics" and item.bundle then
        local setID = Call(C_Item and C_Item.GetItemLearnTransmogSet, item.itemID)
        if not Number(setID) or setID == 0 then return end
        local appearances = Call(C_Transmog and C_Transmog.GetAllSetAppearancesByID, setID)
        if not self:Accessible(appearances) or type(appearances) ~= "table" or #appearances == 0 then return end
        local collected = 0
        for _, appearance in ipairs(appearances) do
            if not self:Accessible(appearance) or type(appearance) ~= "table"
                or not Number(appearance.itemModifiedAppearanceID) then return end
            local known = Call(C_TransmogCollection and C_TransmogCollection.PlayerHasTransmogItemModifiedAppearance,
                appearance.itemModifiedAppearanceID)
            if not self:Accessible(known) or type(known) ~= "boolean" then return end
            if known then collected = collected + 1 end
        end
        return collected == #appearances and 1 or 0, collected, #appearances
    elseif item.group == "Cosmetics" and not item.container then
        local collected = Call(C_TransmogCollection and C_TransmogCollection.PlayerHasTransmogByItemInfo, item.itemID)
        if self:Accessible(collected) and type(collected) == "boolean" then return collected and 1 or 0 end
    end
end

local function Price(item, catalog)
    if item.costText then return item.costText end
    if not Number(item.cost) then return item.source or "See source" end
    local price = Amount(item.cost) .. " " .. (item.currencyName or catalog.currencyName or "gold")
    if item.extraCostText then price = price .. " + " .. item.extraCostText end
    return price
end

local function Destination(catalog)
    local destination = catalog.vendor or catalog.destination
    if destination and destination.factionWaypoints then
        local faction = Call(UnitFactionGroup, "player")
        return { name = destination.factionNames and destination.factionNames[faction] or destination.name, location = destination.location,
            waypoint = destination.factionWaypoints[faction] }
    end
    return destination
end

local function RewardTooltip(row)
    hoveredRow = row
    local item, catalog = row.item, CurrentCatalog()
    GameTooltip:SetOwner(row, "ANCHOR_RIGHT")
    if item.benefit then
        GameTooltip:SetText(item.name)
        GameTooltip:AddLine(item.kind .. " - " .. item.duration, 1, 0.82, 0, true)
        GameTooltip:AddLine(item.description, 1, 1, 1, true)
        GameTooltip:AddLine("How to get it: " .. item.source, 0.8, 0.8, 0.8, true)
        if item.note then GameTooltip:AddLine(item.note, 0.8, 0.8, 0.8, true) end
        GameTooltip:Show()
        return
    end
    if row.itemID then GameTooltip:SetItemByID(row.itemID)
    else GameTooltip:SetText(item.name) end
    GameTooltip:AddLine(Price(item, catalog), 1, 0.82, 0, true)
    if item.reputation then GameTooltip:AddLine("Requires: " .. item.reputation, 1, 1, 1, true) end
    local source = item.source or (catalog.vendor and catalog.vendor.name)
    if source and (Number(item.cost) or item.costText) then GameTooltip:AddLine("Source: " .. source, 1, 1, 1, true) end
    if item.note then GameTooltip:AddLine(item.note, 0.8, 0.8, 0.8, true) end
    if item.bundle then
        local _, collected, total = addon:GetRewardOwnership(item)
        if total then GameTooltip:AddLine("Set appearances: " .. collected .. "/" .. total, 0.8, 0.8, 0.8)
        else GameTooltip:AddLine("Set collection data unavailable; inspect the item tooltip.", 0.8, 0.8, 0.8, true) end
    end
    GameTooltip:Show()
end

local function Label(parent, template, x, y, width, multiline)
    local label = parent:CreateFontString(nil, "OVERLAY", template)
    label:SetPoint("TOPLEFT", x, y)
    label:SetWidth(width)
    label:SetJustifyH("LEFT")
    label:SetWordWrap(multiline == true)
    if not multiline then label:SetMaxLines(1) end
    return label
end

local function CancelLoadingRefresh()
    if loadingTimer then loadingTimer:Cancel(); loadingTimer = nil end
end

local function RefreshWhenLoaded(unresolved)
    if not unresolved then CancelLoadingRefresh(); return end
    if loadingTimer then return end
    local delay = loadingDelays[(loadingAttempt or 0) + 1]
    if not delay then return end
    loadingAttempt = (loadingAttempt or 0) + 1
    -- Some collection caches settle after their item-load event. Retry only
    -- during this opening's short loading window, never continuously.
    loadingTimer = C_Timer.NewTimer(delay, function()
        loadingTimer = nil
        addon:UpdateEventRewards()
    end)
end

local function UpdateBenefitRow(row, item, catalog)
    row.itemID = nil
    row.nameLabel:SetText(item.name)
    local icon = item.icon
        or (item.spellID and Call(C_Spell and C_Spell.GetSpellTexture, item.spellID))
        or (item.itemID and Call(C_Item and C_Item.GetItemIconByID, item.itemID))
        or catalog.benefitIcon
    local validIcon = Number(icon) and icon > 0 or addon:Accessible(icon) and type(icon) == "string" and icon ~= ""
    row.icon:SetTexture(validIcon and icon or "Interface\\Icons\\INV_Misc_QuestionMark")
    row.requirements:SetText(item.duration .. "\n" .. item.description)
    row.status:SetText("|cffffcc66" .. item.kind .. "|r")
end

function addon:UpdateEventRewards()
    if not window or not window:IsShown() then return end
    local catalog = CurrentCatalog()
    local unresolved = false
    for index = 1, window.rowCount do
        local row = window.rows[index]
        local item = row.item
        if item.benefit then
            UpdateBenefitRow(row, item, catalog)
        else
            local info = item.group == "Decor" and DecorInfo(item)
            if not self:Accessible(info) or type(info) ~= "table" then info = nil end
            local itemID = item.itemID or (info and info.itemID)
            if not Number(itemID) or itemID == 0 then itemID = nil end
            row.itemID = itemID
            if itemID then visibleItems[itemID] = true end
            local name = itemID and Call(C_Item and C_Item.GetItemInfo, itemID)
            if not self:Accessible(name) or type(name) ~= "string" or name == "" then
                name = info and info.name or item.name
                if not self:Accessible(name) or type(name) ~= "string" then name = item.name end
                if itemID and not requestedItems[itemID] then
                    requestedItems[itemID] = true
                    Call(C_Item and C_Item.RequestLoadItemDataByID, itemID)
                end
            end
            row.nameLabel:SetText(name)
            local icon = itemID and Call(C_Item and C_Item.GetItemIconByID, itemID) or (info and info.iconTexture)
            if not icon and item.speciesID then
                icon = select(2, Call(C_PetJournal and C_PetJournal.GetPetInfoBySpeciesID, item.speciesID))
            end
            icon = icon or item.icon
            local validIcon = Number(icon) and icon > 0 or self:Accessible(icon) and type(icon) == "string" and icon ~= ""
            row.icon:SetTexture(validIcon and icon or "Interface\\Icons\\INV_Misc_QuestionMark")
            row.requirements:SetText(Price(item, catalog) .. (item.reputation and " - " .. item.reputation or ""))
            local count, collected, total = self:GetRewardOwnership(item)
            local loading = count == nil and not item.customization and not item.pieceCount and not item.container
            if loading then
                unresolved = true
                -- A cached name does not mean collection metadata is ready.
                if itemID and not requestedItems[itemID] then
                    requestedItems[itemID] = true
                    Call(C_Item and C_Item.RequestLoadItemDataByID, itemID)
                end
            end
            if item.pieceCount then
                row.status:SetText("|cffaaaaaa" .. item.pieceCount .. " pieces|r")
            elseif item.container then
                row.status:SetText("|cffaaaaaaRandom unlock|r")
            elseif count == nil then
                local waiting = loading and (loadingTimer or loadingDelays[(loadingAttempt or 0) + 1])
                row.status:SetText(waiting and "|cffaaaaaaLoading...|r" or "|cffaaaaaaUnknown|r")
            elseif item.group == "Decor" then
                row.status:SetText((count > 0 and "|cff66dd88" or "|cffffcc66") .. "Owned: " .. Amount(count) .. "|r")
            elseif total and collected > 0 and collected < total then
                row.status:SetText("|cffffcc66" .. collected .. "/" .. total .. " collected|r")
            else
                row.status:SetText(count > 0 and "|cff66dd88Collected|r" or "|cffffcc66Missing|r")
            end
        end
    end
    local currency = catalog.currencyID and Call(C_CurrencyInfo and C_CurrencyInfo.GetCurrencyInfo, catalog.currencyID)
    local balance = self:Accessible(currency) and type(currency) == "table" and currency.quantity
    if catalog.currencyItemID then
        balance = Call(C_Item and C_Item.GetItemCount, catalog.currencyItemID, true, false, true, true)
    elseif catalog.gold then
        local money = Call(GetMoney)
        balance = Number(money) and math.floor(money / 10000) or nil
    end
    window.balance:SetText((catalog.currencyID or catalog.currencyItemID or catalog.gold)
        and ("Your " .. (catalog.currencyShort or catalog.currencyName) .. ": " .. (Number(balance) and Amount(balance) or "Unknown")) or "")
    local destination = Destination(catalog)
    window.vendorButton:SetEnabled(destination and destination.waypoint and not InCombatLockdown() or false)
    RefreshWhenLoaded(unresolved)
    if hoveredRow then hoveredRow:GetScript("OnEnter")(hoveredRow) end
end

local function QueueUpdate()
    if queued or not window or not window:IsShown() then return end
    queued = true
    C_Timer.After(0.1, function()
        queued = false
        addon:UpdateEventRewards()
    end)
end

function addon:ShowEventRewards(eventKey, variantKey)
    local root = self.rewardCatalogs[eventKey]
    if not root then return false end
    local catalog = root
    if root.variants then
        if not variantKey then
            local active = self.active and self.active[eventKey]
            local now = Call(GetServerTime)
            local id = active and Number(now) and active.endTime and active.endTime > now
                and tonumber((active.occurrenceKey or ""):match("^(%d+):"))
            variantKey = root.calendarVariants[id] or "overview"
        end
        catalog = root.variantsByKey[variantKey] or root
    end
    if not window then
        window = CreateFrame("Frame", "EventNotifierRewards", UIParent, "BasicFrameTemplateWithInset")
        window:Hide()
        window:SetSize(460, 500)
        window:SetPoint("CENTER", 40, 0)
        window:SetFrameStrata("DIALOG")
        window:SetClampedToScreen(true)
        window:SetMovable(true)
        window:EnableMouse(true)
        window:RegisterForDrag("LeftButton")
        window:SetScript("OnDragStart", window.StartMoving)
        window:SetScript("OnDragStop", window.StopMovingOrSizing)
        table.insert(UISpecialFrames, "EventNotifierRewards")
        window.summary = Label(window, "GameFontNormalSmall", 16, -38, 428)
        window.hint = Label(window, "GameFontHighlightSmall", 16, -57, 428, true)

        window.variantDropdown = CreateFrame("DropdownButton", nil, window, "WowStyle1DropdownTemplate")
        window.variantDropdown:SetPoint("TOPLEFT", 16, -78)
        window.variantDropdown:SetWidth(394)
        window.variantDropdown:Hide()

        local scroll = CreateFrame("ScrollFrame", nil, window, "UIPanelScrollFrameTemplate")
        window.scroll = scroll
        scroll:SetPoint("TOPLEFT", 16, -82)
        scroll:SetPoint("BOTTOMRIGHT", -34, 100)
        window.list = CreateFrame("Frame", nil, scroll)
        window.list:SetSize(410, 318)
        scroll:SetScrollChild(window.list)
        window.rows = {}
        window.headings = {}
        window.emptyText = Label(window.list, "GameFontHighlight", 0, -8, 400)
        window.emptyText:SetWordWrap(true)
        window.emptyText:SetMaxLines(12)
        window.emptyText:Hide()
        window.total = Label(window, "GameFontHighlightSmall", 16, -414, 215)
        window.total:SetWordWrap(true)
        window.total:SetMaxLines(2)
        window.balance = Label(window, "GameFontHighlightSmall", 240, -414, 204)
        window.vendorButton = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
        window.vendorButton:SetSize(150, 26)
        window.vendorButton:SetPoint("BOTTOMLEFT", 16, 16)
        window.vendorButton:SetText("Vendor waypoint")
        window.vendorButton:SetScript("OnClick", function()
            local current = CurrentCatalog()
            local destination = Destination(current)
            if destination and destination.waypoint then addon:SetWaypoint(destination.waypoint) end
        end)
        window.vendorName = Label(window, "GameFontNormalSmall", 180, -450, 264)
        window.vendorLocation = Label(window, "GameFontHighlightSmall", 180, -468, 264)
        window:SetScript("OnHide", function()
            CancelLoadingRefresh()
            if hoveredRow then hoveredRow = nil; GameTooltip:Hide() end
        end)
        for _, event in ipairs({ "NEW_MOUNT_ADDED", "PET_JOURNAL_LIST_UPDATE", "TOYS_UPDATED",
            "HOUSING_STORAGE_UPDATED", "HOUSING_STORAGE_ENTRY_UPDATED", "CURRENCY_DISPLAY_UPDATE",
            "HOUSING_CATALOG_CATEGORY_UPDATED", "HOUSING_CATALOG_SUBCATEGORY_UPDATED",
            "TRANSMOG_COLLECTION_UPDATED",
            "BAG_UPDATE_DELAYED", "PLAYER_MONEY",
            "ITEM_DATA_LOAD_RESULT", "GET_ITEM_INFO_RECEIVED", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED" }) do
            window:RegisterEvent(event)
        end
        window:SetScript("OnEvent", function(_, event, id)
            if not window:IsShown() then return end
            if (event == "ITEM_DATA_LOAD_RESULT" or event == "GET_ITEM_INFO_RECEIVED") and not visibleItems[id] then return end
            if event == "CURRENCY_DISPLAY_UPDATE" and id ~= CurrentCatalog().currencyID then return end
            QueueUpdate()
        end)
    end
    if window.eventKey ~= eventKey or window.catalog ~= catalog then
        window.eventKey = eventKey
        window.catalog = catalog
        if hoveredRow then hoveredRow = nil; GameTooltip:Hide() end
        for _, row in ipairs(window.rows) do row:Hide() end
        for _, heading in pairs(window.headings) do heading:Hide() end
        local benefitCount = catalog.benefits and #catalog.benefits or 0
        window.emptyText:SetShown(#catalog.items == 0 and benefitCount == 0)
        window.emptyText:SetText(catalog.emptyText or "No permanent collectible rewards have been verified for this event.")
        window.scroll:SetVerticalScroll(0)
        window.variantDropdown:SetShown(root.variants ~= nil)
        if root.variants then
            window.variantDropdown:SetupMenu(function(_, menu)
                local function AddOption(key, label, candidate)
                    menu:CreateRadio(label, function() return CurrentCatalog() == candidate end,
                        function() addon:ShowEventRewards(eventKey, key) end)
                end
                AddOption("overview", root.variantLabel or "Overview", root)
                for _, variant in ipairs(root.variants) do AddOption(variant.key, variant.name, variant) end
            end)
        end
        window.TitleText:SetText((self.eventsByKey[eventKey] or catalog).name .. " - Rewards")
        if benefitCount > 0 then
            window.summary:SetText((#catalog.items > 0 and #catalog.items .. " collectibles  -  " or "")
                .. benefitCount .. " " .. (catalog.benefitLabel or "benefits & activities"))
        elseif #catalog.items == 0 then
            window.summary:SetText("No verified permanent collection rewards")
        else
            window.summary:SetText(#catalog.items .. " rewards  -  " .. (catalog.currencyName or "Drops, quests and achievements")
                .. (catalog.priceVersion and " (" .. catalog.priceVersion .. ")" or ""))
        end
        window.hint:SetText(catalog.hint)
        local y, total, unpriced, extraCost = -4, 0, false, false
        local entries = {}
        for _, item in ipairs(catalog.items) do entries[#entries + 1] = item end
        for _, benefit in ipairs(catalog.benefits or {}) do entries[#entries + 1] = benefit end
        window.rowCount = 0
        for _, group in ipairs({ "Mounts", "Pets", "Toys", "Cosmetics", "Decor", "Buffs & activities", "Event rewards" }) do
            local headingShown = false
            for _, item in ipairs(entries) do
                if item.group == group then
                    if not headingShown then
                        local heading = window.headings[group] or Label(window.list, "GameFontNormal", 0, y, 400)
                        window.headings[group] = heading
                        heading:ClearAllPoints(); heading:SetPoint("TOPLEFT", 0, y)
                        heading:SetText(group); heading:Show()
                        headingShown = true; y = y - 26
                    end
                    window.rowCount = window.rowCount + 1
                    local row = window.rows[window.rowCount]
                    if not row then
                        row = CreateFrame("Frame", nil, window.list)
                        row:SetSize(410, 48)
                        row:EnableMouse(true)
                        row.icon = row:CreateTexture(nil, "ARTWORK")
                        row.icon:SetSize(28, 28)
                        row.icon:SetPoint("TOPLEFT", 0, -5)
                        row.nameLabel = Label(row, "GameFontHighlightSmall", 36, -3, 270)
                        row.requirements = Label(row, "GameFontDisableSmall", 36, -22, 365)
                        row.status = Label(row, "GameFontHighlightSmall", 310, -3, 96)
                        row.status:SetJustifyH("RIGHT")
                        row:SetScript("OnEnter", RewardTooltip)
                        row:SetScript("OnLeave", function(self)
                            if hoveredRow == self then hoveredRow = nil; GameTooltip:Hide() end
                        end)
                        window.rows[window.rowCount] = row
                    end
                    row.item = item
                    row:SetHeight(item.benefit and 82 or 48)
                    row.requirements:SetWordWrap(item.benefit == true)
                    row.requirements:SetMaxLines(item.benefit and 4 or 1)
                    row.requirements:SetTextColor(item.benefit and 0.8 or 0.5, item.benefit and 0.8 or 0.5, item.benefit and 0.8 or 0.5)
                    row:ClearAllPoints(); row:SetPoint("TOPLEFT", 0, y); row:Show()
                    if not item.benefit then
                        if Number(item.cost) then total = total + item.cost else unpriced = true end
                        extraCost = extraCost or item.extraCostText ~= nil or item.currencyName ~= nil or item.costText ~= nil
                    end
                    y = y - row:GetHeight()
                end
            end
        end
        window.list:SetHeight(math.max(318, -y + 8))
        window.total:SetText(#catalog.items == 0 and (benefitCount > 0 and "Hover an activity for details" or "No verified permanent collection unlocks") or (extraCost or catalog.noTotal) and "Prices shown per reward" or (catalog.currencyID or catalog.currencyItemID or catalog.gold)
            and ((unpriced and "Priced purchases: " or "One of each: ") .. Amount(total) .. " " .. catalog.currencyShort)
            or "No guaranteed drop rates")
        local destination = Destination(catalog)
        window.vendorButton:SetText(catalog.vendor and "Vendor waypoint" or "Event waypoint")
        window.vendorName:SetText(destination and destination.name or "")
        window.vendorLocation:SetText(destination and destination.location or "")
    end
    CancelLoadingRefresh()
    loadingAttempt = 0
    requestedItems, visibleItems = {}, {}
    window:Show()
    window:Raise()
    local hintExtraHeight = math.max(0, (window.hint:GetStringHeight() or 0) - 14)
    window.variantDropdown:ClearAllPoints()
    window.variantDropdown:SetPoint("TOPLEFT", 16, -78 - hintExtraHeight)
    window.scroll:ClearAllPoints()
    window.scroll:SetPoint("TOPLEFT", 16, (root.variants and -116 or -82) - hintExtraHeight)
    window.scroll:SetPoint("BOTTOMRIGHT", -34, 100)
    self:UpdateEventRewards()
    return true
end
