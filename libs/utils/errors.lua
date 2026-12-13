local enum = require('discordia').enums.enum

---User-facing failure messages, shared across commands.
---
---Every value is a `string.format` template: reference the enum member and its
---arguments instead of inlining the text in a command callback.
---
---```lua
---local errors = require('utils/errors')
---
---interaction:reply(string.format(errors.missingPermission, 'manageMessages'), true)
---```

return {
    -- contexts
    guildOnly = 'This command only works in a server.',
    unsupportedChannel = 'This channel does not support this command.',

    -- permissions, formatted with a discordia permission name
    missingPermission = 'You need the `%s` permission to do that.',

    -- API failures, formatted with the underlying error
    historyUnavailable = 'Could not read history: %s',
    deletionFailed = 'Delete failed: %s',
}
