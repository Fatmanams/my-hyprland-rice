-- Lightweight multi-page PDF viewer (zero extra plugins or luarocks).
-- Image mode renders pages via pdftoppm and displays them with snacks.image (Ghostty/Kitty).
-- Text mode renders pages via pdftotext and serves as automatic fallback on unsupported terminals.
local M = {}

local uv = vim.uv or vim.loop

local DEFAULT_DPI = 150
local MIN_DPI = 75
local MAX_DPI = 300
local DPI_STEP = 50
local MAX_IMAGE_CACHE_PAGES = 1 -- prefetch neighbors (+/- N pages)

local SAVED_WIN_OPTS = {
  "number",
  "relativenumber",
  "signcolumn",
  "foldcolumn",
  "list",
  "spell",
  "statuscolumn",
  "wrap",
  "cursorline",
  "winbar",
}

local next_viewer_id = 0
local states_by_id = {} ---@type table<integer, table>
local states_by_buf = {} ---@type table<integer, table>
local warned_text_fallback = false
local group = vim.api.nvim_create_augroup("user_pdfview", { clear = true })

-- Restore window-local options whenever a non-PDF buffer replaces a PDF view in a window.
vim.api.nvim_create_autocmd("BufWinEnter", {
  group = group,
  callback = function(ev)
    local win = vim.api.nvim_get_current_win()
    local saved = vim.w[win].pdfview_saved_wo
    if saved and vim.bo[ev.buf].filetype ~= "pdfview" then
      for opt, val in pairs(saved) do
        pcall(function()
          vim.wo[win][opt] = val
        end)
      end
      vim.w[win].pdfview_saved_wo = nil
    end
  end,
})

---@param value integer
---@param lo integer
---@param hi integer
---@return integer
local function clamp(value, lo, hi)
  if value < lo then
    return lo
  end
  if value > hi then
    return hi
  end
  return value
end

---@param page integer
---@param total integer?
---@return integer
function M._clamp_page(page, total)
  local p = math.floor(tonumber(page) or 1)
  if p < 1 then
    p = 1
  end
  if total and total > 0 and p > total then
    p = total
  end
  return p
end

---@param dpi integer
---@return integer
function M._clamp_dpi(dpi)
  return clamp(math.floor(tonumber(dpi) or DEFAULT_DPI), MIN_DPI, MAX_DPI)
end

---@param stdout string
---@return integer?
function M._parse_page_count(stdout)
  local count = stdout:match("[Pp]ages:%s*(%d+)")
  return count and tonumber(count) or nil
end

---@param stdout string
---@return string?
function M._parse_title(stdout)
  local title = stdout:match("Title:%s*([^\r\n]+)")
  if not title then
    return nil
  end
  title = vim.trim(title)
  return title ~= "" and title or nil
end

---@param path string
---@param stat table?
---@return string
function M._cache_dir_for(path, stat)
  local mtime = (stat and stat.mtime and stat.mtime.sec) or 0
  local nsec = (stat and stat.mtime and stat.mtime.nsec) or 0
  local size = (stat and stat.size) or 0
  local key = vim.fn.sha256(string.format("%s:%d:%d:%d", path, mtime, nsec, size)):sub(1, 16)
  return vim.fs.joinpath(vim.fn.stdpath("cache"), "pdfview", key)
end

---@param state table
---@return string
function M._format_winbar(state)
  local name = vim.fn.fnamemodify(state.path, ":t"):gsub("%%", "%%%%")
  local page_label = state.total_pages and string.format("%d/%d", state.page, state.total_pages)
    or string.format("%d", state.page)
  local mode_label = state.mode == "image" and string.format("image %ddpi", state.dpi) or "text"
  return string.format("  %s · Page %s · %s  [j/k] [t] [+/-] [r] [o] [q]", name, page_label, mode_label)
end

---@return boolean ok, string? reason
local function check_image_support()
  if vim.fn.executable("pdftoppm") ~= 1 then
    return false, "pdftoppm not found (install poppler-utils)"
  end
  local ok, snacks = pcall(require, "snacks")
  if not ok or not snacks or not snacks.image then
    return false, "snacks.image not loaded"
  end
  if not snacks.image.buf or type(snacks.image.buf.attach) ~= "function" then
    return false, "snacks.image.buf.attach unavailable"
  end
  if type(snacks.image.supports_terminal) == "function" and not snacks.image.supports_terminal() then
    return false, "terminal lacks Kitty graphics protocol (using text mode)"
  end
  return true, nil
end

---@param state table
local function stop_watch(state)
  if state.watch_timer then
    if not state.watch_timer:is_closing() then
      state.watch_timer:stop()
      state.watch_timer:close()
    end
    state.watch_timer = nil
  end
  if state.watch_handle then
    if not state.watch_handle:is_closing() then
      state.watch_handle:stop()
      state.watch_handle:close()
    end
    state.watch_handle = nil
  end
end

---@param state table
local function destroy_state(state)
  stop_watch(state)
  if state.buf then
    states_by_buf[state.buf] = nil
  end
  states_by_id[state.id] = nil
end

---@param buf integer
---@return table?
local function get_state(buf)
  return states_by_buf[buf]
end

---@param state table
---@param page integer
---@param dpi integer
---@return string prefix, string png_path
local function page_png_paths(state, page, dpi)
  local prefix = vim.fs.joinpath(state.cache_dir, string.format("p%d_r%d_g%d", page, dpi, state.reload_gen))
  return prefix, prefix .. ".png"
end

---@param path string
---@param stat table?
---@return string
local function file_signature(path, stat)
  stat = stat or uv.fs_stat(path)
  local mtime = (stat and stat.mtime and stat.mtime.sec) or 0
  local nsec = (stat and stat.mtime and stat.mtime.nsec) or 0
  local size = (stat and stat.size) or 0
  return string.format("%d:%d:%d", mtime, nsec, size)
end

---@param state table
---@param buf integer
---@param lines string[]
local function set_buf_lines(state, buf, lines)
  if not vim.api.nvim_buf_is_valid(buf) then
    return
  end
  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
end

---@param win integer
local function save_win_opts(win)
  if vim.w[win].pdfview_saved_wo then
    return
  end
  local saved = {}
  for _, opt in ipairs(SAVED_WIN_OPTS) do
    saved[opt] = vim.wo[win][opt]
  end
  vim.w[win].pdfview_saved_wo = saved
end

---@param win integer
local function restore_win_opts(win)
  local saved = vim.w[win].pdfview_saved_wo
  if not saved then
    return
  end
  for opt, val in pairs(saved) do
    pcall(function()
      vim.wo[win][opt] = val
    end)
  end
  vim.w[win].pdfview_saved_wo = nil
end

---@param state table
---@return integer[] wins
local function find_viewer_wins(state)
  local wins = {}
  local seen = {}
  if state.buf and vim.api.nvim_buf_is_valid(state.buf) then
    for _, w in ipairs(vim.fn.win_findbuf(state.buf) or {}) do
      if vim.api.nvim_win_is_valid(w) and not seen[w] then
        seen[w] = true
        table.insert(wins, w)
      end
    end
  elseif state.win and vim.api.nvim_win_is_valid(state.win) then
    -- Initial open with no source buffer: render strictly in the originating window.
    table.insert(wins, state.win)
  end
  if #wins > 0 then
    state.win = wins[1]
  end
  return wins
end

---@param state table
---@return boolean
local function cache_dir_shared(state)
  for id, other in pairs(states_by_id) do
    if id ~= state.id and other.cache_dir == state.cache_dir then
      return true
    end
  end
  return false
end

---@param buf integer
---@param base_name string
---@param viewer_id integer
local function set_unique_buf_name(buf, base_name, viewer_id)
  local ok = pcall(vim.api.nvim_buf_set_name, buf, base_name)
  if not ok then
    pcall(vim.api.nvim_buf_set_name, buf, string.format("%s #%d", base_name, viewer_id))
  end
end

---@param state table
---@param mode "image"|"text"
---@param lines string[]
---@param png_path string?
local function show_in_buffer(state, mode, lines, png_path)
  local wins = find_viewer_wins(state)
  if #wins == 0 then
    destroy_state(state)
    return
  end

  local old_buf = state.buf
  -- Fresh buffer per render lets snacks.image tear down the previous placement cleanly on wipeout.
  local new_buf = vim.api.nvim_create_buf(true, true)
  -- Avoid "/" in buffer name so fnamemodify(":t") and bufferline display the full title.
  local page_label = state.total_pages and string.format("p%d of %d", state.page, state.total_pages)
    or string.format("p%d", state.page)
  local title = string.format("[PDF] %s [%s]", vim.fn.fnamemodify(state.path, ":t"), page_label)
  set_unique_buf_name(new_buf, title, state.id)

  vim.bo[new_buf].buftype = "nofile"
  vim.bo[new_buf].bufhidden = "wipe"
  vim.bo[new_buf].swapfile = false
  vim.bo[new_buf].filetype = "pdfview"
  vim.bo[new_buf].modifiable = false

  set_buf_lines(state, new_buf, lines)

  -- Register state.buf before deleting old_buf so BufWipeout ignores the outgoing page buffer.
  state.buf = new_buf
  state.win = wins[1]
  states_by_buf[new_buf] = state
  if old_buf then
    states_by_buf[old_buf] = nil
  end

  M._attach_keymaps(new_buf, state)
  vim.api.nvim_create_autocmd("BufWipeout", {
    group = group,
    buffer = new_buf,
    once = true,
    callback = function()
      if state.buf == new_buf then
        destroy_state(state)
      end
    end,
  })
  vim.api.nvim_create_autocmd({ "BufEnter", "FocusGained" }, {
    group = group,
    buffer = new_buf,
    callback = function()
      M._check_external_change(state)
    end,
  })

  local winbar = M._format_winbar(state)
  for _, win in ipairs(wins) do
    save_win_opts(win)
    vim.api.nvim_win_set_buf(win, new_buf)

    local wo = vim.wo[win]
    wo.number = false
    wo.relativenumber = false
    wo.signcolumn = "no"
    wo.foldcolumn = "0"
    wo.list = false
    wo.spell = false
    wo.statuscolumn = ""
    if mode == "image" then
      wo.wrap = false
      wo.cursorline = false
    else
      wo.wrap = true
      wo.cursorline = true
    end
    wo.winbar = winbar
  end

  if old_buf and old_buf ~= new_buf and vim.api.nvim_buf_is_valid(old_buf) then
    local other_wins = vim.fn.win_findbuf(old_buf)
    if not other_wins or #other_wins == 0 then
      pcall(vim.api.nvim_buf_delete, old_buf, { force = true })
    end
  end

  if mode == "image" and png_path then
    local ok, snacks = pcall(require, "snacks")
    if ok and snacks.image and snacks.image.buf and type(snacks.image.buf.attach) == "function" then
      local attached, err = pcall(snacks.image.buf.attach, new_buf, { src = png_path })
      if not attached then
        vim.notify("PDF image render failed: " .. tostring(err), vim.log.levels.WARN, { title = "PDF View" })
        state.mode = "text"
        M._render(state)
      end
    end
  end
end

---@param state table
---@param page integer
---@param dpi integer
---@param cb fun(png_path: string?, err: string?)
local function render_page_png(state, page, dpi, cb)
  if vim.fn.executable("pdftoppm") ~= 1 then
    cb(nil, "pdftoppm not found (install poppler-utils)")
    return
  end

  local prefix, png_path = page_png_paths(state, page, dpi)
  if uv.fs_stat(png_path) then
    cb(png_path, nil)
    return
  end

  vim.fn.mkdir(state.cache_dir, "p")
  local inflight_key = png_path
  if state.inflight[inflight_key] then
    table.insert(state.inflight[inflight_key], cb)
    return
  end
  state.inflight[inflight_key] = { cb }

  vim.system({
    "pdftoppm",
    "-png",
    "-r",
    tostring(dpi),
    "-f",
    tostring(page),
    "-l",
    tostring(page),
    "-singlefile",
    state.path,
    prefix,
  }, { text = true }, function(result)
    vim.schedule(function()
      local callbacks = state.inflight[inflight_key] or {}
      state.inflight[inflight_key] = nil
      if result.code == 0 and uv.fs_stat(png_path) then
        for _, fn in ipairs(callbacks) do
          fn(png_path, nil)
        end
      else
        local err = (result.stderr and result.stderr ~= "") and vim.trim(result.stderr) or "pdftoppm failed"
        for _, fn in ipairs(callbacks) do
          fn(nil, err)
        end
      end
    end)
  end)
end

---@param state table
---@param page integer
---@param cb fun(lines: string[]?, err: string?)
local function render_page_text(state, page, cb)
  if vim.fn.executable("pdftotext") ~= 1 then
    cb(nil, "pdftotext not found (install poppler-utils)")
    return
  end

  vim.system(
    { "pdftotext", "-layout", "-f", tostring(page), "-l", tostring(page), state.path, "-" },
    { text = true },
    function(result)
      vim.schedule(function()
        if result.code ~= 0 then
          local err = (result.stderr and result.stderr ~= "") and vim.trim(result.stderr) or "pdftotext failed"
          cb(nil, err)
          return
        end
        local text = (result.stdout or ""):gsub("\f", ""):gsub("\r\n", "\n")
        local lines = vim.split(text, "\n", { plain = true })
        -- Trim trailing empty lines produced by pdftotext page padding.
        while #lines > 1 and lines[#lines] == "" do
          table.remove(lines)
        end
        if #lines == 0 or (#lines == 1 and lines[1] == "") then
          lines = { string.format("(No extractable text on page %d)", page) }
        end
        cb(lines, nil)
      end)
    end
  )
end

---@param state table
local function prefetch_neighbors(state)
  if state.mode ~= "image" then
    return
  end
  for delta = 1, MAX_IMAGE_CACHE_PAGES do
    for _, target in ipairs({ state.page + delta, state.page - delta }) do
      local clamped = M._clamp_page(target, state.total_pages)
      if clamped ~= state.page then
        render_page_png(state, clamped, state.dpi, function() end)
      end
    end
  end
end

---@param state table
---@param cb fun()
local function ensure_info(state, cb)
  if state.info_loaded then
    cb()
    return
  end
  if vim.fn.executable("pdfinfo") ~= 1 then
    state.info_loaded = true
    cb()
    return
  end

  local gen = state.info_gen
  vim.system({ "pdfinfo", state.path }, { text = true }, function(result)
    vim.schedule(function()
      if gen ~= state.info_gen or not states_by_id[state.id] then
        return
      end
      state.info_loaded = true
      if result.code == 0 and result.stdout then
        state.total_pages = M._parse_page_count(result.stdout)
        state.title = M._parse_title(result.stdout)
      end
      cb()
    end)
  end)
end

---@param state table
function M._render(state)
  if not states_by_id[state.id] then
    return
  end

  state.render_seq = state.render_seq + 1
  local seq = state.render_seq
  state.page = M._clamp_page(state.page, state.total_pages)

  ensure_info(state, function()
    if seq ~= state.render_seq or not states_by_id[state.id] then
      return
    end
    state.page = M._clamp_page(state.page, state.total_pages)

    if state.mode == "image" then
      local ok, reason = check_image_support()
      if not ok then
        state.mode = "text"
        if not warned_text_fallback and reason then
          warned_text_fallback = true
          vim.notify(reason, vim.log.levels.INFO, { title = "PDF View" })
        end
      end
    end

    if state.mode == "image" then
      render_page_png(state, state.page, state.dpi, function(png_path, err)
        if seq ~= state.render_seq or not states_by_id[state.id] then
          return
        end
        if png_path then
          show_in_buffer(state, "image", { "" }, png_path)
          prefetch_neighbors(state)
        else
          vim.notify("PDF render error: " .. tostring(err), vim.log.levels.ERROR, { title = "PDF View" })
          show_in_buffer(state, "text", { "Failed to render PDF page: " .. tostring(err) }, nil)
        end
      end)
    else
      render_page_text(state, state.page, function(lines, err)
        if seq ~= state.render_seq or not states_by_id[state.id] then
          return
        end
        if lines then
          show_in_buffer(state, "text", lines, nil)
        else
          vim.notify("PDF text error: " .. tostring(err), vim.log.levels.ERROR, { title = "PDF View" })
          show_in_buffer(state, "text", { "Failed to extract PDF text: " .. tostring(err) }, nil)
        end
      end)
    end
  end)
end

---@param state table
---@param force boolean?
function M._reload(state, force)
  local stat = uv.fs_stat(state.path)
  if not stat then
    vim.notify("PDF file not found: " .. state.path, vim.log.levels.ERROR, { title = "PDF View" })
    return
  end
  local sig = file_signature(state.path, stat)
  if not force and sig == state.file_sig then
    return
  end
  state.file_sig = sig
  state.cache_dir = M._cache_dir_for(state.path, stat)
  state.info_gen = state.info_gen + 1
  state.info_loaded = false
  state.total_pages = nil
  state.title = nil
  if force then
    state.reload_gen = state.reload_gen + 1
    if next(state.inflight) == nil and not cache_dir_shared(state) then
      vim.fn.delete(state.cache_dir, "rf")
    end
  end
  M._render(state)
end

---@param state table
function M._check_external_change(state)
  if not states_by_id[state.id] then
    return
  end
  local stat = uv.fs_stat(state.path)
  if stat and file_signature(state.path, stat) ~= state.file_sig then
    M._reload(state, false)
  end
end

---@param state table
local function start_watch(state)
  stop_watch(state)
  local dir = vim.fs.dirname(state.path)
  local target_name = vim.fs.basename(state.path)
  if not dir or not uv.fs_stat(dir) then
    return
  end
  local handle = uv.new_fs_event()
  if not handle then
    return
  end
  local timer = uv.new_timer()
  local ok = handle:start(dir, {}, function(err, filename)
    if err or (filename and filename ~= target_name) or not timer or timer:is_closing() then
      return
    end
    timer:start(
      200,
      0,
      vim.schedule_wrap(function()
        M._check_external_change(state)
      end)
    )
  end)
  if ok == 0 or ok == true then
    state.watch_handle = handle
    state.watch_timer = timer
  else
    handle:close()
    if timer then
      timer:close()
    end
  end
end

---@param state table
---@param delta integer
function M._step_page(state, delta)
  local target = M._clamp_page(state.page + delta, state.total_pages)
  if target == state.page then
    return
  end
  state.page = target
  M._render(state)
end

---@param state table
---@param page integer
function M._goto_page(state, page)
  local target = M._clamp_page(page, state.total_pages)
  if target == state.page then
    return
  end
  state.page = target
  M._render(state)
end

---@param state table
---@param delta integer
local function step_dpi(state, delta)
  local target = M._clamp_dpi(state.dpi + delta)
  if target == state.dpi then
    return
  end
  state.dpi = target
  if state.mode == "image" then
    M._render(state)
  else
    vim.notify("PDF render DPI set to " .. target .. " (switch to image mode with t)", vim.log.levels.INFO, {
      title = "PDF View",
    })
  end
end

---@param state table
local function close_viewer(state)
  local buf = state.buf
  local cur_win = vim.api.nvim_get_current_win()
  local buf_wins = (buf and vim.api.nvim_buf_is_valid(buf)) and (vim.fn.win_findbuf(buf) or {}) or {}

  -- If the PDF is visible in multiple splits, close only the current split.
  if #buf_wins > 1 and vim.api.nvim_win_is_valid(cur_win) then
    pcall(vim.api.nvim_win_close, cur_win, true)
    return
  end

  local win = buf_wins[1] or state.win
  destroy_state(state)

  if #vim.api.nvim_tabpage_list_wins(0) > 1 and win and vim.api.nvim_win_is_valid(win) then
    pcall(vim.api.nvim_win_close, win, true)
  elseif buf and vim.api.nvim_buf_is_valid(buf) then
    local listed = vim.tbl_filter(function(b)
      return b ~= buf and vim.bo[b].buflisted and vim.api.nvim_buf_is_valid(b)
    end, vim.api.nvim_list_bufs())
    if #listed > 0 then
      pcall(vim.cmd, "buffer " .. listed[1])
    else
      vim.cmd("enew")
    end
    if win and vim.api.nvim_win_is_valid(win) then
      restore_win_opts(win)
    end
  end

  if buf and vim.api.nvim_buf_is_valid(buf) then
    pcall(vim.api.nvim_buf_delete, buf, { force = true })
  end
end

---@param buf integer
---@param state table
function M._attach_keymaps(buf, state)
  local function map(lhs, fn, desc)
    vim.keymap.set("n", lhs, fn, { buffer = buf, silent = true, nowait = true, desc = desc })
  end

  -- Page navigation works in both image and text modes
  map("]p", function()
    M._step_page(state, vim.v.count1)
  end, "PDF Next Page")
  map("[p", function()
    M._step_page(state, -vim.v.count1)
  end, "PDF Prev Page")
  map("<PageDown>", function()
    M._step_page(state, vim.v.count1)
  end, "PDF Next Page")
  map("<PageUp>", function()
    M._step_page(state, -vim.v.count1)
  end, "PDF Prev Page")

  -- In image mode there is nothing to scroll vertically, so j/k/gg/G turn pages directly
  if state.mode == "image" then
    map("j", function()
      M._step_page(state, vim.v.count1)
    end, "PDF Next Page")
    map("<Down>", function()
      M._step_page(state, vim.v.count1)
    end, "PDF Next Page")
    map("k", function()
      M._step_page(state, -vim.v.count1)
    end, "PDF Prev Page")
    map("<Up>", function()
      M._step_page(state, -vim.v.count1)
    end, "PDF Prev Page")
    map("gg", function()
      M._goto_page(state, vim.v.count > 0 and vim.v.count or 1)
    end, "PDF First / [count] Page")
    map("G", function()
      M._goto_page(state, vim.v.count > 0 and vim.v.count or (state.total_pages or state.page))
    end, "PDF Last / [count] Page")
  end

  map("p", function()
    local total = state.total_pages and ("1-" .. state.total_pages) or "1+"
    vim.ui.input({ prompt = string.format("Go to page (%s): ", total) }, function(input)
      local page = input and tonumber(input)
      if page then
        M._goto_page(state, page)
      end
    end)
  end, "PDF Go to Page")

  map("t", function()
    if state.mode == "image" then
      state.mode = "text"
      M._render(state)
    else
      local ok, reason = check_image_support()
      if not ok then
        vim.notify(reason or "Image mode unavailable", vim.log.levels.WARN, { title = "PDF View" })
        return
      end
      state.mode = "image"
      M._render(state)
    end
  end, "PDF Toggle Image/Text Mode")

  map("+", function()
    step_dpi(state, DPI_STEP)
  end, "PDF Increase Render DPI")
  map("=", function()
    step_dpi(state, DPI_STEP)
  end, "PDF Increase Render DPI")
  map("-", function()
    step_dpi(state, -DPI_STEP)
  end, "PDF Decrease Render DPI")
  -- Preserve normal `0` (start-of-line) motion in text mode
  if state.mode == "image" then
    map("0", function()
      state.dpi = DEFAULT_DPI
      M._render(state)
    end, "PDF Reset Render DPI")
  end

  map("r", function()
    M._reload(state, true)
  end, "PDF Reload")

  map("o", function()
    if vim.ui and type(vim.ui.open) == "function" then
      local _, err = vim.ui.open(state.path)
      if err then
        vim.notify("Failed to open PDF externally: " .. tostring(err), vim.log.levels.ERROR, { title = "PDF View" })
      end
    end
  end, "PDF Open Externally")

  map("i", function()
    local lines = {
      "File: " .. state.path,
      string.format("Page: %d / %s", state.page, state.total_pages and tostring(state.total_pages) or "?"),
      string.format("Mode: %s (%d dpi)", state.mode, state.dpi),
    }
    if state.title then
      table.insert(lines, "Title: " .. state.title)
    end
    vim.notify(table.concat(lines, "\n"), vim.log.levels.INFO, { title = "PDF View" })
  end, "PDF Info")

  map("q", function()
    close_viewer(state)
  end, "PDF Close")
end

---@param path string?
---@param opts? { mode?: "image"|"text", page?: integer, source_buf?: integer }
function M.open(path, opts)
  opts = opts or {}
  local cur_buf = vim.api.nvim_get_current_buf()
  if not path or path == "" then
    local existing = get_state(cur_buf)
    if existing then
      path = existing.path
    else
      vim.ui.input({ prompt = "PDF path: ", completion = "file" }, function(input)
        if input and input ~= "" then
          M.open(input, opts)
        end
      end)
      return
    end
  end

  local abs_path = vim.fn.fnamemodify(path, ":p")
  local stat = uv.fs_stat(abs_path)
  if not stat then
    vim.notify("PDF file not found: " .. abs_path, vim.log.levels.ERROR, { title = "PDF View" })
    return
  end

  -- Defer terminal graphics detection to M._render() so UIEnter has already completed.
  local initial_mode = opts.mode or "image"

  next_viewer_id = next_viewer_id + 1
  local state = {
    id = next_viewer_id,
    path = abs_path,
    page = M._clamp_page(opts.page or 1, nil),
    total_pages = nil,
    title = nil,
    dpi = DEFAULT_DPI,
    mode = initial_mode,
    file_sig = file_signature(abs_path, stat),
    cache_dir = M._cache_dir_for(abs_path, stat),
    info_loaded = false,
    info_gen = 0,
    render_seq = 0,
    reload_gen = 0,
    inflight = {},
    buf = opts.source_buf,
    win = vim.api.nvim_get_current_win(),
    watch_handle = nil,
    watch_timer = nil,
  }
  states_by_id[state.id] = state
  if state.buf then
    local source_buf = state.buf
    vim.bo[source_buf].buftype = "nofile"
    vim.bo[source_buf].bufhidden = "wipe"
    vim.bo[source_buf].swapfile = false
    vim.bo[source_buf].buflisted = false
    vim.bo[source_buf].filetype = "pdfview"
    states_by_buf[source_buf] = state
    vim.api.nvim_create_autocmd("BufWipeout", {
      group = group,
      buffer = source_buf,
      once = true,
      callback = function()
        if state.buf == source_buf then
          destroy_state(state)
        end
      end,
    })
  end

  start_watch(state)

  -- Defer initial render until UI enters so terminal dimensions and graphics detection are ready.
  if vim.v.vim_did_enter == 1 or #vim.api.nvim_list_uis() == 0 then
    vim.schedule(function()
      M._render(state)
    end)
  else
    vim.api.nvim_create_autocmd("UIEnter", {
      group = group,
      once = true,
      callback = function()
        M._render(state)
      end,
    })
  end
end

---@param page integer
function M.goto_page(page)
  local state = get_state(vim.api.nvim_get_current_buf())
  if not state then
    vim.notify("Current buffer is not a PDF view", vim.log.levels.WARN, { title = "PDF View" })
    return
  end
  M._goto_page(state, page)
end

return M
