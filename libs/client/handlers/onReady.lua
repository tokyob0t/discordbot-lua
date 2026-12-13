local slashCommands = require('client/handlers/slashCommands')

return function(client)
    client:info(string.format('Logged in as %s', client.user.name))

    -- remove default commands
    for command in pairs(client:getGlobalApplicationCommands()) do
        client:deleteGlobalApplicationCommand(command)
    end

    -- append ours
    for _, command in pairs(slashCommands) do
        client:createGlobalApplicationCommand(command:toPayload())
    end

    -- get successfully registered commands
    local count = #client:getGlobalApplicationCommands()

    client:info(string.format('Loaded across %d commands', count))

    return client:info('Ready!')
end
