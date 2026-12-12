-- https://wezterm.org
local wezterm = require 'wezterm'
local config = wezterm.config_builder()

config.window_background_opacity = 0.65
config.window_close_confirmation = 'NeverPrompt'
config.hide_tab_bar_if_only_one_tab = true
config.font = wezterm.font_with_fallback {
    'Fira Code',
    'Sarasa Mono CL',
}

config.keys = {
    {
        key = 'Backspace',
        mods = 'CTRL',
        action = wezterm.action.SendString '\x1b[127;5u',
    },
    {
        key = 'Backspace',
        mods = 'SHIFT',
        action = wezterm.action.SendString '\x1b[127;2u',
    },
}

return config
