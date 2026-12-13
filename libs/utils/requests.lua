local async = require('utils/async')
local http = require('coro-http')
local json = require('json')

---@class Response
---@field status_code number
---@field reason_phrase string
---@field ok boolean
---@field text string
---@field body string
---@field url string
local Response = {}

Response.new = function(args, body)
    local res = setmetatable({}, { __index = Response })

    res.text = body
    res.status_code = args.code
    res.reason_phrase = args.reason
    res.ok = res.status_code >= 200 and res.status_code < 300

    return res
end

Response.json = function(self)
    return json.parse(self.text)
end

Response.toString = function(self)
    return json.encode({
        url = self.url,
        ok = self.ok,
        text = self.text,
        status_code = self.status_code,
        reason_phrase = self.reason_phrase,
    })
end

local R = {}

---@param args string | { url: string, params?: table<string, any>, headers?: table<string, string>, body?: string }
---@param callback fun(res: Response): any
R.request = async(function(method, args, callback)
    if type(args) == 'string' then
        args = { url = args, headers = {}, params = {} }
    end

    if args.headers == nil then
        args.headers = {}
    end

    if args.params == nil then
        args.params = {}
    end

    local headers, params = {}, {}

    for key, value in pairs(args.headers) do
        table.insert(headers, { key, value })
    end

    for key, value in pairs(args.params) do
        local v

        if type(value) == 'table' then
            v = table.concat(value, ',')
        else
            v = tostring(value)
        end

        table.insert(params, string.format('%s=%s', key, v))
    end

    args.url = string.format('%s?%s', args.url, table.concat(params, '&'))

    local res, body = http.request(method, args.url, headers, nil, nil)

    callback(Response.new(res, body))
end)

function R.get(args, callback)
    return R.request('GET', args, callback)
end

return R
