-- PDF viewer: paging and zoom on top of snacks.image.
--
-- snacks.image claims *.pdf (see lua/plugins/images.lua) and shows page 1
-- scaled to fit the window. That fit view stays snacks' own: another page is
-- the same file with snacks' `#page=N` suffix.
--
-- Zoom is something snacks cannot do: it scales an image down to fit the
-- window but never up. So a zoomed view is a separate picture of exactly the
-- visible part of the page, cut to the window's pixel size. The page is
-- rendered once per resolution, sharp enough for the zoom level, and every
-- zoom or scroll only crops that render around the view's centre.
local M = {}

local ZOOM_STEP = 1.25
local ZOOM_LEVELS = 9 -- 1.25^9 ≈ 7.5x
local PAN_STEP = 0.25 -- of the visible area, per h/j/k/l
-- Render resolutions, about 1.5x apart so consecutive zoom levels mostly share
-- one render (a page render takes ~0.5-1.5 s; a crop of it ~0.2 s). It stops at
-- 450 because past that a page is tens of megapixels, and decoding it on every
-- scroll gets slow long before the extra detail is visible.
local DPI_LADDER = { 96, 144, 216, 324, 450 }
-- The fit view is trimmed of its white margins, so the content fills more of
-- the window than the page's nominal size suggests; render that much sharper.
local TRIM_HEADROOM = 1.3

local function clamp(value, low, high)
  return math.max(low, math.min(value, high))
end

local function round(value)
  return math.floor(value + 0.5)
end

-- Inside nvim's own temp directory, which nvim deletes on exit, so renders
-- never outlive the session.
local workdir
local function path(name)
  if not workdir then
    workdir = vim.fn.tempname() .. "-pdf"
    vim.fn.mkdir(workdir, "p")
  end
  return workdir .. "/" .. name
end

-- pcall because vim.system throws when the binary is missing, which is the
-- state between editing default.nix and rebuilding.
local function pdfinfo(args)
  local ok, result = pcall(function()
    return vim.system(vim.list_extend({ "pdfinfo" }, args), { text = true }):wait()
  end)
  return ok and result.stdout or ""
end

-- Page size in inches, for picking a render resolution.
local function page_inches(file, page)
  local out = pdfinfo({ "-f", tostring(page), "-l", tostring(page), file })
  local w, h = out:match("size:%s*([%d.]+) x ([%d.]+)")
  w, h = tonumber(w) or 612, tonumber(h) or 792 -- US Letter if unreadable
  local rot = tonumber(out:match("rot:%s*(%d+)")) or 0
  if rot % 180 == 90 then
    w, h = h, w
  end
  return w / 72, h / 72
end

-- Writes `out` with magick unless it already exists, then calls back. Output
-- goes to a temp name first and is renamed into place, so "the file exists"
-- always means "the file is complete"; concurrent requests for the same file
-- share one process.
local pending = {}
local function produce(out, args, callback)
  if vim.uv.fs_stat(out) then
    return callback(true)
  end
  if pending[out] then
    return table.insert(pending[out], callback)
  end
  pending[out] = { callback }
  local tmp = out .. ".part"
  local cmd = vim.list_extend({ "magick" }, args)
  table.insert(cmd, "png:" .. tmp)
  local function finish(ok, err)
    if ok then
      ok = vim.uv.fs_rename(tmp, out) ~= nil
    end
    local waiting = pending[out]
    pending[out] = nil
    if not ok then
      vim.notify("PDF render failed:\n" .. (err or ""), vim.log.levels.ERROR)
    end
    for _, cb in ipairs(waiting) do
      cb(ok)
    end
  end
  local ok, err = pcall(vim.system, cmd, { text = true }, function(result)
    vim.schedule(function()
      finish(result.code == 0, result.stderr)
    end)
  end)
  if not ok then
    finish(false, err)
  end
end

local function status(s)
  local zoom = s.level > 0 and ("  %d%%"):format(round(ZOOM_STEP ^ s.level * 100)) or ""
  vim.api.nvim_echo({ { ("Page %d/%d%s"):format(s.page, s.pages, zoom) } }, false, {})
end

-- Replaces what the buffer shows with `src` once it has loaded, rather than
-- clearing first: snacks blanks the buffer behind a spinner while an image
-- loads, which would flash on every scroll step.
local function swap(s, src, gen)
  local img = Snacks.image.image.new(src)
  local timer = assert(vim.uv.new_timer())
  local waited = 0
  timer:start(
    0,
    20,
    vim.schedule_wrap(function()
      waited = waited + 20
      if not (img:ready() or img:failed() or waited > 15000) then
        return
      end
      timer:stop()
      if not timer:is_closing() then
        timer:close()
      end
      if gen ~= s.gen or not vim.api.nvim_buf_is_valid(s.buf) then
        return
      end
      Snacks.image.placement.clean(s.buf)
      Snacks.image.placement.new(s.buf, src, { conceal = true, auto_resize = true })
      status(s)
    end)
  )
end

-- The page rendered at `dpi`, or at a sharper resolution it already has, as
-- long as that is not wastefully large: going back to a zoom level is then
-- crop-only.
local function render_page(s, dpi, callback)
  local key = s.page .. ":" .. s.mtime
  local renders = s.renders[key] or {}
  s.renders[key] = renders
  for have, png in pairs(renders) do
    if have >= dpi and have <= dpi * 2 then
      return callback(png)
    end
  end
  local png = path(("%d-p%d-%d-%d.png"):format(s.buf, s.page, dpi, s.mtime))
  if not vim.uv.fs_stat(png) then
    vim.api.nvim_echo({ { ("Rendering page %d …"):format(s.page) } }, false, {})
  end
  -- Same pipeline as snacks' fit view (white background, margins trimmed),
  -- so zooming in from it does not jump.
  produce(png, {
    "-density",
    tostring(dpi),
    s.file .. "[" .. (s.page - 1) .. "]",
    "-background",
    "white",
    "-alpha",
    "remove",
    "-trim",
    "+repage",
    "-define",
    "png:compression-level=1",
  }, function(ok)
    if ok then
      renders[dpi] = png
      callback(png)
    end
  end)
end

-- Draws the current page, page number, zoom and centre.
local function view(s)
  s.gen = s.gen + 1
  local gen = s.gen
  status(s)

  if s.level == 0 then
    return swap(s, s.file .. "#page=" .. s.page, gen)
  end

  local win = vim.fn.bufwinid(s.buf)
  if win == -1 then
    return
  end
  local term = Snacks.image.terminal.size()
  local wpx = math.floor(vim.api.nvim_win_get_width(win) * term.cell_width)
  local hpx = math.floor(vim.api.nvim_win_get_height(win) * term.cell_height)
  local zoom = ZOOM_STEP ^ s.level

  s.inches[s.page] = s.inches[s.page] or { page_inches(s.file, s.page) }
  local w_in, h_in = unpack(s.inches[s.page])
  -- The first resolution at which the visible part of the page has as many
  -- pixels as the window does.
  local want = zoom * math.min(wpx / w_in, hpx / h_in) * TRIM_HEADROOM
  local dpi = DPI_LADDER[#DPI_LADDER]
  for _, rung in ipairs(DPI_LADDER) do
    if rung >= want then
      dpi = rung
      break
    end
  end

  render_page(s, dpi, function(png)
    if gen ~= s.gen then
      return
    end
    local dim = Snacks.image.util.dim(png)
    local pw, ph = dim.width, dim.height

    -- Fraction of the page that is visible, and the centre clamped so the view
    -- never runs off the page. Both are kept for the pan keys.
    local fit = math.min(wpx / pw, hpx / ph)
    s.fw = math.min(1, wpx / (pw * fit * zoom))
    s.fh = math.min(1, hpx / (ph * fit * zoom))
    s.cx = clamp(s.cx, s.fw / 2, 1 - s.fw / 2)
    s.cy = clamp(s.cy, s.fh / 2, 1 - s.fh / 2)

    local cw, ch = math.max(1, round(s.fw * pw)), math.max(1, round(s.fh * ph))
    local x, y = round((s.cx - s.fw / 2) * pw), round((s.cy - s.fh / 2) * ph)
    -- Sized to the window exactly: snacks shrinks an image to fit but never
    -- enlarges one, so anything smaller would not fill the window. -strip
    -- drops the density, which snacks would otherwise read as a size hint.
    local scale = math.min(wpx / cw, hpx / ch)
    local ow, oh = math.max(1, round(cw * scale)), math.max(1, round(ch * scale))
    local crop = ("%s-%dx%d+%d+%d-%dx%d.png"):format(png:gsub("%.png$", ""), cw, ch, x, y, ow, oh)

    produce(crop, {
      png,
      "-crop",
      ("%dx%d+%d+%d"):format(cw, ch, x, y),
      "+repage",
      "-resize",
      ("%dx%d!"):format(ow, oh),
      "-strip",
      "-define",
      "png:compression-level=1",
    }, function(ok)
      if ok and gen == s.gen then
        swap(s, crop, gen)
      end
    end)
  end)
end

---@param buf number a buffer snacks has opened as an image
function M.attach(buf)
  local file = vim.api.nvim_buf_get_name(buf)
  local stat = vim.uv.fs_stat(file)
  local s = {
    buf = buf,
    file = file,
    mtime = stat and stat.mtime.sec or 0,
    pages = tonumber(pdfinfo({ file }):match("Pages:%s+(%d+)")) or 1,
    page = 1,
    level = 0, -- zoom is ZOOM_STEP ^ level; 0 is snacks' fit view
    cx = 0.5,
    cy = 0.5,
    fw = 1,
    fh = 1,
    gen = 0, -- bumped per view, so a slow render never replaces a newer one
    renders = {},
    inches = {},
  }

  -- Keeps the zoom level; a new page starts at its top (or, going backwards
  -- by scrolling, at its bottom).
  local function go(page, cy)
    page = clamp(page, 1, s.pages)
    if page == s.page then
      return status(s)
    end
    s.page, s.cy = page, cy or 0
    view(s)
  end

  local function zoom(levels)
    local level = clamp(s.level + levels, 0, ZOOM_LEVELS)
    if level == s.level then
      return status(s)
    end
    s.level = level
    view(s)
  end

  -- At fit there is nothing to scroll, so the scroll keys turn pages instead.
  -- Zoomed in, j/k carry on into the next/previous page at the edge, so a page
  -- can be read top to bottom with j alone.
  local function pan(dx, dy)
    local n = vim.v.count1
    if s.level == 0 then
      return go(s.page + (dx + dy) * n)
    end
    local at_bottom = s.cy + s.fh / 2 >= 1 - 1e-6
    local at_top = s.cy - s.fh / 2 <= 1e-6
    if dy > 0 and at_bottom and s.page < s.pages then
      return go(s.page + 1, 0)
    elseif dy < 0 and at_top and s.page > 1 then
      return go(s.page - 1, 1)
    end
    s.cx = clamp(s.cx + dx * s.fw * PAN_STEP * n, s.fw / 2, 1 - s.fw / 2)
    s.cy = clamp(s.cy + dy * s.fh * PAN_STEP * n, s.fh / 2, 1 - s.fh / 2)
    view(s)
  end

  local function map(keys, fn, desc)
    for _, key in ipairs(keys) do
      vim.keymap.set("n", key, fn, { buffer = buf, desc = desc })
    end
  end

  -- stylua: ignore start
  map({ "l", "<Right>" }, function() pan(1, 0) end, "PDF: scroll right / next page")
  map({ "h", "<Left>" }, function() pan(-1, 0) end, "PDF: scroll left / previous page")
  map({ "j", "<Down>" }, function() pan(0, 1) end, "PDF: scroll down / next page")
  map({ "k", "<Up>" }, function() pan(0, -1) end, "PDF: scroll up / previous page")
  map({ "n", "<Space>", "<PageDown>" }, function() go(s.page + vim.v.count1) end, "PDF: next page")
  map({ "p", "<BS>", "<PageUp>" }, function() go(s.page - vim.v.count1) end, "PDF: previous page")
  map({ "gg" }, function() go(vim.v.count1) end, "PDF: first page")
  map({ "G" }, function() go(vim.v.count > 0 and vim.v.count or s.pages) end, "PDF: last page")
  map({ "+" }, function() zoom(vim.v.count1) end, "PDF: zoom in")
  map({ "-" }, function() zoom(-vim.v.count1) end, "PDF: zoom out")
  map({ "=" }, function() zoom(-s.level) end, "PDF: fit page")
  -- stylua: ignore end

  -- A zoomed view is cut to the window's pixel size, so it has to be cut again
  -- when the window changes; the fit view is resized by snacks itself.
  local group = vim.api.nvim_create_augroup("harmonix_pdf_" .. buf, { clear = true })
  vim.api.nvim_create_autocmd({ "VimResized", "WinResized" }, {
    group = group,
    callback = function()
      if s.level > 0 and vim.api.nvim_buf_is_valid(buf) and vim.fn.bufwinid(buf) ~= -1 then
        view(s)
      end
    end,
  })
  vim.api.nvim_create_autocmd("BufWipeout", {
    group = group,
    buffer = buf,
    once = true,
    callback = function()
      vim.api.nvim_del_augroup_by_id(group)
    end,
  })
end

return M
