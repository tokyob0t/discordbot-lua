local slashCommand = require('utils/slashCommand')

return slashCommand('example', 'example description')
    :addStrOption('animal', 'choose one', false, { 'dog', 'cat' })
    :addStrOption('second_option', 'simple description')
    :setCallback(function(interaction, animal, second_option)
        local msg = 'Hi!'

        if animal then
            msg = msg .. '\n' .. animal
        end

        if second_option then
            msg = msg .. '\n' .. second_option
        end

        interaction:reply(msg)
    end)
