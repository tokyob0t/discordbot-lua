local Client = require('discordia').Client

local env = require('utils/dotenv').loadDotenv()

require('discordia-slash')

local client = Client({
    dateTime = '%T ',
    logFile = env.LOG_FILE,
}):useApplicationCommands()

local onMessageCreate = require('client/handlers/onMessageCreate')
local onReady = require('client/handlers/onReady')
local onSlashCommand = require('client/handlers/onSlashCommand')
-- local onMessageCreate = function(message) print(message) end

client:on('ready', function(...)
    return onReady(client)
end)

client:on('slashCommand', function(...)
    return onSlashCommand(client, ...)
end)

client:on('messageCreate', function(...)
    onMessageCreate(client, ...)
end)

return client
