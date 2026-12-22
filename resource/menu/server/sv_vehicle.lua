--[[
for more info github.com/AmirALiZzZ
AmirALiZzZ
]]

if not TX_SERVER_MODE then return end

if not TX_MENU_ENABLED then return end






RegisterNetEvent('txsv:req:vehicle:fix', function()
  local src = source
  local allow = PlayerHasTxPermission(src, 'menu.vehicle')
  TriggerEvent('txsv:logger:menuEvent', src, 'vehicleRepair', allow)
  if allow then
    TriggerClientEvent('txcl:vehicle:fix', src)
  end
end)

RegisterNetEvent('txsv:req:vehicle:boost', function()
  local src = source
  local allow = PlayerHasTxPermission(src, 'menu.vehicle')
  TriggerEvent('txsv:logger:menuEvent', src, 'vehicleBoost', allow)
  if allow then
    TriggerClientEvent('txcl:vehicle:boost', src)
  end
end)



RegisterNetEvent('txsv:req:vehicle:spawn:redm', function(model)
  if not IS_REDM then return end
  local src = source
  if type(model) ~= 'string' then return end
  local allow = PlayerHasTxPermission(src, 'menu.vehicle')
  TriggerEvent('txsv:logger:menuEvent', src, 'spawnVehicle', allow, model)
  if allow then
    TriggerClientEvent('txcl:vehicle:spawn:redm', src, model)
  end
end)




RegisterNetEvent('txsv:req:vehicle:spawn:fivem', function(model, modelType)
  if not IS_FIVEM then return end
  local src = source
  if type(model) ~= 'string' then return end
  if type(modelType) ~= 'string' then return end


  local allow = PlayerHasTxPermission(src, 'menu.vehicle')
  TriggerEvent('txsv:logger:menuEvent', src, 'spawnVehicle', allow, model)
  if not allow then return end


  local ped = GetPlayerPed(src)
  local coords = GetEntityCoords(ped)
  local heading = GetEntityHeading(ped)
  local sourceBucket = GetPlayerRoutingBucket(src)


  local seatsToPlace = {}
  local oldVeh = GetVehiclePedIsIn(ped, false)
  local oldVehVelocity
  if oldVeh and oldVeh > 0 then
    oldVehVelocity = GetEntityVelocity(oldVeh)


    for i = 6, -1, -1 do
      local pedInSeat = GetPedInVehicleSeat(oldVeh, i)
      if pedInSeat > 0 then
        seatsToPlace[i] = pedInSeat
      end
    end
    DeleteEntity(oldVeh)
  else
    seatsToPlace[-1] = ped
  end


  local newVeh = CreateVehicleServerSetter(model, modelType, coords.x, coords.y, coords.z, heading)
  local attemptsCounter = 0
  local attemptsLimit = 400
  while not DoesEntityExist(newVeh) do
    Wait(5)
    attemptsCounter = attemptsCounter + 1
    if attemptsCounter > attemptsLimit then
      return debugPrint('Failed to spawn vehicle entity')
    end
  end
  SetEntityRoutingBucket(newVeh, sourceBucket)
  SetEntityVelocity(newVeh, oldVehVelocity)

  local vehNetId = NetworkGetNetworkIdFromEntity(newVeh)
  debugPrint(string.format(
    "spawn vehicle (src=^3%d^0, model=^4%s^0, modelType=^4%s^0, vehNetId=^3%s^0)",
    src, model, modelType, vehNetId
  ))



  local players = GetPlayers()
  local pedNetIdMap = {}
  for _, id in pairs(players) do
    local pedId = GetPlayerPed(id)
    pedNetIdMap[pedId] = id
  end

  for seatIndex, seatPed in pairs(seatsToPlace) do
    local targetSrc = pedNetIdMap[seatPed]
    if type(targetSrc) == 'string' then
      debugPrint(("setting netid %d (ped %d) into seat index %d"):format(targetSrc, seatPed, seatIndex))
      TriggerClientEvent('txcl:seatInVehicle', targetSrc, vehNetId, seatIndex, oldVehVelocity)
    end
  end
end)



RegisterNetEvent('txsv:req:vehicle:delete', function(vehNetId)
  local src = source
  local allow = PlayerHasTxPermission(src, 'menu.vehicle')
  TriggerEvent('txsv:logger:menuEvent', src, 'deleteVehicle', allow)
  if allow then
    local vehicle = NetworkGetEntityFromNetworkId(vehNetId)
    DeleteEntity(vehicle)
  end
end)
