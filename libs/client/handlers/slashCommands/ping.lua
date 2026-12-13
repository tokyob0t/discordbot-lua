local slashCommand = require('utils/slashCommand')

return slashCommand('ping', 'replies with \'Pong!\''):setCallback(
    function(interaction)
        interaction:reply('Pong!', true)
    end
)
