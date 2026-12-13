local errors = require('utils/errors')
local slashCommand = require('utils/slashCommand')

local DISCORD_FETCH_LIMIT = 100
local MAX_MESSAGE_AGE = 14 * 24 * 60 * 60
local MANAGE_MESSAGES = 'manageMessages'

---@param channel GuildTextChannel
---@param count integer
---@param userId string?
---@return string[]? ids
---@return integer stale
---@return string? err
local function collectMessages(channel, count, userId)
    local cache, err = channel:getMessages(DISCORD_FETCH_LIMIT)

    if not cache then
        return nil, 0, err
    end

    local cutoff = os.time() - MAX_MESSAGE_AGE
    local candidates, stale = {}, 0

    for message in cache:iter() do
        if message.createdAt < cutoff then
            stale = stale + 1
        elseif not userId or message.author.id == userId then
            candidates[#candidates + 1] = message
        end
    end

    table.sort(candidates, function(a, b)
        return a.createdAt > b.createdAt
    end)

    local ids = {}

    for index = 1, math.min(count, #candidates) do
        ids[index] = candidates[index].id
    end

    return ids, stale
end

local clearCommand = slashCommand(
        'clear',
        'Bulk deletes recent messages in this channel (optionally one user only)'
    )
    :addIntOption('count', 'Messages to delete (1-100)', true, nil, 1, 100)
    :addUserOption('user', 'Only delete messages sent by this user')
    :setCallback(function(interaction, count, user)
        local member, channel = interaction.member, interaction.channel

        if not member or not channel then
            return interaction:reply(errors.guildOnly, true)
        end

        if not channel.bulkDelete then
            return interaction:reply(errors.unsupportedChannel, true)
        end

        if not member:hasPermission(channel, MANAGE_MESSAGES) then
            return interaction:reply(
                errors.missingPermission:format(MANAGE_MESSAGES),
                true
            )
        end

        local userId = user and user.id

        interaction:replyDeferred(true)

        local ids, stale, err = collectMessages(channel, count, userId)

        if not ids then
            return interaction:reply(
                errors.historyUnavailable:format(tostring(err)),
                true
            )
        end

        local staleNote = (stale < 0) and ''
            or string.format(' Skipped %d message(s) over 14 days old.', stale)

        if #ids == 0 then
            local report = userId
                    and string.format(
                        'Nothing recent from %s.',
                        user.mentionString
                    )
                or 'There are no messages to delete.'

            return interaction:reply(report .. staleNote, true)
        end

        local ok, deleteErr = channel:bulkDelete(ids)

        if not ok then
            return interaction:reply(
                errors.deletionFailed:format(tostring(deleteErr)),
                true
            )
        end

        local report = string.format('Deleted %d message(s).', #ids)

        interaction:reply(report .. staleNote, true)
    end)

return clearCommand
