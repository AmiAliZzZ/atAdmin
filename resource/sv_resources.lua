--[[
for more info github.com/AmirALiZzZ
AmirALiZzZ
]]

if not TX_SERVER_MODE then return end






local function reportResourceEvent(event, resource)

    PrintStructuredTrace(json.encode({
        type = 'txAdminResourceEvent',
        event = event,
        resource = resource
    }))
end




AddEventHandler('onResourceStarting', function(resource)
    reportResourceEvent('onResourceStarting', resource)
end)


AddEventHandler('onResourceStart', function(resource)
    reportResourceEvent('onResourceStart', resource)
end)


AddEventHandler('onServerResourceStart', function(resource)
    reportResourceEvent('onServerResourceStart', resource)
end)


AddEventHandler('onResourceListRefresh', function(resource)
    reportResourceEvent('onResourceListRefresh', resource)
end)


AddEventHandler('onResourceStop', function(resource)
    reportResourceEvent('onResourceStop', resource)
end)


AddEventHandler('onServerResourceStop', function(resource)
    reportResourceEvent('onServerResourceStop', resource)
end)





