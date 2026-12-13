---@diagnostic disable:return-type-mismatch
local readFile = require('utils/file').readFile
-- using https://github.com/mcjkula/lua-dotenv/blob/main/env.lua

---@param file_path string
---@return table
local function loadDotenv(file_path)
    local contents = readFile(file_path)

    if not contents then
        return error('.env file not found')
    end

    local vars = {}

    for line in contents:gmatch('[^\r\n]+') do
        if line:sub(1, 1) ~= '#' and line:match('%S') then
            local key, value = line:match('^%s*([^=]+)%s*=%s*(.*)$')

            if key and value then
                vars[key] = value
            end
        end
    end

    return vars
end

local env

return {
    ---@return table
    loadDotenv = function(file_path)
        if type(env) == 'table' then
            return env
        end

        if file_path == nil then
            file_path = './.env'
        end

        env = loadDotenv(file_path)

        return env
    end,
}
