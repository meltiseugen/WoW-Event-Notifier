local _, addon = ...
local frame, title, done, rows, scroll, content, resize
local moving = false

-- Store only observed quest flags. They are snapshots, not live queries of alts.
function addon:UpdateActivityCompletionSnapshots()
    if not self.db or not C_QuestLog or not C_QuestLog.IsQuestFlaggedCompleted then return end
    local name, realm
    if UnitFullName then name, realm = UnitFullName("player") end
    if not name and UnitName then name = UnitName("player") end
    if not realm or realm == "" then realm = GetRealmName and GetRealmName() end
    if not name or not realm or not self:Accessible(name) or not self:Accessible(realm) then return end
    EventNotifierDB.activityCompletion = type(EventNotifierDB.activityCompletion) == "table" and EventNotifierDB.activityCompletion or {}
    local character = name .. " - " .. realm
    local snapshot = EventNotifierDB.activityCompletion[character]
    if type(snapshot) ~= "table" then snapshot = {}; EventNotifierDB.activityCompletion[character] = snapshot end
    snapshot.events = type(snapshot.events) == "table" and snapshot.events or {}
    for _, event in ipairs(self.events) do
        if self.db.selected[event.key] and event.completionQuests then
            local completed, available = false, true
            for _, questID in ipairs(event.completionQuests) do
                local flag = C_QuestLog.IsQuestFlaggedCompleted(questID)
                if not self:Accessible(flag) or type(flag) ~= "boolean" then available = false; break end
                if flag then completed = true end
            end
            if available then snapshot.events[event.key] = { completed = completed, seen = GetServerTime() } end
        end
    end
end

local function FormatTime(seconds)
    seconds = math.max(0, math.ceil(seconds))
    if seconds >= 86400 then return string.format("%dd %dh", math.floor(seconds / 86400), math.floor(seconds / 3600) % 24) end
    if seconds >= 3600 then return string.format("%dh %02dm", math.floor(seconds / 3600), math.floor(seconds / 60) % 60) end
    return string.format("%02d:%02d", math.floor(seconds / 60), seconds % 60)
end

local function Position()
    local saved = addon.db.countdownHUDPosition
    local scale = frame:GetScale()
    frame:ClearAllPoints()
    if type(saved) == "table" and type(saved.x) == "number" and type(saved.y) == "number" then
        frame:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", saved.x * UIParent:GetWidth() / scale, saved.y * UIParent:GetHeight() / scale)
    else
        frame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", 30 / scale, -220 / scale)
    end
end

local function EnsureFrame()
    if frame then return end
    frame = CreateFrame("Frame", "EventNotifierCountdownHUD", UIParent, "BackdropTemplate")
    frame:SetScale(addon.db.countdownHUDScale / 100)
    frame:SetSize(250, 80)
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12 })
    frame:SetBackdropColor(0, 0, 0, 0.6)
    frame:SetBackdropBorderColor(0.8, 0.65, 0.25, 0.7)
    frame:SetScript("OnDragStart", function(self) if moving then self:StartMoving() end end)
    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local x, y = self:GetLeft(), self:GetTop()
        if x and y then
            local scale = self:GetScale()
            addon:SetOption("countdownHUDPosition", { x = x * scale / UIParent:GetWidth(), y = y * scale / UIParent:GetHeight() })
        end
    end)
    title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    title:SetPoint("TOPLEFT", 8, -8)
    title:SetText("Event countdowns")
    done = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    done:SetSize(55, 20)
    done:SetPoint("TOPRIGHT", -5, -4)
    done:SetText("Done")
    done:SetScript("OnClick", function() addon:ToggleCountdownHUDMove() end)
    done:Hide()
    resize = CreateFrame("Button", nil, frame)
    resize:SetSize(18, 18)
    resize:SetPoint("BOTTOMRIGHT", -2, 2)
    resize:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    resize:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    resize:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
    resize:SetFrameLevel(frame:GetFrameLevel() + 10)
    resize:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText("Resize countdown HUD")
        GameTooltip:AddLine("Drag to change the HUD size (50–150%).", 1, 1, 1, true)
        GameTooltip:Show()
    end)
    resize:SetScript("OnLeave", function() GameTooltip:Hide() end)
    resize:SetScript("OnMouseDown", function(self, button)
        if button ~= "LeftButton" or not moving then return end
        local startX = GetCursorPosition()
        local startScale = frame:GetScale()
        local started = false
        self:SetScript("OnUpdate", function()
            local cursorX = GetCursorPosition()
            if not started and math.abs(cursorX - startX) < 1 then return end
            started = true
            local scale = startScale + (cursorX - startX) / (250 * UIParent:GetEffectiveScale())
            local percent = math.max(50, math.min(150, math.floor(scale * 100 + 0.5)))
            if percent ~= addon:GetOption("countdownHUDScale") then
                addon:SetOption("countdownHUDScale", percent)
                addon:UpdateCountdownHUDScale()
                addon:UpdateOptions()
            end
        end)
    end)
    resize:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)
    resize:SetScript("OnHide", function(self) self:SetScript("OnUpdate", nil) end)
    resize:Hide()
    scroll = CreateFrame("ScrollFrame", nil, frame)
    scroll:SetPoint("TOPLEFT", 6, -26)
    scroll:SetPoint("BOTTOMRIGHT", -6, 6)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        local maximum = math.max(0, content:GetHeight() - self:GetHeight())
        self:SetVerticalScroll(math.max(0, math.min(maximum, self:GetVerticalScroll() - delta * 50)))
    end)
    content = CreateFrame("Frame", nil, scroll)
    content:SetSize(238, 25)
    scroll:SetScrollChild(content)
    rows = {}
    Position()
end

local function MakeRow(index)
    local row = CreateFrame("Button", nil, content)
    row:SetSize(238, 24)
    row:SetPoint("TOPLEFT", 0, -(index - 1) * 25)
    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetSize(20, 20)
    row.icon:SetPoint("LEFT")
    row.name = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    row.name:SetPoint("LEFT", row.icon, "RIGHT", 5, 0)
    row.name:SetSize(132, 20)
    row.name:SetJustifyH("LEFT")
    row.name:SetWordWrap(false)
    row.time = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    row.time:SetPoint("RIGHT", -2, 0)
    row:SetScript("OnEnter", function(self)
        if not self.event then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(self.event.name)
        if self.info and self.info.rotation then GameTooltip:AddLine(self.info.rotation.name, 1, 0.82, 0, true) end
        if self.event.key == "grandHunts" then GameTooltip:AddLine("The two-hour timer is for the zone rotation; individual hunts progress separately.", 0.8, 0.8, 0.8, true) end
        if self.event.key == "dreamsurge" then GameTooltip:AddLine("The 30-minute cycle is for major portals, not the weekly zone rotation.", 0.8, 0.8, 0.8, true) end
        if self.info then
            GameTooltip:AddLine(self.info.estimated and "Estimated schedule; actual timing may vary." or "Live or calendar timing when available.", 1, 1, 1, true)
        else
            GameTooltip:AddLine("No timing data is currently available.", 1, 1, 1, true)
        end
        if self.event.completionQuests and C_QuestLog and C_QuestLog.IsQuestFlaggedCompleted then
            local complete = false
            for _, questID in ipairs(self.event.completionQuests) do
                if C_QuestLog.IsQuestFlaggedCompleted(questID) then complete = true; break end
            end
            GameTooltip:AddLine(complete and "A tracked reward quest is completed on this character."
                or "No tracked reward quest is completed on this character.", 0.8, 0.8, 0.8, true)
            GameTooltip:AddLine("Quest flag reset behavior can vary; this does not suppress notifications.", 0.7, 0.7, 0.7, true)
            local snapshots = EventNotifierDB and EventNotifierDB.activityCompletion
            if type(snapshots) == "table" then
                local names = {}
                for character, snapshot in pairs(snapshots) do
                    if type(snapshot) == "table" and type(snapshot.events) == "table"
                        and type(snapshot.events[self.event.key]) == "table" then names[#names + 1] = character end
                end
                table.sort(names)
                if #names > 0 then GameTooltip:AddLine("Observed character quest flags (may be stale):", 1, 0.82, 0, true) end
                for _, character in ipairs(names) do
                    local state = snapshots[character].events[self.event.key]
                    local when = type(state.seen) == "number" and date("%Y-%m-%d", state.seen) or "unknown date"
                    GameTooltip:AddLine(character .. ": " .. (state.completed and "completed" or "not completed") .. " (" .. when .. ")", 0.8, 0.8, 0.8, true)
                end
            end
        end
        for _, achievementID in ipairs(self.event.achievements or {}) do
            if GetAchievementInfo then
                local _, name, _, completed = GetAchievementInfo(achievementID)
                if name then GameTooltip:AddLine(name .. (completed and " - completed" or " - incomplete"), 0.8, 0.8, 0.8, true) end
            end
        end
        GameTooltip:AddLine("Left-click to set an available waypoint.", 1, 0.82, 0, true)
        GameTooltip:Show()
    end)
    row:SetScript("OnLeave", function() GameTooltip:Hide() end)
    row:SetScript("OnClick", function(self)
        if self.event and not moving then
            local info = self.info or {}
            addon:SetNotificationWaypoint({ eventKey = self.event.key, areaPoiID = info.areaPoiID,
                mapID = info.mapID, questID = info.questID, vignetteGUID = info.vignetteGUID,
                waypoint = info.waypoint, endTime = info.endTime })
        end
    end)
    return row
end

function addon:UpdateCountdownHUD()
    if not self.db or not self.db.countdownHUDEnabled and not moving then
        if frame then frame:Hide(); frame:SetScript("OnUpdate", nil) end
        return
    end
    EnsureFrame()
    local active = {}
    for _, entry in pairs(self.active or {}) do
        local current = active[entry.event.key]
        if not current or current.estimated and not entry.estimated then active[entry.event.key] = entry end
    end
    local count = 0
    for _, event in ipairs(self.events) do
        if self.db.selected[event.key] then
            count = count + 1
            local row = rows[count] or MakeRow(count)
            rows[count] = row
            row.event = event
            row.info = active[event.key] or (self.hudUpcoming and self.hudUpcoming[event.key])
            row.isActive = active[event.key] ~= nil
            row.icon:SetTexture(event.icon)
            row.name:SetText(event.name)
            row:Show()
        end
    end
    for index = count + 1, #rows do rows[index]:Hide(); rows[index].event = nil end
    frame:SetSize(250, 32 + math.max(1, math.min(count, 8)) * 25)
    content:SetHeight(math.max(1, count) * 25)
    local maximum = math.max(0, content:GetHeight() - scroll:GetHeight())
    if scroll:GetVerticalScroll() > maximum then scroll:SetVerticalScroll(maximum) end
    frame:EnableMouse(moving)
    done:SetShown(moving)
    resize:SetShown(moving)
    frame:Show()
    local function Tick()
        local now = GetServerTime()
        for index = 1, count do
            local row, info = rows[index], rows[index].info
            local stamp = info and (row.isActive and info.endTime or info.startTime)
            local prefix = info and info.estimated and "~" or ""
            if stamp and stamp > now then row.time:SetText(prefix .. FormatTime(stamp - now))
            elseif row.isActive then row.time:SetText("Active")
            else row.time:SetText("No timer") end
            row.time:SetTextColor(row.isActive and 0.3 or 1, 1, row.isActive and 0.3 or 0.8)
        end
    end
    Tick()
    frame:SetScript("OnUpdate", function(self, elapsed)
        self.elapsed = (self.elapsed or 0) + elapsed
        if self.elapsed >= 1 then self.elapsed = 0; Tick() end
    end)
end

function addon:ToggleCountdownHUDMove()
    EnsureFrame()
    moving = not moving
    if not moving then frame:StopMovingOrSizing() end
    self:UpdateCountdownHUD()
end

function addon:ResetCountdownHUDPosition()
    self:SetOption("countdownHUDPosition", nil)
    if frame then Position() end
end

function addon:RefreshCountdownHUDPosition()
    if frame then Position() end
end

function addon:UpdateCountdownHUDScale()
    if frame then frame:SetScale(self.db.countdownHUDScale / 100); Position() end
end
