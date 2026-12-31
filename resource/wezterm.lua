-- https://wezterm.org
local wezterm = require 'wezterm'
local config = wezterm.config_builder()

local light_tabs = {
    bg = '#ffffff',
    fg = '#4c4f69',
    active_bg = '#dce9ff',
    active_fg = '#174ea6',
    hover_bg = '#eff1f5',
}

if wezterm.gui.get_appearance():find 'Dark' then
    config.color_scheme = ''
else
    config.color_scheme = 'Catppuccin Latte (Gogh)'
    config.window_frame = {
        active_titlebar_bg = light_tabs.bg,
        inactive_titlebar_bg = light_tabs.bg,
    }
    config.colors = {
        tab_bar = {
            background = light_tabs.bg,
            active_tab = { bg_color = light_tabs.active_bg, fg_color = light_tabs.active_fg },
            inactive_tab = { bg_color = light_tabs.bg, fg_color = light_tabs.fg },
            inactive_tab_hover = { bg_color = light_tabs.hover_bg, fg_color = light_tabs.fg },
            new_tab = { bg_color = light_tabs.bg, fg_color = light_tabs.fg },
            new_tab_hover = { bg_color = light_tabs.hover_bg, fg_color = light_tabs.fg },
        },
    }
end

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
