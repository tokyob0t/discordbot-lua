local M = {}

---@param filename string
---@return string?
function M.readFile(filename)
    local file = io.open(filename, 'r')

    if not file then
        return
    end

    local contents = file:read('*a')

    file:close()

    return contents
end

return M
