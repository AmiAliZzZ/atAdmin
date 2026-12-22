--[[
for more info github.com/AmirALiZzZ
AmirALiZzZ
]]

if not TX_SERVER_MODE then return end

if not TX_MENU_ENABLED then return end



local function handleSpectatePlayer(targetId)
  local src = source

  if type(targetId) ~= 'string' and type(targetId) ~= 'number' then
    return
  end
  targetId = tonumber(targetId)

  local allow = PlayerHasTxPermission(src, 'players.spectate')

  if allow then
    local targetPed = GetPlayerPed(targetId)

    if not targetPed then
      return
    end

    local targetBucket = GetPlayerRoutingBucket(targetId)
    local srcBucket = GetPlayerRoutingBucket(src)
    local sourcePlayerStateBag = Player(src).state
    if srcBucket ~= targetBucket then
      debugPrint(('Target and source buckets differ | src: %s, bkt: %i | tgt: %s, bkt: %i'):format(src, srcBucket, targetId, targetBucket))

      if sourcePlayerStateBag.__spectateReturnBucket == nil then
        sourcePlayerStateBag.__spectateReturnBucket = srcBucket
      end
      SetPlayerRoutingBucket(src, targetBucket)
    end

    TriggerClientEvent('txcl:spectate:start', src, targetId, GetEntityCoords(targetPed))
  end
  TriggerEvent('txsv:logger:menuEvent', src, 'spectatePlayer', allow, targetId)
end

RegisterNetEvent('txsv:req:spectate:start', handleSpectatePlayer)





RegisterNetEvent('txsv:req:spectate:cycle', function(currentTargetId, isNextPlayer)
  local src = source

  local onlinePlayers = GetPlayers()

  if #onlinePlayers <= 2 then
    return TriggerClientEvent('txcl:spectate:cycleFailed', src)
  end


  local sourceIndex = tableIndexOf(onlinePlayers, tostring(src))
  table.remove(onlinePlayers, sourceIndex)


  local nextTargetId
  local currentTargetServerIndex = tableIndexOf(onlinePlayers, tostring(currentTargetId))
  if currentTargetServerIndex < 0 then
    debugPrint('Current spectate target id not found for online players, resetting to onlinePlayers[1]')
    nextTargetId = onlinePlayers[1]

  else
    if isNextPlayer then
      nextTargetId = onlinePlayers[currentTargetServerIndex + 1] or onlinePlayers[1]
    else
      nextTargetId = onlinePlayers[currentTargetServerIndex - 1] or onlinePlayers[#onlinePlayers]
    end
  end


  debugPrint(('Cycling to %s player | src: %s, curTgtId: %s, nextTgtId: %s'):format(
    isNextPlayer and 'next' or 'prev',
    src,
    currentTargetId,
    nextTargetId
  ))
  handleSpectatePlayer(nextTargetId)
end)

RegisterNetEvent('txsv:req:spectate:end', function()
  local src = source
  local allow = PlayerHasTxPermission(src, 'players.spectate')
  if allow then
    local sourcePlayerStateBag = Player(src).state


    local prevRoutBucket = sourcePlayerStateBag.__spectateReturnBucket


    if prevRoutBucket then
      SetPlayerRoutingBucket(src, prevRoutBucket)
      sourcePlayerStateBag.__spectateReturnBucket = nil
    end
  end
end)
