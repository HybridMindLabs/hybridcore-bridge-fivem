--[[
    HybridCore — Game-Server Bridge (FiveM)

    Polls the HybridCore site for queued commands (vote/store/giveaway rewards,
    bans, …) and runs them on the server, then acknowledges the executed ones.

    Protocol (bearer token "hcb_..."):
      POST {base}/api/bridge/poll  -> { "commands": [ { "id": 12, "command": "..." } ] }
      POST {base}/api/bridge/ack   <- { "ids": [ 12 ] }

    Author:  HybridMind Labs
    License: Proprietary
]]

local function log(msg)
    print('[HybridCore] ' .. msg)
end

local function debug(msg)
    if Config.Debug then log(msg) end
end

local function baseUrl()
    return (Config.BaseUrl or ''):gsub('/+$', '')
end

local function headers()
    return {
        ['Authorization'] = 'Bearer ' .. tostring(Config.Token),
        ['Content-Type'] = 'application/json',
        ['Accept'] = 'application/json',
        ['X-Requested-With'] = 'XMLHttpRequest',
    }
end

local function isConfigured()
    return type(Config.Token) == 'string'
        and Config.Token ~= 'none'
        and Config.Token:sub(1, 4) == 'hcb_'
end

-- Confirm the commands we executed so the site marks them delivered.
local function ack(ids)
    PerformHttpRequest(baseUrl() .. '/api/bridge/ack', function(code)
        debug('Ack HTTP ' .. tostring(code))
    end, 'POST', json.encode({ ids = ids }), headers())
end

-- Pull the next batch, run each command, then ack.
local function poll()
    if not isConfigured() then return end

    PerformHttpRequest(baseUrl() .. '/api/bridge/poll', function(code, body)
        if code == 401 then
            log('Bridge token rejected (401). Check config.lua.')
            return
        end
        if code ~= 200 or not body or body == '' then
            debug('Poll HTTP ' .. tostring(code))
            return
        end

        local ok, data = pcall(json.decode, body)
        if not ok or type(data) ~= 'table' or type(data.commands) ~= 'table' then
            debug('Invalid JSON in poll response.')
            return
        end

        local ids = {}
        for _, item in ipairs(data.commands) do
            if item.id and item.command and item.command ~= '' then
                ExecuteCommand(item.command)
                ids[#ids + 1] = item.id
                debug(('Exec #%s: %s'):format(item.id, item.command))
            end
        end

        if #ids > 0 then
            ack(ids)
            log(('Executed %d command(s).'):format(#ids))
        end
    end, 'POST', '', headers())
end

-- Manual poll from the server console: hcbridge_poll
RegisterCommand('hcbridge_poll', function(source)
    if source ~= 0 then return end -- console only
    if not isConfigured() then
        print('[HybridCore] Not configured — set Config.Token first.')
        return
    end
    poll()
    print('[HybridCore] Poll requested.')
end, true)

-- Poll loop.
CreateThread(function()
    Wait(2000) -- let the server settle

    if not isConfigured() then
        log('Bridge disabled: set a valid Config.Token (starts with hcb_) in config.lua')
        return
    end

    local interval = math.max(2, tonumber(Config.PollInterval) or 5) * 1000
    log(('Polling %s every %dms.'):format(baseUrl(), interval))

    while true do
        poll()
        Wait(interval)
    end
end)
