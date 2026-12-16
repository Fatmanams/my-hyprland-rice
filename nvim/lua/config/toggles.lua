-- lua/config/toggles.lua
-- Simple toggle commands for all animations and visual effects
-- Usage: :lua require("config.toggles").toggle("animations")

local M = {}

-- Toggle definitions
M.toggles = {
  animations = {
    name = "Animations (master)",
    get = function() return vim.g.animations_enabled end,
    set = function(v) vim.g.animations_enabled = v end,
    notify = "Animations: %s",
  },
  smooth_scroll = {
    name = "Smooth Scroll",
    get = function() return vim.g.smooth_scroll end,
    set = function(v) vim.g.smooth_scroll = v end,
    notify = "Smooth Scroll: %s",
  },
  cursor_smear = {
    name = "Cursor Smear Trail",
    get = function() return vim.g.cursor_smear end,
    set = function(v) vim.g.cursor_smear = v end,
    notify = "Cursor Smear: %s",
  },
  window_animations = {
    name = "Window Animations",
    get = function() return vim.g.window_animations end,
    set = function(v) vim.g.window_animations = v end,
    notify = "Window Animations: %s",
  },
  notify_animations = {
    name = "Notification Animations",
    get = function() return vim.g.notify_animations end,
    set = function(v) vim.g.notify_animations = v end,
    notify = "Notification Animations: %s",
  },
  transparency = {
    name = "Transparency (master)",
    get = function() return vim.g.transparency_enabled end,
    set = function(v) vim.g.transparency_enabled = v end,
    notify = "Transparency: %s",
  },
  transparency_mode = {
    name = "Transparency Mode",
    get = function() return vim.g.transparency_mode end,
    set = function(v) vim.g.transparency_mode = v end,
    notify = "Transparency Mode: %s",
    cycle = { "floating", "none", "full" },
  },
  winbar = {
    name = "Winbar/Breadcrumbs",
    get = function() return vim.g.winbar_enabled end,
    set = function(v) vim.g.winbar_enabled = v end,
    notify = "Winbar: %s",
  },
  indent_guides = {
    name = "Indent Guides",
    get = function() return vim.g.indent_guides end,
    set = function(v) vim.g.indent_guides = v end,
    notify = "Indent Guides: %s",
  },
  rainbow_delimiters = {
    name = "Rainbow Delimiters",
    get = function() return vim.g.rainbow_delimiters end,
    set = function(v) vim.g.rainbow_delimiters = v end,
    notify = "Rainbow Delimiters: %s",
  },
  todo_comments = {
    name = "TODO Comments",
    get = function() return vim.g.todo_comments end,
    set = function(v) vim.g.todo_comments = v end,
    notify = "TODO Comments: %s",
  },
  autoformat = {
    name = "Autoformat on Save",
    get = function() return vim.g.autoformat end,
    set = function(v) vim.g.autoformat = v end,
    notify = "Autoformat: %s",
  },
}

-- Toggle a setting
function M.toggle(key)
  local t = M.toggles[key]
  if not t then
    vim.notify("Unknown toggle: " .. key, vim.log.levels.ERROR)
    return
  end

  if t.cycle then
    -- Cycle through values
    local current = t.get()
    local idx = 1
    for i, v in ipairs(t.cycle) do
      if v == current then idx = i break end
    end
    local next_idx = (idx % #t.cycle) + 1
    t.set(t.cycle[next_idx])
    vim.notify(t.notify:format(t.cycle[next_idx]:upper()), vim.log.levels.INFO)
  else
    -- Boolean toggle
    local new_val = not t.get()
    t.set(new_val)
    vim.notify(t.notify:format(new_val and "ON" or "OFF"), vim.log.levels.INFO)
  end

  -- Reload colorscheme if transparency changed
  if key:match("transparency") then
    vim.defer_fn(function()
      require("tokyonight").setup({
        transparent = vim.g.transparency_mode == "full",
        styles = {
          sidebars = vim.g.transparency_mode ~= "none" and "transparent" or "dark",
          floats = vim.g.transparency_mode ~= "none" and "transparent" or "dark",
        },
      })
      vim.cmd.colorscheme("tokyonight")
    end, 10)
  end
end

-- Toggle all animations
function M.toggle_all_animations()
  local new_val = not vim.g.animations_enabled
  vim.g.animations_enabled = new_val
  vim.g.smooth_scroll = new_val
  vim.g.cursor_smear = new_val
  vim.g.window_animations = new_val
  vim.g.notify_animations = new_val
  vim.notify("All Animations: " .. (new_val and "ON" or "OFF"), vim.log.levels.INFO)
end

-- Show all toggles in a floating window
function M.show_all()
  local lines = { "═══════════════════════════════════", "       VISUAL TOGGLES", "═══════════════════════════════════", "" }
  for key, t in pairs(M.toggles) do
    local val = t.get()
    local display = type(val) == "boolean" and (val and "ON" or "OFF") or val
    table.insert(lines, string.format("  %-25s %s", t.name .. ":", display))
  end
  table.insert(lines, "")
  table.insert(lines, "═══════════════════════════════════")
  table.insert(lines, "  <leader>ua  - Toggle all animations")
  table.insert(lines, "  <leader>ut  - Cycle transparency")
  table.insert(lines, "  <leader>uA  - Toggle cursor smear")
  table.insert(lines, "  <leader>us  - Toggle smooth scroll")
  table.insert(lines, "  <leader>uw  - Toggle window animations")
  table.insert(lines, "  <leader>up  - Toggle precognition")
  table.insert(lines, "  <leader>uh  - Toggle hardtime")
  table.insert(lines, "  <leader>uz  - Toggle zen mode")

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  local width = 50
  local height = #lines
  local row = math.floor((vim.o.lines - height) / 2)
  local col = math.floor((vim.o.columns - width) / 2)
  vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    row = row,
    col = col,
    width = width,
    height = height,
    style = "minimal",
    border = "rounded",
    title = " Toggles ",
    title_pos = "center",
  })
  vim.bo[buf].modifiable = false
  vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = buf, silent = true })
  vim.keymap.set("n", "<Esc>", "<cmd>close<cr>", { buffer = buf, silent = true })
end

-- Create user commands
vim.api.nvim_create_user_command("ToggleAnimations", function() M.toggle_all_animations() end, { desc = "Toggle all animations" })
vim.api.nvim_create_user_command("ToggleTransparency", function() M.toggle("transparency_mode") end, { desc = "Cycle transparency mode" })
vim.api.nvim_create_user_command("ShowToggles", function() M.show_all() end, { desc = "Show all toggles" })

-- Keymaps for quick access
local map = vim.keymap.set
map("n", "<leader>uT", M.show_all, { desc = "Show All Toggles" })
map("n", "<leader>ua", M.toggle_all_animations, { desc = "Toggle All Animations" })

return M