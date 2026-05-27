
Config = {}

Config.NotifyErr = function(id, text, server)
    local data = {
        id = id,
        description = text,
        style = {
            backgroundColor = '#141517',
            ['.description'] = { color = '#ede7e6' }
        },
        icon = "times",
        iconColor = "#e3402d",
        position = "center",
        duration = 5000
    }
    if server then return data end
    lib.notify(data)
end




Config.ArmoryStationRadius = 10.0

Config.ArmoryPromptDistance = 1.5


Config.ArmoryUseOxPoints = true



Config.ArmoryStations = {
    { x = 1720.910, y = 3259.758, z = 41.146 },
    { x = 1641.740, y = 4849.460, z = 42.610 },
    { x = -988.250, y = -2947.780, z = 13.950 },
    { x = -445.680, y = 6017.210, z = 37.010 },
    { x = 151.070,  y = -764.910, z = 50.140 },
    { x = 454.920,  y = -996.150, z = 30.710 },
    { x = 471.670,  y = -969.450, z = 23.940 },
    { x = -2348.790,y = 3267.210, z = 32.810 },
    { x = -1043.890,y = -227.540, z = 32.310 },
    { x = -450.760, y = 7103.410, z = 22.380 },
    { x = 2808.480, y = 4729.820, z = 47.890 },
}


Config.ArmorySpawnGuards = true

Config.ArmoryGuardModel = 's_m_y_cop_01'


Config.ArmoryGuardSpawns = {
    { x = 1720.910, y = 3259.758, z = 41.146, h = 111.336 },
    { x = 1641.740, y = 4849.460, z = 42.610, h = 0.0 },
    { x = -988.250, y = -2947.780, z = 13.950, h = 0.0 },
    { x = -445.680, y = 6017.210, z = 37.010, h = 0.0 },
    { x = 151.070,  y = -764.910, z = 50.140, h = 0.0 },
    { x = 455.110,  y = -996.490, z = 30.780, h = 5.17 },
    { x = 471.670,  y = -969.450, z = 23.940, h = 0.0 },
    { x = -2348.790,y = 3267.210, z = 32.810, h = 0.0 },
    { x = -1043.890,y = -227.540, z = 32.310, h = 0.0 },
    { x = -450.760, y = 7103.410, z = 22.380, h = 0.0 },
    { x = 2807.950, y = 4729.800, z = 47.890, h = 231.67 },
}


Config.DisplayLEOLoadouts = true


Config.LEOLoadouts = {
    {
        name = 'SWAT - RESTRICTED',
        items = {
            { weapon = 'weapon_nightstick',    components = { } },
            { weapon = 'weapon_flashlight',    components = { } },
            { weapon = 'weapon_stungun',       components = { } },
            { weapon = 'weapon_combatpistol',  components = { 'COMPONENT_COMBATPISTOL_CLIP_02', 'COMPONENT_AT_PI_FLSH', 'COMPONENT_AT_PI_SUPP' } },
            { weapon = 'weapon_specialcarbine', components = { 'COMPONENT_SPECIALCARBINE_CLIP_02', 'COMPONENT_AT_AR_AFGRIP', 'COMPONENT_AT_SCOPE_MEDIUM', 'COMPONENT_AT_AR_SUPP_02' } },
            { weapon = 'weapon_pumpshotgun',   components = { 'COMPONENT_AT_SR_SUPP', } },
            { weapon = 'weapon_heavysniper',   components = { 'COMPONENT_AT_SCOPE_MAX' } },
            { weapon = 'weapon_stickybomb',    components = { } },
            { weapon = 'weapon_fireextinguisher', components = { } },
            { weapon = 'weapon_petrolcan',     components = { } },
        }
    },

    {
        name = 'Supervisor - RESTRICTED',
        items = {
            { weapon = 'weapon_nightstick',    components = { } },
            { weapon = 'weapon_flashlight',    components = { } },
            { weapon = 'weapon_stungun',       components = { } },
            { weapon = 'weapon_pistol',        components = { 'COMPONENT_PISTOL_CLIP_02', 'COMPONENT_AT_PI_FLSH', 'COMPONENT_AT_PI_SUPP_02' } },
            { weapon = 'weapon_carbinerifle',  components = { 'COMPONENT_CARBINERIFLE_CLIP_02', 'COMPONENT_AT_AR_AFGRIP', 'COMPONENT_AT_SCOPE_MEDIUM' } },
            { weapon = 'weapon_pumpshotgun',   components = { } },
            { weapon = 'weapon_fireextinguisher', components = { } },
        }
    },

    {
        name = 'PubCop',
        items = {
            { weapon = 'weapon_nightstick',    components = { } },
            { weapon = 'weapon_flashlight',    components = { } },
            { weapon = 'weapon_stungun',       components = { } },
            { weapon = 'weapon_pistol',        components = { 'COMPONENT_PISTOL_CLIP_01', 'COMPONENT_AT_PI_FLSH' } },
            { weapon = 'weapon_fireextinguisher', components = { } },
            { weapon = 'weapon_petrolcan',     components = { } },
        }
    },

    {
        name = 'Police',
        items = {
            { weapon = 'weapon_nightstick',    components = { } },
            { weapon = 'weapon_flashlight',    components = { } },
            { weapon = 'weapon_stungun',       components = { } },
            { weapon = 'weapon_combatpistol',  components = { 'COMPONENT_COMBATPISTOL_CLIP_01', 'COMPONENT_AT_PI_FLSH' } },
            { weapon = 'weapon_carbinerifle',  components = { 'COMPONENT_CARBINERIFLE_CLIP_01' } },
            { weapon = 'weapon_pumpshotgun',   components = { } },
            { weapon = 'weapon_fireextinguisher', components = { } },
        }
    },
}

Config.DisplayNames = {
    
    ['weapon_nightstick'] = 'Nightstick',
    ['weapon_flashlight'] = 'Flashlight',
    ['weapon_stungun'] = 'Stungun',
    ['weapon_fireextinguisher'] = 'FireExtinguisher',
    ['weapon_petrolcan'] = 'JerryCan',

    
    ['weapon_pistol'] = 'Pistol',
    ['weapon_combatpistol'] = 'CombatPistol',
    ['weapon_appistol'] = 'APPistol',
    ['weapon_pistol50'] = 'Pistol.50',
    ['weapon_heavypistol'] = 'HeavyPistol',
    ['weapon_sns_pistol'] = 'SNSPistol',
    ['weapon_vintagepistol'] = 'VintagePistol',
    ['weapon_doubleaction'] = 'Double-ActionRevolver',
    ['weapon_revolver'] = 'HeavyRevolver',
    ['weapon_ceramicpistol'] = 'CeramicPistol',
    ['weapon_marksmanpistol'] = 'MarksmanPistol',

    
    ['weapon_microsmg'] = 'MicroSMG',
    ['weapon_smg'] = 'SMG',
    ['weapon_assaultsmg'] = 'AssaultSMG',
    ['weapon_combatpdw'] = 'CombatPDW',
    ['weapon_machinepistol'] = 'MachinePistol',

    
    ['weapon_carbinerifle'] = 'CarbineRifle',
    ['weapon_carbinerifle_mk2'] = 'CarbineRifleMKII',
    ['weapon_assaultrifle'] = 'AssaultRifle',
    ['weapon_assaultrifle_mk2'] = 'AssaultRifleMKII',
    ['weapon_advancedrifle'] = 'AdvancedRifle',
    ['weapon_specialcarbine'] = 'SpecialCarbine',
    ['weapon_specialcarbine_mk2'] = 'SpecialCarbineMKII',
    ['weapon_bullpuprifle'] = 'BullpupRifle',
    ['weapon_bullpuprifle_mk2'] = 'BullpupRifleMKII',
    ['weapon_compactrifle'] = 'CompactRifle',

    
    ['weapon_mg'] = 'MG',
    ['weapon_combatmg'] = 'CombatMG',
    ['weapon_combatmg_mk2'] = 'CombatMGMKII',
    ['weapon_gusenberg'] = 'GusenbergSweeper',

    
    ['weapon_pumpshotgun'] = 'PumpShotgun',
    ['weapon_pumpshotgun_mk2'] = 'PumpShotgunMKII',
    ['weapon_sawnoffshotgun'] = 'Sawed-OffShotgun',
    ['weapon_bullpupshotgun'] = 'BullpupShotgun',
    ['weapon_heavyshotgun'] = 'HeavyShotgun',
    ['weapon_assaultshotgun'] = 'AssaultShotgun',
    ['weapon_dbshotgun'] = 'DoubleBarrelShotgun',
    ['weapon_musket'] = 'Musket',
    ['weapon_autoshotgun'] = 'SweeperShotgun',

    
    ['weapon_sniperrifle'] = 'SniperRifle',
    ['weapon_heavysniper'] = 'HeavySniper',
    ['weapon_heavysniper_mk2'] = 'HeavySniperMKII',
    ['weapon_marksmanrifle'] = 'MarksmanRifle',
    ['weapon_marksmanrifle_mk2'] = 'MarksmanRifleMKII',

    
    ['weapon_rpg'] = 'RPG',
    ['weapon_grenadelauncher'] = 'GrenadeLauncher',
    ['weapon_compactlauncher'] = 'CompactGrenadeLauncher',
    ['weapon_firework'] = 'FireworkLauncher',
    ['weapon_minigun'] = 'Minigun',
    ['weapon_railgun'] = 'Railgun',
    ['weapon_hominglauncher'] = 'HomingLauncher',

    
    ['weapon_grenade'] = 'Grenade',
    ['weapon_stickybomb'] = 'StickyBomb',
    ['weapon_molotov'] = 'Molotov',
    ['weapon_proxmine'] = 'ProximityMine',
    ['weapon_pipebomb'] = 'PipeBomb',
    ['weapon_smokegrenade'] = 'SmokeGrenade',
    ['weapon_bzgas'] = 'BZGas',
    ['weapon_ball'] = 'Ball',
    ['weapon_snowball'] = 'Snowball',
    ['weapon_flare'] = 'Flare',

    
    ['weapon_dagger'] = 'AntiqueCavalryDagger',
    ['weapon_bat'] = 'BaseballBat',
    ['weapon_bottle'] = 'BrokenBottle',
    ['weapon_crowbar'] = 'Crowbar',
    ['weapon_golfclub'] = 'GolfClub',
    ['weapon_hammer'] = 'Hammer',
    ['weapon_hatchet'] = 'Hatchet',
    ['weapon_knife'] = 'Knife',
    ['weapon_knuckle'] = 'KnuckleDuster',
    ['weapon_machete'] = 'Machete',
    ['weapon_switchblade'] = 'Switchblade',
    ['weapon_poolcue'] = 'PoolCue',
    ['weapon_wrench'] = 'PipeWrench',
    ['weapon_battleaxe'] = 'BattleAxe',

    
    ['weapon_flaregun'] = 'FlareGun',
    ['weapon_fireextinguisher'] = 'FireExtinguisher',
    ['weapon_petrolcan'] = 'JerryCan',
}



Config.DisplayNames['CARBINERIFLE'] = 'Carbine Rifle'
Config.DisplayNames['COMBATPISTOL'] = 'Combat Pistol'
Config.DisplayNames['SMG'] = 'SMG'
Config.DisplayNames['PISTOL'] = 'Pistol'
