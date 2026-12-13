local slashCommand = require('utils/slashCommand')

local durationFn = {
    seconds = function(d)
        return d
    end,
    minutes = function(d)
        return d * 60
    end,
    hours = function(d)
        return d * 3600
    end,
    days = function(d)
        return d * 86400
    end,
    weeks = function(d)
        return d * 604800
    end,
    years = function(d)
        return d * 31536000
    end,
}

local muteCommand =
    slashCommand('mute', 'Mutes a user for a certain amount of time')
        :addUserOption('user', 'user nickname', true)
        :addStrOption('reason', 'reason for being muted')
        :addIntOption('seconds', nil, nil, nil, 1, 59)
        :addIntOption('minutes', nil, nil, nil, 1, 59)
        :addIntOption('hours', nil, nil, nil, 1, 23)
        :addIntOption('days', nil, nil, nil, 1, 7)
        :addIntOption('weeks', nil, nil, nil, 1, 4)
        :addIntOption('years', nil, nil, nil, 1)

---@param user User
---@param reason string?
---@param seconds integer?
---@param minutes integer?
---@param hours integer?
---@param days integer?
---@param weeks integer?
---@param years integer?
return muteCommand:setCallback(
    function(
        interaction,
        user,
        reason,
        seconds,
        minutes,
        hours,
        days,
        weeks,
        years
    )
        if user.bot then
            return interaction:reply('You must choose a valid user.', true)
        end

        ---@type number
        local time = 0

        local message = string.format('Muting user %s for', user.mentionString)

        for name, value in pairs({
            seconds = seconds,
            minutes = minutes,
            hours = hours,
            days = days,
            weeks = weeks,
            years = years,
        }) do
            time = time + durationFn[name](value)

            message = message .. string.format(' `%d %s`', value, name)
        end

        if time == 0 then
            return interaction:reply(
                'Bad format, Usage: `/mute (user) (duration) (reason?)`',
                true
            )
        end

        interaction:reply(message)
        user:timeoutFor(time)
    end
)
