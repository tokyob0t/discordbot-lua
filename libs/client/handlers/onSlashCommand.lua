local registered_commands = require('client/handlers/slashCommands')

---@param interaction Interaction
return function(client, interaction, command, args)
    local ccommand = table.find(registered_commands, function(ccommand)
        return ccommand.name == command.name
    end)

    if ccommand == nil then
        client:info(string.format('Command not found %q', command.name))
        return interaction:reply('Unknown Command!', true)
    end

    client:info(string.format('Command invoked %q', command.name))
    ccommand:invoke(interaction, ccommand:unpackArgs(args))
end
