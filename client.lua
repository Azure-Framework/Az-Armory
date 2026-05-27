



local function dbg(...)
    if type(debugPrint) == "function" then return debugPrint(...) end
    return print(...)
end


local function humanizeKey(key)
    if not key then return "" end
    local s = tostring(key)
    s = s:gsub("^WEAPON_", ""):gsub("^COMPONENT_", "")
    s = s:gsub("_", " ")
    s = s:lower()
    s = s:gsub("(%a)([%w']*)", function(a,b) return a:upper() .. b end)
    return s
end

local function lookupLabel(raw)
    if raw == nil then return "" end
    if type(raw) == "number" then
        local key = tostring(raw)
        if Config and Config.DisplayNames and Config.DisplayNames[key] then
            return Config.DisplayNames[key]
        end
        return key
    end
    if type(raw) == "string" then
        if Config and Config.DisplayNames and Config.DisplayNames[raw] then
            return Config.DisplayNames[raw]
        end
        return raw
    end
    return tostring(raw)
end


local function is_array_like(t)
    if type(t) ~= "table" then return false end
    local count, numeric = 0, 0
    for k,_ in pairs(t) do
        count = count + 1
        if type(k) == "number" then numeric = numeric + 1 end
    end
    return (count > 0 and count == numeric)
end

local function buildUiFromArray(loadouts)
    local uiMap, uiList = {}, {}
    for _, v in ipairs(loadouts) do
        if type(v) == "table" and v.name and type(v.items) == "table" then
            local items = {}
            for _, entry in ipairs(v.items) do
                local weaponKey = entry and entry.weapon or ""
                local weaponLabel = lookupLabel(weaponKey)
                local compKeys = entry and entry.components or {}
                local compLabels = {}
                if type(compKeys) == "table" then
                    for _, c in ipairs(compKeys) do table.insert(compLabels, lookupLabel(c)) end
                end
                table.insert(items, {
                    weapon = weaponKey,
                    components = compKeys,
                    weaponLabel = weaponLabel,
                    componentLabels = compLabels
                })
            end
            uiMap[v.name] = items
            table.insert(uiList, { name = v.name, items = items })
        end
    end
    return uiMap, uiList
end

local function buildAndSendArmory()
    local loadouts = (Config and Config.LEOLoadouts) or {}
    local displayNames = {}
    if Config and Config.DisplayNames then
        for k,v in pairs(Config.DisplayNames) do displayNames[k] = v end
    end

    local uiMap, uiList
    if is_array_like(loadouts) then
        uiMap, uiList = buildUiFromArray(loadouts)
        dbg(("[armory] init from Config.LEOLoadouts (array) -> %d loadouts"):format(#uiList))
    else
        uiMap, uiList = {}, {}
        for name, items in pairs(loadouts) do
            local built = {}
            for _, entry in ipairs(items or {}) do
                local weaponKey = entry and entry.weapon or ""
                local weaponLabel = lookupLabel(weaponKey)
                local compKeys = entry and entry.components or {}
                local compLabels = {}
                for _, c in ipairs(compKeys) do table.insert(compLabels, lookupLabel(c)) end
                table.insert(built, { weapon = weaponKey, components = compKeys, weaponLabel = weaponLabel, componentLabels = compLabels })
            end
            uiMap[name] = built
            table.insert(uiList, { name = name, items = built })
        end
        dbg(("[armory] init from Config.LEOLoadouts (map) -> %d loadouts"):format(#uiList))
    end

    SendNUIMessage({
        type = 'init',
        resource = GetCurrentResourceName(),
        loadouts = loadouts,      
        uiLoadouts = uiList,      
        uiLoadoutsMap = uiMap,    
        displayNames = displayNames,
        translations = displayNames
    })

    Citizen.Wait(20)
    SendNUIMessage({ type = 'show' })  
end


local escBlockUntil = 0
local armoryUiOpen = false
local function isArmoryOpen()
    return armoryUiOpen or IsNuiFocused()
end

local function openArmoryNui()
    dbg('[armory] openArmoryNui called')
    escBlockUntil = GetGameTimer() + 400
    armoryUiOpen = true
    
    SendNUIMessage({ type = 'prompt', action = 'hide' })
    SetNuiFocus(true, true)
    Citizen.Wait(30)
    buildAndSendArmory()
end


RegisterNUICallback('spawnLoadout', function(data, cb)
    local loadout = data and data.loadout
    if loadout then
        dbg('[armory] NUI spawn requested -> server check for "'..tostring(loadout)..'"')
        TriggerServerEvent('az-armory:spawnLoadoutRequest', loadout)
    end
    armoryUiOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ type = 'hide' })
    if cb then cb({ status = 'ok' }) end
end)

RegisterNUICallback('close', function(_, cb)
    if GetGameTimer() < escBlockUntil then
        dbg('[armory] close ignored (grace window)')
        if cb then cb({ status = 'ignored' }) end
        return
    end
    dbg('[armory] close requested from NUI')
    armoryUiOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ type = 'hide' })
    if cb then cb({ status = 'ok' }) end
end)


local function _hash(s)
    if type(s) ~= "string" then return 0 end
    if joaat then return joaat(s) end
    return GetHashKey(s)
end

local function _giveWeapon(ped, weaponKey)
    local h = _hash(weaponKey)
    if h == 0 then
        dbg("[armory] _giveWeapon hash failed for", tostring(weaponKey))
        return false
    end
    GiveWeaponToPed(ped, h, 250, false, true)
    dbg("[armory]  + weapon:", weaponKey)
    return true
end

local function _giveComponent(ped, weaponKey, compKey)
    if not compKey or compKey == "" then return end
    local wepHash = _hash(weaponKey)
    local compHash = _hash(compKey)
    if wepHash == 0 or compHash == 0 then
        dbg("[armory]  - component hash fail", tostring(compKey), "for", tostring(weaponKey))
        return
    end
    if not HasPedGotWeapon(ped, wepHash, false) then
        dbg("[armory]  - ped missing weapon for component", compKey, "->", weaponKey)
        return
    end
    if not HasPedGotWeaponComponent(ped, wepHash, compHash) then
        GiveWeaponComponentToPed(ped, wepHash, compHash)
        dbg("[armory]    + component:", compKey)
    else
        dbg("[armory]    = component already owned:", compKey)
    end
end


function SpawnLoadouts(loadoutName)
    local srcLoadouts = Config and Config.LEOLoadouts or {}
    if not is_array_like(srcLoadouts) then
        dbg('[armory] SpawnLoadouts: expected array loadouts; none found')
        return
    end

    local picked = nil
    for _, v in ipairs(srcLoadouts) do
        if v and v.name == loadoutName then picked = v; break end
    end
    if not picked then
        dbg('[armory] SpawnLoadouts: loadout not found ->', tostring(loadoutName))
        return
    end

    dbg("[armory] Spawning loadout:", loadoutName, "items:", #(picked.items or {}))
    local ped = PlayerPedId()
    local count = 0
    for _, entry in ipairs(picked.items or {}) do
        local weaponKey = entry.weapon
        if weaponKey and _giveWeapon(ped, weaponKey) then
            count = count + 1
            for _, comp in ipairs(entry.components or {}) do
                _giveComponent(ped, weaponKey, comp)
            end
        end
    end

    if Config and Config.NotifyErr then
        Config.NotifyErr('armory_spawn_ok', ('Spawned %s (%d items)'):format(loadoutName, count), false)
    else
        dbg(('[armory] Spawned %s (%d items)'):format(loadoutName, count))
    end
end


RegisterNetEvent('armory:spawnLoadout')
AddEventHandler('armory:spawnLoadout', function(loadoutName)
    dbg('[armory] server approved, spawning ->', tostring(loadoutName))
    SpawnLoadouts(loadoutName)
end)


local promptState = { shown = false, owner = nil }
local inLoadoutStation = false
local openCooldownUntil = 0


local function _vec3from(t) return vec3(t.x+0.0, t.y+0.0, t.z+0.0) end
local function _vec4from(t) return vec4(t.x+0.0, t.y+0.0, t.z+0.0, (t.h or t.w or 0.0)+0.0) end

local stations = {}
do
    local src = (Config and Config.ArmoryStations) or {}
    if type(src) == "table" and next(src) then
        for _, s in ipairs(src) do
            if s and s.x and s.y and s.z then stations[#stations+1] = _vec3from(s) end
        end
    end
    if #stations == 0 then
        stations = {
            vec3(1720.910, 3259.758, 41.146),
            vec3(1641.74,  4849.46,  42.61),
            vec3(-988.25,  -2947.78, 13.95),
            vec3(-445.68,  6017.21,  37.01),
            vec3(151.07,   -764.91,  50.14),
            vec3(454.92,   -996.15,  30.71),
            vec3(471.67,   -969.45,  23.94),
            vec3(-2348.79, 3267.21,  32.81),
            vec3(-1043.89, -227.54,  32.31),
            vec3(-450.76,  7103.41,  22.38),
            vec3(2808.48,  4729.82,  47.89),
        }
        dbg("[armory] stations: using built-in defaults (config empty)")
    else
        dbg(("[armory] stations loaded from config: %d"):format(#stations))
    end
end

local guardSpawns = {}
local spawnGuards = (Config and Config.ArmorySpawnGuards) ~= false
local guardModel = (Config and Config.ArmoryGuardModel) or 's_m_y_cop_01'
do
    local src = (Config and Config.ArmoryGuardSpawns) or {}
    if type(src) == "table" and next(src) then
        for _, s in ipairs(src) do
            if s and s.x and s.y and s.z then guardSpawns[#guardSpawns+1] = _vec4from(s) end
        end
    end
    if #guardSpawns == 0 then
        guardSpawns = {
            vec4(1720.910, 3259.758, 41.146, 111.336),
            vec4(1641.74,  4849.46,  42.61,  0.0),
            vec4(-988.25,  -2947.78, 13.95,  0.0),
            vec4(-445.68,  6017.21,  37.01,  0.0),
            vec4(151.07,   -764.91,  50.14,  0.0),
            vec4(455.11,   -996.49,  30.78,  5.17),
            vec4(471.67,   -969.45,  23.94,  0.0),
            vec4(-2348.79, 3267.21,  32.81,  0.0),
            vec4(-1043.89, -227.54,  32.31,  0.0),
            vec4(-450.76,  7103.41,  22.38,  0.0),
            vec4(2807.95,  4729.8,   47.89,  231.67),
        }
        dbg("[armory] guardSpawns: using built-in defaults (config empty)")
    else
        dbg(("[armory] guardSpawns loaded from config: %d"):format(#guardSpawns))
    end
end


local guarprinteds = {}
local function spawnGuardAtIndexExact(i)
    local v = guardSpawns[i]
    if not v then return end
    local x, y, z, heading = v.x, v.y, v.z, v.w or 0.0
    local model = type(guardModel) == "number" and guardModel or joaat and joaat(guardModel) or GetHashKey(guardModel)
    RequestModel(model)
    local timeout = GetGameTimer() + 8000
    while not HasModelLoaded(model) and GetGameTimer() < timeout do Citizen.Wait(10) end
    if not HasModelLoaded(model) then dbg("[armory] ERROR: guard model failed to load:", tostring(guardModel)) return end

    local ped = CreatePed(4, model, x, y, z, heading, false, true)
    if not DoesEntityExist(ped) then dbg(("[armory] ERROR: CreatePed failed at %.2f %.2f %.2f"):format(x,y,z)) return end

    SetEntityCoordsNoOffset(ped, x, y, z, false, false, false)
    SetEntityHeading(ped, heading)
    SetEntityInvincible(ped, true)
    SetPedCanRagdoll(ped, false)
    FreezeEntityPosition(ped, true)
    SetBlockingOfNonTemporaryEvents(ped, true)
    SetEntityAsMissionEntity(ped, true, true)
    SetEntityProofs(ped, true, true, true, true, true, true, true, true)
    TaskStartScenarioInPlace(ped, "WORLD_HUMAN_GUARD_STAND", 0, true)

    guarprinteds[i] = ped
    dbg(("[armory] spawned guard #%d at EXACT %.2f %.2f %.2f (h=%.2f)"):format(i, x, y, z, heading))
end

Citizen.CreateThread(function()
    if spawnGuards then
        for i = 1, #guardSpawns do
            spawnGuardAtIndexExact(i)
            Citizen.Wait(70)
        end
        if type(guardModel) == "string" then
            local hash = joaat and joaat(guardModel) or GetHashKey(guardModel)
            SetModelAsNoLongerNeeded(hash)
        else
            SetModelAsNoLongerNeeded(guardModel)
        end
        dbg("[armory] finished spawning guards")
    else
        dbg("[armory] guard spawning disabled by config")
    end
end)

AddEventHandler('onResourceStop', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    armoryUiOpen = false
    for i, ped in pairs(guarprinteds) do
        if DoesEntityExist(ped) then
            ClearPedTasksImmediately(ped)
            SetEntityInvincible(ped, false)
            FreezeEntityPosition(ped, false)
            SetEntityAsMissionEntity(ped, false, true)
            DeletePed(ped)
            dbg("[armory] deleted guard ped index", i)
        end
    end
    guarprinteds = {}
    SetNuiFocus(false, false)
    SendNUIMessage({ type = 'hide' })
end)


local hasLibPoints = ((Config and Config.ArmoryUseOxPoints) ~= false) and (type(lib) == "table" and type(lib.points) == "table")

local function openFromPrompt()
    
    SendNUIMessage({ type = 'prompt', action = 'hide' })
    promptState.shown = false
    promptState.owner = nil
    if GetGameTimer() < openCooldownUntil then return end
    openCooldownUntil = GetGameTimer() + 300     
    dbg('[armory] E pressed; opening NUI')
    openArmoryNui()
end

local function disableCommonKeysWhilePrompt()
    
    DisableControlAction(0, 38, true)
    DisableControlAction(0, 322, true)
    DisableControlAction(0, 199, true)
    DisableControlAction(0, 200, true)
end

local promptDistance = (Config and Config.ArmoryPromptDistance) or 1.5
local stationRadius  = (Config and Config.ArmoryStationRadius)  or 10.0

if hasLibPoints then
    for i = 1, #stations do
        local station = stations[i]
        local point = lib.points.new(station, stationRadius, {})

        function point:onEnter()
            if type(LEORestrict) == "function" then
                local ok, allowed = pcall(LEORestrict)
                if ok and allowed then inLoadoutStation = true; dbg("[armory] Entered loadout station (LEO allowed).")
                else dbg("[armory] Entered loadout station but LEORestrict returned false.") end
            else
                inLoadoutStation = true; dbg("[armory] Entered loadout station (no LEORestrict).")
            end
        end

        function point:onExit()
            inLoadoutStation = false
            if promptState.shown and promptState.owner == self then
                SendNUIMessage({ type = 'prompt', action = 'hide' })
                promptState.shown = false; promptState.owner = nil
            end
        end

        function point:nearby()
            
            if isArmoryOpen() then
                if promptState.shown and promptState.owner == self then
                    SendNUIMessage({ type = 'prompt', action = 'hide' })
                    promptState.shown = false; promptState.owner = nil
                end
                return
            end

            if not inLoadoutStation then return end
            if self.currentDistance < promptDistance then
                if not promptState.shown or promptState.owner ~= self then
                    SendNUIMessage({ type = 'prompt', action = 'show', text = 'Press E to open the loadouts menu', key = 'E', sub = 'Interact with police equipment' })
                    promptState.shown = true; promptState.owner = self
                    dbg("[armory] prompt shown (ox_point) at index:", i)
                end
                disableCommonKeysWhilePrompt()
                if IsDisabledControlJustReleased(0, 38) then
                    openFromPrompt()
                end
            else
                if promptState.shown and promptState.owner == self then
                    SendNUIMessage({ type = 'prompt', action = 'hide' })
                    promptState.shown = false; promptState.owner = nil
                end
            end
        end
    end
else
    
    Citizen.CreateThread(function()
        local sleep = 1000
        while true do
            
            if isArmoryOpen() then
                if promptState.shown then
                    SendNUIMessage({ type = 'prompt', action = 'hide' })
                    promptState.shown = false; promptState.owner = nil
                end
                sleep = 450
            else
                
                local ped = PlayerPedId()
                local px, py, pz = table.unpack(GetEntityCoords(ped))
                local nearestIndex, nearestDist = nil, 9999.0
                for i = 1, #stations do
                    local s = stations[i]
                    local d = Vdist(px, py, pz, s.x, s.y, s.z)
                    if d < nearestDist then nearestDist, nearestIndex = d, i end
                end

                if nearestIndex and nearestDist <= stationRadius then sleep = 100 else sleep = 450 end

                if nearestIndex and nearestDist <= promptDistance then
                    local allowed = true
                    if type(LEORestrict) == "function" then allowed = LEORestrict() end
                    if allowed then
                        if not promptState.shown or promptState.owner ~= nearestIndex then
                            SendNUIMessage({ type = 'prompt', action = 'show', text = 'Press E to open the loadouts menu', key = 'E', sub = 'Interact with police equipment' })
                            promptState.shown = true; promptState.owner = nearestIndex
                            dbg("[armory] prompt shown (fallback) for index:", nearestIndex)
                        end
                        disableCommonKeysWhilePrompt()
                        if IsDisabledControlJustReleased(0, 38) then
                            openFromPrompt()
                        end
                    else
                        if promptState.shown and promptState.owner == nearestIndex then
                            SendNUIMessage({ type = 'prompt', action = 'hide' })
                            promptState.shown = false; promptState.owner = nil
                        end
                    end
                else
                    if promptState.shown then
                        SendNUIMessage({ type = 'prompt', action = 'hide' })
                        promptState.shown = false; promptState.owner = nil
                    end
                end
            end

            Citizen.Wait(sleep)
        end
    end)
end


RegisterCommand('armory', function()
    dbg('[armory] /armory -> openArmoryNui()')
    openArmoryNui()
end)
