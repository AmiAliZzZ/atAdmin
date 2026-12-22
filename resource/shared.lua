--[[
for more info github.com/AmirALiZzZ
AmirALiZzZ
]]




function GetConvarBool(cvName, defaultConvarValue)
  if not cvName then
    return false
  elseif defaultConvarValue then
    return (GetConvar(cvName, 'true') == 'true')
  else
    return (GetConvar(cvName, 'false') == 'true')
  end
end





















local envName = GetGameName()
if envName == 'fxserver' then
  local gameConvar = GetConvar('gamename', 'gta5')
  GAME_NAME = gameConvar == 'gta5' and 'fivem' or 'redm'
else
  GAME_NAME = envName
end
IS_FIVEM = GAME_NAME == 'fivem'
IS_REDM = GAME_NAME == 'redm'



TX_SERVER_MODE = GetConvarBool('txAdminServerMode')


TX_MENU_ENABLED = GetConvarBool('txAdmin-menuEnabled')




TX_DEBUG_MODE = GetConvarBool('txAdmin-debugMode')



function txPrint(...)
  local args = {...}
  local appendedStr = ''
  for _, v in ipairs(args) do
    appendedStr = appendedStr .. ' ' .. (type(v)=="table" and json.encode(v) or tostring(v))
  end
  local msgTemplate = '^5[txAdmin]^0%s^0'
  local msg = msgTemplate:format(appendedStr)
  print(msg)
end


function debugPrint(...)
  if TX_DEBUG_MODE then
    txPrint(...)
  end
end






function tableIndexOf(tgtTable, value)
  for i=1, #tgtTable do
    debugPrint(('tgtTableVal: %s, value: %s'):format(tgtTable[i], value))
    if tgtTable[i] == value then
      return i
    end
  end
  return -1
end





function GetPedHealthPercent(ped)
  return math.floor((GetEntityHealth(ped) / GetEntityMaxHealth(ped)) * 100)
end
