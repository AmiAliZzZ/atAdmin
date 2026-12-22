--[[
for more info github.com/AmirALiZzZ
AmirALiZzZ
]]

if not TX_MENU_ENABLED then return end






local tonumber = tonumber
local tostring = tostring
local floor = math.floor


LOCAL_PLAYERLIST = {}
local requirePlayerNames = false
local vTypeMap = {
    ["0"] = "walking",
    ["1"] = "driving",
    ["2"] = "biking",
    ["3"] = "boating",
    ["4"] = "flying",
    ["5"] = "flying",
    ["6"] = "boating",
    ["7"] = "driving",
    ["8"] = "driving",
}




function sendReactPlayerlist()
    local upload = {}
    for pids, playerData in pairs(LOCAL_PLAYERLIST) do
        upload[#upload + 1] = {
            id = tonumber(pids),
            name = playerData.name or "unknown",
            health = playerData.health,
            dist = playerData.dist,
            vType = playerData.vType,
            admin = playerData.admin
        }
    end



    sendMenuMessage('setPlayerList', upload)
end




RegisterNetEvent('txcl:plist:setInitial', function(payload)



    LOCAL_PLAYERLIST = {}
    for _, playerData in pairs(payload) do
        local pids = tostring(playerData[1])
        LOCAL_PLAYERLIST[pids] = {
            name = playerData[2],
            health = 0,
            dist = -1,
            vType = "unknown",
            admin = false
        }
    end



    sendReactPlayerlist()
end)





RegisterNetEvent('txcl:plist:setDetailed', function(players, admins)



    local myID = GetPlayerServerId(PlayerId())
    local myPed = PlayerPedId()
    local myCoords = GetEntityCoords(myPed)

    for _, playerData in pairs(players) do
        local pid = playerData[1]
        local pidStr = tostring(playerData[1])
        local localPlayer = LOCAL_PLAYERLIST[pidStr]

        if localPlayer == nil then
            debugPrint("Playerlist: received detailed info for player "..pidStr.." not present in local playerlist")
            requirePlayerNames = true
            LOCAL_PLAYERLIST[pidStr] = {
                name = "unknown",
                health = playerData[2],
                vType = vTypeMap[tostring(playerData[3])] or "unknown",
                admin = false
            }
        else
            LOCAL_PLAYERLIST[pidStr].health = playerData[2]
            LOCAL_PLAYERLIST[pidStr].vType = vTypeMap[tostring(playerData[3])] or "unknown"

            if playerData[6] then
                LOCAL_PLAYERLIST[pidStr].name = playerData[6]
            end
        end


        LOCAL_PLAYERLIST[pidStr].inLastUpdate = true



        if pid == myID then
            LOCAL_PLAYERLIST[pidStr].dist = 0
            if IS_REDM then
                LOCAL_PLAYERLIST[pidStr].health = GetPedHealthPercent(myPed)
            end
        else

            if playerData[4] == nil or playerData[5] == nil then
                LOCAL_PLAYERLIST[pidStr].dist = -1
            else
                local remoteCoords = vector3(playerData[4], playerData[5], myCoords.z)
                LOCAL_PLAYERLIST[pidStr].dist = floor(#(myCoords - remoteCoords))
            end


            if IS_REDM then
                local remotePlayer = GetPlayerFromServerId(pid)
                if remotePlayer == -1 then
                    LOCAL_PLAYERLIST[pidStr].health = -1
                else
                    local remotePed = GetPlayerPed(remotePlayer)
                    LOCAL_PLAYERLIST[pidStr].health = GetPedHealthPercent(remotePed)
                end
            end
        end
    end


    for playerID, playerData in pairs(LOCAL_PLAYERLIST) do
        if playerData.inLastUpdate == true then
            playerData.inLastUpdate = false
        else
            debugPrint("Playerlist: did not receive detailed info for player "..playerID.." present in local playerlist")
            LOCAL_PLAYERLIST[playerID] = nil
        end
    end


    for _, adminID in pairs(admins) do
        local id = tostring(adminID)
        if LOCAL_PLAYERLIST[id] ~= nil then
            LOCAL_PLAYERLIST[id].admin = true
        end
    end




    sendReactPlayerlist()
end)




RegisterNetEvent('txcl:plist:updatePlayer', function(id, data)
    local pids = tostring(id)
    if data == false then
        debugPrint("^2txcl:plist:updatePlayer: ^3"..id.."^2 disconnected")
        LOCAL_PLAYERLIST[pids] = nil
    else
        debugPrint("^2txcl:plist:updatePlayer: ^3"..id.."^2 connected")
        LOCAL_PLAYERLIST[pids] = {
            name = data,
            health = 0,
            dist = -1,
            vType = "unknown",
            admin = false
        }
    end
    sendReactPlayerlist()
end)



RegisterSecureNuiCallback('signalPlayersPageOpen', function(_, cb)
    TriggerServerEvent('txsv:req:plist:getDetailed', requirePlayerNames)
    requirePlayerNames = false
    cb({})
end)











