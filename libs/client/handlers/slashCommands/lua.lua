local slashCommand = require('utils/slashCommand')

local codeBlock = function(s)
    return string.format('```\n%s```', s)
end

local printLine = function(...)
    local ret = {}
    for i = 1, select('#', ...) do
        local args = tostring(select(i, ...))
        table.insert(ret, args)
    end
    return table.concat(ret, '\t')
end

return slashCommand('lua', 'run a string as lua code')
    :addStrOption('code', 'code', true)
    :setCallback(function(interaction, code)
        local lines = {}
        local sandbox = setmetatable({}, { __index = _G })

        sandbox.os, sandbox.io, sandbox.require = {}, {}, function() end

        sandbox.print = function(...)
            table.insert(lines, printLine(...))
        end

        local fn, sintax_error = load(code, 'DiscordBot', 't', sandbox)

        if fn == nil then
            return interaction:reply(codeBlock(sintax_error))
        end

        local success, runtime_error = pcall(fn)

        if not success then
            return interaction:reply(codeBlock(runtime_error))
        end

        local str_lines = table.concat(lines, '\n')

        if #str_lines > 1990 then
            str_lines = string.sub(str_lines, 1, 1990)
        end

        return interaction:reply(codeBlock(str_lines))
    end)
