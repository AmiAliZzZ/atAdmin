--[[
for more info github.com/AmirALiZzZ
AmirALiZzZ
]]

if not TX_SERVER_MODE then return end

if not TX_MENU_ENABLED then return end







RegisterNetEvent('txsv:req:tpToPlayer', function(tgtId)
  local src = source

  if type(tgtId) ~= 'number' then
    return
  end

  local allow = PlayerHasTxPermission(src, 'players.teleport')
  local data = { x = nil, y = nil, z = nil, target = tgtId }


  if allow then

    local tgtBucket = GetPlayerRoutingBucket(tgtId)
    local srcBucket = GetPlayerRoutingBucket(src)



    if tgtBucket ~= srcBucket then
      SetPlayerRoutingBucket(src, tgtBucket)
    end


    local ped = GetPlayerPed(tgtId)
    if ped then
      local coords = GetEntityCoords(ped)
      data.x = coords[1]
      data.y = coords[2]
      data.z = coords[3]
      TriggerClientEvent('txcl:tpToCoords', src, data.x, data.y, data.z)
    end
  end

  TriggerEvent('txsv:logger:menuEvent', src, 'teleportPlayer', allow, data)
end)

RegisterNetEvent('txsv:req:bringPlayer', function(id)
  local src = source
  if type(id) ~= 'number' then
    return
  end
  local allow = PlayerHasTxPermission(src, 'players.teleport')
  if allow then

    local ped = GetPlayerPed(id)
    if ped then
      local coords = GetEntityCoords(GetPlayerPed(src))
      TriggerClientEvent('txcl:tpToCoords', id, coords[1], coords[2], coords[3])
    end
  end
  TriggerEvent('txsv:logger:menuEvent', src, 'summonPlayer', allow, id)
end)
