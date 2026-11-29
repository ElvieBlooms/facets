-- FONT: the letters in another game's style -Elvie
--
-- Red to Crystal draw their text through src.render.Font, which can take a
-- font of its own (a translation's TrueType font): each character then
-- comes from that font, with its own width, standing on the Game Boy
-- font's line, and anything it hasn't got (the <PK><MN> pair, the arrows,
-- the frames) stays the game's own tile. FONT hands it a font made here,
-- from the player's own imported FireRed, LeafGreen or Emerald. A
-- translation that brings its own font keeps it: FONT steps aside. -Elvie
--
-- Nothing from any game comes with Facets: the letters are read from the
-- player's own import. -Elvie
-- --------------------------------------------------

local fonts = {}

fonts.GAME = "game"
-- (what the game's font is told to load, for the font made here) -Elvie
local SENTINEL = "facets://font"

-- 1, 2 or 3 for the running game (as main.lua has it) -Elvie
local function generation()
  local ok, GameVersion = pcall(require, "src.core.GameVersion")
  if not ok or type(GameVersion) ~= "table" then return 3 end
  if type(GameVersion.generation) == "function" then
    local okG, gen = pcall(GameVersion.generation)
    if okG and type(gen) == "number" then return gen end
  end
  return 3
end

-- The characters a love Font is made from, one image row: each glyph its
-- own advance wide, a column of the separator colour before each.
-- glyphs: { { ch = "A", data = ImageData, x, y, w, h }, ... } read from
-- `data` at x, y, w wide and h high (rows past the cell are blank) -Elvie
function fonts.imageFont(list, height, spacing)
  if #list == 0 then return nil end
  local total = 1
  for _, g in ipairs(list) do total = total + g.w + 1 end
  local out = love.image.newImageData(total, height)
  local SEP = { 1, 0, 1, 1 }
  local chars = {}
  local x = 0
  out:setPixel(x, 0, SEP[1], SEP[2], SEP[3], SEP[4])
  for row = 0, height - 1 do out:setPixel(x, row, SEP[1], SEP[2], SEP[3], SEP[4]) end
  x = x + 1
  for _, g in ipairs(list) do
    local sw, sh = g.data:getDimensions()
    -- (source row for each row, and column for each column, when it's
    -- been fitted; nil is blank) -Elvie
    local rows, cols = g.rows, g.cols
    for row = 0, height - 1 do
      local from = row
      if rows then from = rows[row + 1] end
      for col = 0, g.w - 1 do
        local fromX = { col }
        if cols then fromX = cols[col + 1] end
        local sy = g.y + (from or -1)
        if from and fromX and not g.blank and sy < sh and sy >= g.y and col < (g.ink or g.w) then
          -- (the first of its columns with ink there) -Elvie
          for _, c in ipairs(fromX) do
            local sx = g.x + c
            if sx >= g.x and sx < sw then
              local r, gg, b, a = g.data:getPixel(sx, sy)
              if a > 0 then
                if g.mask then r, gg, b = 1, 1, 1 end
                out:setPixel(x + col, row, r, gg, b, a)
                break
              end
            end
          end
        end
      end
    end
    x = x + g.w
    for row = 0, height - 1 do out:setPixel(x, row, SEP[1], SEP[2], SEP[3], SEP[4]) end
    x = x + 1
    chars[#chars + 1] = g.ch
  end
  local ok, font = pcall(love.graphics.newImageFont, out, table.concat(chars), spacing or 0)
  if not ok then return nil, font end
  if font.setFilter then font:setFilter("nearest", "nearest") end
  return font
end

-- FireRed's letters (or LeafGreen's, or Emerald's): 16x16 cells, white on
-- clear, the capitals' tops on row 3 and the line on row 10, widths from
-- the game's own table -Elvie
local GBA_GAMES = { "firered", "leafgreen", "emerald" }
function fonts.gbaSheet()
  local gba = require("mods.facets.classic_gba")
  for _, game in ipairs(GBA_GAMES) do
    local data = gba.image(gba.read(game, "chrome/fonts/latin_normal_fg.rgba"), 256, 512)
    local src = gba.read(game, "chrome/fonts/latin_widths.lua")
    local widths
    if type(src) == "string" then
      local chunk = load(src, "=latin_widths", "t", {})
      local ok, w = pcall(chunk or function() end)
      if ok and type(w) == "table" then widths = w end
    end
    if data and widths then return { data = data, widths = widths, game = game } end
  end
  return nil
end

-- Which GBA glyph a character is, or nil (FireRed's own table) -Elvie
local function gbaGlyph(ch)
  local ok, FrlgFont = pcall(require, "src.ui.game3.frlg_font")
  if not (ok and type(FrlgFont) == "table" and type(FrlgFont.glyphId) == "function") then return nil end
  local okG, id = pcall(FrlgFont.glyphId, ch)
  if not okG or type(id) ~= "number" then return nil end
  if id == 0 and ch ~= " " then return nil end
  return id
end
fonts.gbaGlyph = gbaGlyph

-- The single characters a charmap has (the Game Boy games' font.lua) -Elvie
local function singles(def)
  local out, seen = {}, {}
  local function add(seq)
    if type(seq) ~= "string" or seq == "" or seen[seq] then return end
    local n = 0
    for _ in seq:gmatch("[%z\1-\127\194-\244][\128-\191]*") do n = n + 1 end
    if n == 1 then seen[seq] = true; out[#out + 1] = seq end
  end
  for _, e in ipairs(type(def) == "table" and def.charmap or {}) do
    if type(e) == "table" then add(e.seq) end
  end
  for c = 32, 126 do add(string.char(c)) end
  return out
end
fonts.singles = singles

-- FireRed's capitals stand eight rows tall and its numbers, ! ? / and the
-- like nine; the Game Boy's lines are eight pixels apart (a move list,
-- the level under a name), with seven-row capitals. Each letter is
-- brought down to seven rows (from capTop) by leaving out a row that
-- repeats the one under it (a straight side), so its shape stays.
-- Accents and quotes, which sit above the capitals on purpose, are left
-- as they are. Returns the source rows
-- (0-based, nil for blank) for each of `height` rows, or nil -Elvie
function fonts.fitRows(data, gx, gy, w, height, capTop)
  local function row(r)
    local bits = {}
    for c = 0, w - 1 do
      local _, _, _, a = data:getPixel(gx + c, gy + r)
      bits[#bits + 1] = a > 0.5 and "1" or "0"
    end
    return table.concat(bits)
  end
  local src = {}
  for r = 0, height - 1 do src[#src + 1] = r end
  local function top()
    for i, r in ipairs(src) do
      if r and row(r):find("1") then return i - 1 end
    end
    return nil
  end
  local t = top()
  if not t or t == 0 or t >= capTop then return nil end
  while t and t < capTop do
    local cut
    for i = t + 2, #src - 1 do
      if i - 1 >= capTop + 1 and row(src[i]) == row(src[i + 1]) and row(src[i]):find("1") then cut = i; break end
    end
    -- (no straight side, a slant: the row halfway down goes) -Elvie
    if not cut then cut = math.min(#src - 1, t + 1 + math.floor((capTop + 7 - t) / 2)) end
    table.remove(src, cut)
    table.insert(src, 1, false)
    t = top()
  end
  local out = {}
  for i = 1, height do out[i] = src[i] or nil end
  return out
end

-- FireRed's font as a love Font for the Game Boy games, and the characters
-- it leaves to the game's tiles -Elvie
function fonts.gbaFor(def)
  local sheet = fonts.gbaSheet()
  if not sheet then return nil end
  local list, tiles = {}, {}
  for _, ch in ipairs(singles(def)) do
    local id = gbaGlyph(ch)
    local w = id and sheet.widths[id]
    if id and w and w > 0 then
      local gx, gy = (id % 16) * 16, math.floor(id / 16) * 16
      list[#list + 1] = { ch = ch, data = sheet.data, x = gx, y = gy, w = w,
        rows = fonts.fitRows(sheet.data, gx, gy, w, 14, 4) }
    else
      tiles[#tiles + 1] = ch
    end
  end
  -- rows 0-13 of each cell, every letter brought to the Game Boy's height
  -- (seven rows for a capital, fitRows): the capitals' tops land on the
  -- Game Boy's row 0 (yOffset -4) and the line on its row 6, with a row
  -- clear under them, so lines eight pixels apart (a move list) don't
  -- touch. The tails of g, j, p, q, y hang a row below the cell -Elvie
  local font = fonts.imageFont(list, 14, 0)
  if not font then return nil end
  return { font = font, yOffset = -4, tiles = tiles }
end

-- BOLD: each cell's ink drawn again a pixel to the right, but no further
-- right than the letter's own last column, so the gap before the next
-- letter stays and nothing gets wider. ink(r, g, b, a) says which pixels
-- are the letter -Elvie
function fonts.boldInBox(data, cw, ch, ink)
  local w, h = data:getDimensions()
  local out = data:clone()
  for cy = 0, h - ch, ch do
    for cx = 0, w - cw, cw do
      local right = -1
      for y = 0, ch - 1 do
        for x = 0, cw - 1 do
          if ink(data:getPixel(cx + x, cy + y)) then right = math.max(right, x) end
        end
      end
      for y = 0, ch - 1 do
        for x = 0, right - 1 do
          local r, g, b, a = data:getPixel(cx + x, cy + y)
          if ink(r, g, b, a) then out:setPixel(cx + x + 1, cy + y, r, g, b, a) end
        end
      end
    end
  end
  return out
end
local function lit(_, _, _, a) return a > 0.5 end
local function dark(r, g, b, a) return a > 0.5 and r + g + b < 1.5 end

-- The Game Boy games' FONT choices -Elvie
fonts.CLASSIC_CHOICES = { { "GAME", "game" }, { "BOLD", "bold" }, { "GBA", "gba" } }

-- ---- FireRed to Emerald -------------------------------------------------
-- The GBA games print each line as far as its box allows and drop the
-- letters past it, and their text is written to FireRed's letter widths.
-- So a letter from another font keeps to FireRed's width for it: drawn
-- that wide, its own shape brought in by leaving out a column that
-- repeats the one beside it (a stroke two pixels thick), so every line
-- still fits. -Elvie

-- The source columns (0-based) for each column of a glyph `w` wide
-- brought to `target` columns of ink, or nil when it's blank. Two columns
-- side by side become one (their pixels together), the pair that differs
-- least each time, nearest the middle: a stroke two pixels thick goes to
-- one, and a slant (Y, V) loses a step rather than a piece. Each entry is
-- a list of the columns that make it -Elvie
function fonts.fitCols(data, gx, gy, w, h, target)
  local function bits(c)
    local t = {}
    for r = 0, h - 1 do
      local _, _, _, a = data:getPixel(gx + c, gy + r)
      t[r + 1] = a > 0.5
    end
    return t
  end
  local first, last
  for c = 0, w - 1 do
    for _, on in ipairs(bits(c)) do
      if on then first = first or c; last = c; break end
    end
  end
  if not first then return nil end
  local src = {}
  for c = first, last do src[#src + 1] = { cols = { c }, bits = bits(c) } end
  local function cost(a, b)
    local n = 0
    for r = 1, h do if a.bits[r] ~= b.bits[r] then n = n + 1 end end
    return n
  end
  while #src > math.max(1, target) do
    local best, bestCost
    local mid = #src / 2
    for i = 1, #src - 1 do
      local c = cost(src[i], src[i + 1])
      if not best or c < bestCost or (c == bestCost and math.abs(i - mid) < math.abs(best - mid)) then
        best, bestCost = i, c
      end
    end
    local a, b = src[best], src[best + 1]
    local merged = { cols = {}, bits = {} }
    for _, c in ipairs(a.cols) do merged.cols[#merged.cols + 1] = c end
    for _, c in ipairs(b.cols) do merged.cols[#merged.cols + 1] = c end
    for r = 1, h do merged.bits[r] = a.bits[r] or b.bits[r] end
    src[best] = merged
    table.remove(src, best + 1)
  end
  local out = {}
  for i, e in ipairs(src) do out[i] = e.cols end
  return out
end

-- FireRed's widths, by character (the font's width table, through its
-- glyph numbers); nil without FireRed, LeafGreen or Emerald -Elvie
function fonts.gbaWidth(ch, widths)
  local id = gbaGlyph(ch)
  return id and widths[id] or nil
end

-- The Game Boy font (Crystal's, or Gold's, Silver's, Red's...): 8x8 cells,
-- ink on colour 1, from the player's own import, and its charmap -Elvie
function fonts.gbSheet()
  local gb = require("mods.facets.gb")
  local data = gb.readImage(gb.path("assets", "fonts/font.png"))
  local src = gb.readAt(gb.path("data", "font.lua"))
  if not (data and type(src) == "string") then return nil end
  local chunk = load(src, "=font", "t", {})
  local ok, def = pcall(chunk or function() end)
  if not (ok and type(def) == "table") then return nil end
  -- ink: the dark pixels (the sheet's colour 1), made white on clear -Elvie
  local w, h = data:getDimensions()
  local ink = love.image.newImageData(w, h)
  for y = 0, h - 1 do
    for x = 0, w - 1 do
      local r, g, b, a = data:getPixel(x, y)
      if a > 0.5 and r + g + b < 1.5 then ink:setPixel(x, y, 1, 1, 1, 1) end
    end
  end
  local byChar = {}
  local base = def.mainBase or 0x80
  local perRow = def.glyphsPerRow or 16
  for _, e in ipairs(def.charmap or {}) do
    if type(e) == "table" and type(e.seq) == "string" and type(e.code) == "number"
        and e.code >= base and e.code < base + perRow * math.floor(h / 8) and not byChar[e.seq] then
      local i = e.code - base
      byChar[e.seq] = { x = (i % perRow) * 8, y = math.floor(i / perRow) * 8 }
    end
  end
  return { data = ink, byChar = byChar }
end

-- A font for FireRed to Emerald from cells of `sheet` (8 rows each, the
-- capitals' tops on row 0): each letter FireRed's width, its ink brought in
-- to leave a column clear -Elvie
function fonts.gen3From(sheet, widths)
  local list = {}
  for ch, at in pairs(sheet.byChar) do
    local adv = fonts.gbaWidth(ch, widths)
    if adv and adv > 1 and ch ~= " " then
      local cols = fonts.fitCols(sheet.data, at.x, at.y, 8, 8, adv - 1)
      -- a narrow letter (i, l, !) in the middle of its width -Elvie
      if cols and #cols < adv - 1 then
        local pad = math.floor((adv - 1 - #cols) / 2)
        for _ = 1, pad do table.insert(cols, 1, false) end
      end
      list[#list + 1] = { ch = ch, data = sheet.data, x = at.x, y = at.y, w = adv, cols = cols }
    end
  end
  local space = widths[0] or 6
  list[#list + 1] = { ch = " ", data = sheet.data, x = 0, y = 0, w = space, blank = true }
  table.sort(list, function(a, b) return a.ch < b.ch end)
  local font = fonts.imageFont(list, 8, 0)
  if not font then return nil end
  local have = {}
  for _, g in ipairs(list) do have[g.ch] = true end
  -- the capitals' tops on FireRed's row 4, their foot on its line (row
  -- 10) -Elvie
  return { font = font, yOffset = 4, tiles = fonts.missing(have) }
end

-- A code point as UTF-8 (LuaJIT has no utf8 library) -Elvie
local function u8(cp)
  if cp < 0x80 then return string.char(cp) end
  if cp < 0x800 then return string.char(0xC0 + math.floor(cp / 64), 0x80 + cp % 64) end
  return string.char(0xE0 + math.floor(cp / 4096), 0x80 + math.floor(cp / 64) % 64, 0x80 + cp % 64)
end
fonts.u8 = u8

-- The characters FrlgFont would take from a mod's font (FontMods
-- ttfEligible): any of them a font made here hasn't got stays the
-- game's own -Elvie
function fonts.missing(have)
  local out = {}
  local function add(cp)
    local ch = u8(cp)
    if not have[ch] then out[#out + 1] = ch end
  end
  for cp = 0x20, 0x7E do add(cp) end
  for cp = 0xC0, 0x24F do add(cp) end
  return out
end

-- BOLD on the GBA games: FireRed's own letters, each bolder within its
-- own width (boldInBox), drawn just where the game's own would be -Elvie
function fonts.gen3Bold(sheet)
  local data = fonts.boldInBox(sheet.data, 16, 16, lit)
  local list, have = {}, {}
  for _, ch in ipairs(fonts.singles({})) do
    local id = gbaGlyph(ch)
    local w = id and sheet.widths[id]
    if id and w and w > 0 and not have[ch] then
      have[ch] = true
      list[#list + 1] = { ch = ch, data = data, x = (id % 16) * 16, y = math.floor(id / 16) * 16, w = w }
    end
  end
  for code = 0xC0, 0x24F do
    local ch = u8(code)
    local id = not have[ch] and gbaGlyph(ch)
    local w = id and sheet.widths[id]
    if id and w and w > 0 then
      have[ch] = true
      list[#list + 1] = { ch = ch, data = data, x = (id % 16) * 16, y = math.floor(id / 16) * 16, w = w }
    end
  end
  local font = fonts.imageFont(list, 16, 0)
  if not font then return nil end
  return { font = font, yOffset = 0, tiles = fonts.missing(have) }
end

fonts.GEN3_CHOICES = { { "GAME", "game" }, { "BOLD", "bold" }, { "GBC", "gbc" } }

function fonts.init(mod, rows)
  local gen = generation()
  if gen == 3 then return fonts.init3(mod, rows) end
  if gen ~= 1 and gen ~= 2 then return nil end
  rows[#rows + 1] = { key = "classicFont", type = "choice", label = "FONT", choices = fonts.CLASSIC_CHOICES, default = fonts.GAME }
  return function()
    local okF, Font = pcall(require, "src.render.Font")
    if not (okF and type(Font) == "table" and type(Font.load) == "function") then
      mod.log:warn("the game's font not found; FONT is off")
      return
    end
    local made = {} -- [choice] = { font, yOffset, tiles } or false -Elvie
    local function wanted(def)
      local v = mod.options:get("classicFont")
      if v == fonts.GAME or v == nil then return nil end
      -- a translation's own font: FONT steps aside -Elvie
      if type(def) ~= "table" or def.ttf ~= nil then return nil end
      if made[v] == nil then
        made[v] = false
        local ok, f = pcall(function()
          if v == "gba" then return fonts.gbaFor(def) end
          -- BOLD: the game's own letters, bolder (its main sheet) -Elvie
          if v == "bold" and type(def.image) == "string" then
            local Assets = require("src.render.Assets")
            local data = Assets.imageData(def.image)
            local img = love.graphics.newImage(fonts.boldInBox(data, 8, 8, dark))
            img:setFilter("nearest", "nearest")
            return { pages = { [def.image] = img } }
          end
        end)
        if ok and f then made[v] = f
        elseif not ok then mod.log:warn("FONT %s: %s", tostring(v), tostring(f)) end
      end
      return made[v] or nil
    end
    local own = Font.load
    Font.load = function(data, ...)
      local def = type(data) == "table" and data.font or nil
      local f = wanted(def)
      if not f then return own(data, ...) end
      if f.pages then
        -- (the sheets swapped while it loads them) -Elvie
        local Assets = require("src.render.Assets")
        local image = Assets.image
        Assets.image = function(path, ...)
          if f.pages[path] then return f.pages[path] end
          return image(path, ...)
        end
        local results = { pcall(own, data, ...) }
        Assets.image = image
        if not results[1] then error(results[2], 0) end
        return unpack(results, 2)
      end
      local G = love.graphics
      local newFont = G.newFont
      G.newFont = function(file, ...)
        if file == SENTINEL then return f.font end
        return newFont(file, ...)
      end
      def.ttf = { file = SENTINEL, yOffset = f.yOffset, spacing = 0, tiles = f.tiles }
      local results = { pcall(own, data, ...) }
      def.ttf = nil
      G.newFont = newFont
      if not results[1] then error(results[2], 0) end
      return unpack(results, 2)
    end
    -- a new FONT: the font loaded again, with it or without -Elvie
    local function reload()
      if type(Font.invalidate) == "function" then pcall(Font.invalidate) end
    end
    if mod.events and type(mod.events.on) == "function" then
      mod.events:on("mod.options_changed", function(change)
        if type(change) == "table" and change.mod == mod.id and change.key == "classicFont" then reload() end
      end)
    end
    reload()
  end
end

-- FireRed to Emerald: their text goes through FrlgFont, which takes a mod's
-- font (FontMods) the same way: each character it has comes from it, the
-- rest stay the game's. The game's own mod font (a translation's) is kept
-- and FONT steps aside for it -Elvie
function fonts.init3(mod, rows)
  rows[#rows + 1] = { key = "font", type = "choice", label = "FONT", choices = fonts.GEN3_CHOICES, default = fonts.GAME }
  return function()
    local okF, FrlgFont = pcall(require, "src.ui.game3.frlg_font")
    if not (okF and type(FrlgFont) == "table" and type(FrlgFont.setModFont) == "function") then
      mod.log:warn("Gen 3's font not found; FONT is off")
      return
    end
    local engineDef -- the game's own mod font, as it last set it -Elvie
    local own = FrlgFont.setModFont
    local made = {}
    local function build(v)
      if made[v] == nil then
        made[v] = false
        local ok, f = pcall(function()
          local sheet = fonts.gbaSheet()
          if not sheet then return nil end
          if v == "gbc" then
            local gbs = fonts.gbSheet()
            return gbs and fonts.gen3From(gbs, sheet.widths)
          end
          if v == "bold" then return fonts.gen3Bold(sheet) end
        end)
        if ok and f then made[v] = f
        elseif not ok then mod.log:warn("FONT %s: %s", tostring(v), tostring(f)) end
      end
      return made[v] or nil
    end
    local function apply()
      local v = mod.options:get("font")
      local theirs = type(engineDef) == "table" and (engineDef.ttf ~= nil
        or (type(engineDef.pages) == "table" and next(engineDef.pages) ~= nil)
        or (type(engineDef.charmap) == "table" and #engineDef.charmap > 0))
      local f = not theirs and v ~= fonts.GAME and v ~= nil and build(v) or nil
      if not f then return own(engineDef) end
      local G = love.graphics
      local newFont = G.newFont
      G.newFont = function(file, ...)
        if file == SENTINEL then return f.font end
        return newFont(file, ...)
      end
      local ok, res = pcall(own, { ttf = { file = SENTINEL, yOffset = f.yOffset, spacing = 0, tiles = f.tiles } })
      G.newFont = newFont
      if not ok then error(res, 0) end
      return res
    end
    FrlgFont.setModFont = function(def, ...)
      engineDef = def
      return apply()
    end
    if mod.events and type(mod.events.on) == "function" then
      mod.events:on("mod.options_changed", function(change)
        if type(change) == "table" and change.mod == mod.id and change.key == "font" then pcall(apply) end
      end)
    end
    pcall(apply)
  end
end

return fonts
