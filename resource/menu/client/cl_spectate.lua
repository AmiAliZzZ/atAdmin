--[[
for more info github.com/AmirALiZzZ
AmirALiZzZ
]]

if not TX_MENU_ENABLED then return end






local CONTROLS
if IS_FIVEM then
    CONTROLS = {
        next = 187,
        prev = 188,
        exit = 194,
    }
else
    CONTROLS = {
        next = 0x05CA7C52,
        prev = 0x6319DB71,
        exit = 0x156F7119,
    }
end



local spectatorReturnCoords

local isSpectateEnabled = false

local isInTransitionState = false

local storedTargetPed

local storedTargetPlayerId

local storedTargetServerId



local function calculateSpectatorCoords(coords)
    return vec3(coords.x, coords.y, coords.z - 15.0)
end



local function prepareSpectatorPed(enabled)
    local playerPed = PlayerPedId()
    FreezeEntityPosition(playerPed, enabled)
    SetEntityVisible(playerPed, not enabled, 0)

    if enabled then
        TaskLeaveAnyVehicle(playerPed, 0, 16)
    end
end





local function collisionTpCoordTransition(coords)
    debugPrint('Starting full collision teleport')


    if not IsScreenFadedOut() then DoScreenFadeOut(500) end
    while not IsScreenFadedOut() do Wait(5) end


    local playerPed = PlayerPedId()
    RequestCollisionAtCoord(coords.x, coords.y, coords.z)
    SetEntityCoords(playerPed, coords.x, coords.y, coords.z)
    local attempts = 0
    while not HasCollisionLoadedAroundEntity(playerPed) do
        Wait(5)
        attempts = attempts + 1
        if attempts > 1000 then
            debugPrint('Failed to load collisions')
            error()
        end
    end

    debugPrint('Collisions loaded, player teleported')
end


local function stopSpectating()
    debugPrint('Stopping spectate process init')
    isSpectateEnabled = false
    isInTransitionState = true


    DoScreenFadeOut(500)
    while not IsScreenFadedOut() do Wait(5) end


    NetworkSetInSpectatorMode(false, nil)
    if IS_FIVEM then
        SetMinimapInSpectatorMode(false, nil)
    end
    if spectatorReturnCoords then
        debugPrint('Returning spectator to original coords')
        if not pcall(collisionTpCoordTransition, spectatorReturnCoords) then
            debugPrint('collisionTpCoordTransition failed!')
        end
    else
        debugPrint('No spectator return coords saved')
    end
    prepareSpectatorPed(false)
    toggleShowPlayerIDs(false, false)


    storedTargetPed = nil
    storedTargetPlayerId = nil
    storedTargetServerId = nil
    spectatorReturnCoords = nil


    DoScreenFadeIn(500)
    while IsScreenFadingIn() do Wait(5) end
    isInTransitionState = false


    TriggerServerEvent('txsv:req:spectate:end')
end




local function createSpectatorTeleportThread()
    debugPrint('Starting teleport follower thread')
    CreateThread(function()
        local initialTargetServerid = storedTargetServerId
        while isSpectateEnabled and storedTargetServerId == initialTargetServerid do

            if not DoesEntityExist(storedTargetPed) then
                local newPed = GetPlayerPed(storedTargetPlayerId)
                if newPed > 0 then
                    if newPed ~= storedTargetPed then
                        debugPrint(("Spectated target ped (%s) updated to %s"):format(storedTargetPlayerId, newPed))
                    end
                    storedTargetPed = newPed
                else
                    sendSnackbarMessage('error', 'nui_menu.player_modal.actions.interaction.notifications.spectate_failed', true)
                    debugPrint(("Spectated player (%s) no longer exists, ending spectate..."):format(storedTargetPlayerId))
                    stopSpectating()
                    break
                end
            end


            local newSpectateCoords = calculateSpectatorCoords(GetEntityCoords(storedTargetPed))
            SetEntityCoords(PlayerPedId(), newSpectateCoords.x, newSpectateCoords.y, newSpectateCoords.z, 0, 0, 0, false)

            Wait(500)
        end
    end)
end




local function handleSpecCycle(isNext)


    if isMenuVisible or IsPauseMenuActive() or not isSpectateEnabled then
        return
    end
    if isInTransitionState then
        return debugPrint('Currently in transition moment, cannot change target')
    end
    if storedTargetServerId == nil then
        return debugPrint('Cannot cycle prev/next player because current one is not saved')
    end
    debugPrint(('Cycling spectate from target: %s, isNext: %s'):format(
        tostring(storedTargetServerId),
        tostring(isNext)
    ))
    TriggerServerEvent('txsv:req:spectate:cycle', storedTargetServerId, isNext)
end


local keysTable = {
    {'Exit Spectate', CONTROLS.exit},
    {'Previous Player', CONTROLS.prev},
    {'Next Player', CONTROLS.next},
}
local redmInstructionGroup, redmPromptTitle


local function fivemCheckControls()
    if IsControlJustPressed(0, CONTROLS.next) then
        handleSpecCycle(true)
    end
    if IsControlJustPressed(0, CONTROLS.prev) then
        handleSpecCycle(false)
    end
    if IsControlJustPressed(0, CONTROLS.exit) then
        stopSpectating()
    end
end


local function redmCheckControls()
    if PromptIsJustPressed(redmInstructionGroup.prompts['Next Player']) then
        handleSpecCycle(true)
    end
    if PromptIsJustPressed(redmInstructionGroup.prompts['Previous Player']) then
        handleSpecCycle(false)
    end
    if PromptIsJustPressed(redmInstructionGroup.prompts['Exit Spectate']) then
        debugPrint('exit spectate button pressed')
        stopSpectating()
    end
end
local checkControlsFunc = IS_FIVEM and fivemCheckControls or redmCheckControls



local function createInstructionalThreads()
    debugPrint('Starting instructional buttons thread')

    CreateThread(function()
        local fivemScaleform = IS_FIVEM and makeFivemInstructionalScaleform(keysTable)
        while isSpectateEnabled do
            if IS_FIVEM then
                DrawScaleformMovieFullscreen(fivemScaleform, 255, 255, 255, 255, 0)
            else
                PromptSetActiveGroupThisFrame(redmInstructionGroup.groupId, redmPromptTitle, 1, 0, 0, 0)
            end
            Wait(0)
        end


        if IS_FIVEM then
            SetScaleformMovieAsNoLongerNeeded()
        end
        debugPrint('Finished drawer thread')
    end)


    CreateThread(function()
        while isSpectateEnabled do
            if not isMenuVisible then
                checkControlsFunc()
            end
            Wait(5)
        end

        debugPrint('Finished buttons checker thread')
    end)
end



RegisterSecureNuiCallback('spectatePlayer', function(data, cb)
    TriggerServerEvent('txsv:req:spectate:start', tonumber(data.id))
    cb({})
end)



RegisterNetEvent('txcl:spectate:cycleFailed', function()
    sendSnackbarMessage('error', 'nui_menu.player_modal.actions.interaction.notifications.spectate_cycle_failed', true)
end)


RegisterNetEvent('txcl:spectate:start', function(targetServerId, targetCoords)
    if IS_REDM then
        redmPromptTitle = CreateVarString(10, 'LITERAL_STRING', 'Spectate')
        redmInstructionGroup = makeRedmInstructionalGroup(keysTable)
    end

    if isInTransitionState then
        stopSpectating()
        error('Spectate request received while in transition state')
    end


    if targetServerId == GetPlayerServerId(PlayerId()) then
        return sendSnackbarMessage('error', 'nui_menu.player_modal.actions.interaction.notifications.spectate_yourself', true)
    end


    isInTransitionState = true



    storedTargetPed = nil
    storedTargetPlayerId = nil
    storedTargetServerId = nil


    if spectatorReturnCoords == nil then
        local spectatorPed = PlayerPedId()
        spectatorReturnCoords = GetEntityCoords(spectatorPed)
    end
    prepareSpectatorPed(true)


    debugPrint(('Targets coords = x: %f, y: %f, z: %f'):format(targetCoords.x, targetCoords.y, targetCoords.z))
    local coordsUnderTarget = calculateSpectatorCoords(targetCoords)
    if not pcall(collisionTpCoordTransition, coordsUnderTarget) then
        debugPrint('collisionTpCoordTransition failed!')
        stopSpectating()
        return
    end



    local targetResolveAttempts = 0
    local resolvedPlayerId = -1
    local resolvedPed = 0
    while (resolvedPlayerId <= 0 or resolvedPed <= 0) and targetResolveAttempts < 300 do
        targetResolveAttempts = targetResolveAttempts + 1
        resolvedPlayerId = GetPlayerFromServerId(targetServerId)
        resolvedPed = GetPlayerPed(resolvedPlayerId)
        Wait(50)
    end


    if (resolvedPlayerId <= 0 or resolvedPed <= 0) then
        debugPrint('Failed to resolve target PlayerId or Ped')

        if not pcall(collisionTpCoordTransition, spectatorReturnCoords) then
            debugPrint('collisionTpCoordTransition failed!')
        end
        prepareSpectatorPed(false)

        DoScreenFadeIn(500)
        while IsScreenFadedOut() do Wait(5) end

        isInTransitionState = false
        spectatorReturnCoords = nil
        return sendSnackbarMessage('error', 'nui_menu.player_modal.actions.interaction.notifications.spectate_failed', true)
    end


    debugPrint('Resolved target player ped: ' .. tostring(resolvedPed))
    storedTargetPed = resolvedPed
    storedTargetPlayerId = resolvedPlayerId
    storedTargetServerId = targetServerId


    NetworkSetInSpectatorMode(true, resolvedPed)
    if IS_FIVEM then
        SetMinimapInSpectatorMode(true, resolvedPed)
    end
    debugPrint(('Set spectate to true for resolvedPed (%s)'):format(resolvedPed))

    isSpectateEnabled = true
    isInTransitionState = false
    toggleShowPlayerIDs(true, false)
    createSpectatorTeleportThread()
    createInstructionalThreads()


    DoScreenFadeIn(500)
    while IsScreenFadedOut() do Wait(5) end
end)
