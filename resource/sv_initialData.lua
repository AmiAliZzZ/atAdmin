--[[
for more info github.com/AmirALiZzZ
AmirALiZzZ
]]

local function logError(x)
    txPrint("^1" .. x)
end



local CLEANUP_INTERVAL = 60 * 1000
local MAX_AGE = 5 * 60 * 1000
local initialDataCache = {}

local function cacheData(data)
    data.ts = GetGameTimer()
    initialDataCache[data.netId] = data
end

local function popData(netId)
    if not initialDataCache[netId] then return nil end
    local data = initialDataCache[netId]
    initialDataCache[netId] = nil
    return data
end

CreateThread(function()
    while true do
        local now = GetGameTimer()
        for netId, data in pairs(initialDataCache) do
            if now - data.ts > MAX_AGE then
                initialDataCache[netId] = nil
            end
        end

        Wait(CLEANUP_INTERVAL)
    end
end)



local function useInitData(data)
    if not data then return end
    if data.pendingWarn ~= nil then
        TX_EVENT_HANDLERS.playerWarned({
            author = data.pendingWarn.author,
            reason = data.pendingWarn.reason,
            actionId = data.pendingWarn.actionId,
            targetNetId = data.pendingWarn.targetNetId,
            targetIds = data.pendingWarn.targetIds,
            targetName = data.pendingWarn.targetName,
        }, false)
    end
end

RegisterCommand('txaInitialData', function(source, args)

    if type(args[1]) ~= 'string' then
        return logError('Invalid arguments for txaEvent')
    end

    if source ~= 0 or GetInvokingResource() ~= nil then return end


    local initialData = json.decode(unDeQuote(args[1]))
    if not initialData or type(initialData.netId) ~= 'number' then
        return logError('Invalid arguments for txaEvent: ' .. args[1])
    end
    cacheData(initialData)
    CancelEvent()
end, true)




RegisterNetEvent('txsv:startedWalking', function()
    useInitData(popData(tonumber(source)))
end)
