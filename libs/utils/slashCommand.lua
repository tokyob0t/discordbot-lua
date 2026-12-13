local tools = require('discordia-slash').util.tools()

---@alias optionType "string"|"integer"|"boolean"|"user"|"channel"|"role"|"mentionable"|"number"|"attachment"

---@class Option
---@field name string
---@field description string
---@field type optionType
---@field required boolean
---@field choices table<string, string>

local applicationCommand = tools.applicationCommand()
local commandMeta = getmetatable(applicationCommand)

---@class slashCommand
---@field name string
---@field description string
---@field type integer
---@field options table[]
---@field callback function
---@field private _orderedOptions string[]
---@overload fun(name: string, description: string): slashCommand
local slashCommand = setmetatable({}, {
    __index = commandMeta,
    __call = function(self, name, description)
        return self.new(name, description)
    end,
})

slashCommand.__index = slashCommand

local rawAddOption = commandMeta.addOption

---@param name string
---@param description string
slashCommand.new = function(name, description)
    local new = tools.slashCommand(name, description or '')

    new._orderedOptions = {}

    return setmetatable(new, slashCommand)
end

---@param name string
---@param description? string
---@param option_type optionType
---@param required? boolean
---@param choices? table<string, string> | string[]
---@param min? number
---@param max? number
---@return slashCommand
function slashCommand:addOption(
    name,
    description,
    option_type,
    required,
    choices,
    min,
    max
)
    if description == nil then
        description = name
    end

    if required == nil then
        required = false
    end

    if choices == nil then
        choices = {}
    end

    local builder = tools[option_type]

    if not builder then
        error(
            string.format('Invalid option type \'%s\'', tostring(option_type))
        )
    end

    local new_option = builder(name, description):setRequired(required)

    if next(choices) then
        if choices[1] ~= nil then
            for _, value in ipairs(choices) do
                new_option:addChoice(tools.choice(value, value))
            end
        else
            for label, value in pairs(choices) do
                new_option:addChoice(tools.choice(label, value))
            end
        end
    end

    if min ~= nil then
        new_option:setMinValue(min)
    end

    if max ~= nil then
        new_option:setMaxValue(max)
    end

    rawAddOption(self, new_option)

    self._orderedOptions[#self._orderedOptions + 1] = name

    return self
end

---@param name string
---@param description? string
---@param required? boolean
---@param choices? table<string, string> | string[]
---@return slashCommand
function slashCommand:addStrOption(name, description, required, choices)
    return self:addOption(name, description, 'string', required, choices)
end

---@param name string
---@param description? string
---@param required? boolean
---@param choices? table<string, string> | string[]
---@param min? integer
---@param max? integer
---@return slashCommand
function slashCommand:addIntOption(
    name,
    description,
    required,
    choices,
    min,
    max
)
    return self:addOption(
        name,
        description,
        'integer',
        required,
        choices,
        min,
        max
    )
end

---@param name string
---@param description? string
---@param required? boolean
---@param choices? table<string, string> | string[]
---@return slashCommand
function slashCommand:addBoolOption(name, description, required, choices)
    return self:addOption(name, description, 'boolean', required, choices)
end

---@param name string
---@param description? string
---@param required? boolean
---@param choices? table<string, string> | string[]
---@return slashCommand
function slashCommand:addUserOption(name, description, required, choices)
    return self:addOption(name, description, 'user', required, choices)
end

---@param name string
---@param description? string
---@param required? boolean
---@param choices? table<string, string> | string[]
---@return slashCommand
function slashCommand:addChannelOption(name, description, required, choices)
    return self:addOption(name, description, 'channel', required, choices)
end

---@param name string
---@param description? string
---@param required? boolean
---@param choices? table<string, string> | string[]
---@return slashCommand
function slashCommand:addRoleOption(name, description, required, choices)
    return self:addOption(name, description, 'role', required, choices)
end

---@param name string
---@param description? string
---@param required? boolean
---@param choices? table<string, string> | string[]
---@return slashCommand
function slashCommand:addMentionableOption(name, description, required, choices)
    return self:addOption(name, description, 'mentionable', required, choices)
end

---@param name string
---@param description? string
---@param required? boolean
---@param choices? table<string, string> | string[]
---@return slashCommand
function slashCommand:addNumOption(name, description, required, choices)
    return self:addOption(name, description, 'number', required, choices)
end

---@param name string
---@param description? string
---@param required? boolean
---@param choices? table<string, string> | string[]
---@return slashCommand
function slashCommand:addAttachmentOption(name, description, required, choices)
    return self:addOption(name, description, 'attachment', required, choices)
end

---@param callback fun(interaction: Interaction, ...: any): any
---@return slashCommand
function slashCommand:setCallback(callback)
    self.callback = callback
    return self
end

---@return boolean
---@return string?
function slashCommand:invoke(...)
    return self.callback(...)
end

---@param args table<string, any>?
---@return any ...
function slashCommand:unpackArgs(args)
    args = args or {}

    local values = {}

    for index, name in ipairs(self._orderedOptions) do
        values[index] = args[name]
    end

    return unpack(values, 1, #self._orderedOptions)
end

---@return table
function slashCommand:toPayload()
    local payload = {
        name = self.name,
        description = self.description,
        type = self.type,
    }

    if self.options then
        payload.options = self.options
    end

    if self.default_permission ~= nil then
        payload.default_permission = self.default_permission
    end

    return payload
end

return slashCommand
