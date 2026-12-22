--[[
for more info github.com/AmirALiZzZ
AmirALiZzZ
]]

if not TX_MENU_ENABLED then return end





local PTFX_DICT, PTFX_ASSET, PTFX_SCALE, PTFX_DURATION, PTFX_AUDIONAME, PTFX_AUDIOREF, LOOP_AMOUNT, LOOP_DELAY
if IS_FIVEM then
    PTFX_DICT = 'core'
    PTFX_ASSET = 'ent_dst_elec_fire_sp'
    PTFX_SCALE = 1.75
    PTFX_DURATION = 1500
    PTFX_AUDIONAME = 'ent_amb_elec_crackle'
    PTFX_AUDIOREF = 0
    LOOP_AMOUNT = 7
    LOOP_DELAY = 75
else
    PTFX_DICT = 'core'
    PTFX_ASSET = 'fire_wrecked_hot_air_balloon'
    PTFX_SCALE = 1.5
    PTFX_DURATION = 1250
    PTFX_AUDIONAME = 'Man_On_Fire'
    PTFX_AUDIOREF = 'REKR_Dispute_Sounds'
    LOOP_AMOUNT = 1
    LOOP_DELAY = 0
end


local function playPtfxSoundFivem(index, tgtPedId, isSelf)



    PlaySoundFromEntity(
        -1,
        PTFX_AUDIONAME,
        tgtPedId,
        PTFX_AUDIOREF,
        false,
        0
    )
end

local function playPtfxSoundRedm(index, tgtPedId, isSelf)


































end

local playPtfxSound = IS_FIVEM and playPtfxSoundFivem or playPtfxSoundRedm


function CreatePlayerModePtfxLoop(tgtPedId, isSelf)
    CreateThread(function()
        if tgtPedId <= 0 or tgtPedId == nil then return end
        RequestNamedPtfxAsset(PTFX_DICT)


        while not HasNamedPtfxAssetLoaded(PTFX_DICT) do
            Wait(5)
        end

        local particleTbl = {}
        for i = 0, LOOP_AMOUNT do
            UseParticleFxAsset(PTFX_DICT)
            playPtfxSound(i, tgtPedId, isSelf)
            local partiResult = StartParticleFxLoopedOnEntity(
                PTFX_ASSET,
                tgtPedId,
                0.0, 0.0, 0.0,
                0.0, 0.0, 0.0,
                PTFX_SCALE,
                false, false, false
            )
            particleTbl[#particleTbl + 1] = partiResult
            Wait(LOOP_DELAY)
        end

        Wait(PTFX_DURATION)
        for _, parti in ipairs(particleTbl) do
            StopParticleFxLooped(parti, true)
        end
        RemoveNamedPtfxAsset(PTFX_DICT)
    end)
end



















RegisterNetEvent('txcl:showPtfx', function(tgtSrc)
    debugPrint('Syncing particle effect for target netId', tgtSrc)
    local tgtPlayer = GetPlayerFromServerId(tgtSrc)
    if tgtPlayer == -1 then return end
    CreatePlayerModePtfxLoop(GetPlayerPed(tgtPlayer), false)
end)
