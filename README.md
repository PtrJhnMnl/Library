## Read this first

Every element takes a table of options. The tables in this file have a `Default` column. A value of `Required` means the key must be set. The key order puts required keys at the top.
The examples show the required keys only. `Name` is required on every element. Every element also takes a `Callback`, so the examples always show it. If you skip `Name`, the row shows a plain default text.

## Load

```lua
local Ssamachi = loadstring(game:HttpGet("https://raw.githubusercontent.com/PtrJhnMnl/Library/main/Ssamachi.lua"))()
```

Loading the library again destroys the previous window.

## Window

### `Ssamachi:CreateWindow(options)`

| Key | Type | Default | Meaning |
| --- | --- | --- | --- |
| `Title` | string | `"Ssamachi UI"` | Window title. |
| `Subtitle` | string | `""` | Small line under the title. |
| `Size` | UDim2 | `UDim2.fromOffset(470, 360)` | Window size. Scale values are turned into pixels. |
| `ToggleKey` | EnumItem | `Enum.KeyCode.RightShift` | Key that shows and hides the window. |
| `Config` | table | `nil` | Config file settings, see below. |

### `Config`

```lua
Config = {
    Auto = true,
    Name = "Game",
    Folder = "MyHub",
}
```

This example saves to `MyHub/Game.json`.

| Key | Type | Default | Meaning |
| --- | --- | --- | --- |
| `Auto` | boolean | `false` | Save on every change, and load the file when the window is made. |
| `Name` | string | `"Default"` | Config file name. |
| `Folder` | string | `nil` | Config folder. |

If you set `Folder`, the file is `<Folder>/<Name>.json`. If `Folder` is nil, the file is `Ssamachi/<Name>.json`. Auto load starts 0.3 seconds after `CreateWindow` starts, so create your elements first.

### Window methods

| Method | Returns | Meaning |
| --- | --- | --- |
| `Window:CreateTab(Options)` | Tab | Make a tab. Options: `Name`, `Icon`. A string is also accepted. |
| `Window:SelectTab(Tab)` | nil | Open a tab. |
| `Window:Toggle(Visible)` | nil | Show or hide the window. No argument flips it. |
| `Window:SetTitle(Text)` | nil | Change the title text. |
| `Window:SaveConfig(Name)` | boolean, string? | Save all flagged values. Default name is `Config.Name`. |
| `Window:LoadConfig(Name)` | boolean, string? | Load a config. |
| `Window:ListConfigs()` | table | Sorted config names in the window folder. |
| `Window:DeleteConfig(Name)` | boolean, string? | Delete a config file. |
| `Window:Destroy()` | nil | Save pending changes, turn off toggles, remove the window. |

### `Window:CreateTab(options)`

| Key | Type | Default | Meaning |
| --- | --- | --- | --- |
| `Name` | string | Required | Tab label in the sidebar. |
| `Icon` | string, number | `nil` | Icon for the tab. See Icons below. |

## Tab

| Method | Returns | Meaning |
| --- | --- | --- |
| `Tab:Select()` | nil | Open this tab. |
| `Tab:CreateSection(Name)` | Section | Add a section. A table with `Name` or `Title` is also accepted. |

## Section

A section holds elements. It has every `Create*` method below, plus:

| Method | Meaning |
| --- | --- |
| `Section:SetText(Text)` | Change the section header. |
| `Section:Destroy()` | Remove the section and its elements. |

## Elements

Every element handle has these:

| Method / field | Meaning |
| --- | --- |
| `Handle:SetText(Text)` | Change the row label. |
| `Handle:SetVisible(Visible)` | Show or hide the row. |
| `Handle:Destroy()` | Remove the row and clear its flag. |
| `Handle.Instance` | The root Frame of the row. |

### `CreateButton`

```lua
Section:CreateButton({
    Name = "Run",
    Callback = function()
        print("Clicked")
    end,
})
```

| Key | Type | Default | Meaning |
| --- | --- | --- | --- |
| `Name` | string | Required | Row label. |
| `Callback` | function | `nil` | Runs on click. |

Handle: `Fire()`.

### `CreateToggle`

```lua
Section:CreateToggle({
    Name = "Aimbot",
    Callback = function(On, Active)
        print(On)
    end,
})
```

| Key | Type | Default | Meaning |
| --- | --- | --- | --- |
| `Name` | string | Required | Row label. |
| `Callback` | function | `nil` | `Callback(On, Active)`. `Active()` is true until the toggle turns off, turns on again, or is destroyed. |
| `Default` | boolean | `false` | Starting value. |
| `Flag` | string | `nil` | Config key. |

Handle: `Set(Value, Silent?)`, `Get()`.

### `CreateSlider`

The value on the right is a text box. Type a number and press Enter to set it, or drag the track.

```lua
Section:CreateSlider({
    Name = "Speed",
    Callback = function(Value)
        print(Value)
    end,
})
```

| Key | Type | Default | Meaning |
| --- | --- | --- | --- |
| `Name` | string | Required | Row label. |
| `Callback` | function | `nil` | Runs when the value changes. |
| `Min` | number | `0` | Lowest value. |
| `Max` | number | `100` | Highest value. |
| `Step` | number | `1` | Step size. |
| `Default` | number | `Min` | Starting value. |
| `Suffix` | string | `""` | Text after the value, for example `"%"`. |
| `Flag` | string | `nil` | Config key. |

Handle: `Set(Value, Silent?)`, `Get()`.

### `CreateDropdown`

More than 3 options, or `Multi`, opens a list with a search box at the top. 2 or 3 single-pick options show as a segmented switch.

```lua
Section:CreateDropdown({
    Name = "Weapon",
    Options = { "Sword", "Bow", "Staff" },
    Callback = function(Value)
        print(Value)
    end,
})
```

| Key | Type | Default | Meaning |
| --- | --- | --- | --- |
| `Name` | string | Required | Row label. |
| `Options` | table | Required | List of strings or numbers. |
| `Callback` | function | `nil` | Runs on a pick. |
| `Multi` | boolean | `false` | Allow more than one pick. |
| `Default` | any | `nil` | Starting value. A table for `Multi`. |
| `Flag` | string | `nil` | Config key. |

Handle: `Set(Value, Silent?)`, `Get()`, `Refresh(options, keepSelected?)`.

### `CreateInput`

```lua
Section:CreateInput({
    Name = "Webhook",
    Callback = function(Value)
        print(Value)
    end,
})
```

| Key | Type | Default | Meaning |
| --- | --- | --- | --- |
| `Name` | string | Required | Row label. |
| `Callback` | function | `nil` | Runs when the box loses focus or Enter is pressed. |
| `Placeholder` | string | `"Type here..."` | Grey hint text. |
| `Default` | string or number | `""` | Starting text. |
| `Numeric` | boolean | `false` | Keep the value as a number. Bad text is put back. |
| `OnEnterOnly` | boolean | `false` | Only run the callback on Enter. |
| `ClearOnSubmit` | boolean | `false` | Clear the box after Enter. |
| `Flag` | string | `nil` | Config key. |

Handle: `Set(Value, Silent?)`, `Get()`.

### `CreateKeybind`

```lua
Section:CreateKeybind({
    Name = "Menu key",
    Changed = function(Key)
        print(Key)
    end,
    Callback = function()
        print("Pressed")
    end,
})
```

| Key | Type | Default | Meaning |
| --- | --- | --- | --- |
| `Name` | string | Required | Row label. |
| `Changed` | function | `nil` | Runs when the key changes. |
| `Callback` | function | `nil` | Runs when the key is pressed. |
| `Default` | EnumItem | `nil` | KeyCode, `MouseButton2` or `MouseButton3`. |
| `Flag` | string | `nil` | Config key. |

Click the box, then press a key. Escape cancels. Backspace clears it. Handle: `Set(Key, Silent?)`, `Get()`.

### `CreateLabel`

```lua
Section:CreateLabel({
    Text = "Status: Ready",
})
```

A plain string also works: `Section:CreateLabel("Status: Ready")`.

| Key | Type | Default | Meaning |
| --- | --- | --- | --- |
| `Text` | string | Required | Label text. |
| `Color` | Color3 | `#FFFFFF` | Text colour. |

Handle: `SetText(Text, Color?)`, `SetColor(Color)`.

### `CreateParagraph`

```lua
Section:CreateParagraph({
    Title = "Info",
    Content = "Long Text here.",
})
```

| Key | Type | Default | Meaning |
| --- | --- | --- | --- |
| `Title` | string | `""` | Bold line at the top. |
| `Content` | string | `""` | Body text. |

Handle: `SetContent(Text)`, `Set({ Title = ..., Content = ... })`.

### `CreateDivider`

```lua
Section:CreateDivider()

Section:CreateDivider({
    Space = true,
})
```

| Key | Type | Default | Meaning |
| --- | --- | --- | --- |
| `Space` | boolean | `false` | `true` gives a gap with no line. |

### `CreateImage`

```lua
Section:CreateImage({
    Image = 123456789,
})
```

| Key | Type | Default | Meaning |
| --- | --- | --- | --- |
| `Image` | number, string | Required | Asset id, `rbxthumb://` link or `rbxassetid://` string. |

Handle: `Set(Image)`, `Get()`, `Image` (the ImageLabel).

### `CreateProgress`

```lua
local Bar = Section:CreateProgress({
    Name = "Loading",
})

Bar:Set(50)
Bar:SetMax(200)
```

| Key | Type | Default | Meaning |
| --- | --- | --- | --- |
| `Name` | string | Required | Row label. |
| `Max` | number | `100` | Highest value. |
| `Value` | number | `0` | Starting value. |

Handle: `Set(Value)`, `Get()`, `SetMax(Max)`.

### `CreateStat`

```lua
Section:CreateStat({
    Name = "Coins",
})
```

| Key | Type | Default | Meaning |
| --- | --- | --- | --- |
| `Name` | string | Required | Row label. |
| `Value` | number | `0` | Starting value. |
| `Prefix` | string | `""` | Text before the value. |
| `Suffix` | string | `""` | Text after the value. |
| `Decimals` | number | `0` | Digits after the point, 0 to 4. |

Handle: `Set(Value)`, `Add(Amount)`, `Get()`.

### `CreateColorPicker`

```lua
Section:CreateColorPicker({
    Name = "Colour",
    Callback = function(Color)
        print(Color)
    end,
})
```

| Key | Type | Default | Meaning |
| --- | --- | --- | --- |
| `Name` | string | Required | Row label. |
| `Callback` | function | `nil` | Runs when the colour changes. |
| `Default` | Color3, string | Accent (`#FACC15`) | Starting colour. A hex string is also accepted. |
| `Flag` | string | `nil` | Config key. |

Handle: `Set(ColorOrHex, Silent?)`, `Get()`.

## Notifications

```lua
Ssamachi:Notify("Saved")

Ssamachi:Notify({
    Title = "Loaded",
    Content = "Main",
    Duration = 4,
})
```

| Key | Type | Default | Meaning |
| --- | --- | --- | --- |
| `Title` | string | `"Notice"` | Bold line at the top. |
| `Content` | string | `""` | Body text. |
| `Duration` | number | `4` | Seconds on screen. |

Click a notice to close it early.

## Flags

`Ssamachi.Flags[Flag]` is the element handle for a flag. `Ssamachi.Flags.Range:Get()` reads it.

## Icons

`Icon` on a tab takes a name from `Ssamachi.Icons` (`"home"`, `"settings"`, `"swords"`), an `rbxassetid://` string, an asset id number, or an emoji. Unknown emojis show as text.
