--[[
    ECLIPSE UI  -  example menu

    Run it in Matcha as it is, or copy it and replace the tabs with your own.
    Every control and option is described in the README: https://github.com/Leox385/Eclipse-UI
]]

-- Optional: change the defaults before loading (all the options are at the top of Eclipse.lua)
_G.EclipseConfig = {
    Title     = "Eclipse",
    Theme     = "Solar",         -- Solar, Crimson, Aurora, Frost, Amethyst
    ToggleKey = 0xA1,            -- Right Shift
    Folder    = "Eclipse",       -- where the settings are saved, inside Matcha's workspace
}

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

local Players = game:GetService("Players")

Eclipse.AddTab("Home", function(tab)
    local live = tab:Section("Session", "Full")
    live:Stats({
        { "Script FPS", function() return string.format("%.0f", Eclipse.Stats.fps) end },
        { "Ping (ms)", function() return string.format("%.0f", GetPingValue()) end },
        { "Players", function() return #Players:GetPlayers() end },
        { "Time", function()
            local s = math.floor(tick() - Eclipse.Stats.start)
            return string.format("%d:%02d", math.floor(s / 60), s % 60)
        end },
    })
    live:Graph("Script engine frames per second", function() return Eclipse.Stats.fps end, { top = 90, height = 132 })

    local a = tab:Section("Notifications", "Left")
    a:Button("Show a notification", function()
        Eclipse.Notify("Totality reached", "Notifications stack, close with a click and show how long they have left.", "info", 5)
    end):Primary()
    a:Button("Show an error", function()
        Eclipse.Notify("Something failed", "This is what an error looks like.", "bad", 5)
    end)

    local b = tab:Section("Minimize", "Right")
    b:Text("When minimized, the window collapses into an eclipse you can throw to any edge. Each active toggle is a moon in orbit.")
    b:Button("Minimize now", function() Eclipse.Minimize() end)
end, "home", { sub = "Live state of the game" })

Eclipse.AddTab("Controls", function(tab)
    local g = tab:Section("Toggles", "Left")
    g:Toggle("demo_a", "With a keybind", true, function(on) print("With a keybind:", on) end)
    g:Keybind("demo_a_kb", 0x46, "hold"):AddToHotkey("With a keybind", "demo_a")
    g:Tip("Click the key to change it, right click it to choose the mode.")
    g:Toggle("demo_b", "With a color", false)
    g:ColorPicker("demo_b_col", 0.24, 0.62, 1, 1, function(color, alpha) print("Color:", color, alpha) end)
    g:Toggle("demo_c", "With two colors", true)
    g:ColorPicker2("demo_c1", { 0.3, 1, 0.55, 1 }, "demo_c2", { 1, 0.3, 0.35, 1 })
    g:Spacing()
    g:Button("Action", function() Eclipse.Notify("Action", "Button pressed.", "good", 3) end):Primary()
    g:HoldButton("Delicate action", 0.8, function() Eclipse.Notify("Confirmed", "Delicate buttons have to be held down.", "warn", 3) end)

    -- a section with pages: the function runs once per page and s.page says which one it is
    local s = tab:Section("Sliders", "Right", { "Integers", "Decimals" })
    if s.page == 0 then
        s:SliderInt("demo_s1", "Range", 0, 1000, 420, function(v) print("Range:", v) end)
        s:SliderInt("demo_s2", "Intensity", 0, 100, 72)
        s:SliderInt("demo_s3", "Steps", 1, 8, 3)
    else
        s:SliderFloat("demo_f1", "Smoothing", 0, 20, 6, "%.1f")
        s:SliderFloat("demo_f2", "Factor", 0, 1, 0.35, "%.2f")
    end

    local f = tab:Section("Fields", "Right")
    f:Combo("demo_combo", "Mode", { "Automatic", "Manual", "Balanced", "Fast", "Silent" }, 0, function(i, name) print("Mode:", i, name) end)
    f:InputText("demo_txt", "Name", "", function(text) print("Name:", text) end)
end, "sliders", { sub = "Every control you can use" })
