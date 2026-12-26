-- Automatic Omarchy theme compatibility (no LazyVim, no manual Neovim controls).
-- Mirrors Omarchy 4 (~/.local/state/omarchy) and Omarchy 3 (~/.config/omarchy)
-- so switching themes from Omarchy's theme changer updates Neovim live.
local M = {}

local uv = vim.uv or vim.loop
local handles = {}
local watch_timer = nil

-- Return Omarchy root dirs (state dir for Omarchy 4, config dir for Omarchy 3).
---@return string[]
function M.root_dirs()
  local state_home = vim.env.XDG_STATE_HOME or vim.fs.joinpath(vim.fn.expand("~"), ".local", "state")
  local config_home = vim.env.XDG_CONFIG_HOME or vim.fs.joinpath(vim.fn.expand("~"), ".config")
  return {
    vim.fs.joinpath(state_home, "omarchy"),
    vim.fs.joinpath(config_home, "omarchy"),
  }
end

-- Return candidate paths for Omarchy's active neovim.lua spec.
---@return string[]
function M.theme_paths()
  local paths = {}
  for _, root in ipairs(M.root_dirs()) do
    table.insert(paths, vim.fs.joinpath(root, "current", "theme", "neovim.lua"))
  end
  return paths
end

-- True when an Omarchy directory exists on this machine (Linux Omarchy).
---@return boolean
function M.is_present()
  for _, root in ipairs(M.root_dirs()) do
    if uv.fs_stat(root) then
      return true
    end
  end
  return false
end

-- Return the first existing Omarchy neovim.lua path, or nil outside Omarchy.
---@return string?
function M.find_theme_file()
  for _, path in ipairs(M.theme_paths()) do
    if uv.fs_stat(path) then
      return path
    end
  end
  return nil
end

-- Normalize known stale colorscheme aliases emitted by older Omarchy templates.
---@param name string?
---@return string?
local function normalize_colorscheme(name)
  if type(name) ~= "string" or name == "" then
    return nil
  end
  if name == "catppuccin-nvim" then
    return "catppuccin-mocha"
  end
  return name
end

-- Parse an Omarchy neovim.lua file while stripping any LazyVim/LazyVim entry.
---@param path string?
---@return table[] specs, string? colorscheme, string? source_path
function M.load_spec(path)
  path = path or M.find_theme_file()
  if not path then
    return {}, nil, nil
  end

  local ok, raw = pcall(dofile, path)
  if not ok or type(raw) ~= "table" then
    return {}, nil, path
  end

  -- Support single-plugin return table `{ "owner/repo", opts = ... }`
  if type(raw[1]) == "string" then
    raw = { raw }
  end

  local specs = {}
  local colorscheme = nil

  for _, entry in ipairs(raw) do
    if type(entry) == "table" and type(entry[1]) == "string" then
      if entry[1] == "LazyVim/LazyVim" then
        if type(entry.opts) == "table" and type(entry.opts.colorscheme) == "string" then
          colorscheme = normalize_colorscheme(entry.opts.colorscheme)
        end
      else
        entry.lazy = false
        entry.priority = math.max(entry.priority or 1000, 1001)
        table.insert(specs, entry)
      end
    end
  end

  return specs, colorscheme, path
end

-- Highlight groups cleared when toggles.transparent is true across any Omarchy theme.
local transparent_groups = {
  "Normal",
  "NormalNC",
  "NormalFloat",
  "FloatBorder",
  "FloatTitle",
  "SignColumn",
  "EndOfBuffer",
  "FoldColumn",
  "LineNr",
  "StatusLine",
  "StatusLineNC",
  "WinBar",
  "WinBarNC",
  "Pmenu",
}

-- Clear background fills on the active colorscheme when transparency is enabled.
---@param enabled boolean
function M.apply_transparency(enabled)
  if not enabled then
    return
  end
  for _, group in ipairs(transparent_groups) do
    local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = group, link = false })
    if ok and hl then
      hl.bg = nil
      hl.ctermbg = nil
      pcall(vim.api.nvim_set_hl, 0, group, hl)
    end
  end
end

-- Re-apply whatever theme Omarchy's theme changer just staged (called by watcher only).
---@param fallback? fun()
function M.apply_active(fallback)
  local toggles = require("config.toggles")
  local specs, scheme, path = M.load_spec()
  if not path then
    if fallback then
      fallback()
    end
    return
  end

  -- Re-run setup on loaded theme modules carrying live color opts (e.g. aether.nvim)
  for _, entry in ipairs(specs) do
    local mod_name = entry.name or (entry[1] and entry[1]:match("/([%w%._%-]+)$"))
    if mod_name then
      mod_name = mod_name:gsub("%.nvim$", "")
      local mod = package.loaded[mod_name]
      if type(entry.opts) == "table" and type(mod) == "table" and type(mod.setup) == "function" then
        pcall(mod.setup, entry.opts)
      end
    end
  end

  if scheme then
    local ok = pcall(vim.cmd.colorscheme, scheme)
    if not ok then
      if fallback then
        fallback()
      end
      return
    end
  elseif fallback then
    fallback()
    return
  end

  M.apply_transparency(toggles.transparent)

  -- Refresh lualine so bar accents follow the new Omarchy theme
  if package.loaded["lualine"] then
    local bar_theme = vim.g.colors_name == "tokyonight-night" and "tokyonight" or "auto"
    pcall(function()
      require("lualine").setup({ options = { theme = bar_theme } })
    end)
  end
end

-- Stop all active libuv filesystem watchers.
function M.stop_watcher()
  if watch_timer then
    watch_timer:stop()
    watch_timer:close()
    watch_timer = nil
  end
  for path, handle in pairs(handles) do
    if handle and not handle:is_closing() then
      handle:stop()
      handle:close()
    end
    handles[path] = nil
  end
end

local function watch_dir(dir, on_event)
  if handles[dir] or not uv.fs_stat(dir) then
    return
  end
  local h = uv.new_fs_event()
  if not h then
    return
  end
  local ok = h:start(dir, {}, function(err, filename)
    if not err then
      on_event(filename)
    end
  end)
  if ok == 0 or ok == true then
    handles[dir] = h
  else
    h:close()
  end
end

-- Watch Omarchy's anchor/current/theme dirs so atomic swaps from Omarchy's theme changer reload live.
---@param fallback? fun()
function M.start_watcher(fallback)
  M.stop_watcher()
  if not M.is_present() then
    return
  end

  watch_timer = uv.new_timer()
  local function schedule()
    if not watch_timer then
      return
    end
    watch_timer:start(
      150,
      0,
      vim.schedule_wrap(function()
        -- Re-attach theme dir watcher after atomic symlink/dir replacement
        for _, root in ipairs(M.root_dirs()) do
          watch_dir(vim.fs.joinpath(root, "current", "theme"), schedule)
          watch_dir(vim.fs.joinpath(root, "current"), schedule)
        end
        M.apply_active(fallback)
      end)
    )
  end

  for _, root in ipairs(M.root_dirs()) do
    watch_dir(root, schedule)
    watch_dir(vim.fs.joinpath(root, "current"), schedule)
    watch_dir(vim.fs.joinpath(root, "current", "theme"), schedule)
  end
end

return M
