# Eclipse UI

A solar eclipse themed interface library for [Matcha](https://huoadf.github.io/matcha-docs/), drawn with the `Drawing` API in its own window, separate from Matcha's menu.

![Eclipse UI](images/hero.png)

- **Its own window.** Drag it, resize it and minimize it into a floating eclipse. It remembers its position, theme and values.
- **Same API as Matcha's `UI.*`.** If you know [ui-binding](https://huoadf.github.io/matcha-docs/ui-binding/), you already know this one: write `Eclipse` instead of `UI`.
- **Light.** It rests while nothing moves and wakes up in the same frame you touch it: about 0.06 ms per frame at rest, measured in Matcha at 144 fps.
- **One file.** Textures and 29 icons are included, so nothing else is downloaded.

![Minimizing the window](images/minimize.gif)

## Try it

Run this in Matcha to open the example menu:

```lua
loadstring(httpget("https://raw.githubusercontent.com/Leox385/Eclipse-UI/main/example.lua"))()
```

**Right Shift** opens and minimizes the window.

## Use it in your script

Paste this at the top. It downloads the latest version and, if something goes wrong, tells you what:

```lua
local URL = "https://raw.githubusercontent.com/Leox385/Eclipse-UI/main/Eclipse.lua"
local src = httpget(URL)
if type(src) ~= "string" or #src < 1000 then
    warn("[Eclipse] Could not download the library: " .. URL)
    return
end
loadstring(src)()

local Eclipse = _G.Eclipse
if not Eclipse then
    warn("[Eclipse] The library did not load. Check the errors above in the console.")
    return
end
```

Then add your tabs:

```lua
Eclipse.AddTab("Combat", function(tab)
    local sec = tab:Section("Aim", "Left")
    sec:Toggle("aim_on", "Enabled", false, function(on) print("Aim:", on) end)
    sec:Keybind("aim_key", 0x02, "hold")
    sec:Tip("Right click the key to change its mode.")
    sec:SliderInt("aim_fov", "FOV", 10, 500, 120)
end, "crosshair", { sub = "Everything about aiming" })

-- read any value by its id, from anywhere
if Eclipse.GetValue("aim_on") and Eclipse.GetValue("aim_key") then
    print("FOV", Eclipse.GetValue("aim_fov"))
end
```

[example.lua](example.lua) shows every control working.

To use a local copy instead, put `Eclipse.lua` in Matcha's workspace folder (`C:\matcha\workspace\`) and replace `httpget(URL)` with `readfile("Eclipse.lua")`.

## Options

Set `_G.EclipseConfig` **before** loading the library. Every field is optional:

```lua
_G.EclipseConfig = {
    Title     = "My hub",
    Theme     = "Aurora",
    ToggleKey = 0x2D,        -- Insert
    Folder    = "MyHub",
}
```

| Option | Default | Description |
| --- | --- | --- |
| `Title` | `"Eclipse"` | Text at the top left |
| `Theme` | `"Solar"` | `Solar`, `Crimson`, `Aurora`, `Frost` or `Amethyst` |
| `ToggleKey` | `0xA1` | Key that opens and minimizes ([virtual-key code](https://learn.microsoft.com/windows/win32/inputdev/virtual-key-codes)); Right Shift by default |
| `Scale` | `1` | Extra size on top of the automatic fit to the screen |
| `Keyboard` | `"US"` | Layout used when typing: `"US"` or `"ES"` |
| `Folder` | `"Eclipse"` | Workspace folder for the saved settings. Use a different one for each script |
| `Save` | `true` | Remember values between runs |
| `Settings` | `true` | Include the Settings tab |
| `Intro` | `true` | Eclipse animation on load |
| `Ambient` | `true` | Moving flare, stars and corona |
| `Block` | `true` | Ask Matcha to keep the mouse away from the game while it is over the window |

What the user changes in the Settings tab is saved and takes priority over the options on the next run.

![Themes](images/themes.png)

## Controls

`local sec = tab:Section(name, side, pages)`, where `side` is `"Left"`, `"Right"` or `"Full"`. `pages` is an optional list of names: the tab function runs once per page, and `sec.page` (from 0) says which one is being built.

| Method | Callback | Notes |
| --- | --- | --- |
| `sec:Toggle(id, label, default, fn)` | `fn(on)` | |
| `sec:Keybind(id, key, mode)` | | Attaches to the toggle above it. Modes: `"toggle"`, `"hold"`, `"always"`, `"click"` |
| `sec:ColorPicker(id, r, g, b, a, fn)` | `fn(color, alpha)` | Attaches to the toggle above it. Values from 0 to 1 |
| `sec:ColorPicker2(id1, {r,g,b,a}, id2, {r,g,b,a}, fn)` | `fn(c1, a1, c2, a2)` | Two colors in the same row |
| `sec:SliderInt(id, label, min, max, default, fn)` | `fn(value)` | Click the number to type an exact value |
| `sec:SliderFloat(id, label, min, max, default, format, fn)` | `fn(value)` | `format` such as `"%.2f"` |
| `sec:Combo(id, label, items, default, fn)` | `fn(index, text)` | Indexes start at 0 |
| `sec:InputText(id, label, default, fn)` | `fn(text)` | |
| `sec:Button(label, fn)` | `fn()` | Add `:Primary()` for the highlighted style |
| `sec:HoldButton(label, seconds, fn)` | `fn()` | Has to be held down; good for delicate actions |
| `sec:Text(text)` | | Wraps on its own; change it with `:SetText(text)` |
| `sec:Tip(text)` | | Tooltip for the control above it |
| `sec:Spacing()` | | Separator line |
| `sec:Stats({ {label, fn}, ... })` | | Live numbers; `fn` returns the value |
| `sec:Graph(label, fn, { top, height, every, format })` | | Live graph; `fn` returns a number |

Every control returns an object with `:GetValue()` and `:SetValue(value)`. Some have more:

- **Keybind:** `:IsEnabled()`, `:SetKey(key)`, `:SetType(mode)`, `:GetKeyName()`, and `:AddToHotkey(label, toggleId)` to show it in the on-screen hotkey list.
- **Combo:** `:GetText()`, `:GetItems()`, `:Add(text)`, `:Remove(text)`, `:Clear()`.

## Functions

| Function | Description |
| --- | --- |
| `Eclipse.AddTab(name, fn, icon, { sub = "subtitle" })` | Adds a tab. Without an icon, one is chosen from the name |
| `Eclipse.RemoveTab(name)` / `Eclipse.SelectTab(name)` | |
| `Eclipse.GetValue(id)` / `Eclipse.SetValue(id, value)` | |
| `Eclipse.Notify(title, text, kind, seconds)` | `kind`: `"info"`, `"good"`, `"warn"` or `"bad"` |
| `Eclipse.SetTheme(name)` | |
| `Eclipse.Open()` / `Minimize()` / `Toggle()` / `IsOpen()` | |
| `Eclipse.Unload()` | Removes the interface. Running the script again also replaces the previous one |

**Icons:** `home` `sliders` `gear` `eye` `crosshair` `bolt` `globe` `user` `drop` `key` `folder` `bell` `check` `info` `warn` `x` `search` `play` `trash` `star` `shield` `moon` `sun` `code` `refresh` `lock` `clock` `pulse` `wifi`

## Using the window

- Drag it from the header or the planet. The small eclipse at the top right minimizes it.
- Minimized, click the eclipse to open it or throw it to any edge. Each moon in orbit is an active toggle.
- Click a key to change it, then press the new one (Esc clears it). Right click it to choose its mode.
- Matcha has no mouse wheel: scroll long tabs by dragging the background or with Page Up and Page Down.

## Keep your script fast

Matcha runs all your scripts in the same engine, so a slow loop anywhere also slows down the interface. `Eclipse.Stats.fps` is the speed of that engine, not the FPS of the game, and `Eclipse.Stats.ms` is the average time the interface itself takes per frame.

If the first number drops and the second one stays low, look at your own loops:

- **Store things by `player.UserId`, never by the player object.** `GetPlayers()` returns new objects on every call, so `cache[player]` never finds the previous entry. A script that keeps its drawings that way creates new ones on every frame until the engine crawls.
- **Look things up a few times per second, not on every frame.** Keep the results of `GetPlayers`, `FindFirstChild` and `GetAttribute`, and on every frame only read positions and move your drawings.
- **Connect each loop once.** Running a script again does not stop the loops it started before.

```lua
local drawings = {}
for _, player in ipairs(game:GetService("Players"):GetPlayers()) do
    local id = player.UserId
    drawings[id] = drawings[id] or Drawing.new("Square")   -- created once per player
end
```

## Good to know

- Matcha's `loadstring` does not return values, so the library is read from `_G.Eclipse`.
- Matcha hides everything it draws when Roblox is not the active window. The interface comes back with it.
- Matcha is external, so keys typed into a text field may also reach the game.

## License

[MIT](LICENSE)
