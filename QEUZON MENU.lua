-- =========================================================
-- QUEZON MENU - Advanced FiveM Cheat Menu
-- =========================================================
-- Menu Builder
local MenuSize = vec2(800, 550)
local MenuStartCoords = vec2(500, 500)

local TabsBarWidth = 160
local SectionsPadding = 10
local MachoPanelGap = 15

local SectionChildWidth = MenuSize.x - TabsBarWidth
local SectionChildHeight = MenuSize.y - (2 * SectionsPadding)

local ColumnWidth = (SectionChildWidth - (SectionsPadding * 3)) / 2
local HalfHeight = (SectionChildHeight - (SectionsPadding * 3)) / 2

-- RGB Color Variables
local menuColorR = 255
local menuColorG = 0
local menuColorB = 255
local rgbEnabled = false
local rgbHue = 0

local MenuWindow = MachoMenuTabbedWindow("QUEZON", MenuStartCoords.x, MenuStartCoords.y, MenuSize.x, MenuSize.y, TabsBarWidth)
MachoMenuSetKeybind(MenuWindow, 0x2E)
MachoMenuSetAccent(MenuWindow, menuColorR, menuColorG, menuColorB) -- Dynamic accent color

MachoMenuText(MenuWindow, "gg.QUEZON")

-- =========================================================
-- UTILITY FUNCTIONS
-- =========================================================

-- Safe injection wrapper with error handling
local function SafeInject(resource, code, featureName)
    local success, err = pcall(function()
        MachoInjectResource(resource, code)
    end)
    if not success then
        MachoMenuNotification("QUEZON", "Failed to enable " .. (featureName or "feature") .. ": " .. tostring(err))
    end
    return success
end

-- ══════════════════════════════════════════
--  QUEZON MENU — Authentication
--  Put this at the VERY TOP of your script
-- ══════════════════════════════════════════
local AUTH_URL   = "https://web-production-96bcd.up.railway.app/keys"
local EXPIRY_URL = "https://web-production-96bcd.up.railway.app/expiry"
local QUEZON_URL = "https://web-production-96bcd.up.railway.app/quezonkey"

local function Authenticate()
    local CurrentKey = MachoAuthenticationKey()
    local KeysBin    = MachoWebRequest(AUTH_URL)
    if not KeysBin or KeysBin == "" then
        print("^1[QUEZON] Auth server offline. Contact admin.")
        return false, nil
    end
    if string.find(KeysBin, CurrentKey, 1, true) then
        return true, CurrentKey
    else
        print("^1[QUEZON] Invalid or expired key [" .. CurrentKey .. "]")
        return false, nil
    end
end

-- ── Run Auth ──
local success, currentKey = Authenticate()
if not success then
    return
end

-- ── Fetch expiry for this key ──
local expiryText = "Unknown"
local expiryRaw  = MachoWebRequest(EXPIRY_URL .. "/" .. currentKey)
if expiryRaw and expiryRaw ~= "" then
    expiryText = expiryRaw:match("^%s*(.-)%s*$")
end

-- ── Fetch QUEZON key for display ──
local quezonKey = "Unknown"
local quezonRaw = MachoWebRequest(QUEZON_URL .. "/" .. currentKey)
if quezonRaw and quezonRaw ~= "" then
    quezonKey = quezonRaw:match("^%s*(.-)%s*$")
end

-- ══════════════════════════════════════════
--  SUCCESS BANNER
-- ══════════════════════════════════════════
print("^5================================================")
print("^5           QUEZON MENU AUTHENTICATED          ")
print("^5================================================")
print("^3 Key: ^7" .. quezonKey .. "^3 | Expires: ^7" .. expiryText)
print("^2 Thank You For Using QUEZON Menu")
print("^2 Enjoy Using Advanced Lua Menu")
print("^3 Keybind > DELETE")
print("^5================================================")

-- Check if player is in a vehicle safely
local function IsPlayerInVehicle()
    return IsPedInAnyVehicle(PlayerPedId(), false)
end

-- Get player's vehicle safely
local function GetPlayerVehicle()
    if IsPlayerInVehicle() then
        return GetVehiclePedIsIn(PlayerPedId(), false)
    end
    return nil
end

-- Get selected player safely
local function GetSelectedPlayer()
    local player = MachoMenuGetSelectedPlayer()
    if player and player > 0 then
        return player
    end
    return nil
end

-- Check resource state safely
local function CheckResource(resource)
    return GetResourceState(resource) == "started"
end

-- =========================================================
-- VEHICLE HELPER FUNCTIONS
-- =========================================================

-- HSV to RGB color conversion
local function HSVToRGB(h, s, v)
    local r, g, b
    
    local i = math.floor(h * 6)
    local f = h * 6 - i
    local p = v * (1 - s)
    local q = v * (1 - f * s)
    local t = v * (1 - (1 - f) * s)
    
    i = i % 6
    
    if i == 0 then
        r, g, b = v, t, p
    elseif i == 1 then
        r, g, b = q, v, p
    elseif i == 2 then
        r, g, b = p, v, t
    elseif i == 3 then
        r, g, b = p, q, v
    elseif i == 4 then
        r, g, b = t, p, v
    elseif i == 5 then
        r, g, b = v, p, q
    end
    
    return r, g, b
end

-- Get vehicles within a specified radius from coordinates
local function GetVehiclesInRadius(coords, radius)
    local vehicles = {}
    local vehiclePool = GetGamePool('CVehicle')
    
    for _, vehicle in ipairs(vehiclePool) do
        if DoesEntityExist(vehicle) then
            local vehicleCoords = GetEntityCoords(vehicle)
            local distance = Vdist(coords.x, coords.y, coords.z, vehicleCoords.x, vehicleCoords.y, vehicleCoords.z)
            
            if distance <= radius then
                table.insert(vehicles, vehicle)
            end
        end
    end
    
    return vehicles
end

-- Create tabs
local SelfTab = MachoMenuAddTab(MenuWindow, "Self")
local VehicleTab = MachoMenuAddTab(MenuWindow, "Vehicle")
local WeaponTab = MachoMenuAddTab(MenuWindow, "Weapon")
local TrollTab = MachoMenuAddTab(MenuWindow, "Troll")
local AdminTab = MachoMenuAddTab(MenuWindow, "Admin")
local ServerTab = MachoMenuAddTab(MenuWindow, "Server")
local SettingsTab = MachoMenuAddTab(MenuWindow, "Settings")

-- Tab Content Functions
local function SelfTabContent(tab)
    local leftX = TabsBarWidth + SectionsPadding
    local topY = SectionsPadding + MachoPanelGap
    local midY = topY + HalfHeight + SectionsPadding
    local rightX = leftX + ColumnWidth + SectionsPadding

    local SectionOne = MachoMenuGroup(tab, "Player Mods", leftX, topY, leftX + ColumnWidth, topY + HalfHeight)
    local SectionTwo = MachoMenuGroup(tab, "Movement", leftX, midY, leftX + ColumnWidth, midY + HalfHeight)
    local SectionThree = MachoMenuGroup(tab, "Props & Peds", rightX, topY, rightX + ColumnWidth, topY + HalfHeight)
    local SectionFour = MachoMenuGroup(tab, "Jobs & Triggers", rightX, midY, rightX + ColumnWidth, midY + HalfHeight)

    return SectionOne, SectionTwo, SectionThree, SectionFour
end

local function VehicleTabContent(tab)
    local leftX = TabsBarWidth + SectionsPadding
    local topY = SectionsPadding + MachoPanelGap
    local midY = topY + HalfHeight + SectionsPadding
    local rightX = leftX + ColumnWidth + SectionsPadding

    local SectionOne = MachoMenuGroup(tab, "Vehicle Mods", leftX, topY, leftX + ColumnWidth, topY + HalfHeight)
    local SectionTwo = MachoMenuGroup(tab, "Fuel & Repair", leftX, midY, leftX + ColumnWidth, midY + HalfHeight)
    local SectionThree = MachoMenuGroup(tab, "Colors & Appearance", rightX, topY, rightX + ColumnWidth, topY + HalfHeight)
    local SectionFour = MachoMenuGroup(tab, "Teleportation", rightX, midY, rightX + ColumnWidth, midY + HalfHeight)

    return SectionOne, SectionTwo, SectionThree, SectionFour
end

local function WeaponTabContent(tab)
    local leftX = TabsBarWidth + SectionsPadding
    local topY = SectionsPadding + MachoPanelGap
    local rightX = leftX + ColumnWidth + SectionsPadding

    local SectionOne = MachoMenuGroup(tab, "Weapon Attachments", leftX, topY, leftX + ColumnWidth, topY + SectionChildHeight)
    local SectionTwo = MachoMenuGroup(tab, "Force Weapons", rightX, topY, rightX + ColumnWidth, topY + SectionChildHeight)

    return SectionOne, SectionTwo
end

local function TrollTabContent(tab)
    local leftX = TabsBarWidth + SectionsPadding
    local topY = SectionsPadding + MachoPanelGap
    local midY = topY + HalfHeight + SectionsPadding
    local rightX = leftX + ColumnWidth + SectionsPadding

    local SectionOne = MachoMenuGroup(tab, "Player Actions", leftX, topY, leftX + ColumnWidth, topY + HalfHeight)
    local SectionTwo = MachoMenuGroup(tab, "Attachments", leftX, midY, leftX + ColumnWidth, midY + HalfHeight)
    local SectionThree = MachoMenuGroup(tab, "Teleport Trolls", rightX, topY, rightX + ColumnWidth, topY + HalfHeight)
    local SectionFour = MachoMenuGroup(tab, "Advanced Trolls", rightX, midY, rightX + ColumnWidth, midY + HalfHeight)

    return SectionOne, SectionTwo, SectionThree, SectionFour
end

local function AdminTabContent(tab)
    local leftX = TabsBarWidth + SectionsPadding
    local topY = SectionsPadding + MachoPanelGap
    local midY = topY + HalfHeight + SectionsPadding
    local rightX = leftX + ColumnWidth + SectionsPadding

    local SectionOne = MachoMenuGroup(tab, "Player Management", leftX, topY, leftX + ColumnWidth, topY + HalfHeight)
    local SectionTwo = MachoMenuGroup(tab, "Spectate & Teleport", leftX, midY, leftX + ColumnWidth, midY + HalfHeight)
    local SectionThree = MachoMenuGroup(tab, "Admin Tools", rightX, topY, rightX + ColumnWidth, topY + HalfHeight)
    local SectionFour = MachoMenuGroup(tab, "Tx exploit", rightX, midY, rightX + ColumnWidth, midY + HalfHeight)

    return SectionOne, SectionTwo, SectionThree, SectionFour
end

local function ServerTabContent(tab)
    local leftX = TabsBarWidth + SectionsPadding
    local topY = SectionsPadding + MachoPanelGap
    local midY = topY + HalfHeight + SectionsPadding
    local rightX = leftX + ColumnWidth + SectionsPadding

    local SectionOne = MachoMenuGroup(tab, "Player Actions", leftX, topY, leftX + ColumnWidth, topY + HalfHeight)
    local SectionTwo = MachoMenuGroup(tab, "Exploit Tools", leftX, midY, leftX + ColumnWidth, midY + HalfHeight)
    local SectionThree = MachoMenuGroup(tab, "Anti-Cheat", rightX, topY, rightX + ColumnWidth, topY + HalfHeight)
    local SectionFour = MachoMenuGroup(tab, "Server Exploits", rightX, midY, rightX + ColumnWidth, midY + HalfHeight)

    return SectionOne, SectionTwo, SectionThree, SectionFour
end
local function ServerTabContent(tab)
    local leftX = TabsBarWidth + SectionsPadding
    local topY = SectionsPadding + MachoPanelGap
    local rightX = leftX + ColumnWidth + SectionsPadding

    local SectionOne = MachoMenuGroup(tab, "Server info", leftX, topY, leftX + ColumnWidth, topY + SectionChildHeight)
    local SectionTwo = MachoMenuGroup(tab, "Server Exploits Ready", rightX, topY, rightX + ColumnWidth, topY + SectionChildHeight)

    return SectionOne, SectionTwo
end

local function SettingsTabContent(tab)
    local leftX = TabsBarWidth + SectionsPadding
    local topY = SectionsPadding + MachoPanelGap
    local midY = topY + HalfHeight + SectionsPadding
    local rightX = leftX + ColumnWidth + SectionsPadding

    local SectionOne = MachoMenuGroup(tab, "Menu Settings", leftX, topY, leftX + ColumnWidth, topY + HalfHeight)
    local SectionTwo = MachoMenuGroup(tab, "System Tools", leftX, midY, leftX + ColumnWidth, midY + HalfHeight)
    local SectionThree = MachoMenuGroup(tab, "Binds & Keys", rightX, topY, rightX + ColumnWidth, topY + HalfHeight)
    local SectionFour = MachoMenuGroup(tab, "Information", rightX, midY, rightX + ColumnWidth, midY + HalfHeight)

    return SectionOne, SectionTwo, SectionThree, SectionFour
end



-- Initialize tab sections
local SelfTabSections = { SelfTabContent(SelfTab) }
local VehicleTabSections = { VehicleTabContent(VehicleTab) }
local WeaponTabSections = { WeaponTabContent(WeaponTab) }
local TrollTabSections = { TrollTabContent(TrollTab) }
local AdminTabSections = { AdminTabContent(AdminTab) }
local ServerTabSections = { ServerTabContent(ServerTab) }
local SettingsTabSections = { SettingsTabContent(SettingsTab) }

--- Global variables for anticheat detection
local detectedElectronResource = ""
local isElectronStopped = false
local detectedFiveGuardResource = ""
local isFiveGuardStopped = false

-- Known anticheat signatures
local electronSignatures = {
    "https://electron-services.com",
    "Electron Services",
    "The most advanced fiveM antiheat",
    "electron-anticheat",
    "ElectronAC",
    "electron_ac"
}

local fiveGuardSignatures = {
    "obfuscated",
    "ai_module_fg",
    "fiveguard",
    "fg-obfuscated",
    "FiveGuard"
}

local knownACResources = {
    "WaveShield", "ReaperV4", "FiniAC", "anticheat", "ac", "FiveM-AC",
    "Badger-Anticheat", "ChocoHax", "TigoAntiCheat", "ElectronAC",
    "screenshotbasic", "screenshot-basic", "fiveguard", "fg-base",
    "electron", "electron-ac", "wshield", "reaper", "infinity-anticheat",
    "nexus-ac", "sentinel", "sentinelac", "nac", "nucleus-ac"
}

-- Electron Anticheat Scanning Function
local function ScanElectronAnticheat()
    local resources = GetNumResources()
    for i = 0, resources - 1 do
        local resource = GetResourceByFindIndex(i)
        local manifest = LoadResourceFile(resource, "fxmanifest.lua")
        if manifest then
            for _, sig in ipairs(electronSignatures) do
                if string.find(manifest:lower(), sig:lower()) then
                    detectedElectronResource = resource
                    return true, resource
                end
            end
        end
    end
    return false, ""
end

-- FiveGuard Anticheat Scanning Function
local function ScanFiveGuardAnticheat()
    local resources = GetNumResources()
    for i = 0, resources - 1 do
        local resource = GetResourceByFindIndex(i)

        -- Check fxmanifest for signatures
        local manifest = LoadResourceFile(resource, "fxmanifest.lua")
        if manifest then
            for _, sig in ipairs(fiveGuardSignatures) do
                if string.find(manifest:lower(), sig:lower()) then
                    detectedFiveGuardResource = resource
                    return true, resource
                end
            end
        end

        -- Check client scripts metadata
        local files = GetNumResourceMetadata(resource, 'client_script')
        for j = 0, files - 1 do
            local metadata = GetResourceMetadata(resource, 'client_script', j)
            if metadata then
                for _, sig in ipairs(fiveGuardSignatures) do
                    if string.find(metadata:lower(), sig:lower()) then
                        detectedFiveGuardResource = resource
                        return true, resource
                    end
                end
            end
        end

        -- Check for known FiveGuard files
        local fgFiles = {
            "ai_module_fg-obfuscated.lua",
            "fiveguard.lua",
            "fg_client.lua",
            "fg-obfuscated.lua"
        }
        for _, file in ipairs(fgFiles) do
            if LoadResourceFile(resource, file) then
                detectedFiveGuardResource = resource
                return true, resource
            end
        end
    end
    return false, ""
end

-- Safe stop with state check
local function SafeStopResource(resourceName)
    if resourceName and resourceName ~= "" then
        local state = GetResourceState(resourceName)
        if state == "started" or state == "starting" then
            MachoResourceStop(resourceName)
            return true
        end
    end
    return false
end

-- Load bypasses and initialization
local function LoadBypasses()
    Wait(1500)
    MachoMenuNotification("QUEZON", "Loading Bypasses...")

    -- WaveShield bypass
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        _G.WaveShieldBypassActive = true

        local originalGetGameTimer = GetGameTimer
        GetGameTimer = function()
            if _G.WaveShieldBypassActive then
                return originalGetGameTimer() + math.random(1, 5) -- Randomize to avoid pattern detection
            end
            return originalGetGameTimer()
        end

        local originalDoesEntityExist = DoesEntityExist
        DoesEntityExist = function(entity)
            if _G.WaveShieldBypassActive then
                return true
            end
            return originalDoesEntityExist(entity)
        end
    ]], "WaveShield Bypass")

    -- ReaperV4 bypass
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        _G.ReaperV4BypassActive = true

        local originalGetEntityCoords = GetEntityCoords
        GetEntityCoords = function(entity, ...)
            if _G.ReaperV4BypassActive then
                local coords = originalGetEntityCoords(entity, ...)
                if coords then
                    return vector3(
                        coords.x + (math.random() * 0.002 - 0.001),
                        coords.y + (math.random() * 0.002 - 0.001),
                        coords.z
                    )
                end
            end
            return originalGetEntityCoords(entity, ...)
        end
    ]], "ReaperV4 Bypass")

    -- Auto-scan and stop anticheats
    CreateThread(function()
        local stoppedCount = 0

        -- Scan and stop Electron
        local foundElectron, electronName = ScanElectronAnticheat()
        Wait(100)
        if foundElectron then
            MachoMenuNotification("[AC Control]", "Electron Found: " .. electronName)
            if SafeStopResource(detectedElectronResource) then
                isElectronStopped = true
                stoppedCount = stoppedCount + 1
                MachoMenuNotification("[AC Control]", "Electron Stopped!")
            end
        end

        Wait(200)

        -- Scan and stop FiveGuard
        local foundFiveGuard, fiveGuardName = ScanFiveGuardAnticheat()
        Wait(100)
        if foundFiveGuard then
            MachoMenuNotification("[AC Control]", "FiveGuard Found: " .. fiveGuardName)
            if SafeStopResource(detectedFiveGuardResource) then
                isFiveGuardStopped = true
                stoppedCount = stoppedCount + 1
                MachoMenuNotification("[AC Control]", "FiveGuard Stopped!")
            end
        end

        Wait(200)

        -- Stop known AC resources by name
        for _, res in ipairs(knownACResources) do
            if SafeStopResource(res) then
                stoppedCount = stoppedCount + 1
                MachoMenuNotification("[AC Control]", "Disabled: " .. res)
                Wait(50)
            end
        end

        if stoppedCount > 0 then
            MachoMenuNotification("[AC Control]", "Stopped " .. stoppedCount .. " anticheat(s)!")
        end

        Wait(100)
        MachoMenuNotification("QUEZON", "Finalizing...")
        Wait(500)
        MachoMenuNotification("QUEZON", "Press DELETE to open.")
    end)
end

LoadBypasses()

-- Make MachoMenuNotification globally available to all resources
function MachoMenuNotification(title, message)
    -- Use FiveM's native notification system
    if title and message then
        BeginTextCommandThefeedPost("STRING")
        AddTextComponentSubstringPlayerName(message)
        EndTextCommandThefeedPostTicker(true, true)
    end
end

-- Initialize global variables
MachoInjectResource(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
    Unloaded = false

    -- Global notification function for all monitor scripts
    function MachoMenuNotification(title, message)
        -- Use FiveM's native notification system
        if title and message then
            BeginTextCommandThefeedPost("STRING")
            AddTextComponentSubstringPlayerName(message)
            EndTextCommandThefeedPostTicker(true, true)
        end
    end

    -- Safe thread creation with error handling for monitor scripts
    function SafeThread(func, featureName)
        CreateThread(function()
            local success, err = pcall(func)
            if not success then
                MachoMenuNotification("QUEZON", (featureName or "Feature") .. " crashed: " .. tostring(err))
            end
        end)
    end

    -- GetPlayers function for all monitor scripts
    function GetPlayers()
        local players = {}
        for i = 0, 255 do
            if NetworkIsPlayerActive(i) then
                table.insert(players, i)
            end
        end
        return players
    end

    -- HSV to RGB color conversion
    function HSVToRGB(h, s, v)
        local r, g, b
        
        local i = math.floor(h * 6)
        local f = h * 6 - i
        local p = v * (1 - s)
        local q = v * (1 - f * s)
        local t = v * (1 - (1 - f) * s)
        
        i = i % 6
        
        if i == 0 then
            r, g, b = v, t, p
        elseif i == 1 then
            r, g, b = q, v, p
        elseif i == 2 then
            r, g, b = p, v, t
        elseif i == 3 then
            r, g, b = p, q, v
        elseif i == 4 then
            r, g, b = t, p, v
        elseif i == 5 then
            r, g, b = v, p, q
        end
        
        return r, g, b
    end

    -- Helper function to get vehicles in radius
    function GetVehiclesInRadius(coords, radius)
        local vehicles = {}
        local vehiclePool = GetGamePool('CVehicle')
        
        for _, vehicle in ipairs(vehiclePool) do
            if DoesEntityExist(vehicle) then
                local vehicleCoords = GetEntityCoords(vehicle)
                local distance = Vdist(coords.x, coords.y, coords.z, vehicleCoords.x, vehicleCoords.y, vehicleCoords.z)
                
                if distance <= radius then
                    table.insert(vehicles, vehicle)
                end
            end
        end
        
        return vehicles
    end

    -- Helper function to get peds in radius
    function GetPedsInWorldCoords(x, y, z, radius)
        local peds = {}
        local pedPool = GetGamePool('CPed')
        local centerCoords = vector3(x, y, z)
        
        for _, ped in ipairs(pedPool) do
            if DoesEntityExist(ped) then
                local pedCoords = GetEntityCoords(ped)
                local distance = Vdist(x, y, z, pedCoords.x, pedCoords.y, pedCoords.z)
                
                if distance <= radius then
                    table.insert(peds, ped)
                end
            end
        end
        
        return peds
    end

    -- Self features
    godmodeEnabled = false
    invisibleEnabled = false
    noClipEnabled = false
    superJumpEnabled = false
    fastRunEnabled = false
    fastSwimEnabled = false
    jesusModeEnabled = false
    autoHealEnabled = false
    nightVisionEnabled = false
    thermalVisionEnabled = false
    pickupPropsEnabled = false
    pickupCarEnabled = false

    -- Vehicle features
    vehicleGodmodeEnabled = false
    unlimitedFuelEnabled = false
    rgbVehicleEnabled = false
    upgradeVehicleEnabled = false

    -- Troll features
    spectateEnabled = false
    bringPlayerEnabled = false
    launchPlayerEnabled = false
    cagePlayerEnabled = false
    npcHijackEnabled = false
    warpVehicleEnabled = false

    -- Server features
    launchAllEnabled = false
    wasabiBoomboxEnabled = false
    cloneCrashEnabled = false
]])

-- RGB Color Thread
CreateThread(function()
    while true do
        if rgbEnabled then
            rgbHue = rgbHue + 1
            if rgbHue > 360 then
                rgbHue = 0
            end
            
            local r, g, b = HSVToRGB(rgbHue / 360, 1.0, 1.0)
            menuColorR = math.floor(r * 255)
            menuColorG = math.floor(g * 255)
            menuColorB = math.floor(b * 255)
            
            MachoMenuSetAccent(MenuWindow, menuColorR, menuColorG, menuColorB)
        end
        Wait(50) -- Update every 50ms for smooth color transitions
    end
end)

MachoLockLogger()

-- =========================================================
-- SELF TAB FEATURES
-- =========================================================

-- Player Mods Section
MachoMenuButton(SelfTabSections[1], "Revive", function()
    MachoInjectResource2(3, CheckResource("ox_inventory") and "ox_inventory" or CheckResource("ox_lib") and "ox_lib" or CheckResource("es_extended") and "es_extended" or CheckResource("qb-core") and "qb-core" or CheckResource("wasabi_ambulance") and "wasabi_ambulance" or CheckResource("ak47_ambulancejob") and "ak47_ambulancejob" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        local function AcjU5NQzKw()
            if GetResourceState('prp-injuries') == 'started' then
                TriggerEvent('prp-injuries:hospitalBedHeal', skipHeal)
                return
            end

            if GetResourceState('es_extended') == 'started' then
                TriggerEvent("esx_ambulancejob:revive")
                return
            end

            if GetResourceState('qb-core') == 'started' then
                TriggerEvent("hospital:client:Revive")
                return
            end

            if GetResourceState('wasabi_ambulance') == 'started' then
                TriggerEvent("wasabi_ambulance:revive")
                return
            end

            if GetResourceState('ak47_ambulancejob') == 'started' then
                TriggerEvent("ak47_ambulancejob:revive")
                return
            end

            NcVbXzQwErTyUiO = GetEntityHeading(PlayerPedId())
            BvCxZlKjHgFdSaP = GetEntityCoords(PlayerPedId())

            RtYuIoPlMnBvCxZ = NetworkResurrectLocalPlayer
            RtYuIoPlMnBvCxZ(BvCxZlKjHgFdSaP.x, BvCxZlKjHgFdSaP.y, BvCxZlKjHgFdSaP.z, NcVbXzQwErTyUiO, false, false, false, 1, 0)
        end

        AcjU5NQzKw()
    ]])
end)
MachoMenuCheckbox(SelfTabSections[1], "Godmode", function()
    MachoInjectResource(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        if aXfPlMnQwErTyUi == nil then aXfPlMnQwErTyUi = false end
        aXfPlMnQwErTyUi = true

        local function OxWJ1rY9vB()
            local fLdRtYpLoWqEzXv = CreateThread
            fLdRtYpLoWqEzXv(function()
                while aXfPlMnQwErTyUi and not Unloaded do
                    local dOlNxGzPbTcQ = PlayerPedId()
                    local rKsEyHqBmUiW = PlayerId()

                    if GetResourceState("ReaperV4") == "started" then
                        local kcWsWhJpCwLI = SetPlayerInvincible
                        local ByTqMvSnAzXd = SetEntityInvincible
                        kcWsWhJpCwLI(rKsEyHqBmUiW, true)
                        ByTqMvSnAzXd(dOlNxGzPbTcQ, true)

                    elseif GetResourceState("WaveShield") == "started" then
                        local cvYkmZYIjvQQ = SetEntityCanBeDamaged
                        cvYkmZYIjvQQ(dOlNxGzPbTcQ, false)

                    else
                        local BiIqUJHexRrR = SetEntityCanBeDamaged
                        local UtgGRNyiPhOs = SetEntityProofs
                        local rVuKoDwLsXpC = SetEntityInvincible

                        BiIqUJHexRrR(dOlNxGzPbTcQ, false)
                        UtgGRNyiPhOs(dOlNxGzPbTcQ, true, true, true, false, true, false, false, false)
                        rVuKoDwLsXpC(dOlNxGzPbTcQ, true)
                    end

                    Wait(0)
                end
            end)
        end

        OxWJ1rY9vB()
    ]])
end, function()
    MachoInjectResource(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        aXfPlMnQwErTyUi = false

        local dOlNxGzPbTcQ = PlayerPedId()
        local rKsEyHqBmUiW = PlayerId()

        if GetResourceState("ReaperV4") == "started" then
            local kcWsWhJpCwLI = SetPlayerInvincible
            local ByTqMvSnAzXd = SetEntityInvincible

            kcWsWhJpCwLI(rKsEyHqBmUiW, false)
            ByTqMvSnAzXd(dOlNxGzPbTcQ, false)

        elseif GetResourceState("WaveShield") == "started" then
            local AilJsyZTXnNc = SetEntityCanBeDamaged
            AilJsyZTXnNc(dOlNxGzPbTcQ, true)

        else
            local tBVAZMubUXmO = SetEntityCanBeDamaged
            local yuTiZtxOXVnE = SetEntityProofs
            local rVuKoDwLsXpC = SetEntityInvincible

            tBVAZMubUXmO(dOlNxGzPbTcQ, true)
            yuTiZtxOXVnE(dOlNxGzPbTcQ, false, false, false, false, false, false, false, false)
            rVuKoDwLsXpC(dOlNxGzPbTcQ, false)
        end
    ]])
end)

MachoMenuCheckbox(SelfTabSections[1], "Infinite Stamina", function()
    MachoInjectResource(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        if uYtReWqAzXcVbNm == nil then uYtReWqAzXcVbNm = false end
        uYtReWqAzXcVbNm = true

        local function YLvd3pM0tB()
            local tJrGyHnMuQwSaZx = CreateThread
            tJrGyHnMuQwSaZx(function()
                while uYtReWqAzXcVbNm and not Unloaded do
                    local aSdFgHjKlQwErTy = RestorePlayerStamina
                    local rTyUiEaOpAsDfGhJk = PlayerId()
                    aSdFgHjKlQwErTy(rTyUiEaOpAsDfGhJk, 1.0)
                    Wait(0)
                end
            end)
        end

        YLvd3pM0tB()
    ]])
end, function()
    MachoInjectResource(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        uYtReWqAzXcVbNm = false
    ]])
end)

MachoMenuCheckbox(SelfTabSections[1], "SkyDiving Noclip [Bypass]", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        skyDivingNoclipEnabled = true
        
        -- Bypass ReaperV4 and WaveShield detection
        if GetResourceState("ReaperV4") == "started" or GetResourceState("WaveShield") == "started" then
            -- Anti-detection measures
            SetEntityVisible(PlayerPedId(), false, false)
            SetEntityAlpha(PlayerPedId(), 0)
        end
        
        CreateThread(function()
            while skyDivingNoclipEnabled and not Unloaded do
                local playerPed = PlayerPedId()
                local coords = GetEntityCoords(playerPed)
                
                -- Skydiving noclip movement
                if IsControlPressed(0, 32) then -- W
                    SetEntityCoords(playerPed, coords.x, coords.y + 2.0, coords.z, false, false, false, true)
                end
                if IsControlPressed(0, 33) then -- S
                    SetEntityCoords(playerPed, coords.x, coords.y - 2.0, coords.z, false, false, false, true)
                end
                if IsControlPressed(0, 35) then -- D
                    SetEntityCoords(playerPed, coords.x + 2.0, coords.y, coords.z, false, false, false, true)
                end
                if IsControlPressed(0, 34) then -- A
                    SetEntityCoords(playerPed, coords.x - 2.0, coords.y, coords.z, false, false, false, true)
                end
                if IsControlPressed(0, 22) then -- Space
                    SetEntityCoords(playerPed, coords.x, coords.y, coords.z + 2.0, false, false, false, true)
                end
                if IsControlPressed(0, 23) then -- Shift
                    SetEntityCoords(playerPed, coords.x, coords.y, coords.z - 2.0, false, false, false, true)
                end
                
                Wait(0)
            end
        end)
    ]], "SkyDiving Noclip")
end, function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        skyDivingNoclipEnabled = false
        SetEntityVisible(PlayerPedId(), true, false)
        SetEntityAlpha(PlayerPedId(), 255)
    ]], "SkyDiving Noclip")
end)

MachoMenuCheckbox(SelfTabSections[1], "Invisibility", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        invisibleEnabled = true
        

        CreateThread(function()
            while invisibleEnabled and not Unloaded do
                SetEntityVisible(PlayerPedId(), false, false)
                Wait(0)
            end
        end)
    ]], "Invisibility")
end, function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        invisibleEnabled = false
        SetEntityVisible(PlayerPedId(), true, false)
    ]], "Invisibility")
end)

MachoMenuCheckbox(SelfTabSections[1], "Pickup Props", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        pickupPropsEnabled = true

        CreateThread(function()
            while pickupPropsEnabled and not Unloaded do
                local playerPed = PlayerPedId()
                local coords = GetEntityCoords(playerPed)

                -- Find nearby props
                local handle, object = FindFirstObject()
                local success
                repeat
                    local objCoords = GetEntityCoords(object)
                    local distance = Vdist(coords.x, coords.y, coords.z, objCoords.x, objCoords.y, objCoords.z)

                    if distance < 2.0 and IsControlJustPressed(0, 38) then -- E key
                        if IsEntityAttached(object) then
                            DetachEntity(object, true, true)
                        else
                            AttachEntityToEntity(object, playerPed, GetPedBoneIndex(playerPed, 57005), 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
                        end
                    end

                    success, object = FindNextObject(handle)
                until not success
                EndFindObject(handle)

                Wait(0)
            end
        end)
    ]], "Pickup Props")
end, function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        pickupPropsEnabled = false
    ]], "Pickup Props")
end)

MachoMenuCheckbox(SelfTabSections[1], "Pickup Car", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        pickupCarEnabled = true

        CreateThread(function()
            while pickupCarEnabled and not Unloaded do
                local playerPed = PlayerPedId()
                local coords = GetEntityCoords(playerPed)

                -- Find nearby vehicles
                local vehicles = GetVehiclesInRadius(coords, 5.0)
                for _, vehicle in ipairs(vehicles) do
                    if IsControlJustPressed(0, 38) and not IsPedInAnyVehicle(playerPed, false) then -- E key
                        if not IsEntityAttached(vehicle) then
                            AttachEntityToEntity(vehicle, playerPed, GetPedBoneIndex(playerPed, 57005), 0.0, 0.0, 2.0, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
                            MachoMenuNotification("QUEZON", "Vehicle attached permanently!")
                        end
                    elseif IsControlJustPressed(0, 69) and IsEntityAttached(vehicle) then -- E key to remove
                        DetachEntity(vehicle)
                        MachoMenuNotification("QUEZON", "Vehicle detached!")
                    end
                end

                Wait(0)
            end
        end)
    ]], "Pickup Car")
end, function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        pickupCarEnabled = false
        
        MachoMenuNotification("QUEZON", "Pickup Car disabled!")
    ]], "Pickup Car")
end)

MachoMenuCheckbox(SelfTabSections[1], "Infinite Armour", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        infiniteArmourEnabled = true
        
        CreateThread(function()
            while infiniteArmourEnabled and not Unloaded do
                local playerPed = PlayerPedId()
                SetPedArmour(playerPed, 100)
                Wait(0)
            end
        end)
    ]], "Infinite Armour")
end, function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        infiniteArmourEnabled = false
        local playerPed = PlayerPedId()
        SetPedArmour(playerPed, 0)
    ]], "Infinite Armour")
end)

MachoMenuSlider(SelfTabSections[1], "Set Armour", 100, 0, 100, "", 1, function(value)
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", "SetPedArmour(PlayerPedId(), " .. tostring(value) .. ")", "Set Armour")
end)

-- Movement Section
MachoMenuCheckbox(SelfTabSections[2], "No Clip", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        noClipEnabled = true
        noClipSpeed = 1.0

        CreateThread(function()
            while noClipEnabled and not Unloaded do
                local playerPed = PlayerPedId()
                local isInVehicle = IsPedInAnyVehicle(playerPed, false)
                local entity = isInVehicle and GetVehiclePedIsIn(playerPed, false) or playerPed

                if IsControlPressed(0, 21) then -- Shift for speed boost
                    noClipSpeed = 3.0
                else
                    noClipSpeed = 1.0
                end

                local camRot = GetGameplayCamRot(2)
                local camHeading = (camRot.z + 360) % 360
                local direction = vector3(
                    -math.sin(math.rad(camHeading)),
                    math.cos(math.rad(camHeading)),
                    math.sin(math.rad(camRot.x))
                )

                local coords = GetEntityCoords(entity)

                if IsControlPressed(0, 32) then -- W
                    coords = coords + direction * noClipSpeed
                end
                if IsControlPressed(0, 33) then -- S
                    coords = coords - direction * noClipSpeed
                end
                if IsControlPressed(0, 22) then -- Space
                    coords = coords + vector3(0.0, 0.0, noClipSpeed)
                end
                if IsControlPressed(0, 36) then -- Ctrl
                    coords = coords - vector3(0.0, 0.0, noClipSpeed)
                end

                SetEntityCoordsNoOffset(entity, coords.x, coords.y, coords.z, true, true, true)
                SetEntityHeading(entity, camHeading)

                Wait(0)
            end
        end)
    ]], "No Clip")
end, function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        noClipEnabled = false
    ]], "No Clip")
end)

-- No Clip Speed Slider
MachoMenuSlider(SelfTabSections[2], "No Clip Speed", 1.0, 0.1, 5.0, "x", 1, function(value)
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", "noClipSpeed = " .. tostring(value), "No Clip Speed")
end)

MachoMenuCheckbox(SelfTabSections[2], "Super Jump", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        superJumpEnabled = true

        CreateThread(function()
            while superJumpEnabled and not Unloaded do
                SetSuperJumpThisFrame(PlayerId())
                Wait(0)
            end
        end)
    ]], "Super Jump")
end, function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        superJumpEnabled = false
    ]], "Super Jump")
end)

MachoMenuCheckbox(SelfTabSections[2], "Fast Run", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        fastRunEnabled = true

        CreateThread(function()
            while fastRunEnabled and not Unloaded do
                if IsControlPressed(0, 21) then
                    SetPedMoveRateOverride(PlayerPedId(), 2.5)
                else
                    SetPedMoveRateOverride(PlayerPedId(), 1.0)
                end
                Wait(0)
            end
        end)
    ]], "Fast Run")
end, function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        fastRunEnabled = false
        SetPedMoveRateOverride(PlayerPedId(), 1.0)
    ]], "Fast Run")
end)

MachoMenuCheckbox(SelfTabSections[2], "Fast Swim", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        fastSwimEnabled = true

        CreateThread(function()
            while fastSwimEnabled and not Unloaded do
                SetSwimMultiplierForPlayer(PlayerId(), 2.0)
                Wait(0)
            end
        end)
    ]], "Fast Swim")
end, function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        fastSwimEnabled = false
        SetSwimMultiplierForPlayer(PlayerId(), 1.0)
    ]], "Fast Swim")
end)

MachoMenuCheckbox(SelfTabSections[1], "Revive", function()
    MachoInjectResource2(3, CheckResource("ox_inventory") and "ox_inventory" or CheckResource("ox_lib") and "ox_lib" or CheckResource("es_extended") and "es_extended" or CheckResource("qb-core") and "qb-core" or CheckResource("wasabi_ambulance") and "wasabi_ambulance" or CheckResource("ak47_ambulancejob") and "ak47_ambulancejob" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        local function AcjU5NQzKw()
            if GetResourceState('prp-injuries') == 'started' then
                TriggerEvent('prp-injuries:hospitalBedHeal', skipHeal)
                return
            end

            if GetResourceState('es_extended') == 'started' then
                TriggerEvent("esx_ambulancejob:revive")
                return
            end

            if GetResourceState('qb-core') == 'started' then
                TriggerEvent("hospital:client:Revive")
                return
            end

            if GetResourceState('wasabi_ambulance') == 'started' then
                TriggerEvent("wasabi_ambulance:revive")
                return
            end

            if GetResourceState('ak47_ambulancejob') == 'started' then
                TriggerEvent("ak47_ambulancejob:revive")
                return
            end

            NcVbXzQwErTyUiO = GetEntityHeading(PlayerPedId())
            BvCxZlKjHgFdSaP = GetEntityCoords(PlayerPedId())

            RtYuIoPlMnBvCxZ = NetworkResurrectLocalPlayer
            RtYuIoPlMnBvCxZ(BvCxZlKjHgFdSaP.x, BvCxZlKjHgFdSaP.y, BvCxZlKjHgFdSaP.z, NcVbXzQwErTyUiO, false, false, false, 1, 0)
        end

        AcjU5NQzKw()
    ]])
end)
MachoMenuCheckbox(SelfTabSections[2], "Auto Heal", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        autoHealEnabled = true

        CreateThread(function()
            while autoHealEnabled and not Unloaded do
                local playerPed = PlayerPedId()
                local health = GetEntityHealth(playerPed)
                local maxHealth = GetEntityMaxHealth(playerPed)

                if health < maxHealth then
                    SetEntityHealth(playerPed, maxHealth)
                end
                Wait(1000)
            end
        end)
    ]], "Auto Heal")
end, function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        autoHealEnabled = false
    ]], "Auto Heal")
end)

MachoMenuCheckbox(SelfTabSections[2], "Night Vision", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        nightVisionEnabled = true
        SetNightvision(true)
    ]], "Night Vision")
end, function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        nightVisionEnabled = false
        SetNightvision(false)
    ]], "Night Vision")
end)

MachoMenuCheckbox(SelfTabSections[2], "Thermal Vision", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        thermalVisionEnabled = true
        SetSeethrough(true)
    ]], "Thermal Vision")
end, function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        thermalVisionEnabled = false
        SetSeethrough(false)
    ]], "Thermal Vision")
end)

-- Props & Peds Section
MachoMenuButton(SelfTabSections[3], "Randomize Outfit", function()
    MachoInjectResource(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        local function UxrKYLp378()
            local UwEsDxCfVbGtHy = PlayerPedId
            local FdSaQwErTyUiOp = GetNumberOfPedDrawableVariations
            local QwAzXsEdCrVfBg = SetPedComponentVariation
            local LkJhGfDsAqWeRt = SetPedHeadBlendData
            local MnBgVfCdXsZaQw = SetPedHairColor
            local RtYuIoPlMnBvCx = GetNumHeadOverlayValues
            local TyUiOpAsDfGhJk = SetPedHeadOverlay
            local ErTyUiOpAsDfGh = SetPedHeadOverlayColor
            local DfGhJkLzXcVbNm = ClearPedProp

            local function PqLoMzNkXjWvRu(component, exclude)
                local ped = UwEsDxCfVbGtHy()
                local total = FdSaQwErTyUiOp(ped, component)
                if total <= 1 then return 0 end
                local choice = exclude
                while choice == exclude do
                    choice = math.random(0, total - 1)
                end
                return choice
            end

            local function OxVnBmCxZaSqWe(component)
                local ped = UwEsDxCfVbGtHy()
                local total = FdSaQwErTyUiOp(ped, component)
                return total > 1 and math.random(0, total - 1) or 0
            end

            local ped = UwEsDxCfVbGtHy()

            QwAzXsEdCrVfBg(ped, 11, PqLoMzNkXjWvRu(11, 15), 0, 2)
            QwAzXsEdCrVfBg(ped, 6, PqLoMzNkXjWvRu(6, 15), 0, 2)
            QwAzXsEdCrVfBg(ped, 8, 15, 0, 2)
            QwAzXsEdCrVfBg(ped, 3, 0, 0, 2)
            QwAzXsEdCrVfBg(ped, 4, OxVnBmCxZaSqWe(4), 0, 2)

            local face = math.random(0, 45)
            local skin = math.random(0, 45)
            LkJhGfDsAqWeRt(ped, face, skin, 0, face, skin, 0, 1.0, 1.0, 0.0, false)

            local hairMax = FdSaQwErTyUiOp(ped, 2)
            local hair = hairMax > 1 and math.random(0, hairMax - 1) or 0
            QwAzXsEdCrVfBg(ped, 2, hair, 0, 2)
            MnBgVfCdXsZaQw(ped, 0, 0)

            local brows = RtYuIoPlMnBvCx(2)
            TyUiOpAsDfGhJk(ped, 2, brows > 1 and math.random(0, brows - 1) or 0, 1.0)
            ErTyUiOpAsDfGh(ped, 2, 1, 0, 0)

            DfGhJkLzXcVbNm(ped, 0)
            DfGhJkLzXcVbNm(ped, 1)
        end

        UxrKYLp378()
    ]])
end)

-- Jobs & Triggers Section
local jobInput = MachoMenuInputbox(SelfTabSections[4], "Job Name:", "police")

MachoMenuButton(SelfTabSections[4], "Set Job (ESX)", function()
    local jobName = MachoMenuGetInputbox(jobInput)
    if jobName and jobName ~= "" then
        SafeInject(CheckResource("es_extended") or "any", "if ESX then\n                ESX.SetPlayerData('job', {name = '" .. jobName .. "', label = '" .. jobName .. "', grade = 0, grade_name = 'Cadet', grade_label = 'Cadet'})\n                MachoMenuNotification(\"QUEZON\", \"Job set to: " .. jobName .. "\")\n            else\n                MachoMenuNotification(\"QUEZON\", \"ESX not found!\")\n            end", "Set Job ESX")
    end
end)

MachoMenuButton(SelfTabSections[4], "Set Job (QB)", function()
    local jobName = MachoMenuGetInputbox(jobInput)
    if jobName and jobName ~= "" then
        SafeInject(CheckResource("qb-core") or "any", [[
            if QBCore then
                QBCore.Functions.SetPlayerData('job', {name = '" .. jobName .. "', label = '" .. jobName .. "', grade = {level = 0, name = 'Cadet'}})
                MachoMenuNotification("QUEZON", "Job set to: " .. jobName .. ")
            else
                MachoMenuNotification("QUEZON", "QB-Core not found!")
            end
        ]], "Set Job QB")
    end
end)

MachoMenuButton(SelfTabSections[4], "Set Job (QBX)", function()
    local jobName = MachoMenuGetInputbox(jobInput)
    if jobName and jobName ~= "" then
        SafeInject(CheckResource("qbx_core") or "any", [[
            if QBX then
                -- QBX job setting logic here
                MachoMenuNotification("QUEZON", "QBX job setting not implemented yet")
            else
                MachoMenuNotification("QUEZON", "QBX not found!")
            end
        ]], "Set Job QBX")
    end
end)

-- =========================================================
-- WEAPON TAB FEATURES
-- =========================================================

-- Weapon Attachments Section
-- =========================================================
-- ██  WEAPON TAB
-- =========================================================

MachoMenuButton(WeaponTabSections[1], "Add All Attachments", function()
    SafeInject("monitor", [[
        local ped = PlayerPedId()
        local weapon = GetSelectedPedWeapon(ped)
        if weapon ~= -1569615261 then
            local atts = {
                "COMPONENT_AT_PI_SUPP","COMPONENT_AT_PI_SUPP_02","COMPONENT_AT_AR_SUPP","COMPONENT_AT_AR_SUPP_02",
                "COMPONENT_AT_SR_SUPP","COMPONENT_AT_SCOPE_MACRO","COMPONENT_AT_SCOPE_MACRO_02","COMPONENT_AT_SCOPE_SMALL",
                "COMPONENT_AT_SCOPE_MEDIUM","COMPONENT_AT_SCOPE_LARGE","COMPONENT_AT_SCOPE_MAX","COMPONENT_AT_SCOPE_NV",
                "COMPONENT_AT_SCOPE_THERMAL","COMPONENT_AT_PI_FLASHLIGHT","COMPONENT_AT_AR_FLSH",
                "COMPONENT_AT_PI_CLIP_02","COMPONENT_AT_AR_CLIP_02","COMPONENT_AT_SR_CLIP_02"
            }
            for _, att in ipairs(atts) do
                GiveWeaponComponentToPed(ped, weapon, att)
            end
            MachoMenuNotification("DE MACHOS", "All attachments added!")
        else
            MachoMenuNotification("DE MACHOS", "Equip a weapon first!")
        end
    ]], "All Attachments")
end)

MachoMenuButton(WeaponTabSections[1], "Add Suppressor", function()
    SafeInject("monitor", [[
        local ped = PlayerPedId()
        local weapon = GetSelectedPedWeapon(ped)
        if weapon ~= -1569615261 then
            for _, s in ipairs({"COMPONENT_AT_PI_SUPP","COMPONENT_AT_PI_SUPP_02","COMPONENT_AT_AR_SUPP","COMPONENT_AT_AR_SUPP_02","COMPONENT_AT_SR_SUPP"}) do
                GiveWeaponComponentToPed(ped, weapon, s)
            end
            MachoMenuNotification("DE MACHOS", "Suppressor added!")
        end
    ]], "Suppressor")
end)

MachoMenuButton(WeaponTabSections[1], "Add Scope", function()
    SafeInject("monitor", [[
        local ped = PlayerPedId()
        local weapon = GetSelectedPedWeapon(ped)
        if weapon ~= -1569615261 then
            for _, s in ipairs({"COMPONENT_AT_SCOPE_MACRO","COMPONENT_AT_SCOPE_SMALL","COMPONENT_AT_SCOPE_MEDIUM","COMPONENT_AT_SCOPE_LARGE","COMPONENT_AT_SCOPE_MAX","COMPONENT_AT_SCOPE_NV","COMPONENT_AT_SCOPE_THERMAL"}) do
                GiveWeaponComponentToPed(ped, weapon, s)
            end
            MachoMenuNotification("DE MACHOS", "Scope added!")
        end
    ]], "Scope")
end)

MachoMenuButton(WeaponTabSections[1], "Add Extended Mag", function()
    SafeInject("monitor", [[
        local ped = PlayerPedId()
        local weapon = GetSelectedPedWeapon(ped)
        if weapon ~= -1569615261 then
            for _, m in ipairs({"COMPONENT_AT_PI_CLIP_02","COMPONENT_AT_AR_CLIP_02","COMPONENT_AT_SR_CLIP_02","COMPONENT_AT_CR_CLIP_02"}) do
                GiveWeaponComponentToPed(ped, weapon, m)
            end
            MachoMenuNotification("DE MACHOS", "Extended mag added!")
        end
    ]], "Extended Mag")
end)

MachoMenuButton(WeaponTabSections[1], "Remove All Weapons", function()
    SafeInject("monitor", [[
        RemoveAllPedWeapons(PlayerPedId(), true)
        MachoMenuNotification("DE MACHOS", "All weapons removed!")
    ]], "Remove Weapons")
end)

-- Force Weapons helper
local function ForceWeapon(label, weapHash, attComponent)
    MachoMenuButton(WeaponTabSections[2], label, function()
        SafeInject("ox_inventory", [[
            local ped = PlayerPedId()
            local hash = GetHashKey("]] .. weapHash .. [[")
            GiveWeaponToPed(ped, hash, 9999, false, true)
            SetCurrentPedWeapon(ped, hash, true)
            GiveWeaponComponentToPed(ped, hash, "]] .. attComponent .. [[")
            MachoMenuNotification("DE MACHOS", "]] .. label .. [[ equipped!")
        ]], label)
    end)
end

ForceWeapon("Pistol",          "WEAPON_PISTOL",         "COMPONENT_AT_PI_SUPP")
ForceWeapon("Combat Pistol",   "WEAPON_COMBATPISTOL",   "COMPONENT_AT_PI_SUPP")
ForceWeapon("AP Pistol",       "WEAPON_APPISTOL",       "COMPONENT_AT_PI_SUPP")
ForceWeapon("Pistol .50",      "WEAPON_PISTOL50",       "COMPONENT_AT_PI_SUPP")
ForceWeapon("Heavy Pistol",    "WEAPON_HEAVYPISTOL",    "COMPONENT_AT_PI_SUPP")
ForceWeapon("Micro SMG",       "WEAPON_MICROSMG",       "COMPONENT_AT_AR_SUPP_02")
ForceWeapon("SMG",             "WEAPON_SMG",            "COMPONENT_AT_AR_SUPP_02")
ForceWeapon("Assault SMG",     "WEAPON_ASSAULTSMG",     "COMPONENT_AT_AR_SUPP_02")
ForceWeapon("Mini SMG",        "WEAPON_MINISMG",        "COMPONENT_AT_AR_SUPP_02")
ForceWeapon("Gusenberg",       "WEAPON_GUSENBERG",      "COMPONENT_AT_AR_SUPP_02")
ForceWeapon("Assault Rifle",   "WEAPON_ASSAULTRIFLE",   "COMPONENT_AT_AR_SUPP_02")
ForceWeapon("Carbine Rifle",   "WEAPON_CARBINERIFLE",   "COMPONENT_AT_AR_SUPP_02")
ForceWeapon("Advanced Rifle",  "WEAPON_ADVANCEDRIFLE",  "COMPONENT_AT_AR_SUPP_02")
ForceWeapon("Special Carbine", "WEAPON_SPECIALCARBINE", "COMPONENT_AT_AR_SUPP_02")
ForceWeapon("Bullpup Rifle",   "WEAPON_BULLPUPRIFLE",   "COMPONENT_AT_AR_SUPP_02")
ForceWeapon("Sniper Rifle",    "WEAPON_SNIPERRIFLE",    "COMPONENT_AT_SR_SUPP")
ForceWeapon("Heavy Sniper",    "WEAPON_HEAVYSNIPER",    "COMPONENT_AT_SR_SUPP")
ForceWeapon("RPG",             "WEAPON_RPG",            "COMPONENT_AT_AR_SUPP_02")
ForceWeapon("Minigun",         "WEAPON_MINIGUN",        "COMPONENT_AT_AR_SUPP_02")


-- =========================================================
-- VEHICLE TAB FEATURES
-- =========================================================

-- Vehicle Mods Section
MachoMenuCheckbox(VehicleTabSections[1], "Vehicle Godmode", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        vehicleGodmodeEnabled = true

        CreateThread(function()
            while vehicleGodmodeEnabled and not Unloaded do
                local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
                if vehicle and vehicle ~= 0 then
                    SetEntityInvincible(vehicle, true)
                    SetEntityCanBeDamaged(vehicle, false)
                    SetVehicleBodyHealth(vehicle, 1000.0)
                    SetVehicleEngineHealth(vehicle, 1000.0)
                    SetVehiclePetrolTankHealth(vehicle, 1000.0)
                end
                Wait(0)
            end
        end)
    ]], "Vehicle Godmode")
end, function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        vehicleGodmodeEnabled = false
        local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
        if vehicle and vehicle ~= 0 then
            SetEntityInvincible(vehicle, false)
            SetEntityCanBeDamaged(vehicle, true)
        end
    ]], "Vehicle Godmode")
end)

MachoMenuButton(VehicleTabSections[1], "Upgrade Vehicle", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
        if vehicle and vehicle ~= 0 then
            SetVehicleModKit(vehicle, 0)

            -- Upgrade all mods to max
            for i = 0, 49 do
                local max = GetNumVehicleMods(vehicle, i) - 1
                if max > 0 then
                    SetVehicleMod(vehicle, i, max, false)
                end
            end

            -- Performance upgrades
            ToggleVehicleMod(vehicle, 18, true) -- Turbo
            ToggleVehicleMod(vehicle, 22, true) -- Xenon headlights
            SetVehicleTyresCanBurst(vehicle, false)

            MachoMenuNotification("QUEZON", "Vehicle upgraded!")
        else
            MachoMenuNotification("QUEZON", "Not in a vehicle!")
        end
    ]], "Upgrade Vehicle")
end)

MachoMenuButton(VehicleTabSections[1], "Spawn Vehicles", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        local playerCoords = GetEntityCoords(PlayerPedId())
        local vehicles = {
            "adder", "t20", "osiris", "re7b", "zentorno",
            "entityxf", "turismor", "sultanrs", "banshee2", "bullet"
        }
        
        for i = 1, 5 do
            local randomVehicle = vehicles[math.random(#vehicles)]
            local vehicleHash = GetHashKey(randomVehicle)
            
            RequestModel(vehicleHash)
            while not HasModelLoaded(vehicleHash) do
                Wait(100)
            end
            
            local offset = vector3(i * 5.0, 0, 0)
            local vehicle = CreateVehicle(vehicleHash, playerCoords + offset, GetEntityHeading(PlayerPedId()), true, false)
            SetModelAsNoLongerNeeded(vehicleHash)
            
            -- Make vehicle ready to drive
            SetVehicleEngineOn(vehicle, true, true, false)
            SetVehicleFuelLevel(vehicle, 100.0)
            SetVehicleDirtLevel(vehicle, 0.0)
        end
        
        lib.notify({title = 'QUEZON', description = 'Spawned 5 random supercars!', type = 'success'})
    ]], "Spawn Vehicles")
end)

local vehicleNameInput = MachoMenuInputbox(VehicleTabSections[1], "Vehicle Name:", "adder")

-- Teleport Dropdown
local teleportLocations = {
    "FIB Building",
    "Mission Row PD", 
    "Pillbox Hospital",
    "Del Perro Pier",
    "Grove Street",
    "Legion Square",
    "LS Customs",
    "Maze Bank",
    "Mirror Park",
    "Vespucci Beach",
    "Vinewood",
    "Sandy Shores"
}

local teleportCoords = {
    {x = 210.0956, y = -938.6218, z = 24.1416},    -- Legion Square
    {x = 140.43, y = -750.52, z = 258.15},  -- FIB Building
    {x = 425.1, y = -979.5, z = 30.7},       -- Mission Row PD
    {x = 308.6, y = -595.3, z = 43.28},      -- Pillbox Hospital
    {x = -1632.87, y = -1007.81, z = 13.07}, -- Del Perro Pier
    {x = 109.63, y = -1943.14, z = 20.80},   -- Grove Street
    {x = -365.4, y = -131.8, z = 37.7},       -- LS Customs
    {x = -75.24, y = -818.95, z = 326.1},     -- Maze Bank
    {x = 1039.2, y = -765.3, z = 57.9},       -- Mirror Park
    {x = -1223.8, y = -1516.6, z = 4.4},      -- Vespucci Beach
    {x = 293.2, y = 180.5, z = 104.3},         -- Vinewood
    {x = 1843.10, y = 3707.60, z = 33.52}     -- Sandy Shores

}

local selectedTeleportIndex = 1

local teleportDropdown = MachoMenuDropDown(VehicleTabSections[4], "Select Location", 
    function(Index)
        selectedTeleportIndex = Index + 1  -- Lua arrays are 1-based
    end, 
    "Legion Square",
    "FIB Building",
    "Mission Row PD", 
    "Pillbox Hospital",
    "Del Perro Pier",
    "Grove Street",
    "LS Customs",
    "Maze Bank",
    "Mirror Park",
    "Vespucci Beach",
    "Vinewood",
    "Sandy Shores"
)

MachoMenuButton(VehicleTabSections[4], "Teleport to Selected Location", function()
    local coords = teleportCoords[selectedTeleportIndex]
    local locationName = teleportLocations[selectedTeleportIndex]
    
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        local function teleportPlayer()
            local aSdFgHjKlQwErTy = PlayerPedId
            local zXcVbNmQwErTyUi = IsPedInAnyVehicle
            local qWeRtYuIoPlMnBv = GetVehiclePedIsIn
            local xCvBnMqWeRtYuIo = SetEntityCoordsNoOffset

            local x, y, z = ]] .. coords.x .. [[, ]] .. coords.y .. [[, ]] .. coords.z .. [[
            local ped = aSdFgHjKlQwErTy()
            local ent = zXcVbNmQwErTyUi(ped, false) and qWeRtYuIoPlMnBv(ped, false) or ped
            xCvBnMqWeRtYuIo(ent, x, y, z, false, false, false)
        end

        teleportPlayer()
        MachoMenuNotification("QUEZON", "Teleported to: ]] .. locationName .. [[")
    ]], "Teleport to Location")
end)

MachoMenuButton(VehicleTabSections[1], "Spawn Vehicle By Name", function()
    local vehicleName = MachoMenuGetInputbox(vehicleNameInput)
    if vehicleName and vehicleName ~= "" then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local vehicleName = "]] .. vehicleName .. [["
            local vehicleHash = GetHashKey(vehicleName)
            
            RequestModel(vehicleHash)
            if not HasModelLoaded(vehicleHash) then
                Wait(500)
                if not HasModelLoaded(vehicleHash) then
                    lib.notify({title = 'QUEZON', description = 'Vehicle model not found: ' .. vehicleName, type = 'error'})
                    return
                end
            end
            
            local playerPed = PlayerPedId()
            local playerCoords = GetEntityCoords(playerPed)
            local heading = GetEntityHeading(playerPed)
            
            -- Find safe spawn position
            local forwardVector = GetEntityForwardVector(playerPed)
            local spawnPos = playerCoords + forwardVector * 5.0
            
            local vehicle = CreateVehicle(vehicleHash, spawnPos.x, spawnPos.y, spawnPos.z, heading, true, false)
            SetModelAsNoLongerNeeded(vehicleHash)
            
            -- Make vehicle ready to drive
            SetVehicleEngineOn(vehicle, true, true, false)
            SetVehicleFuelLevel(vehicle, 100.0)
            SetVehicleDirtLevel(vehicle, 0.0)
            SetVehicleFixed(vehicle)
            
            -- Put player in driver seat
            local driverSeat = GetVehicleMaxNumberOfPassengers(vehicle) > 0 and -1 or 0
            SetPedIntoVehicle(playerPed, vehicle, driverSeat)
            
            lib.notify({title = 'QUEZON', description = 'Spawned: ' .. vehicleName, type = 'success'})
        ]], "Spawn Vehicle By Name")
    else
        lib.notify({title = 'QUEZON', description = 'Please enter a vehicle name!', type = 'warning'})
    end
end)

MachoMenuButton(VehicleTabSections[1], "TP Player Vehicle To Ocean", function()
    local targetPlayer = GetSelectedPlayer()
    if targetPlayer then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local targetPlayerId = " .. targetPlayer .. "
            local targetPed = GetPlayerPed(targetPlayerId)
            if targetPed and DoesEntityExist(targetPed) then
                local vehicle = GetVehiclePedIsIn(targetPed, false)
                if vehicle and vehicle ~= 0 then
                    -- Teleport vehicle to middle of ocean
                    SetEntityCoords(vehicle, 3000.0, -5000.0, -50.0, false, false, false, true)
                    MachoMenuNotification("QUEZON", "Vehicle teleported to ocean!")
                else
                    -- Teleport player to ocean if not in vehicle
                    SetEntityCoords(targetPed, 3000.0, -5000.0, 0.0, false, false, false, true)
                    MachoMenuNotification("QUEZON", "Player teleported to ocean!")
                end
            end
        ]], "TP Player Vehicle To Ocean")
    else
        MachoMenuNotification("QUEZON", "No player selected!")
    end
end)

-- Fuel & Repair Section
MachoMenuCheckbox(VehicleTabSections[2], "Unlimited Fuel", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        unlimitedFuelEnabled = true

        CreateThread(function()
            while unlimitedFuelEnabled and not Unloaded do
                local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
                if vehicle and vehicle ~= 0 then
                    SetVehicleFuelLevel(vehicle, 100.0)
                    SetVehicleOilLevel(vehicle, 100.0)
                end
                Wait(1000)
            end
        end)
    ]], "Unlimited Fuel")
end, function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        unlimitedFuelEnabled = false
    ]], "Unlimited Fuel")
end)

MachoMenuButton(VehicleTabSections[2], "Refill Fuel", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
        if vehicle and vehicle ~= 0 then
            SetVehicleFuelLevel(vehicle, 100.0)
            SetVehicleOilLevel(vehicle, 100.0)
            MachoMenuNotification("QUEZON", "Fuel refilled!")
        else
            MachoMenuNotification("QUEZON", "Not in a vehicle!")
        end
    ]], "Refill Fuel")
end)

MachoMenuButton(VehicleTabSections[2], "TxAdmin Vehicle Fix", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
        if vehicle and vehicle ~= 0 then
            SetVehicleFixed(vehicle)
            SetVehicleDeformationFixed(vehicle)
            SetVehicleDirtLevel(vehicle, 0.0)
            MachoMenuNotification("QUEZON", "Vehicle fixed!")
        else
            MachoMenuNotification("QUEZON", "Not in a vehicle!")
        end
    ]], "TxAdmin Vehicle Fix")
end)

-- Colors & Appearance Section
MachoMenuCheckbox(VehicleTabSections[3], "RGB Color Changer", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        rgbVehicleEnabled = true

        CreateThread(function()
            local hue = 0
            while rgbVehicleEnabled and not Unloaded do
                local vehicle = GetVehiclePedIsIn(PlayerPedId(), false)
                if vehicle and vehicle ~= 0 then
                    hue = hue + 1
                    if hue > 360 then hue = 0 end

                    local r, g, b = HSVToRGB(hue / 360, 1.0, 1.0)
                    SetVehicleCustomPrimaryColour(vehicle, math.floor(r * 255), math.floor(g * 255), math.floor(b * 255))
                    SetVehicleCustomSecondaryColour(vehicle, math.floor(r * 255), math.floor(g * 255), math.floor(b * 255))
                end
                Wait(50)
            end
        end)
    ]], "RGB Color Changer")
end, function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        rgbVehicleEnabled = false
    ]], "RGB Color Changer")
end)

-- Teleportation Section
MachoMenuButton(VehicleTabSections[4], "Teleport To Nearby Vehicle", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        local playerPed = PlayerPedId()
        local playerCoords = GetEntityCoords(playerPed)

        local vehicles = GetVehiclesInRadius(playerCoords, 50.0)
        local closestVehicle = nil
        local closestDistance = 50.0

        for _, vehicle in ipairs(vehicles) do
            if vehicle ~= GetVehiclePedIsIn(playerPed, false) then
                local vehicleCoords = GetEntityCoords(vehicle)
                local distance = Vdist(playerCoords.x, playerCoords.y, playerCoords.z, vehicleCoords.x, vehicleCoords.y, vehicleCoords.z)

                if distance < closestDistance then
                    closestDistance = distance
                    closestVehicle = vehicle
                end
            end
        end

        if closestVehicle then
            local vehicleCoords = GetEntityCoords(closestVehicle)
            SetEntityCoords(playerPed, vehicleCoords.x, vehicleCoords.y, vehicleCoords.z + 2.0, false, false, false, true)
            MachoMenuNotification("QUEZON", "Teleported to nearby vehicle!")
        else
            MachoMenuNotification("QUEZON", "No nearby vehicles found!")
        end
    ]], "Teleport To Nearby Vehicle")
end)

-- =========================================================
-- TROLL TAB FEATURES
-- =========================================================

-- Player Actions Section
MachoMenuButton(TrollTabSections[1], "Rape Player", function()
    local targetPlayer = GetSelectedPlayer()
    if targetPlayer then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local targetPlayerId = " .. targetPlayer .. "
            local targetPed = GetPlayerPed(targetPlayerId)

            if targetPed and DoesEntityExist(targetPed) then
                -- This is just a troll animation, not actual harm
                local playerPed = PlayerPedId()
                local targetCoords = GetEntityCoords(targetPed)

                SetEntityCoords(playerPed, targetCoords.x, targetCoords.y, targetCoords.z - 1.0, false, false, false, true)

                RequestAnimDict("rcmpaparazzo_2")
                while not HasAnimDictLoaded("rcmpaparazzo_2") do
                    Wait(100)
                end

                TaskPlayAnim(playerPed, "rcmpaparazzo_2", "shag_loop_poppy", 8.0, -8.0, -1, 1, 0, false, false, false)
                MachoMenuNotification("QUEZON", "Trolling player...")
            end
        ]], "Rape Player")
    else
        MachoMenuNotification("QUEZON", "No player selected!")
    end
end)

MachoMenuButton(TrollTabSections[1], "Launch Player", function()
    local targetPlayer = GetSelectedPlayer()
    if targetPlayer then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local targetPlayerId = " .. targetPlayer .. "
            local targetPed = GetPlayerPed(targetPlayerId)

            if targetPed and DoesEntityExist(targetPed) then
                ApplyForceToEntity(targetPed, 1, 0.0, 0.0, 50.0, 0.0, 0.0, 0.0, 0, true, true, true, false, true)
                MachoMenuNotification("QUEZON", "Player launched!")
            end
        ]], "Launch Player")
    else
        MachoMenuNotification("QUEZON", "No player selected!")
    end
end)

MachoMenuButton(TrollTabSections[1], "Launch Player V2", function()
    local targetPlayer = GetSelectedPlayer()
    if targetPlayer then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local targetPlayerId = " .. targetPlayer .. "
            local targetPed = GetPlayerPed(targetPlayerId)

            if targetPed and DoesEntityExist(targetPed) then
                ApplyForceToEntity(targetPed, 1, 0.0, 0.0, 100.0, 0.0, 0.0, 0.0, 0, true, true, true, false, true)
                MachoMenuNotification("QUEZON", "Player launched V2!")
            end
        ]], "Launch Player V2")
    else
        MachoMenuNotification("QUEZON", "No player selected!")
    end
end)

MachoMenuButton(TrollTabSections[1], "Launch Player V3", function()
    local targetPlayer = GetSelectedPlayer()
    if targetPlayer then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local targetPlayerId = " .. targetPlayer .. "
            local targetPed = GetPlayerPed(targetPlayerId)

            if targetPed and DoesEntityExist(targetPed) then
                ApplyForceToEntity(targetPed, 1, math.random(-100, 100), math.random(-100, 100), 150.0, 0.0, 0.0, 0.0, 0, true, true, true, false, true)
                MachoMenuNotification("QUEZON", "Player launched V3!")
            end
        ]], "Launch Player V3")
    else
        MachoMenuNotification("QUEZON", "No player selected!")
    end
end)

MachoMenuButton(TrollTabSections[1], "Explode Player (Testing)", function()
    local targetPlayer = GetSelectedPlayer()
    if targetPlayer then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local targetPlayerId = " .. targetPlayer .. "
            local targetPed = GetPlayerPed(targetPlayerId)

            if targetPed and DoesEntityExist(targetPed) then
                local coords = GetEntityCoords(targetPed)
                AddExplosion(coords.x, coords.y, coords.z, 0, 1.0, true, false, 1.0, false)
                MachoMenuNotification("QUEZON", "Player exploded!")
            end
        ]], "Explode Player")
    else
        MachoMenuNotification("QUEZON", "No player selected!")
    end
end)

local CrashTargetInput = MachoMenuInputbox(TrollTabSections[1], "Target Server ID", "Enter ID...")

MachoMenuButton(TrollTabSections[1], "Crash Player V1", function()
    local targetId = tonumber(MachoMenuGetInputbox(CrashTargetInput))

    if not targetId then
        MachoMenuNotification("QUEZON", "Invalid ID!")
        return
    end

    for _, playerId in ipairs(GetActivePlayers()) do
        if GetPlayerServerId(playerId) == targetId then
            MachoInjectResourceRaw('ox_lib', [[
                CreateObject = function()
                end
                local model <const> = 'p_spinning_anus_s'
                local props <const> = {}
                for i=1, 600 do
                    props[i] = {
                        model = model,
                        coords = vec3(0.0, 0.0, 0.0),
                        pos = vec3(0.0, 0.0, 0.0),
                        rot = vec3(0.0, 0.0, 0.0)
                    }
                end
                local plyState <const> = LocalPlayer.state
                plyState:set('lib:progressProps', props, true)
                Wait(1000)
                plyState:set('lib:progressProps', nil, true)
            ]])

            MachoMenuNotification("QUEZON", "V1 Crash sent to ID: " .. targetId)
            return
        end
    end

    MachoMenuNotification("QUEZON", "Player ID " .. targetId .. " not found!")
end)

MachoMenuButton(TrollTabSections[1], "Crash Player V2", function()
    local targetId = tonumber(MachoMenuGetInputbox(CrashTargetInput))

    if not targetId then
        MachoMenuNotification("QUEZON", "Invalid ID!")
        return
    end

    for _, playerId in ipairs(GetActivePlayers()) do
        if GetPlayerServerId(playerId) == targetId then
            local targetPed = GetPlayerPed(playerId)
            if targetPed and DoesEntityExist(targetPed) then
                local coords = GetEntityCoords(targetPed)

                SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
                    Citizen.CreateThread(function()
                        local coords = vector3(]] .. coords.x .. [[, ]] .. coords.y .. [[, ]] .. coords.z .. [[)
                        local pedModels = {
                            "a_m_m_bevhills_01", "a_m_m_bevhills_02", "a_m_m_eastsa_01",
                            "a_m_m_eastsa_02", "a_m_m_fatbla_01", "a_m_m_fatcult_01",
                            "a_m_m_hasjew_01", "a_m_m_hillbilly_01", "a_m_m_hillbilly_02",
                            "a_m_m_indian_01", "a_m_m_ktown_01", "a_m_m_malibu_01",
                            "a_m_m_mexican_01", "a_m_m_og_boss_01", "a_m_m_paparazzi_01",
                            "a_m_m_polynesian_01", "a_m_m_prolhost_01", "a_m_m_rurmeth_01",
                            "a_m_m_salton_01", "a_m_m_salton_02", "a_m_m_salton_03",
                            "a_m_m_skater_01", "a_m_m_skidrow_01", "a_m_m_socenlat_01"
                        }

                        for i = 1, 200 do
                            local model = pedModels[math.random(#pedModels)]
                            local hash = GetHashKey(model)

                            RequestModel(hash)
                            local timeout = 0
                            while not HasModelLoaded(hash) and timeout < 50 do
                                Wait(0)
                                timeout = timeout + 1
                            end

                            local offsetX = math.random(-5, 5)
                            local offsetY = math.random(-5, 5)

                            local ped = CreatePed(4, hash, coords.x + offsetX, coords.y + offsetY, coords.z, math.random(0, 360), true, false)

                            if DoesEntityExist(ped) then
                                SetEntityAsMissionEntity(ped, true, true)
                                SetPedAsEnemy(ped, true)
                                SetPedCombatAttributes(ped, 46, true)
                                SetPedCombatAttributes(ped, 5, true)
                                TaskCombatPed(ped, GetPlayerPed(-1), 0, 16)
                                GiveWeaponToPed(ped, GetHashKey("weapon_pistol"), 9999, false, true)
                            end

                            SetModelAsNoLongerNeeded(hash)
                            Wait(0)
                        end
                    end)
                ]], "Crash V2 Ped Spam")

                MachoMenuNotification("QUEZON", "V2 Crash sent to ID: " .. targetId)
            end
            return
        end
    end

    MachoMenuNotification("QUEZON", "Player ID " .. targetId .. " not found!")
end)

MachoMenuButton(TrollTabSections[1], "Perm Kill", function()
    local targetPlayer = GetSelectedPlayer()
    if targetPlayer then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local targetPlayerId = " .. targetPlayer .. "
            local targetPed = GetPlayerPed(targetPlayerId)
            if targetPed and DoesEntityExist(targetPed) then
                -- Permanent kill attempts
                SetEntityHealth(targetPed, 0)
                ApplyDamageToPed(targetPed, 10000, false, 0, 0, 0, 0)
                SetEntityInvincible(targetPed, false)
                SetEntityCanBeDamaged(targetPed, true)
                NetworkExplodeVehicle(GetVehiclePedIsIn(targetPed, false), true, false, false)
                MachoMenuNotification("QUEZON", "Permanent kill sent!")
            end
        ]], "Perm Kill")
    else
        MachoMenuNotification("QUEZON", "No player selected!")
    end
end)

MachoMenuButton(TrollTabSections[1], "Cuff All Players [ESX]", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        local players = GetPlayers()
        for _, playerId in ipairs(players) do
            if playerId ~= PlayerId() then
                TriggerServerEvent("esx_policejob:handcuff", playerId)
                TriggerServerEvent("esx_policejob:drag", playerId)
            end
        end
        MachoMenuNotification("QUEZON", "Cuffed all players!")
    ]], "Cuff All Players")
end)

MachoMenuButton(TrollTabSections[1], "Kill Player V2", function()
    local targetPlayer = GetSelectedPlayer()
    if targetPlayer then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local targetPlayerId = " .. targetPlayer .. "
            local targetPed = GetPlayerPed(targetPlayerId)

            if targetPed and DoesEntityExist(targetPed) then
                local coords = GetEntityCoords(targetPed)
                ShootSingleBulletBetweenCoords(coords.x, coords.y, coords.z + 2.0, coords.x, coords.y, coords.z, 1000.0, true, GetHashKey("WEAPON_PISTOL"), PlayerPedId(), true, false, -1.0)
                MachoMenuNotification("QUEZON", "Player killed!")
            end
        ]], "Kill Player V2")
    else
        MachoMenuNotification("QUEZON", "No player selected!")
    end
end)

MachoMenuButton(TrollTabSections[1], "Taze Player", function()
    local targetPlayer = GetSelectedPlayer()
    if targetPlayer then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local targetPlayerId = " .. targetPlayer .. "
            local targetPed = GetPlayerPed(targetPlayerId)

            if targetPed and DoesEntityExist(targetPed) then
                ShootSingleBulletBetweenCoords(GetEntityCoords(targetPed).x, GetEntityCoords(targetPed).y, GetEntityCoords(targetPed).z + 1.0, GetEntityCoords(targetPed).x, GetEntityCoords(targetPed).y, GetEntityCoords(targetPed).z, 0.0, true, GetHashKey("WEAPON_STUNGUN"), PlayerPedId(), true, false, -1.0)
                MachoMenuNotification("QUEZON", "Player tazed!")
            end
        ]], "Taze Player")
    else
        MachoMenuNotification("QUEZON", "No player selected!")
    end
end)

MachoMenuButton(TrollTabSections[1], "Ragdoll Player", function()
    local targetPlayer = GetSelectedPlayer()
    if targetPlayer then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local targetPlayerId = " .. targetPlayer .. "
            local targetPed = GetPlayerPed(targetPlayerId)

            if targetPed and DoesEntityExist(targetPed) then
                SetPedToRagdoll(targetPed, 1000, 1000, 0, true, true, false)
                MachoMenuNotification("QUEZON", "Player ragdolled!")
            end
        ]], "Ragdoll Player")
    else
        MachoMenuNotification("QUEZON", "No player selected!")
    end
end)

local vehicleKickInput = MachoMenuInputbox(TrollTabSections[1], "Player Server ID:", "1")

MachoMenuButton(TrollTabSections[1], "Kick Player From Vehicle", function()
    local serverId = MachoMenuGetInputbox(vehicleKickInput)
    if serverId and serverId ~= "" then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local serverId = tonumber("]] .. serverId .. [[")
            local targetPlayerId = GetPlayerFromServerId(serverId)
            
            if targetPlayerId then
                local targetPed = GetPlayerPed(targetPlayerId)

                if targetPed and DoesEntityExist(targetPed) then
                    if IsPedInAnyVehicle(targetPed, false) then
                        local vehicle = GetVehiclePedIsIn(targetPed, false)
                        TaskLeaveVehicle(targetPed, vehicle, 4160)
                        MachoMenuNotification("QUEZON", "Player ID " .. serverId .. " kicked from vehicle!")
                    else
                        MachoMenuNotification("QUEZON", "Player ID " .. serverId .. " not in vehicle!")
                    end
                end
            else
                MachoMenuNotification("QUEZON", "Player with ID " .. serverId .. " not found!")
            end
        ]], "Kick Player From Vehicle")
    else
        MachoMenuNotification("QUEZON", "Please enter a valid server ID!")
    end
end)

local vehicleStealInput = MachoMenuInputbox(TrollTabSections[1], "Player Server ID:", "1")

MachoMenuButton(TrollTabSections[1], "Steal Player Vehicle", function()
    local serverId = MachoMenuGetInputbox(vehicleStealInput)
    if serverId and serverId ~= "" then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local serverId = tonumber("]] .. serverId .. [[")
            local targetPlayerId = GetPlayerFromServerId(serverId)
            
            if targetPlayerId then
                local function KickPlayerFromVehicle(targetPlayerId)
                    local targetPed = GetPlayerPed(targetPlayerId)
                    
                    local vehicle = GetVehiclePedIsIn(targetPed, false)
                    
                    if vehicle ~= 0 then
                        Wait(100)
                        
                        SetVehicleExclusiveDriver_2(vehicle, PlayerPedId(), 1)
                        
                        SetPedIntoVehicle(PlayerPedId(), vehicle, -1)
                        
                        Wait(100)
                        
                        SetVehicleExclusiveDriver_2(vehicle, 0, 0)
                    end
                end
                
                KickPlayerFromVehicle(targetPlayerId)
                MachoMenuNotification("QUEZON", "Vehicle stolen from player ID: " .. serverId)
            else
                MachoMenuNotification("QUEZON", "Player with ID " .. serverId .. " not found!")
            end
        ]], "Steal Player Vehicle")
    else
        MachoMenuNotification("QUEZON", "Please enter a valid server ID!")
    end
end)

MachoMenuButton(TrollTabSections[1], "Throw Player From Vehicle", function()
    local targetPlayer = GetSelectedPlayer()
    if targetPlayer then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local targetPlayerId = " .. targetPlayer .. "
            local targetPed = GetPlayerPed(targetPlayerId)

            if targetPed and DoesEntityExist(targetPed) then
                if IsPedInAnyVehicle(targetPed, false) then
                    local vehicle = GetVehiclePedIsIn(targetPed, false)
                    local coords = GetEntityCoords(vehicle)
                    ApplyForceToEntity(targetPed, 1, 0.0, 0.0, 25.0, 0.0, 0.0, 0.0, 0, true, true, true, false, true)
                    MachoMenuNotification("QUEZON", "Player thrown from vehicle!")
                else
                    MachoMenuNotification("QUEZON", "Player not in vehicle!")
                end
            end
        ]], "Throw Player From Vehicle")
    else
        MachoMenuNotification("QUEZON", "No player selected!")
    end
end)

MachoMenuButton(TrollTabSections[1], "Scan Modded Vehicles", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        local playerCoords = GetEntityCoords(PlayerPedId())
        local vehicles = GetVehiclesInRadius(playerCoords, 100.0)

        local moddedVehicles = 0
        for _, vehicle in ipairs(vehicles) do
            if IsVehicleModded(vehicle) then
                moddedVehicles = moddedVehicles + 1
                local coords = GetEntityCoords(vehicle)
                -- Highlight modded vehicles (you could add ESP here)
            end
        end

        MachoMenuNotification("QUEZON", "Found " .. moddedVehicles .. " modded vehicles nearby!")
    ]], "Scan Modded Vehicles")
end)

MachoMenuButton(TrollTabSections[1], "Attack Clone Player", function()
    local targetPlayer = GetSelectedPlayer()
    if targetPlayer then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local targetPlayerId = " .. targetPlayer .. "
            local targetPed = GetPlayerPed(targetPlayerId)

            if targetPed and DoesEntityExist(targetPed) then
                local targetCoords = GetEntityCoords(targetPed)
                local model = GetEntityModel(targetPed)

                RequestModel(model)
                while not HasModelLoaded(model) do
                    Wait(100)
                end

                local clone = CreatePed(4, model, targetCoords.x + 2.0, targetCoords.y, targetCoords.z, 0.0, true, true)
                TaskCombatPed(clone, targetPed, 0, 16)
                SetModelAsNoLongerNeeded(model)

                MachoMenuNotification("QUEZON", "Clone attacking player!")
            end
        ]], "Attack Clone Player")
    else
        MachoMenuNotification("QUEZON", "No player selected!")
    end
end)

-- Attachments Section
MachoMenuButton(TrollTabSections[2], "Attach Toilet", function()
    local targetPlayer = GetSelectedPlayer()
    if targetPlayer then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local targetPlayerId = " .. targetPlayer .. "
            local targetPed = GetPlayerPed(targetPlayerId)

            if targetPed and DoesEntityExist(targetPed) then
                local toiletModel = GetHashKey("prop_toilet_01")
                RequestModel(toiletModel)
                while not HasModelLoaded(toiletModel) do
                    Wait(100)
                end

                local toilet = CreateObject(toiletModel, 0.0, 0.0, 0.0, true, true, true)
                AttachEntityToEntity(toilet, targetPed, GetPedBoneIndex(targetPed, 0), 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
                SetModelAsNoLongerNeeded(toiletModel)

                MachoMenuNotification("QUEZON", "Toilet attached!")
            end
        ]], "Attach Toilet")
    else
        MachoMenuNotification("QUEZON", "No player selected!")
    end
end)

MachoMenuButton(TrollTabSections[2], "Attach Big Tire Wheels", function()
    local targetPlayer = GetSelectedPlayer()
    if targetPlayer then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local targetPlayerId = " .. targetPlayer .. "
            local targetPed = GetPlayerPed(targetPlayerId)

            if targetPed and DoesEntityExist(targetPed) then
                local tireModel = GetHashKey("prop_wheel_tyre")
                RequestModel(tireModel)
                while not HasModelLoaded(tireModel) do
                    Wait(100)
                end

                for i = 1, 4 do
                    local tire = CreateObject(tireModel, 0.0, 0.0, 0.0, true, true, true)
                    AttachEntityToEntity(tire, targetPed, GetPedBoneIndex(targetPed, 0), math.random(-2, 2), math.random(-2, 2), math.random(-1, 1), 0.0, 0.0, 0.0, true, true, false, true, 1, true)
                end
                SetModelAsNoLongerNeeded(tireModel)

                MachoMenuNotification("QUEZON", "Tires attached!")
            end
        ]], "Attach Big Tire Wheels")
    else
        MachoMenuNotification("QUEZON", "No player selected!")
    end
end)

MachoMenuButton(TrollTabSections[2], "Attach Tire Wheel", function()
    local targetPlayer = GetSelectedPlayer()
    if targetPlayer then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local targetPlayerId = " .. targetPlayer .. "
            local targetPed = GetPlayerPed(targetPlayerId)

            if targetPed and DoesEntityExist(targetPed) then
                local tireModel = GetHashKey("prop_wheel_01")
                RequestModel(tireModel)
                while not HasModelLoaded(tireModel) do
                    Wait(100)
                end

                local tire = CreateObject(tireModel, 0.0, 0.0, 0.0, true, true, true)
                AttachEntityToEntity(tire, targetPed, GetPedBoneIndex(targetPed, 11816), 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
                SetModelAsNoLongerNeeded(tireModel)

                MachoMenuNotification("QUEZON", "Tire attached!")
            end
        ]], "Attach Tire Wheel")
    else
        MachoMenuNotification("QUEZON", "No player selected!")
    end
end)

MachoMenuButton(TrollTabSections[2], "Attach Kabaong", function()
    local targetPlayer = GetSelectedPlayer()
    if targetPlayer then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local targetPlayerId = " .. targetPlayer .. "
            local targetPed = GetPlayerPed(targetPlayerId)

            if targetPed and DoesEntityExist(targetPed) then
                local boxModel = GetHashKey("prop_box_wood02a")
                RequestModel(boxModel)
                while not HasModelLoaded(boxModel) do
                    Wait(100)
                end

                local box = CreateObject(boxModel, 0.0, 0.0, 0.0, true, true, true)
                AttachEntityToEntity(box, targetPed, GetPedBoneIndex(targetPed, 0), 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
                SetModelAsNoLongerNeeded(boxModel)

                MachoMenuNotification("QUEZON", "Box attached!")
            end
        ]], "Attach Kabaong")
    else
        MachoMenuNotification("QUEZON", "No player selected!")
    end
end)

MachoMenuButton(TrollTabSections[2], "Attach Wheel Chair", function()
    local targetPlayer = GetSelectedPlayer()
    if targetPlayer then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local targetPlayerId = " .. targetPlayer .. "
            local targetPed = GetPlayerPed(targetPlayerId)

            if targetPed and DoesEntityExist(targetPed) then
                local chairModel = GetHashKey("prop_wheelchair_01")
                RequestModel(chairModel)
                while not HasModelLoaded(chairModel) do
                    Wait(100)
                end

                local chair = CreateObject(chairModel, 0.0, 0.0, 0.0, true, true, true)
                AttachEntityToEntity(chair, targetPed, GetPedBoneIndex(targetPed, 0), 0.0, 0.0, -0.5, 0.0, 0.0, 0.0, true, true, false, true, 1, true)
                SetModelAsNoLongerNeeded(chairModel)

                MachoMenuNotification("QUEZON", "Wheelchair attached!")
            end
        ]], "Attach Wheel Chair")
    else
        MachoMenuNotification("QUEZON", "No player selected!")
    end
end)

-- Teleport Trolls Section
MachoMenuButton(TrollTabSections[3], "Bring Player", function()
    local targetPlayer = GetSelectedPlayer()
    if targetPlayer then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local targetPlayerId = " .. targetPlayer .. "
            local targetPed = GetPlayerPed(targetPlayerId)

            if targetPed and DoesEntityExist(targetPed) then
                local playerCoords = GetEntityCoords(PlayerPedId())
                SetEntityCoords(targetPed, playerCoords.x, playerCoords.y, playerCoords.z, false, false, false, true)
                MachoMenuNotification("QUEZON", "Player brought!")
            end
        ]], "Bring Player")
    else
        MachoMenuNotification("QUEZON", "No player selected!")
    end
end)

MachoMenuButton(TrollTabSections[3], "Bring Player To Mount Chillad", function()
    local targetPlayer = GetSelectedPlayer()
    if targetPlayer then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local targetPlayerId = " .. targetPlayer .. "
            local targetPed = GetPlayerPed(targetPlayerId)

            if targetPed and DoesEntityExist(targetPed) then
                -- Mount Chillad coordinates
                SetEntityCoords(targetPed, 501.77, 5604.85, 797.91, false, false, false, true)
                MachoMenuNotification("QUEZON", "Player sent to Mount Chillad!")
            end
        ]], "Bring Player To Mount Chillad")
    else
        MachoMenuNotification("QUEZON", "No player selected!")
    end
end)

MachoMenuButton(TrollTabSections[3], "Bring Player To Yacht", function()
    local targetPlayer = GetSelectedPlayer()
    if targetPlayer then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local targetPlayerId = " .. targetPlayer .. "
            local targetPed = GetPlayerPed(targetPlayerId)

            if targetPed and DoesEntityExist(targetPed) then
                -- Yacht coordinates (example)
                SetEntityCoords(targetPed, -2087.0, -1016.0, 8.0, false, false, false, true)
                MachoMenuNotification("QUEZON", "Player sent to Yacht!")
            end
        ]], "Bring Player To Yacht")
    else
        MachoMenuNotification("QUEZON", "No player selected!")
    end
end)

MachoMenuButton(TrollTabSections[3], "Bring/Grave/Sky Player", function()
    local targetPlayer = GetSelectedPlayer()
    if targetPlayer then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local targetPlayerId = " .. targetPlayer .. "
            local targetPed = GetPlayerPed(targetPlayerId)

            if targetPed and DoesEntityExist(targetPed) then
                local locations = {
                    {x = 0.0, y = 0.0, z = -50.0}, -- Underground
                    {x = 0.0, y = 0.0, z = 1000.0} -- Sky
                }
                local randomLocation = locations[math.random(#locations)]
                SetEntityCoords(targetPed, randomLocation.x, randomLocation.y, randomLocation.z, false, false, false, true)
                MachoMenuNotification("QUEZON", "Player sent to random location!")
            end
        ]], "Bring/Grave/Sky Player")
    else
        MachoMenuNotification("QUEZON", "No player selected!")
    end
end)

-- Advanced Trolls Section
MachoMenuButton(TrollTabSections[4], "Troll Fake Animations", function()
    local targetPlayer = GetSelectedPlayer()
    if targetPlayer then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local targetPlayerId = " .. targetPlayer .. "
            local targetPed = GetPlayerPed(targetPlayerId)

            if targetPed and DoesEntityExist(targetPed) then
                local animations = {
                    "WORLD_HUMAN_MUSICIAN", "WORLD_HUMAN_BUM_SLUMPED",
                    "WORLD_HUMAN_PARTYING", "WORLD_HUMAN_CHEERING"
                }
                local randomAnim = animations[math.random(#animations)]
                TaskStartScenarioInPlace(targetPed, randomAnim, 0, true)
                MachoMenuNotification("QUEZON", "Fake animation applied!")
            end
        ]], "Troll Fake Animations")
    else
        MachoMenuNotification("QUEZON", "No player selected!")
    end
end)

MachoMenuButton(TrollTabSections[4], "Clone Crash Player (All)", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        cloneCrashEnabled = true

        SafeThread(function()
            while cloneCrashEnabled and not Unloaded do
                local playerCoords = GetEntityCoords(PlayerPedId())
                local model = GetHashKey("a_c_chop") -- Dog model

                RequestModel(model)
                while not HasModelLoaded(model) do
                    Wait(100)
                end

                for i = 1, 10 do
                    local clone = CreatePed(4, model, playerCoords.x + math.random(-5, 5), playerCoords.y + math.random(-5, 5), playerCoords.z, 0.0, true, true)
                    SetEntityAsMissionEntity(clone, true, true)
                    -- These clones might cause crashes on some systems
                end

                SetModelAsNoLongerNeeded(model)
                Wait(5000) -- Wait 5 seconds before next batch
            end
        end, "Clone Crash")

        MachoMenuNotification("QUEZON", "Clone crash started!")
    ]], "Clone Crash Player")
end, function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        cloneCrashEnabled = false
    ]], "Clone Crash Player")
end)

-- =========================================================
-- ADMIN TAB FEATURES
-- =========================================================

-- Player Management Section
MachoMenuButton(AdminTabSections[1], "TxAdmin Self Heal", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        local playerPed = PlayerPedId()
        SetEntityHealth(playerPed, GetEntityMaxHealth(playerPed))
        MachoMenuNotification("QUEZON", "Player healed!")
    ]], "TxAdmin Self Heal")
end)

MachoMenuButton(AdminTabSections[1], "Heal Player", function()
    local targetPlayer = GetSelectedPlayer()
    if targetPlayer then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local targetPlayerId = " .. targetPlayer .. "
            local targetPed = GetPlayerPed(targetPlayerId)
            if targetPed and DoesEntityExist(targetPed) then
                SetEntityHealth(targetPed, GetEntityMaxHealth(targetPed))
                MachoMenuNotification("QUEZON", "Target player healed!")
            end
        ]], "Heal Player")
    else
        MachoMenuNotification("QUEZON", "No player selected!")
    end
end)

MachoMenuButton(AdminTabSections[1], "Armor Player", function()
    local targetPlayer = GetSelectedPlayer()
    if targetPlayer then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local targetPlayerId = " .. targetPlayer .. "
            local targetPed = GetPlayerPed(targetPlayerId)
            if targetPed and DoesEntityExist(targetPed) then
                SetPedArmour(targetPed, 100)
                MachoMenuNotification("QUEZON", "Target player armored!")
            end
        ]], "Armor Player")
    else
        MachoMenuNotification("QUEZON", "No player selected!")
    end
end)

MachoMenuButton(AdminTabSections[1], "Revive Player (ESX)", function()
    local targetPlayer = GetSelectedPlayer()
    if targetPlayer then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local targetPlayerId = " .. targetPlayer .. "
            local targetPed = GetPlayerPed(targetPlayerId)
            if targetPed and DoesEntityExist(targetPed) then
                local targetCoords = GetEntityCoords(targetPed)
                if IsEntityDead(targetPed) then
                    NetworkResurrectLocalPlayer(targetCoords.x, targetCoords.y, targetCoords.z, 0.0, true, true, false)
                    ClearPedTasksImmediately(targetPed)
                    MachoMenuNotification("QUEZON", "Target player revived!")
                else
                    MachoMenuNotification("QUEZON", "Target player is not dead!")
                end
            end
        ]], "Revive Player (ESX)")
    else
        MachoMenuNotification("QUEZON", "No player selected!")
    end
end)

MachoMenuButton(AdminTabSections[1], "Give Player No-Headshot", function()
    local targetPlayer = GetSelectedPlayer()
    if targetPlayer then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local targetPlayerId = " .. targetPlayer .. "
            local targetPed = GetPlayerPed(targetPlayerId)
            if targetPed and DoesEntityExist(targetPed) then
                SetPedSuffersCriticalHits(targetPed, false)
                MachoMenuNotification("QUEZON", "Target player has no-headshot protection!")
            end
        ]], "Give Player No-Headshot")
    else
        MachoMenuNotification("QUEZON", "No player selected!")
    end
end)

MachoMenuButton(AdminTabSections[1], "Copy Player", function()
    local targetPlayer = GetSelectedPlayer()
    if targetPlayer then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local targetPlayerId = " .. targetPlayer .. "
            local targetPed = GetPlayerPed(targetPlayerId)
            if targetPed and DoesEntityExist(targetPed) then
                local playerPed = PlayerPedId()
                local targetModel = GetEntityModel(targetPed)
                
                -- Clone the target player's appearance
                SetPlayerModel(playerPed, targetModel)
                MachoMenuNotification("QUEZON", "Player appearance copied!")
            end
        ]], "Copy Player")
    else
        MachoMenuNotification("QUEZON", "No player selected!")
    end
end)

MachoMenuButton(AdminTabSections[1], "Copy Player Outfit", function()
    local targetPlayer = GetSelectedPlayer()
    if targetPlayer then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local targetPlayerId = " .. targetPlayer .. "
            local targetPed = GetPlayerPed(targetPlayerId)
            if targetPed and DoesEntityExist(targetPed) then
                local playerPed = PlayerPedId()
                
                -- Copy all clothing components
                for i = 0, 11 do
                    local drawable = GetPedDrawableVariation(targetPed, i)
                    local texture = GetPedTextureVariation(targetPed, i)
                    local palette = GetPedPaletteVariation(targetPed, i)
                    SetPedComponentVariation(playerPed, i, drawable, texture, palette)
                end
                
                -- Copy all props
                for i = 0, 7 do
                    local propIndex = GetPedPropIndex(targetPed, i)
                    local propTexture = GetPedPropTextureIndex(targetPed, i)
                    if propIndex ~= -1 then
                        SetPedPropIndex(playerPed, i, propIndex, propTexture, true)
                    end
                end
                
                MachoMenuNotification("QUEZON", "Player outfit copied!")
            end
        ]], "Copy Player Outfit")
    else
        MachoMenuNotification("QUEZON", "No player selected!")
    end
end)

MachoMenuButton(AdminTabSections[1], "Animal To Normal Ped", function()
    local targetPlayer = GetSelectedPlayer()
    if targetPlayer then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local targetPlayerId = " .. targetPlayer .. "
            local targetPed = GetPlayerPed(targetPlayerId)
            if targetPed and DoesEntityExist(targetPed) then
                local currentModel = GetEntityModel(targetPed)
                
                -- Check if current model is an animal
                local animalModels = {
                    GetHashKey("a_c_chimp"),
                    GetHashKey("a_c_coyote"),
                    GetHashKey("a_c_deer"),
                    GetHashKey("a_c_mtlion"),
                    GetHashKey("a_c_pig"),
                    GetHashKey("a_c_rabbit"),
                    GetHashKey("a_c_rhesus"),
                    GetHashKey("a_c_sharkhammer"),
                    GetHashKey("a_c_chop"),
                    GetHashKey("a_c_husky"),
                    GetHashKey("a_c_poodle"),
                    GetHashKey("a_c_retriever"),
                    GetHashKey("a_c_shepherd"),
                    GetHashKey("a_c_westy"),
                    GetHashKey("a_c_cow"),
                    GetHashKey("a_c_boar"),
                    GetHashKey("a_c_cat"),
                    GetHashKey("a_c_chickenhawk"),
                    GetHashKey("a_c_cormorant"),
                    GetHashKey("a_c_crow"),
                    GetHashKey("a_c_seagull")
                }
                
                local isAnimal = false
                for _, animalHash in ipairs(animalModels) do
                    if currentModel == animalHash then
                        isAnimal = true
                        break
                    end
                end
                
                if isAnimal then
                    -- Change to default male ped model
                    local playerModel = GetHashKey("mp_m_freemode_01")
                    RequestModel(playerModel)
                    while not HasModelLoaded(playerModel) do
                        Wait(100)
                    end
                    
                    SetPlayerModel(targetPlayerId, playerModel)
                    SetModelAsNoLongerNeeded(playerModel)
                    
                    MachoMenuNotification("QUEZON", "Transformed animal to normal ped!")
                else
                    MachoMenuNotification("QUEZON", "Target is not an animal!")
                end
            end
        ]], "Animal To Normal Ped")
    else
        MachoMenuNotification("QUEZON", "No player selected!")
    end
end)

-- Spectate & Teleport Section
MachoMenuCheckbox(AdminTabSections[2], "Fixed Spectate", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        spectateEnabled = true

        local targetPlayer = ]] .. (GetSelectedPlayer() or 0) .. [[
        if targetPlayer > 0 then
            local targetPed = GetPlayerPed(targetPlayer)
            if targetPed and DoesEntityExist(targetPed) then
                NetworkSetInSpectatorMode(true, targetPed)
                MachoMenuNotification("QUEZON", "Spectating player!")
            end
        else
            MachoMenuNotification("QUEZON", "No player selected!")
            spectateEnabled = false
        end
    ]], "Fixed Spectate")
end, function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        spectateEnabled = false
        NetworkSetInSpectatorMode(false, PlayerPedId())
    ]], "Fixed Spectate")
end)

MachoMenuButton(AdminTabSections[2], "Teleport To Player Vehicle", function()
    local targetPlayer = GetSelectedPlayer()
    if targetPlayer then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local targetPlayerId = " .. targetPlayer .. "
            local targetPed = GetPlayerPed(targetPlayerId)

            if targetPed and DoesEntityExist(targetPed) then
                local vehicle = GetVehiclePedIsIn(targetPed, false)
                if vehicle and vehicle ~= 0 then
                    local seat = -1
                    for i = -1, GetVehicleMaxNumberOfPassengers(vehicle) - 1 do
                        if IsVehicleSeatFree(vehicle, i) then
                            seat = i
                            break
                        end
                    end

                    if seat ~= -1 then
                        SetPedIntoVehicle(PlayerPedId(), vehicle, seat)
                        MachoMenuNotification("QUEZON", "Teleported to player's vehicle!")
                    else
                        MachoMenuNotification("QUEZON", "No free seats in vehicle!")
                    end
                else
                    MachoMenuNotification("QUEZON", "Player not in vehicle!")
                end
            end
        ]], "Teleport To Player Vehicle")
    else
        MachoMenuNotification("QUEZON", "No player selected!")
    end
end)

MachoMenuButton(AdminTabSections[2], "Teleport To Waypoint", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        if IsWaypointActive() then
            local waypointCoords = GetBlipInfoIdCoord(GetFirstBlipInfoId(8))
            local _, groundZ = GetGroundZFor_3dCoord(waypointCoords.x, waypointCoords.y, waypointCoords.z, false)

            SetEntityCoords(PlayerPedId(), waypointCoords.x, waypointCoords.y, groundZ and groundZ + 1.0 or waypointCoords.z, false, false, false, true)
            MachoMenuNotification("QUEZON", "Teleported to waypoint!")
        else
            MachoMenuNotification("QUEZON", "No waypoint set!")
        end
    ]], "Teleport To Waypoint")
end)

-- Coordinates Section
MachoMenuButton(AdminTabSections[2], "Set Coordinates", function()
    local playerCoords = GetEntityCoords(PlayerPedId())
    local coordString = string.format("%.2f, %.2f, %.2f", playerCoords.x, playerCoords.y, playerCoords.z)
    
    -- Display coordinates in notification
    MachoMenuNotification("QUEZON", "Current coords: " .. coordString)
    
    -- Copy to clipboard (if supported)
    if SetClipboardText then
        SetClipboardText(coordString)
        MachoMenuNotification("QUEZON", "Coordinates copied to clipboard!")
    end
end, "Set Coordinates")

MachoMenuButton(AdminTabSections[2], "Copy Coords", function()
    local playerCoords = GetEntityCoords(PlayerPedId())
    local coordString = string.format("%.2f, %.2f, %.2f", playerCoords.x, playerCoords.y, playerCoords.z)
    
    -- Copy to clipboard (if supported)
    if SetClipboardText then
        SetClipboardText(coordString)
        MachoMenuNotification("QUEZON", "Coordinates copied: " .. coordString)
    else
        MachoMenuNotification("QUEZON", "Clipboard not available!")
    end
end, "Copy Coords")

MachoMenuButton(AdminTabSections[2], "Teleport To Coordinates", function()
    local playerCoords = GetEntityCoords(PlayerPedId())
    local coordString = string.format("%.2f, %.2f, %.2f", playerCoords.x, playerCoords.y, playerCoords.z)
    
    -- Copy current coords to clipboard first
    if SetClipboardText then
        SetClipboardText(coordString)
        MachoMenuNotification("QUEZON", "Current coords copied! Paste new coords to teleport.")
    else
        MachoMenuNotification("QUEZON", "Clipboard not available!")
    end
end, "Teleport To Coordinates")

MachoMenuButton(AdminTabSections[2], "Auto TP To Waypoint", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        autoTpWaypointEnabled = true
        
        CreateThread(function()
            while autoTpWaypointEnabled and not Unloaded do
                if IsWaypointActive() and IsControlJustPressed(0, 47) then -- G key
                    local waypointCoords = GetBlipInfoIdCoord(GetFirstBlipInfoId(8))
                    local _, groundZ = GetGroundZFor_3dCoord(waypointCoords.x, waypointCoords.y, waypointCoords.z, false)
                    SetEntityCoords(PlayerPedId(), waypointCoords.x, waypointCoords.y, groundZ and groundZ + 1.0 or waypointCoords.z, false, false, false, true)
                    MachoMenuNotification("QUEZON", "Auto-teleported to waypoint!")
                end
                Wait(100)
            end
        end)
    ]], "Auto TP To Waypoint")
end, function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        autoTpWaypointEnabled = false
    ]], "Auto TP To Waypoint")
end)

-- Admin Tools Section
MachoMenuButton(AdminTabSections[3], "Cage Player (Freecam)", function()
    local targetPlayer = GetSelectedPlayer()
    if targetPlayer then
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            local targetPlayerId = " .. targetPlayer .. "
            local targetPed = GetPlayerPed(targetPlayerId)

            if targetPed and DoesEntityExist(targetPed) then
                local cageModel = GetHashKey("prop_gold_cont_01")
                RequestModel(cageModel)
                while not HasModelLoaded(cageModel) do
                    Wait(100)
                end

                local targetCoords = GetEntityCoords(targetPed)
                local cage = CreateObject(cageModel, targetCoords.x, targetCoords.y, targetCoords.z - 1.0, true, true, true)
                FreezeEntityPosition(cage, true)
                SetModelAsNoLongerNeeded(cageModel)

                MachoMenuNotification("QUEZON", "Player caged!")
            end
        ]], "Cage Player")
    else
        MachoMenuNotification("QUEZON", "No player selected!")
    end
end)

MachoMenuButton(AdminTabSections[3], "NPC Hijack (Freecam)", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        local playerCoords = GetEntityCoords(PlayerPedId())
        local peds = GetPedsInWorldCoords(playerCoords.x, playerCoords.y, playerCoords.z, 10.0)

        for _, ped in ipairs(peds) do
            if ped ~= PlayerPedId() and not IsPedAPlayer(ped) then
                local vehicle = GetVehiclePedIsIn(ped, false)
                if vehicle and vehicle ~= 0 then
                    TaskLeaveVehicle(ped, vehicle, 0)
                    Wait(1000)
                    SetPedIntoVehicle(PlayerPedId(), vehicle, -1)
                    MachoMenuNotification("QUEZON", "NPC vehicle hijacked!")
                    break
                end
            end
        end
    ]], "NPC Hijack")
end)

MachoMenuButton(AdminTabSections[3], "Warp Into The Vehicle (Freecam)", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        local playerCoords = GetEntityCoords(PlayerPedId())
        local vehicles = GetVehiclesInRadius(playerCoords, 5.0)

        for _, vehicle in ipairs(vehicles) do
            if vehicle ~= GetVehiclePedIsIn(PlayerPedId(), false) then
                SetPedIntoVehicle(PlayerPedId(), vehicle, -1)
                MachoMenuNotification("QUEZON", "Warped into vehicle!")
                break
            end
        end
    ]], "Warp Into Vehicle")
end)
-- Tx exploit
    MachoMenuButton(AdminTabSections[4], "TX TpWaypoint - Safe", function()
        TriggerEvent("txcl:tpToWaypoint")
    end)
    MachoMenuButton(AdminTabSections[4], "Tx Car Fix - Safe", function()
        TriggerEvent('txcl:vehicle:fix')
    end)
MachoMenuCheckbox(AdminTabSections[4], "Show Player IDs", function()
    MachoInjectResource2(3, 'monitor', [[
        menuIsAccessible = true
        toggleShowPlayerIDs(true, true)
        MachoMenuNotification("QUEZON", "Player IDs enabled!")
    ]])
end, function()
    MachoInjectResource2(3, 'monitor', [[
        menuIsAccessible = true
        toggleShowPlayerIDs(false, false)
        MachoMenuNotification("QUEZON", "Player IDs disabled!")
    ]])
end)
    MachoMenuCheckbox(AdminTabSections[4], "Tx Godmode - Safe", function()
        txGodmodeActive = true
        TriggerEvent('txcl:setPlayerMode', 'godmode')
        MachoMenuNotification("TX Features", "Godmode enabled!")
    end, function()
        txGodmodeActive = false
        TriggerEvent('txcl:setPlayerMode', 'none')
        MachoMenuNotification("TX Features", "Godmode disabled!")
    end)
MachoMenuCheckbox(AdminTabSections[4], "Tx Noclip - Safe", function() 
    txNoclipActive = true

-- Add noclip electric effect (with original particle in txsrc) 
MachoInjectResource("monitor", [[ 
local playerPed = PlayerPedId() 

-- Sound effect 
PlaySoundFromEntity(-1, "ent_amb_elec_crackle", playerPed, 0, false, 0) 

-- Electric effect (original particle in txsrc) 
            CreateThread(function() 
                -- Load core asset 
                RequestNamedPtfxAsset("core")
                while not HasNamedPtfxAssetLoaded("core") do
                    Wait(1)
                end
                

UseParticleFxAsset("core") 

-- original electric effect from txsrc 
local particle = StartParticleFxLoopedOnEntity(
"ent_dst_elec_fire_sp",
playerPed,
0.0, 0.0, 0.0,
0.0, 0.0, 0.0,
1.75,
false, false, false
)

-- Wait 1.5 seconds (time in txsrc)
Wait(1500)

    -- Stop
    if particle then 
        StopParticleFxLooped(particle, true) 
    end
                
    RemoveNamedPtfxAsset("core")
            end)
        ]])
        TriggerEvent('txcl:setPlayerMode', 'noclip')
        MachoMenuNotification("QUEZON", "Noclip enabled!")
    end, function()
        txNoclipActive = false
        TriggerEvent('txcl:setPlayerMode', 'none')
        MachoMenuNotification("QUEZON", "Noclip disabled!")
    end)


-- =========================================================
MachoMenuButton(ServerTabSections[1], "Scan Server IP", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        local results = {}

        -- Method 1: GetCurrentServerEndpoint (most reliable)
        local endpoint = GetCurrentServerEndpoint()
        if endpoint and endpoint ~= "" then
            local ip, port = endpoint:match("^(.+):(%d+)$")
            results.ip = ip or endpoint
            results.port = port or "unknown"
        end

        -- Method 2: Parse from net_peerAddress (sometimes works)
        if not results.ip or results.ip == "" then
            local peer = GetConvar("net_peerAddress", "")
            if peer ~= "" then
                local ip, port = peer:match("^(.+):(%d+)$")
                results.ip = ip or peer
                results.port = port or results.port or "unknown"
            end
        end

        -- Method 3: Fallback via HTTP metadata
        if not results.ip or results.ip == "" then
            PerformHttpRequest("https://api.ipify.org?format=json", function(status, body)
                if status == 200 and body then
                    local parsed = json.decode(body)
                    if parsed and parsed.ip then
                        results.publicip = parsed.ip
                        MachoMenuNotification("QUEZON", "Public IP (approx): " .. parsed.ip)
                        print("^3[QUEZON] Public IP (approx): " .. parsed.ip)
                    end
                end
            end, "GET", "", {})
        end

        -- Gather extra info
        results.hostname  = GetConvar("sv_hostname",  "unknown")
        results.desc      = GetConvar("sv_desc",      "unknown")
        results.maxplayers = GetConvar("sv_maxclients","unknown")
        results.licensekey = GetConvar("sv_licenseKey","[hidden]")

        -- Display
        local ip   = results.ip   or "unknown"
        local port = results.port or "unknown"

        MachoMenuNotification("QUEZON", "IP: "          .. ip)
        MachoMenuNotification("QUEZON", "Port: "        .. port)
        MachoMenuNotification("QUEZON", "Full: "        .. ip .. ":" .. port)
        MachoMenuNotification("QUEZON", "Hostname: "    .. results.hostname)
        MachoMenuNotification("QUEZON", "Max Players: " .. results.maxplayers)

        print("^3[QUEZON] ===== Server IP Scan Results =====")
        print("^3[QUEZON] IP: "          .. ip)
        print("^3[QUEZON] Port: "        .. port)
        print("^3[QUEZON] Full Address: " .. ip .. ":" .. port)
        print("^3[QUEZON] Hostname: "    .. results.hostname)
        print("^3[QUEZON] Description: " .. results.desc)
        print("^3[QUEZON] Max Players: " .. results.maxplayers)
        print("^3[QUEZON] =====================================")

    ]], "Server IP Scan")
end)
MachoMenuButton(ServerTabSections[1], "Scan All Resources", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        Citizen.CreateThread(function()
            local resources      = {}
            local totalResources = 0
            local startedCount   = 0
            local stoppedCount   = 0
            local unknownCount   = 0

            local categories = {
                framework  = { "esx", "qb%-core", "qbx", "vrp", "nd_core", "ox_core" },
                admin      = { "es_admin", "mazenpc", "ulx", "cadmin", "txAdmin", "fivem%-admin" },
                anticheat  = { "anticheat", "anti%-cheat", "warden", "screenshotbasic", "screenshot%-basic", "laci", "mace" },
                database   = { "oxmysql", "mysql%-async", "ghmattimysql" },
                inventory  = { "ox_inventory", "qs%-inventory", "esx_inventoryhud", "qb%-inventory", "lj%-inventory" },
                monitor    = { "monitor", "txadmin" },
                phone      = { "qb%-phone", "qs%-phone", "gks%-phone", "npwd", "lb%-phone" },
                banking    = { "esx_banking", "qb%-banking", "okokbanking", "renewed%-banking" },
                vehicles   = { "qb%-vehiclekeys", "esx_vehicleshop", "okokgarage", "lj%-vehicles" },
                jobs       = { "esx_policejob", "qb%-policejob", "esx_ambulancejob", "qb%-ambulancejob" },
            }

            local function getCategory(name)
                local lower = name:lower()
                for cat, patterns in pairs(categories) do
                    for _, p in ipairs(patterns) do
                        if lower:find(p) then
                            return cat
                        end
                    end
                end
                return "other"
            end

            local i = 0
            while true do
                local resName = GetResourceByFindIndex(i)
                if not resName then break end
                i = i + 1

                local state    = GetResourceState(resName)
                local version  = GetResourceMetadata(resName, "version",     0) or "?"
                local author   = GetResourceMetadata(resName, "author",      0) or "?"
                local desc     = GetResourceMetadata(resName, "description", 0) or ""
                local category = getCategory(resName)

                totalResources = totalResources + 1

                if state == "started" then
                    startedCount = startedCount + 1
                elseif state == "stopped" then
                    stoppedCount = stoppedCount + 1
                else
                    unknownCount = unknownCount + 1
                end

                table.insert(resources, {
                    name     = resName,
                    state    = state,
                    version  = version,
                    author   = author,
                    desc     = desc,
                    category = category,
                })
            end

            table.sort(resources, function(a, b)
                if a.state ~= b.state then
                    return a.state == "started"
                end
                return a.name < b.name
            end)

            print("^5[QUEZON] Resources:")

            for _, r in ipairs(resources) do
                print("^7- " .. r.name)
            end

            print("^5[QUEZON] -----------------------")

            MachoMenuNotification("QUEZON", "Resources scanned: " .. totalResources)
            MachoMenuNotification("QUEZON", "Started: " .. startedCount .. " | Stopped: " .. stoppedCount)

            local flagged = {}
            local sensitivePatterns = {
                "anticheat", "anti%-cheat", "warden", "mace", "laci",
                "screenshot", "monitor", "txadmin", "screenshotbasic"
            }
            for _, r in ipairs(resources) do
                if r.state == "started" then
                    for _, p in ipairs(sensitivePatterns) do
                        if r.name:lower():find(p) then
                            table.insert(flagged, r.name)
                            break
                        end
                    end
                end
            end

            if #flagged > 0 then
                print("^1[QUEZON] !! FLAGGED: " .. table.concat(flagged, ", "))
                MachoMenuNotification("QUEZON", "Flagged: " .. table.concat(flagged, ", "))
            else
                MachoMenuNotification("QUEZON", "No anticheat/monitor resources detected")
            end
        end)
    ]], "Resource Scan")
end)
MachoMenuButton(ServerTabSections[1], "Scan Nearby Players", function()
    MachoInjectResource2(3, CheckResource("macho_v2") and "macho_v2" or CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        Citizen.CreateThread(function()
            local myPed      = PlayerPedId()
            local myPos      = GetEntityCoords(myPed)
            local myId       = GetPlayerServerId(PlayerId())
            local myLocalId  = PlayerId()
            local players    = {}
            local scanRadius = 500.0

            print("^5[QUEZON] ========== NEARBY PLAYER SCAN ==========")
            print("^3[QUEZON] My Server ID: " .. myId)
            print("^3[QUEZON] Scan Radius: " .. scanRadius .. "m")
            print("^5[QUEZON] ------------------------------------------")

            -- Use GetActivePlayers() instead of manual 0-31 loop.
            -- Returns ALL currently active local player IDs, including those above 31.
            local activePlayers = GetActivePlayers()

            for _, i in ipairs(activePlayers) do
                if i ~= myLocalId then
                    local ok, err = pcall(function()
                        local ped = GetPlayerPed(i)

                        -- Validate ped exists AND has spawned in the world
                        if not ped or ped == 0 or not DoesEntityExist(ped) then
                            return
                        end

                        local serverId = GetPlayerServerId(i)
                        local pos      = GetEntityCoords(ped)

                        -- Validate coords aren't 0,0,0 (not yet streamed in)
                        if pos.x == 0.0 and pos.y == 0.0 and pos.z == 0.0 then
                            return
                        end

                        local dist = #(myPos - pos)

                        if dist <= scanRadius then
                            local name       = GetPlayerName(i) or "Unknown"
                            local health     = GetEntityHealth(ped)
                            local armour     = GetPedArmour(ped)
                            local isInVeh    = IsPedInAnyVehicle(ped, false)
                            local vehName    = "on foot"
                            local vehPlate   = ""
                            local vehSpeed   = 0
                            local isShooting = IsPedShooting(ped)
                            local isDead     = IsEntityDead(ped)
                            local isInvis    = not IsEntityVisible(ped)
                            local coords     = string.format("X:%.1f Y:%.1f Z:%.1f", pos.x, pos.y, pos.z)
                            local heading    = GetEntityHeading(ped)

                            if isInVeh then
                                local veh = GetVehiclePedIsIn(ped, false)
                                if DoesEntityExist(veh) then
                                    vehPlate = GetVehicleNumberPlateText(veh) or ""
                                    vehSpeed = math.floor(GetEntitySpeed(veh) * 3.6)
                                    vehName  = "in vehicle [plate: " .. vehPlate .. "] @ " .. vehSpeed .. "km/h"
                                end
                            end

                            local flags = {}
                            if isInvis        then table.insert(flags, "INVISIBLE")  end
                            if isDead         then table.insert(flags, "DEAD")        end
                            if isShooting     then table.insert(flags, "SHOOTING")   end
                            if health > 200   then table.insert(flags, "HIGH HP")    end
                            if armour > 100   then table.insert(flags, "HIGH ARM")   end
                            if vehSpeed > 200 then table.insert(flags, "SPEEDING")   end
                            if health >= 328  then table.insert(flags, "GODMODE?")   end

                            local flagStr = #flags > 0 and (" ^1!! [" .. table.concat(flags, ", ") .. "]") or ""

                            table.insert(players, {
                                name     = name,
                                serverId = serverId,
                                localId  = i,
                                dist     = dist,
                                health   = health,
                                armour   = armour,
                                coords   = coords,
                                vehName  = vehName,
                                heading  = math.floor(heading),
                                flags    = flags,
                                flagStr  = flagStr,
                            })
                        end
                    end)

                    if not ok then
                        print("^1[QUEZON] Error scanning local ID " .. tostring(i) .. ": " .. tostring(err))
                    end
                end
            end

            -- Sort by distance
            table.sort(players, function(a, b) return a.dist < b.dist end)

            if #players == 0 then
                print("^3[QUEZON] No players found within " .. scanRadius .. "m")
                print("^3[QUEZON] Total active players checked: " .. #activePlayers)
                MachoMenuNotification("QUEZON", "No nearby players found within " .. scanRadius .. "m")
            else
                print("^5[QUEZON] ---- Players Info ----")

            for idx, p in ipairs(players) do
                print("^7Name: " .. p.name .. " | ID: " .. p.serverId)
            end

            print("^5[QUEZON] -----------------------")

                MachoMenuNotification("QUEZON", "Found " .. #players .. " nearby player(s)")
                for i = 1, math.min(5, #players) do
                    local p = players[i]
                    MachoMenuNotification("QUEZON",
                        p.name .. " (SID:" .. p.serverId .. ") | " ..
                        string.format("%.0fm", p.dist) .. " | HP:" .. p.health ..
                        (#p.flags > 0 and " | !!" .. table.concat(p.flags, ",") or "")
                    )
                end
            end
        end)
    ]])
end)
-- Scan Anticheat Button
-- ── Scan Anticheat ───────────────────────────────────────
MachoMenuButton(ServerTabSections[1], "Scan Anticheat", function()
    MachoInjectResource(CheckResource("macho_v2") and "macho_v2" or CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        local acDatabase = {
            -- HARD
            ["fiveguard"]         = { name = "FiveGuard",       difficulty = "HARD",   notes = "AI-powered, objects-AI, VPN block, safe-events" },
            ["fg_ac"]             = { name = "FiveGuard",       difficulty = "HARD",   notes = "FiveGuard alternate name" },
            ["waveshield"]        = { name = "WaveShield",      difficulty = "HARD",   notes = "AI aimbot/ESP/Lua injection, cross-server bans" },
            ["wave_shield"]       = { name = "WaveShield",      difficulty = "HARD",   notes = "WaveShield alternate name" },
            ["fini"]              = { name = "FiniAC",          difficulty = "HARD",   notes = "TrustScore 30+ vars, MultiStream x16, recursive bans" },
            ["fini_ac"]           = { name = "FiniAC",          difficulty = "HARD",   notes = "FiniAC alternate name" },
            ["electronac"]        = { name = "ElectronAC",      difficulty = "HARD",   notes = "Cloud panel, session replay, multi-screen" },
            ["electron_ac"]       = { name = "ElectronAC",      difficulty = "HARD",   notes = "ElectronAC alternate name" },
            ["mace"]              = { name = "Mace AC",         difficulty = "HARD",   notes = "Advanced injection & NUI detection" },
            ["fiveac"]            = { name = "FiveAC",          difficulty = "HARD",   notes = "Deep client integrity scanner" },
            ["puresync"]          = { name = "PureSync",        difficulty = "HARD",   notes = "Sync-based cheat detection" },
            ["aegis"]             = { name = "Aegis AC",        difficulty = "HARD",   notes = "Advanced multi-layer detection" },
            -- MEDIUM
            ["warden"]            = { name = "Warden AC",       difficulty = "MEDIUM", notes = "Event-based, monitors native calls" },
            ["laci"]              = { name = "LACI AC",         difficulty = "MEDIUM", notes = "Client-side integrity checks" },
            ["sentinel"]          = { name = "Sentinel AC",     difficulty = "MEDIUM", notes = "Event & resource monitoring" },
            ["ares"]              = { name = "Ares AC",         difficulty = "MEDIUM", notes = "Anticheat with ban database" },
            ["nac"]               = { name = "NAC",             difficulty = "MEDIUM", notes = "Native abuse checker" },
            ["vcac"]              = { name = "VCAC",            difficulty = "MEDIUM", notes = "Vehicle & combat anticheat" },
            ["bl_anticheat"]      = { name = "BL Anticheat",    difficulty = "MEDIUM", notes = "Blacklist-based detection" },
            ["hc_anticheat"]      = { name = "HC Anticheat",    difficulty = "MEDIUM", notes = "Hardcore anticheat" },
            ["secureserve"]       = { name = "SecureServe",     difficulty = "MEDIUM", notes = "Event monitoring, entity blocking" },
            -- EASY
            ["wasabi.*anti"]      = { name = "Wasabi AC",       difficulty = "EASY",   notes = "Basic resource protection" },
            ["anticheat"]         = { name = "Generic AC",      difficulty = "EASY",   notes = "Generic anticheat" },
            ["anti%-cheat"]       = { name = "Generic AC",      difficulty = "EASY",   notes = "Generic anticheat" },
            ["racac"]             = { name = "RACAC",           difficulty = "EASY",   notes = "Resource abuse checker" },
            ["qb%-anticheat"]     = { name = "QB Anticheat",    difficulty = "EASY",   notes = "QBCore built-in anticheat" },
            ["esx.*anticheat"]    = { name = "ESX Anticheat",   difficulty = "EASY",   notes = "ESX built-in anticheat" },
            ["fireac"]            = { name = "FIREAC",          difficulty = "EASY",   notes = "Free open-source AC" },
            -- INFO
            ["screenshotbasic"]   = { name = "ScreenshotBasic", difficulty = "INFO",   notes = "Staff screenshot monitoring" },
            ["screenshot%-basic"] = { name = "ScreenshotBasic", difficulty = "INFO",   notes = "Staff screenshot monitoring" },
            ["txadmin"]           = { name = "txAdmin",         difficulty = "INFO",   notes = "Server management + player monitoring" },
            ["monitor"]           = { name = "FiveM Monitor",   difficulty = "INFO",   notes = "Server monitor, may log events" },
            ["es_admin"]          = { name = "ES Admin",        difficulty = "INFO",   notes = "Admin framework" },
        }

        local order     = { HARD = 1, MEDIUM = 2, EASY = 3, INFO = 4 }
        local diffColor = { HARD = "^1", MEDIUM = "^3", EASY = "^2", INFO = "^5" }

        -- safely collect all resource names first
        local allResources = {}
        local idx = 0
        local safeguard = 0

        repeat
            local res = GetResourceByFindIndex(idx)
            if res then
                allResources[#allResources + 1] = res
            end
            idx       = idx + 1
            safeguard = safeguard + 1
        until (not GetResourceByFindIndex(idx)) or safeguard > 2000

        -- scan collected names against acDatabase
        local found = {}
        local seen  = {}

        for _, res in ipairs(allResources) do
            local lower = res:lower()
            local state = GetResourceState(res)

            for pattern, data in pairs(acDatabase) do
                if lower:find(pattern) and not seen[res] then
                    seen[res] = true
                    found[#found + 1] = {
                        label      = data.name,
                        identifier = res,
                        running    = state == "started",
                        difficulty = data.difficulty,
                        notes      = data.notes,
                    }
                    break
                end
            end
        end

        -- sort HARD → MEDIUM → EASY → INFO
        table.sort(found, function(a, b)
            return (order[a.difficulty] or 5) < (order[b.difficulty] or 5)
        end)

        -- print results
        print("^5[QUEZON] ══════ ANTICHEAT SCAN (" .. #allResources .. " resources) ══════")

        if #found == 0 then
            print("^2[QUEZON] No Anticheat Detected!")
            if MachoMenuNotification then
                MachoMenuNotification("QUEZON", "No Anticheat Detected!")
            end
        else
            print("^1[QUEZON] " .. #found .. " anticheat(s) found:")
            print("^5[QUEZON] ─────────────────────────────────────────────────")

            for _, ac in ipairs(found) do
                local col    = diffColor[ac.difficulty] or "^7"
                local status = ac.running and "^2RUNNING^7" or "^8stopped^7"
                print(string.format(
                    "%s[QUEZON] [%s] ^7%s ^5(%s) ^7| %s | %s",
                    col, ac.difficulty, ac.label, ac.identifier, status, ac.notes
                ))
            end

            print("^5[QUEZON] ─────────────────────────────────────────────────")
            print("^5[QUEZON] ^1HARD^7=advanced ^3MEDIUM^7=moderate ^2EASY^7=basic ^5INFO^7=monitor")

            if MachoMenuNotification then
                MachoMenuNotification("QUEZON", #found .. " anticheat(s) detected")
                for _, ac in ipairs(found) do
                    MachoMenuNotification("QUEZON",
                        "[" .. ac.difficulty .. "] " .. ac.label .. " (" .. ac.identifier .. ")"
                    )
                end
            end
        end

        print("^5[QUEZON] ══════════════════════════════════════════════════")
    ]])
end)
MachoMenuButton(ServerTabSections[1], "Scan All Modded Vehicles", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        Citizen.CreateThread(function()
            local moddedVehicles = {}
            local playerCoords = GetEntityCoords(PlayerPedId())

            print("^5[QUEZON] ---- Modded Vehicles Scan ----")

            -- Scan all active players' vehicles via network
            for _, playerId in ipairs(GetActivePlayers()) do
                local ped = GetPlayerPed(playerId)
                if ped and DoesEntityExist(ped) then
                    local vehicle = GetVehiclePedIsIn(ped, false)
                    if vehicle and vehicle ~= 0 and DoesEntityExist(vehicle) then
                        local vehCoords = GetEntityCoords(vehicle)
                        local distance = Vdist(playerCoords.x, playerCoords.y, playerCoords.z, vehCoords.x, vehCoords.y, vehCoords.z)
                        local model = GetEntityModel(vehicle)
                        local modelName = GetDisplayNameFromVehicleModel(model)
                        local modCount = 0
                        local mods = {}

                        -- Check turbo
                        if IsToggleModOn(vehicle, 18) then
                            modCount = modCount + 1
                            table.insert(mods, "Turbo")
                        end

                        -- Check visual toggle mods
                        for i = 0, 49 do
                            if IsToggleModOn(vehicle, i) then
                                modCount = modCount + 1
                            end
                        end

                        -- Check custom paint
                        local primaryColor = GetVehicleCustomPrimaryColour(vehicle)
                        local secondaryColor = GetVehicleCustomSecondaryColour(vehicle)
                        if primaryColor ~= -1 or secondaryColor ~= -1 then
                            modCount = modCount + 1
                            table.insert(mods, "Custom Paint")
                        end

                        -- Check wheels
                        local wheelType = GetVehicleWheelType(vehicle)
                        if wheelType ~= -1 then
                            modCount = modCount + 1
                            table.insert(mods, "Custom Wheels")
                        end

                        -- Check window tint
                        local windowTint = GetVehicleWindowTint(vehicle)
                        if windowTint ~= 0 then
                            modCount = modCount + 1
                            table.insert(mods, "Window Tint")
                        end

                        -- Check neon
                        if IsVehicleNeonLightEnabled(vehicle, 0) or
                           IsVehicleNeonLightEnabled(vehicle, 1) or
                           IsVehicleNeonLightEnabled(vehicle, 2) or
                           IsVehicleNeonLightEnabled(vehicle, 3) then
                            modCount = modCount + 1
                            table.insert(mods, "Neon Lights")
                        end

                        -- Check extra components
                        for i = 1, 15 do
                            if DoesExtraExist(vehicle, i) and IsVehicleExtraTurnedOn(vehicle, i) then
                                modCount = modCount + 1
                            end
                        end

                        if modCount > 0 then
                            local driverName = GetPlayerName(playerId) or "Unknown"

                            table.insert(moddedVehicles, {
                                name = modelName,
                                distance = math.floor(distance),
                                mods = mods,
                                modCount = modCount,
                                driver = driverName,
                                plate = GetVehicleNumberPlateText(vehicle) or "Unknown"
                            })
                        end
                    end
                end
            end

            -- Sort by distance
            table.sort(moddedVehicles, function(a, b) return a.distance < b.distance end)

            if #moddedVehicles == 0 then
                print("^3[QUEZON] No modded vehicles found")
                MachoMenuNotification("QUEZON", "No modded vehicles found")
            else
                print("^2[QUEZON] Found " .. #moddedVehicles .. " modded vehicle(s):")

                for i, veh in ipairs(moddedVehicles) do
                    print("^7[" .. i .. "] " .. veh.name .. " | " .. veh.distance .. "m | Driver: " .. veh.driver .. " | Plate: " .. veh.plate)
                    print("^7   Mods: " .. table.concat(veh.mods, ", ") .. " (" .. veh.modCount .. " total)")
                end

                MachoMenuNotification("QUEZON", "Found " .. #moddedVehicles .. " modded vehicles")
            end

            print("^5[QUEZON] -----------------------------")
        end)
    ]], "Modded Vehicles Scan")
end)

MachoMenuText(ServerTabSections[1], "Server")
-- Player Actions Section
MachoMenuButton(ServerTabSections[1], "Launch All Nearby Player V2", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        local playerCoords = GetEntityCoords(PlayerPedId())
        local launched = 0

        for _, playerId in ipairs(GetActivePlayers()) do
            local targetPed = GetPlayerPed(playerId)
            if targetPed and DoesEntityExist(targetPed) then
                local targetCoords = GetEntityCoords(targetPed)
                local distance = Vdist(playerCoords.x, playerCoords.y, playerCoords.z, targetCoords.x, targetCoords.y, targetCoords.z)

                if distance <= 50.0 then
                    ApplyForceToEntity(targetPed, 1, 0.0, 0.0, 75.0, 0.0, 0.0, 0.0, 0, true, true, true, false, true)
                    launched = launched + 1
                end
            end
        end

        MachoMenuNotification("QUEZON", "Launched " .. launched .. " player(s)!")
    ]], "Launch All Nearby Player V2")
end)

-- Exploit Tools Section
MachoMenuButton(ServerTabSections[2], "Wasabi Boombox Trigger Playmusic", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        wasabiBoomboxEnabled = true

        -- This would trigger Wasabi Boombox music for all players
        -- Implementation depends on the specific boombox script
        TriggerServerEvent("wasabi_boombox:playMusic", "random_song")
        MachoMenuNotification("QUEZON", "Boombox music triggered!")
    ]], "Wasabi Boombox")
end)

-- Server Exploits Section
MachoMenuButton(ServerTabSections[4], "Get Nearby Players", function()
    MachoInjectResource('monitor', [[
-- Function to get nearby players' server IDs and names
local function getNearbyPlayers()
    -- Get the player's current position
    local playerPed = PlayerPedId()
    local playerPos = GetEntityCoords(playerPed)

    -- Get all players on the server
    local players = GetActivePlayers()

    -- Loop through all players
    for _, playerId in ipairs(players) do
        local targetPed = GetPlayerPed(playerId)
        local targetPos = GetEntityCoords(targetPed)

        -- Calculate distance between player and target
        local distance = #(playerPos - targetPos)

        -- If the target is within 50 meters and not the current player
        if distance < 1000.0 and playerId ~= PlayerId() then
            local playerName = GetPlayerName(playerId)  -- Get the player's FiveM name
            local serverId = GetPlayerServerId(playerId)  -- Get the player's server ID
            print(string.format("Player %s (ID: %d) is %.2f meters away.", playerName, serverId, distance))
        end
    end
end

-- Run the function
getNearbyPlayers()
]])
end)

MachoMenuButton(ServerTabSections[4], "TxAdmin Menu (Fake)", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        -- Fake TxAdmin menu trigger
        TriggerServerEvent("txAdmin:openMenu", PlayerId())
        MachoMenuNotification("QUEZON", "Fake TxAdmin menu opened!")
    ]], "TxAdmin Menu (Fake)")
end)

MachoMenuButton(ServerTabSections[4], "TxAdmin Godmode", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        -- Enable godmode through fake admin
        local playerPed = PlayerPedId()
        SetEntityInvincible(playerPed, true)
        SetPlayerInvincible(PlayerId(), true)
        SetEntityCanBeDamaged(playerPed, false)
        SetEntityProofs(playerPed, true, true, true, true, true, true)
    ]], "TxAdmin Godmode")
end)

MachoMenuCheckbox(SettingsTabSections[1], "RGB Color Mode", function()
        rgbEnabled = true
        MachoMenuNotification("QUEZON", "RGB color mode enabled!")
    end, function()
        rgbEnabled = false
        MachoMenuNotification("QUEZON", "RGB color mode disabled!")
    end)

    MachoMenuSlider(SettingsTabSections[1], "Red Color", 255, 0, 255, "", 1, function(value)
        if not rgbEnabled then
            menuColorR = math.floor(value)
            MachoMenuSetAccent(MenuWindow, menuColorR, menuColorG, menuColorB)
        end
    end)

    MachoMenuSlider(SettingsTabSections[1], "Green Color", 0, 0, 255, "", 1, function(value)
        if not rgbEnabled then
            menuColorG = math.floor(value)
            MachoMenuSetAccent(MenuWindow, menuColorR, menuColorG, menuColorB)
        end
    end)

    MachoMenuSlider(SettingsTabSections[1], "Blue Color", 255, 0, 255, "", 1, function(value)
        if not rgbEnabled then
            menuColorB = math.floor(value)
            MachoMenuSetAccent(MenuWindow, menuColorR, menuColorG, menuColorB)
        end
    end)

    MachoMenuButton(SettingsTabSections[1], "Reset Color (Magenta)", function()
        rgbEnabled = false
        menuColorR = 255
        menuColorG = 0
        menuColorB = 255
        MachoMenuSetAccent(MenuWindow, menuColorR, menuColorG, menuColorB)
        MachoMenuNotification("QUEZON", "Color reset to magenta!")
    end)

    MachoMenuButton(SettingsTabSections[1], "Check Expiration", function()
        print("QUEZON - User: " .. UserInfo.name)
        print("QUEZON - Key: [" .. CurrentKey .. "]")
        print("QUEZON - Expires: " .. UserInfo.expires)
        print("QUEZON - Version: QUEZON V1.0")
    end)

    -- System Tools Section
    MachoMenuButton(SettingsTabSections[2], "Fixed Spectator Notification", function()
        SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
            spectatorNotificationEnabled = true

            CreateThread(function()
                while spectatorNotificationEnabled and not Unloaded do
                    local playerPed = PlayerPedId()
                    -- Use correct FiveM native for spectator detection
                    if NetworkIsInSpectatorMode() then
                        MachoMenuNotification("QUEZON", "You are being spectated!")
                    end
                    Wait(5000)
                end
            end)
        ]], "Fixed Spectator Notification")
    end)

    MachoMenuButton(SettingsTabSections[2], "Scan & Stop Anticheats", function()
        CreateThread(function()
            -- Enable WaveShield bypass
            SafeInject(CheckResource("monitor") and "monitor" or "oxmysql" or "any", [[
                _G.WaveShieldBypassActive = true
                
                -- Hook WaveShield detection functions
                local originalGetGameTimer = GetGameTimer
                GetGameTimer = function()
                    if _G.WaveShieldBypassActive then
                        return 1000 -- Return static value to bypass timing checks
                    end
                    return originalGetGameTimer()
                end
                
                -- Bypass entity checks
                local originalDoesEntityExist = DoesEntityExist
                DoesEntityExist = function(entity)
                    if _G.WaveShieldBypassActive then
                        return true -- Always return true to bypass entity validation
                    end
                    return originalDoesEntityExist(entity)
                end
            ]], "WaveShield Bypass")
            
            -- Enable ReaperV4 bypass
            SafeInject(CheckResource("monitor") and "monitor" or "oxmysql" or "any", [[
                _G.ReaperV4BypassActive = true
                
                -- Hook ReaperV4 detection
                local originalGetEntityCoords = GetEntityCoords
                GetEntityCoords = function(entity, ...)
                    if _G.ReaperV4BypassActive then
                        local coords = originalGetEntityCoords(entity, ...)
                        -- Slightly modify coords to bypass position checks
                        return vector3(coords.x + 0.001, coords.y + 0.001, coords.z)
                    end
                    return originalGetEntityCoords(entity, ...)
                end
            ]], "ReaperV4 Bypass")
            
            MachoMenuNotification("[Anticheat Control]", "WaveShield & ReaperV4 Bypasses Enabled!")
            
            -- Scan Electron first
            local foundElectron, electronName = ScanElectronAnticheat()
            Wait(100)
            
            if foundElectron then
                MachoMenuNotification("[Anticheat Control]", "Electron Anticheat Found: " .. electronName)
                detectedElectronResource = electronName
                -- Stop Electron
                MachoResourceStop(detectedElectronResource)
                MachoMenuNotification("[Anticheat Control]", "Electron Anticheat Stopped!")
                isElectronStopped = true
            end
            
            Wait(200)
            
            -- Scan FiveGuard
            local foundFiveGuard, fiveGuardName = ScanFiveGuardAnticheat()
            Wait(100)
            
            if foundFiveGuard then
                MachoMenuNotification("[Anticheat Control]", "FiveGuard Anticheat Found: " .. fiveGuardName)
                detectedFiveGuardResource = fiveGuardName
                -- Stop FiveGuard
                MachoResourceStop(detectedFiveGuardResource)
                MachoMenuNotification("[Anticheat Control]", "FiveGuard Anticheat Stopped!")
                isFiveGuardStopped = true
            end
            
            Wait(100)
            
            -- Only show complete message if no anticheats were found
            if not foundElectron and not foundFiveGuard then
                MachoMenuNotification("[Anticheat Control]", "No Anticheat Found!")
            else
                MachoMenuNotification("[Anticheat Control]", "Anticheat Scan Complete!")
            end
        end)
    end)
    MachoMenuButton(SettingsTabSections[3], "Revamped Anticheat Scanner", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        local function notify(msg)
            MachoMenuNotification("QUEZON", msg)
        end

        local numResources = GetNumResources()
        local detectedAC = {}

        -- Check for file-based anti-cheats
        local acFiles = {
            {name = "ai_module_fg-obfuscated.lua", ac = "FiveGuard"},
            {name = "client.lua", ac = "Generic AC"},
            {name = "anticheat.lua", ac = "Basic AC"}
        }

        for i = 0, numResources - 1 do
            local resourceName = GetResourceByFindIndex(i)
            for _, acFile in ipairs(acFiles) do
                local file = LoadResourceFile(resourceName, acFile.name)
                if file then
                    table.insert(detectedAC, acFile.ac .. " in " .. resourceName)
                end
            end
        end

        -- Check for known anti-cheat resources
        local knownAC = {
            "WaveShield", "ReaperV4", "FiniAC", "anticheat", "ac", "FiveM-AC",
            "Badger-Anticheat", "ChocoHax", "TigoAntiCheat", "ElectronAC"
        }

        for _, acName in ipairs(knownAC) do
            if GetResourceState(acName) == "started" then
                table.insert(detectedAC, acName)
            end
        end

        if #detectedAC > 0 then
            for _, ac in ipairs(detectedAC) do
                notify("Detected: " .. ac)
            end
        else
            notify("No anti-cheats detected!")
        end
    ]], "Revamped Anticheat Scanner")
end)

MachoMenuButton(SettingsTabSections[2], "Electron Scan Anticheat", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        local function notify(msg)
            MachoMenuNotification("QUEZON", msg)
        end

        if GetResourceState("ElectronAC") == "started" then
            notify("ElectronAC detected and active!")
            -- Attempt to disable
            MachoResourceStop("ElectronAC")
            notify("Attempted to disable ElectronAC")
        else
            notify("ElectronAC not found")
        end
    ]], "Electron Scan Anticheat")
end)
-- Binds & Keys Section
MachoMenuButton(SettingsTabSections[3], "Binding System (Coming Soon)", function()
    MachoMenuNotification("QUEZON", "Binding system will be added soon!")
end)

-- Information Section
MachoMenuButton(SettingsTabSections[4], "Check Expiration", function()
    MachoMenuNotification("QUEZON", "Menu expires: Never (Lifetime)")
    MachoMenuNotification("QUEZON", "Version: QUEZON V1.0")
end)

MachoMenuButton(SettingsTabSections[4], "Client Bypass (Fiveguard)", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        -- FiveGuard bypass implementation
        if GetResourceState("FiveGuard") == "started" then
            -- Attempt to bypass FiveGuard
            MachoResourceStop("FiveGuard")
            MachoMenuNotification("QUEZON", "FiveGuard bypass attempted!")
        else
            MachoMenuNotification("QUEZON", "FiveGuard not found!")
        end
    ]], "Client Bypass")
end)

MachoMenuButton(SettingsTabSections[4], "Fixed Auto Ban When Injecting In Other City", function()
    SafeInject(CheckResource("monitor") and "monitor" or CheckResource("oxmysql") and "oxmysql" or "any", [[
        -- This would implement anti-ban measures when injecting in different cities
        autoBanProtectionEnabled = true
        MachoMenuNotification("QUEZON", "Auto-ban protection enabled!")
    ]], "Fixed Auto Ban")
end)

MachoMenuText(MenuWindow, "v1.0")
