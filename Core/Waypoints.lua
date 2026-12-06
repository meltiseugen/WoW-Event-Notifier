local _, addon = ...

-- Fixed references from docs/midnight-events.md. Moving objectives use live data.
local locations = {
    [8528] = { mapID = 2395, x = 0.5678, y = 0.6579 },
    [8525] = { mapID = 2437, x = 0.3162, y = 0.2614 },
    [8527] = { mapID = 2413, x = 0.6614, y = 0.6169 },
    [8526] = { mapID = 2405, x = 0.3882, y = 0.5331 },
    [8936] = { mapID = 2512, x = 0.264, y = 0.648 },
    [8937] = { mapID = 2512, x = 0.672, y = 0.774 },
    [8938] = { mapID = 2512, x = 0.452, y = 0.284 },
    [8939] = { mapID = 2512, x = 0.712, y = 0.313 },
    [8940] = { mapID = 2512, x = 0.469, y = 0.622 },
}
local entranceMaps = { [8614] = 2437, [8615] = 2395 }

function addon:Accessible(value)
    return not canaccessvalue or canaccessvalue(value)
end

function addon:Location(mapID, x, y)
    if not self:Accessible(mapID) or not self:Accessible(x) or not self:Accessible(y)
        or type(mapID) ~= "number" or type(x) ~= "number" or type(y) ~= "number"
        or mapID <= 0 or mapID % 1 ~= 0 or x ~= x or y ~= y or x < 0 or x > 1 or y < 0 or y > 1 then return end
    return { mapID = mapID, x = x, y = y }
end

function addon:GetEventMap(id)
    -- Ritual Site links may lead inside; the waypoint belongs to the outdoor portal.
    if entranceMaps[id] then return entranceMaps[id] end
    if C_EventScheduler and C_EventScheduler.GetEventUiMapID then
        local mapID = C_EventScheduler.GetEventUiMapID(id)
        if self:Accessible(mapID) and type(mapID) == "number" then return mapID end
    end
    return locations[id] and locations[id].mapID
end

function addon:GetPOILocation(id, mapID)
    mapID = mapID or self:GetEventMap(id)
    if not mapID or not C_AreaPoiInfo then return end
    -- Never pair coordinates obtained with a nil map with a guessed map ID.
    local poi = C_AreaPoiInfo.GetAreaPOIInfo(mapID, id)
    if not poi then return end
    if not self:Accessible(poi.isLocked) or poi.isLocked then return nil, true end
    local position = poi.position
    if self:Accessible(position) and position then
        return self:Location(mapID, position.x, position.y)
    end
end

function addon:GetNotificationDestination(info)
    if InCombatLockdown() then return end
    if info.endTime and info.endTime <= GetServerTime() and (info.calendar or not info.reminder) then return end
    if info.waypoint then
        local point = self:Location(info.waypoint.mapID, info.waypoint.x, info.waypoint.y)
        if point then return point end
    end
    if info.questID and info.mapID and C_TaskQuest and C_TaskQuest.GetQuestLocation then
        if not C_TaskQuest.IsActive or C_TaskQuest.IsActive(info.questID) then
            local x, y = C_TaskQuest.GetQuestLocation(info.questID, info.mapID)
            local point = self:Location(info.mapID, x, y)
            if point then return point end
        end
    end
    if info.vignetteGUID and C_VignetteInfo then
        local vignette = C_VignetteInfo.GetVignetteInfo(info.vignetteGUID)
        if vignette and self:Accessible(vignette.isDead) and not vignette.isDead then
            local position = C_VignetteInfo.GetVignettePosition(info.vignetteGUID, info.mapID)
            if position then return self:Location(info.mapID, position.x, position.y) end
        end
    end
    if info.areaPoiID then
        local point, blocked = self:GetPOILocation(info.areaPoiID, info.mapID)
        if blocked then return end
        if point then return point end
        -- These are fixed sites, not the last observed position of a moving task.
        local fallback = locations[info.areaPoiID]
        if fallback then return self:Location(fallback.mapID, fallback.x, fallback.y) end
    end
    local event = self.eventsByKey[info.eventKey]
    local fallback = event and event.waypoint
    if event and event.factionWaypoints and UnitFactionGroup then
        fallback = event.factionWaypoints[UnitFactionGroup("player")] or fallback
    end
    if fallback then return self:Location(fallback.mapID, fallback.x, fallback.y) end
end

function addon:SetWaypoint(point)
    if InCombatLockdown() then return false end
    if not point or not C_Map or not C_Map.CanSetUserWaypointOnMap
        or not C_Map.SetUserWaypoint or not UiMapPoint
        or not C_Map.CanSetUserWaypointOnMap(point.mapID) then return false end
    if not C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(point.mapID, point.x, point.y)) then
        return false
    end
    if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then
        C_SuperTrack.SetSuperTrackedUserWaypoint(true)
    end
    return true
end

function addon:SetNotificationWaypoint(info)
    return self:SetWaypoint(self:GetNotificationDestination(info))
end
