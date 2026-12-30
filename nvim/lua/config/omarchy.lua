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

-- Point every aether.nvim owner (omacom, bjarneo) at one plugin, so two copies are never installed or loaded.
local function unify_aether(spec)
  if type(spec) == "string" then
    if not spec:match("/aether%.nvim$") then
      return spec
    end
    spec = { spec }
  end
  if type(spec) ~= "table" then
    return spec
  end
  if type(spec[1]) == "string" and spec[1]:match("/aether%.nvim$") then
    spec[1], spec.name, spec.branch = "omacom/aether.nvim", "aether", "v3"
  end
  local deps = spec.dependencies
  if type(deps) == "table" and vim.islist(deps) then
    spec.dependencies = vim.tbl_map(unify_aether, deps)
  elseif deps then
    spec.dependencies = unify_aether(deps)
  end
  return spec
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
        table.insert(specs, unify_aether(entry))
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

-- Load one theme-file entry's plugin, then run its setup with that entry's options.
---@param entry table
---@return string? err
local function setup_entry(entry)
  local plugins = require("lazy.core.config").plugins
  local name = entry.name or entry[1]:match("([^/]+)$")
  local plugin = plugins[name]
  if not plugin then
    -- A theme file may omit `name`, so fall back to matching the repository.
    for _, candidate in pairs(plugins) do
      if candidate.url and vim.endswith(candidate.url, "/" .. entry[1] .. ".git") then
        plugin = candidate
      end
    end
  end
  if not (plugin and plugin._.installed) then
    return name .. " is not installed, restart Neovim"
  end

  require("lazy").load({ plugins = { plugin.name } })

  local opts = type(entry.opts) == "table" and entry.opts or nil
  local ok, err = true, nil
  if type(entry.config) == "function" then
    ok, err = pcall(entry.config, plugin, opts or {})
  elseif opts then
    ok, err = pcall(function()
      require(require("lazy.core.loader").get_main(plugin)).setup(opts)
    end)
  end
  if not ok then
    return name .. " setup failed: " .. tostring(err)
  end
end

-- Refresh lualine so bar accents follow the new theme.
local function refresh_statusline()
  if package.loaded["lualine"] then
    local bar_theme = vim.g.colors_name == "tokyonight-night" and "tokyonight" or "auto"
    pcall(function()
      require("lualine").setup({ options = { theme = bar_theme } })
    end)
  end
end

-- Start each theme from a blank slate: a light theme leaves 'background' set, and gruvbox reads it.
---@param theme_file? string Omarchy marks a light theme with a `light.mode` file next to it
local function reset_highlights(theme_file)
  vim.cmd("highlight clear")
  vim.g.colors_name = nil -- or setting 'background' would reload the old colorscheme
  local light = theme_file and uv.fs_stat(vim.fs.joinpath(vim.fs.dirname(theme_file), "light.mode"))
  vim.o.background = light and "light" or "dark"
end

-- Apply the theme Omarchy has staged, or `fallback` when there is none or it fails.
---@param fallback? fun()
---@return boolean ok
---@return string message Applied colorscheme, or why the theme could not be applied
function M.apply_active(fallback)
  local specs, scheme, path = M.load_spec()
  local reason = nil

  if not path then
    reason = "no theme file at " .. table.concat(M.theme_paths(), " or ")
  elseif not scheme then
    reason = "no colorscheme found in " .. path
  else
    reset_highlights(path)
    for _, entry in ipairs(specs) do
      reason = reason or setup_entry(entry)
    end
    if not reason then
      local ok, err = pcall(vim.cmd.colorscheme, scheme)
      if not ok then
        reason = "colorscheme " .. scheme .. " failed: " .. tostring(err)
      end
    end
  end

  if not reason then
    M.apply_transparency(require("config.toggles").transparent)
  elseif fallback then
    reset_highlights()
    fallback()
  end
  refresh_statusline()
  return reason == nil, reason or scheme
end

-- Automatic apply (startup, watcher): stay quiet outside Omarchy, but never hide a broken theme.
---@param fallback? fun()
function M.apply_and_warn(fallback)
  local ok, message = M.apply_active(fallback)
  if not ok and M.find_theme_file() then
    vim.notify(message, vim.log.levels.WARN, { title = "Omarchy" })
  end
end

-- Manual reapply for :OmarchyReload. Also re-attaches the watchers.
---@param fallback? fun()
---@return boolean ok
---@return string message
function M.reload(fallback)
  if not M.is_present() then
    return false, "no Omarchy directory at " .. table.concat(M.root_dirs(), " or ")
  end
  M.start_watcher(fallback)
  return M.apply_active(fallback)
end

local function unwatch_dir(dir)
  local handle = handles[dir]
  if handle and not handle:is_closing() then
    handle:stop()
    handle:close()
  end
  handles[dir] = nil
end

-- Stop all active libuv filesystem watchers.
function M.stop_watcher()
  if watch_timer then
    watch_timer:stop()
    watch_timer:close()
    watch_timer = nil
  end
  for dir in pairs(handles) do
    unwatch_dir(dir)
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
          -- The old handle still watches the directory the swap deleted
          unwatch_dir(vim.fs.joinpath(root, "current", "theme"))
          watch_dir(vim.fs.joinpath(root, "current", "theme"), schedule)
          watch_dir(vim.fs.joinpath(root, "current"), schedule)
        end
        M.apply_and_warn(fallback)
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
