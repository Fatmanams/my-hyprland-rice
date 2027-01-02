-- Central switches for animations and visual effects.
-- Every plugin with an effect reads its initial state from here.
local M = {
  -- Master switch for smooth animations
  animations = true,
  -- Transparent background (native tokyonight / UI highlight clearing)
  transparent = true,
  -- Smooth scrolling via snacks.scroll
  smooth_scroll = true,
  -- Expressive cursor glide via smear-cursor.nvim
  smear_cursor = true,
  -- Indent guides and active scope highlight via snacks.indent/scope
  indent_guides = true,
  -- LSP document word highlights via snacks.words
  word_highlight = true,
  -- Pinned function/class header at top of window via treesitter-context
  treesitter_context = true,
}

-- Optional callback registered by colorscheme.lua so full theme opts are reapplied
---@type fun(transparent: boolean)?
M.on_transparency = nil

-- Flip a toggle flag and notify the user of its new state.
---@param name string
---@return boolean?
function M.toggle(name)
  if M[name] == nil then
    vim.notify("Unknown toggle: " .. tostring(name), vim.log.levels.WARN, { title = "Toggles" })
    return nil
  end
  M[name] = not M[name]
  vim.notify(string.format("%s: %s", name, M[name] and "ON" or "OFF"), vim.log.levels.INFO, { title = "Toggles" })
  return M[name]
end

-- True only when both the master animations switch and the feature flag are enabled.
---@param name string
---@return boolean
function M.anim(name)
  return M.animations and (M[name] == true)
end

local function apply_effects()
  local ok_sc, sc = pcall(require, "smear_cursor")
  if ok_sc then
    sc.enabled = M.anim("smear_cursor")
  end
  local ok_sn, snacks = pcall(require, "snacks")
  if ok_sn and snacks.scroll then
    if M.anim("smooth_scroll") then
      snacks.scroll.enable()
    else
      snacks.scroll.disable()
    end
  end
end

-- Toggle transparent background using the theme callback (works across Omarchy themes).
function M.toggle_transparency()
  M.toggle("transparent")
  if M.on_transparency then
    M.on_transparency(M.transparent)
  end
end

-- Toggle smear-cursor.nvim at runtime if loaded.
function M.toggle_smear()
  M.toggle("smear_cursor")
  apply_effects()
end

-- Toggle snacks.scroll at runtime if loaded.
function M.toggle_scroll()
  M.toggle("smooth_scroll")
  apply_effects()
end

-- Flip the master animations switch and update loaded animation plugins.
function M.toggle_animations()
  M.toggle("animations")
  apply_effects()
end

-- Toggle Snacks indent guides at runtime.
function M.toggle_indent_guides()
  M.toggle("indent_guides")
  local ok, snacks = pcall(require, "snacks")
  if ok and snacks.indent then
    if M.indent_guides then
      snacks.indent.enable()
    else
      snacks.indent.disable()
    end
  end
end

-- Toggle Snacks LSP word highlight at runtime.
function M.toggle_word_highlight()
  M.toggle("word_highlight")
  local ok, snacks = pcall(require, "snacks")
  if ok and snacks.words then
    if M.word_highlight then
      snacks.words.enable()
    else
      snacks.words.disable()
    end
  end
end

return M
