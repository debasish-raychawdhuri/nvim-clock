# nvim-clock

A simple digital clock plugin for Neovim that displays the current time in the bottom right corner of your editor.

## Features

- Digital clock display in the editor
- Configurable position (bottom right, bottom left, top right, top left)
- Customizable time format
- Adjustable update interval
- Toggle clock visibility with commands or keybindings

## Installation

### Using [packer.nvim](https://github.com/wbthomason/packer.nvim)

```lua
use 'username/nvim-clock'
```

### Using [lazy.nvim](https://github.com/folke/lazy.nvim)

```lua
{
  'username/nvim-clock',
  config = function()
    require('nvim-clock').setup()
  end
}
```

## Configuration

Add this to your Neovim configuration:

```lua
require('nvim-clock').setup({
  -- Time format (see Lua os.date formatting options)
  format = "%H:%M:%S",
  
  -- Update interval in milliseconds
  update_interval = 1000,
  
  -- Whether the clock is enabled by default
  enabled = true,
  
  -- Position of the clock (bottomright, bottomleft, topright, topleft)
  position = "bottomright",
  
  -- Vertical offset from the edge (positive moves away from the edge)
  vertical_offset = 2,
  
  -- Horizontal offset from the edge (positive moves away from the edge)
  horizontal_offset = 0,
  
  -- Padding around the clock text
  padding = 2,
  
  -- Highlight group for the clock
  highlight_group = "NvimClock",
  
  -- Use 24-hour format
  format_24h = true,
})
```

## Commands

- `:ClockToggle` - Toggle the clock visibility
- `:ClockStart` - Start/show the clock
- `:ClockStop` - Stop/hide the clock

## Default Keybindings

- `<leader>ct` - Toggle the clock visibility

## Customizing the Appearance

You can customize the appearance of the clock by defining the `NvimClock` highlight group:

```vim
" In your init.vim or vimrc
highlight NvimClock guifg=#00ffff guibg=#333333
```

Or in Lua:

```lua
-- In your init.lua
vim.cmd([[highlight NvimClock guifg=#00ffff guibg=#333333]])
```

## License

MIT
