-- nvim-clock: A simple digital clock for Neovim
local M = {}

-- Default configuration
local default_config = {
  format = "%H:%M:%S", -- Time format (HH:MM:SS)
  update_interval = 1000, -- Update interval in milliseconds
  enabled = true, -- Whether the clock is enabled by default
  position = "bottomright", -- Position of the clock (bottomright, bottomleft, topright, topleft)
  padding = 2, -- Padding around the clock text
  highlight_group = "NvimClock", -- Highlight group for the clock
  format_24h = true, -- Use 24-hour format
  vertical_offset = 0, -- Vertical offset from the edge (positive moves away from the edge)
  horizontal_offset = 0 -- Horizontal offset from the edge (positive moves away from the edge)
}

-- Plugin configuration
M.config = default_config

-- Store the timer and window/buffer IDs
local timer = nil
local win_id = nil
local buf_id = nil

-- Function to create the floating window
local function create_clock_window()
  -- Create a buffer for the clock
  buf_id = vim.api.nvim_create_buf(false, true)
  
  -- Set buffer options
  vim.api.nvim_buf_set_option(buf_id, 'buftype', 'nofile')
  vim.api.nvim_buf_set_option(buf_id, 'bufhidden', 'hide')
  vim.api.nvim_buf_set_option(buf_id, 'swapfile', false)
  
  -- Get editor dimensions
  local width = vim.o.columns
  local height = vim.o.lines
  
  -- Calculate window size and position
  local win_width = 10 + (M.config.padding * 2) -- Width of the clock window
  local win_height = 1 -- Height of the clock window
  local row, col
  
  -- Set position based on configuration
  if M.config.position == "bottomright" then
    row = height - win_height - 1 - M.config.vertical_offset
    col = width - win_width - 1 - M.config.horizontal_offset
  elseif M.config.position == "bottomleft" then
    row = height - win_height - 1 - M.config.vertical_offset
    col = 1 + M.config.horizontal_offset
  elseif M.config.position == "topright" then
    row = 1 + M.config.vertical_offset
    col = width - win_width - 1 - M.config.horizontal_offset
  elseif M.config.position == "topleft" then
    row = 1 + M.config.vertical_offset
    col = 1 + M.config.horizontal_offset
  else
    -- Default to bottom right
    row = height - win_height - 1 - M.config.vertical_offset
    col = width - win_width - 1 - M.config.horizontal_offset
  end
  
  -- Window configuration
  local opts = {
    relative = 'editor',
    width = win_width,
    height = win_height,
    row = row,
    col = col,
    style = 'minimal',
    focusable = false,
    border = 'none',
  }
  
  -- Create the window
  win_id = vim.api.nvim_open_win(buf_id, false, opts)
  
  -- Set window options
  vim.api.nvim_win_set_option(win_id, 'winblend', 0)
  vim.api.nvim_win_set_option(win_id, 'winhighlight', 'Normal:' .. M.config.highlight_group)
  
  -- Create highlight group if it doesn't exist
  vim.cmd([[
    if !hlexists('NvimClock')
      highlight NvimClock guifg=#ffffff guibg=#333333
    endif
  ]])
end

-- Function to update the clock
local function update_clock()
  if not win_id or not vim.api.nvim_win_is_valid(win_id) then
    create_clock_window()
  end
  
  -- Get current time
  local time_format = M.config.format
  local current_time = os.date(time_format)
  
  -- Add padding
  local padding = string.rep(" ", M.config.padding)
  local display_text = padding .. current_time .. padding
  
  -- Update buffer content
  vim.api.nvim_buf_set_lines(buf_id, 0, -1, false, {display_text})
end

-- Function to start the clock
function M.start()
  if timer then
    return -- Clock is already running
  end
  
  -- Create the window
  create_clock_window()
  
  -- Update immediately
  update_clock()
  
  -- Start the timer
  timer = vim.loop.new_timer()
  timer:start(0, M.config.update_interval, vim.schedule_wrap(update_clock))
  
  -- Set enabled flag
  M.config.enabled = true
end

-- Function to stop the clock
function M.stop()
  if timer then
    -- Stop the timer
    timer:stop()
    timer:close()
    timer = nil
  end
  
  -- Close the window if it exists
  if win_id and vim.api.nvim_win_is_valid(win_id) then
    vim.api.nvim_win_close(win_id, true)
    win_id = nil
  end
  
  -- Set enabled flag
  M.config.enabled = false
end

-- Function to toggle the clock
function M.toggle()
  if M.config.enabled then
    M.stop()
  else
    M.start()
  end
end

-- Setup function to initialize the plugin with user config
function M.setup(opts)
  -- Merge user config with defaults
  M.config = vim.tbl_deep_extend("force", default_config, opts or {})
  
  -- Create user commands
  vim.api.nvim_create_user_command('ClockToggle', function()
    M.toggle()
  end, {})
  
  vim.api.nvim_create_user_command('ClockStart', function()
    M.start()
  end, {})
  
  vim.api.nvim_create_user_command('ClockStop', function()
    M.stop()
  end, {})
  
  -- Start the clock if enabled by default
  if M.config.enabled then
    M.start()
  end
  
  -- Handle window resize events
  vim.api.nvim_create_autocmd("VimResized", {
    callback = function()
      if M.config.enabled then
        -- Close and recreate the window
        if win_id and vim.api.nvim_win_is_valid(win_id) then
          vim.api.nvim_win_close(win_id, true)
          win_id = nil
        end
        create_clock_window()
        update_clock()
      end
    end,
  })
end

return M
