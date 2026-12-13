require('globals')

local env = require('utils/dotenv').loadDotenv()

if not env.BOT_TOKEN then
    error('BOT_TOKEN not found')
end

local client = require('client')

client:run(string.format('Bot %s', env.BOT_TOKEN), {})
