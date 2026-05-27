


local DISCORD = {
    enabled   = true,

    
    guildId   = "1378183960215032000",

    
    token     = "",

    timeoutMs = 5000,

    debug = {
        allowAll  = false,        
        whitelist = {
            
            
            
        }
    }
}


local LOADOUT_PERMS = {
    ["SWAT - RESTRICTED"]       = { "1383518537628389406" },
    ["Supervisor - RESTRICTED"] = { "345678901234567890" },
    ["PubCop"]                   = {},   
    ["Police"]                   = { "456789012345678901" },
}


local function dbg(...) print("^3[az-armory]^7", ...) end


local function getIdentifier(src, prefix)
    for _, id in ipairs(GetPlayerIdentifiers(src)) do
        if id:sub(1, #prefix + 1) == (prefix .. ":") then return id end
    end
    return nil
end

local function getDiscordId(src)
    local did = getIdentifier(src, "discord")
    return did and did:sub(#"discord:" + 1) or nil
end

local function isWhitelistedDebug(src)
    local wl = DISCORD.debug and DISCORD.debug.whitelist or {}
    if not wl or #wl == 0 then return false end
    local ids = GetPlayerIdentifiers(src)
    for _, have in ipairs(ids) do
        for __, want in ipairs(wl) do
            if have == want then return true end
        end
    end
    return false
end

local function notifyErr(src, text)
    if Config and Config.NotifyErr then
        local data = Config.NotifyErr('armory_perm', text, true)
        TriggerClientEvent('ox_lib:notify', src, data)
    else
        TriggerClientEvent('chat:addMessage', src, { args = { '^1ARMORY', text } })
    end
end


local function maskToken(tok)
    tok = tostring(tok or "")
    if #tok <= 8 then return "(len="..#tok..")" end
    return tok:sub(1,8) .. "...(len="..#tok..")"
end

local function headerAuth()
    
    return "Bot " .. (DISCORD.token or "")
end


local function verifyDiscordToken()
    if not DISCORD.enabled then
        dbg("Discord check disabled.")
        return
    end
    if DISCORD.token == "" or DISCORD.token == "REPLACE_WITH_RAW_BOT_TOKEN" then
        dbg("^1Discord not configured: set DISCORD.token in server.lua (RAW token, no 'Bot ')^7")
        return
    end
    local headers = {
        ["Authorization"] = headerAuth(),
        ["Content-Type"]  = "application/json"
    }
    PerformHttpRequest("https://discord.com/api/v10/users/@me", function(status, body)
        if status == 200 then
            dbg(("Discord token OK; @me response length=%d"):format((body and #body) or 0))
        else
            dbg(("^1Discord token test failed (status %s).^7"):format(status))
            if status == 401 then
                dbg("^1401 Unauthorized:^7 check that:")
                dbg("  • Header uses EXACTLY 'Authorization: Bot <token>' (capital B).")
                dbg("  • DISCORD.token is RAW (no 'Bot ' inside), looks like: " .. maskToken(DISCORD.token))
                dbg("  • The token is valid (not revoked) and belongs to the bot in your guild.")
                dbg("  • In the Developer Portal, enable 'Server Members Intent' (Privileged Intents).")
            end
        end
    end, "GET", "", headers, { timeout = DISCORD.timeoutMs or 5000 })
end

CreateThread(verifyDiscordToken)


local roleCache = {}  
local CACHE_MS = 20 * 1000


local function fetchDiscordMemberRoles(discordId, cb)
    if not DISCORD.enabled then return cb(nil, "discord_disabled") end
    if DISCORD.token == "" or DISCORD.token == "REPLACE_WITH_RAW_BOT_TOKEN" then
        return cb(nil, "discord_not_configured")
    end

    
    local now = GetGameTimer()
    local ent = roleCache[discordId]
    if ent and (now - (ent.ts or 0)) < CACHE_MS then
        return cb(ent.roles or {}, nil)
    end

    local url = ("https://discord.com/api/v10/guilds/%s/members/%s"):format(DISCORD.guildId, discordId)
    local headers = {
        ["Authorization"] = headerAuth(), 
        ["Content-Type"]  = "application/json"
    }

    PerformHttpRequest(url, function(status, body)
        if status ~= 200 then
            if status == 401 then
                
                dbg(("^1Discord 401 when fetching roles for %s.^7 Header looks like 'Bot <token %s>'."):format(discordId, maskToken(DISCORD.token)))
            end
            return cb(nil, ("http_status_%s"):format(status))
        end
        local ok, decoded = pcall(json.decode, body or "{}")
        if not ok or type(decoded) ~= "table" then
            return cb(nil, "decode_failed")
        end
        roleCache[discordId] = { roles = decoded.roles or {}, ts = GetGameTimer() }
        cb(decoded.roles or {}, nil)
    end, "GET", "", headers, { timeout = DISCORD.timeoutMs or 5000 })
end


local function canUseLoadout(src, loadoutName, callback)
    
    if DISCORD.debug then
        if DISCORD.debug.allowAll or isWhitelistedDebug(src) then
            return callback(true, "debug")
        end
    end

    local needs = LOADOUT_PERMS[loadoutName]
    if not needs or #needs == 0 then
        return callback(true, "public")
    end

    if not DISCORD.enabled then
        return callback(false, "discord_disabled")
    end

    local discordId = getDiscordId(src)
    if not discordId then
        return callback(false, "no_discord_linked")
    end

    fetchDiscordMemberRoles(discordId, function(memberRoles, err)
        if err or not memberRoles then
            return callback(false, "discord_lookup_failed:" .. tostring(err))
        end
        local set = {}
        for _, r in ipairs(memberRoles) do set[r] = true end
        for _, requiredRole in ipairs(needs) do
            if set[requiredRole] then return callback(true, "role_match") end
        end
        callback(false, "missing_role")
    end)
end


RegisterNetEvent('az-armory:spawnLoadoutRequest', function(loadoutName)
    local src = source
    if type(loadoutName) ~= "string" or loadoutName == "" then
        return notifyErr(src, "Invalid loadout.")
    end

    canUseLoadout(src, loadoutName, function(allowed, reason)
        dbg(("perm %s src=%s => %s (%s)"):format(loadoutName, src, tostring(allowed), tostring(reason)))
        if not allowed then
            return notifyErr(src, "You are not permitted to use this loadout.")
        end
        TriggerClientEvent('armory:spawnLoadout', src, loadoutName)
    end)
end)


if lib and lib.callback then
    lib.callback.register('az-armory:getAllowedLoadouts', function(src, names)
        local result = {}; names = names or {}; if #names == 0 then return result end
        local done, total = 0, #names
        for _, nm in ipairs(names) do
            canUseLoadout(src, nm, function(ok) result[nm] = ok and true or false; done = done + 1 end)
        end
        local deadline = GetGameTimer() + 4000
        while done < total and GetGameTimer() < deadline do Wait(50) end
        return result
    end)
end
