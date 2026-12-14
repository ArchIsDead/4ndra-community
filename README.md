# Sfix Key UI Library

```lua
local KeySystem = loadstring(game:HttpGet("https://raw.githubusercontent.com/ArchIsDead/4ndra-community/refs/heads/main/key.luau"))()

local Success, Key = KeySystem:Init({
    Title = "Sfix",
    Subtitle = "key system",
    Note = "Get your key from the Discord server, then paste it below.",
    AllowCancel = false,
    Key = {
        Link = "https://discord.gg/yourserver",
        Placeholder = "Enter key here",
        SaveKey = true,
        SaveFolder = "KeySystem",
        SaveName = "key",
        Check = function(key)
            return key == "VALID-KEY-123"
        end,
    },
    OnCancel = function() end,
    Loaded = function(key)
        print("key accepted:", key)
    end,
})

if Success then
    print("continuing script, key =", Key)
end
```

## Settings

| Field | Type | Default | Notes |
|---|---|---|---|
| `Title` | string | `"Key System"` | header text |
| `Subtitle` | string | `"verification"` | shown next to `Title` |
| `Note` | string | none | instructions above the input |
| `AllowCancel` | boolean | `false` | shows an `x` close button |
| `OnCancel` | function | none | fires if closed via `x` |
| `Loaded` | function(key) | none | fires on valid key |
| `Key.Check` | function(key) → bool, string? | none | your validation; no `Check` = any non-empty key passes |
| `Key.Link` | string | none | Get Key button target; copies via `setclipboard`, falls back to pasting into the input box if unsupported |
| `Key.Placeholder` | string | `"Enter key here"` | input placeholder |
| `Key.SaveKey` | boolean | `true` | remembers a valid key, auto-skips the UI next time |
| `Key.SaveFolder` | string | `"KeySystem"` | folder for the saved key file |
| `Key.SaveName` | string | `"key"` | file name (no extension) for the saved key file |
