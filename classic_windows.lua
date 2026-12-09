-- WINDOWS on the Game Boy games
-- Every box Red/Blue/Yellow and Gold/Silver/Crystal draw goes through
-- Font.drawBox (Gold/Silver/Crystal's with a palette shader on), one 8x8
-- tile border round a filled inside: the same grid as Gen 3's windows.
-- So a box drawn there gets a Gen 3 frame instead, in two choices:
--   WINDOWS, every box but the text box: FIRERED 1-10, the frames from
--     FireRed's OPTION menu, read from the player's imported FireRed
--     (then LeafGreen, then Emerald), or a window set's frames
--     (assets/windows/<set>/, LIBERTY's).
--   TEXT BOX, the six-row box at the bottom: FireRed's own text box, or a
--     window set's (TITO's, LIBERTY's). MATCH, the default, follows
--     WINDOWS: FireRed's box with a FIRERED frame, a set's with its.
-- Six-row boxes are the text box: Gen 3's is two tiles thick at the sides
-- and one at the top and bottom, round four rows of text. Boxes under
-- three tiles either way stay the game's own. -Elvie
-- --------------------------------------------------

local windows = {}

local GAME = "game"
local DIR = "assets/windows"
local T = 8
local gba = require("mods.facets.classic_gba")
local GAMES = { "firered", "leafgreen", "emerald" }

windows.FRAMES = 10
-- Emerald's twenty, and the ones Ruby and Sapphire draw differently
-- (the rest are Emerald's) -Elvie
windows.EM_FRAMES = 20
windows.RS_FRAMES = { 5, 7, 9, 10, 12, 13, 14, 17, 19 }
local RS_OWN = {}
for _, n in ipairs(windows.RS_FRAMES) do RS_OWN[n] = true end

-- A tile row: the next box drawn there (eight wide, four tall or more)
-- gets the text box look. The FACETS page sets it for the WINDOWS row,
-- so that row shows the text box the style gives -Elvie
windows.textBoxAt = nil

-- Whether WINDOWS or TEXT BOX changes anything, and whether TEXT BOX
-- does, once init has run -Elvie
function windows.styled() return false end
function windows.textStyled() return false end

-- How many letters a line of game text takes: <PK>, <MN> and the like
-- are one each -Elvie
function windows.letters(text)
  local plain = tostring(text or ""):gsub("<[^>]+>", "#")
  local n = 0
  for _ in plain:gmatch("[%z\1-\127\194-\244][\128-\191]*") do n = n + 1 end
  return n
end

-- The text box drawn last with a coloured inside (TITO's WOODY and the
-- like): { x, y, w, h, fill = {r, g, b} 0-255, at = time, calls = draw
-- calls }. Gold/Silver/Crystal print letters on a white tile, so text in
-- it takes that colour instead -Elvie
windows.paper = nil

-- Whether pixel x, y is inside the paper box drawn this frame. Boxes are
-- drawn again every frame, so one from before the last present is stale:
-- the draw call count starts again from nothing then -Elvie
function windows.paperAt(paper, x, y, now, calls)
  if type(paper) ~= "table" or type(x) ~= "number" or type(y) ~= "number" then return nil end
  if now and paper.at and now - paper.at > 0.012 then return nil end
  if calls and paper.calls and calls < paper.calls then return nil end
  if x < paper.x or y < paper.y or x >= paper.x + paper.w or y >= paper.y + paper.h then return nil end
  return paper.fill
end

-- whether this box is Pikachu's picture box, while it's up (pictureBox is
-- set by pikachu_pics round the picture's drawing) -Elvie
function windows.isPictureBox(kind, tx, ty, tw, th)
  local pb = windows.pictureBox
  return kind ~= "dialogue" and type(pb) == "table"
    and pb[1] == tx and pb[2] == ty and pb[3] == tw and pb[4] == th
end

-- A palette with its paper (colour 0) as fill, as a new table -Elvie
function windows.onPaper(pal, fill)
  if type(pal) ~= "table" or type(fill) ~= "table" then return pal end
  return { { fill[1], fill[2], fill[3] }, pal[2], pal[3], pal[4] }
end

-- A WINDOWS value: "fr:<n>" for FireRed's frame n, "<set>:<n>" for a
-- set's style n. Returns kind, key, n -Elvie
function windows.parse(value)
  local key, n = tostring(value or ""):match("^([%w_%-]+):(%d+)$")
  if not key then return nil end
  n = tonumber(n)
  if key == "fr" then
    if n >= 1 and n <= windows.FRAMES then return "fr", key, n end
    return nil
  end
  if key == "em" then
    if n >= 1 and n <= windows.EM_FRAMES then return "fr", key, n end
    return nil
  end
  if key == "rs" then
    if RS_OWN[n] then return "fr", key, n end
    return nil
  end
  return "set", key, n
end

-- A TEXT BOX value: "match" follows WINDOWS (its own value), "fr" is
-- FireRed's text box, "<set>:<n>" a set style's. Returns "fr", key, n for
-- FireRed's or a set's, nil for the game's -Elvie
function windows.textParse(value, windowsValue)
  local v = tostring(value or "match")
  if v == "match" then v = tostring(windowsValue or "") end
  if v == "fr" then return "fr", "fr", 0 end
  return windows.parse(v)
end

-- A set's WINDOWS choices (styles with a frame) and TEXT BOX choices (one
-- per text box picture: LIBERTY's ten frames share one, so it's just
-- LIBERTY) -Elvie
function windows.setChoices(set)
  local frames, boxes, seen, distinct = {}, {}, {}, 0
  for _, st in ipairs(set.styles) do
    if type(st) == "table" and type(st.dialogue) == "string" and not seen[st.dialogue] then
      seen[st.dialogue] = true
      distinct = distinct + 1
    end
  end
  seen = {}
  for n, st in ipairs(set.styles) do
    if type(st) == "table" then
      -- (short: the style's name alone, PAPER WOOD's colours) -Elvie
      local name = set.short and tostring(st.name or n) or set.label .. " " .. tostring(st.name or n)
      if type(st.frame) == "string" then frames[#frames + 1] = { name, set.key .. ":" .. n } end
      if type(st.dialogue) == "string" and not seen[st.dialogue] then
        seen[st.dialogue] = true
        boxes[#boxes + 1] = { distinct == 1 and set.label or name, set.key .. ":" .. n }
      end
    end
  end
  return frames, boxes
end

-- Which art a box gets: "dialogue" for the six-row text box, "frame" for
-- the rest, nil to leave it to the game -Elvie
function windows.kind(tw, th)
  if type(tw) ~= "number" or type(th) ~= "number" or tw < 3 or th < 3 then return nil end
  if th == 6 and tw >= 8 then return "dialogue" end
  return "frame"
end

-- As kind, with the FACETS page's WINDOWS row (textBoxAt) as a text box -Elvie
function windows.boxKind(ty, tw, th)
  local kind = windows.kind(tw, th)
  if kind and windows.textBoxAt == ty and tw >= 8 and th >= 4 then return "dialogue" end
  return kind
end

-- The text box's tiles from Gen 3's 18-tile atlas, for a box at tx, ty
-- tw x th (tiles): cell index and flip for each tile on the border, as
-- pokefirered's menu.c lays them out round content (2, 15) 26x4. Calls
-- put(cell, cx, cy, flip, dx), dx a pixel nudge. With shiftL / shiftR
-- (pixels, from sideShift) the left and right sides move out that far,
-- and the top and bottom edges reach out to meet them -Elvie
function windows.dialogueCells(tx, ty, tw, th, put, shiftL, shiftR, hugT, hugB)
  local L, Top, W, H = tx + 2, ty + 1, tw - 4, th - 2
  local sl, sr = shiftL or 0, shiftR or 0
  local ht, hb = hugT or 0, hugB or 0
  -- hugging (hugT / hugB, pixels): the top edge moves up and the bottom
  -- one down, and the sides run on to meet them -Elvie
  -- (the corners move whole, both their rows, and the sides' middle
  -- fills in where they were, under them: moving only the top row left
  -- the corners' lower halves behind, broken in two) -Elvie
  if ht > 0 then
    put(10, L - 2, Top, false, -sl, 0); put(11, L - 1, Top, false, -sl, 0)
    put(12, L + W, Top, false, sr, 0); put(13, L + W + 1, Top, false, sr, 0)
  end
  if hb > 0 then
    put(10, L - 2, Top + H - 1, true, -sl, 0); put(11, L - 1, Top + H - 1, true, -sl, 0)
    put(12, L + W, Top + H - 1, true, sr, 0); put(13, L + W + 1, Top + H - 1, true, sr, 0)
  end
  for _, edge in ipairs({ { Top - 1, false, -ht }, { Top + H, true, hb } }) do
    local y, f, dy = edge[1], edge[2], edge[3]
    if sl > 0 then put(2, L - 1, y, f, 0, dy) end
    if sr > 0 then put(2, L + W, y, f, 0, dy) end
    put(0, L - 2, y, f, -sl, dy); put(1, L - 1, y, f, -sl, dy)
    for i = 0, W - 1 do put(2, L + i, y, f, 0, dy) end
    put(3, L + W, y, f, sr, dy); put(4, L + W + 1, y, f, sr, dy)
  end
  local rows = { { 5, 6, 8, 9, false }, { 10, 11, 12, 13, false }, { 10, 11, 12, 13, true }, { 5, 6, 8, 9, true } }
  for r = 1, H do
    -- rows past the fourth repeat the middle ones -Elvie
    local c = rows[r == H and 4 or (r == 1 and 1 or (r <= H / 2 and 2 or 3))]
    local y = Top + r - 1
    local dy = (r == 1 and -ht or 0) + (r == H and hb or 0)
    put(c[1], L - 2, y, c[5], -sl, dy); put(c[2], L - 1, y, c[5], -sl, dy)
    put(c[3], L + W, y, c[5], sr, dy); put(c[4], L + W + 1, y, c[5], sr, dy)
  end
end

-- How far a text box's sides move out on the Game Boy, in pixels. Gen 3
-- starts its text two tiles in, past both side tiles; the Game Boy starts
-- one tile in, on the inner one. A style whose border sits on that inner
-- tile (LIBERTY's) would run under the first and last letters, so its
-- side moves out until the border clears the text, but only as far as the
-- outer tile is empty, so nothing is cut off at the screen's edge. Styles
-- that draw their border on the outer tile (TITO's, FireRed's own) don't
-- move. pixel(x, y) gives r, g, b, a (0-255) of the 48x24 atlas; fill is
-- the inside colour (0-255). Returns left, right -Elvie
function windows.sideShift(pixel, fill)
  local f = type(fill) == "table" and fill or { 255, 255, 255 }
  local function strip(c1, c2)
    local out = {}
    for k, c in ipairs({ c1, c2 }) do
      local x0, y = (c % 6) * T, math.floor(c / 6) * T + 4
      for x = 0, T - 1 do
        local r, g, b, a = pixel(x0 + x, y)
        local kind = "clear"
        if (a or 0) > 0 then
          local same = math.abs(r - f[1]) <= 2 and math.abs(g - f[2]) <= 2 and math.abs(b - f[3]) <= 2
          kind = same and "fill" or "border"
        end
        out[(k - 1) * T + x + 1] = kind
      end
    end
    return out
  end
  local function clamp(v, hi) return math.max(0, math.min(v, hi)) end
  -- left: cells 10 (outer) and 11 (inner), pixels 1-16 from the outside -Elvie
  local left = strip(10, 11)
  local firstOpaque, innerEnd = 2 * T, 0
  for i = 1, 2 * T do
    if left[i] ~= "clear" and firstOpaque == 2 * T then firstOpaque = i - 1 end
    if left[i] == "border" then innerEnd = i end
  end
  local shiftL = clamp(innerEnd - T, firstOpaque)
  -- right: cells 12 (inner) and 13 (outer) -Elvie
  local right = strip(12, 13)
  local innerStart, lastOpaque = 2 * T, -1
  for i = 2 * T, 1, -1 do
    if right[i] ~= "clear" and lastOpaque < 0 then lastOpaque = i - 1 end
    if right[i] == "border" then innerStart = i - 1 end
  end
  local shiftR = clamp(T - innerStart, 2 * T - 1 - lastOpaque)
  return shiftL, shiftR
end

-- Which see-through pixels of a frame are inside its border: those the
-- outside can't reach by stepping through see-through pixels from the
-- picture's edge. clear(x, y) says whether a pixel is see-through. Returns
-- a set of y * w + x. Only they get the inside colour, so round a frame's
-- corners and outer edge the map shows, as in Gen 3 -Elvie
function windows.insideMask(clear, w, h)
  local outside, stack = {}, {}
  local function push(x, y)
    if x < 0 or y < 0 or x >= w or y >= h then return end
    local k = y * w + x
    if outside[k] or not clear(x, y) then return end
    outside[k] = true
    stack[#stack + 1] = k
  end
  for x = 0, w - 1 do push(x, 0); push(x, h - 1) end
  for y = 0, h - 1 do push(0, y); push(w - 1, y) end
  while #stack > 0 do
    local k = table.remove(stack)
    local x, y = k % w, math.floor(k / w)
    push(x + 1, y); push(x - 1, y); push(x, y + 1); push(x, y - 1)
  end
  local inside = {}
  for y = 0, h - 1 do
    for x = 0, w - 1 do
      local k = y * w + x
      if not outside[k] and clear(x, y) then inside[k] = true end
    end
  end
  return inside
end

-- A 3x3 frame's tiles on a box's border ring: put(cell, cx, cy, dy, dx).
-- Hugging (hugT / hugB / hugL / hugR, pixels) moves the top row up, the
-- bottom one down and the sides out, the edges running on to meet them
-- -Elvie
function windows.frameCells(tx, ty, tw, th, put, hugT, hugB, hugL, hugR)
  local ht, hb, hl, hr = hugT or 0, hugB or 0, hugL or 0, hugR or 0
  local R = tx + tw - 1
  if ht > 0 and th > 2 then put(3, tx, ty + 1, -ht, -hl); put(5, R, ty + 1, -ht, hr) end
  if hb > 0 and th > 2 then put(3, tx, ty + th - 2, hb, -hl); put(5, R, ty + th - 2, hb, hr) end
  if hl > 0 and tw > 2 then put(1, tx, ty, -ht, 0); put(7, tx, ty + th - 1, hb, 0) end
  if hr > 0 and tw > 2 then put(1, R, ty, -ht, 0); put(7, R, ty + th - 1, hb, 0) end
  put(0, tx, ty, -ht, -hl)
  for i = 1, tw - 2 do put(1, tx + i, ty, -ht, 0) end
  put(2, R, ty, -ht, hr)
  for j = 1, th - 2 do
    put(3, tx, ty + j, 0, -hl)
    put(5, R, ty + j, 0, hr)
  end
  put(6, tx, ty + th - 1, hb, -hl)
  for i = 1, tw - 2 do put(7, tx + i, ty + th - 1, hb, 0) end
  put(8, R, ty + th - 1, hb, hr)
end

-- How many see-through lines a cell of an atlas (cols cells across) has
-- on one side before its drawing starts: side is "top", "bottom", "left"
-- or "right". pixel(x, y) gives r, g, b, a -Elvie
function windows.clearLines(pixel, cols, cell, side)
  local x0, y0 = (cell % cols) * T, math.floor(cell / cols) * T
  for k = 0, T - 1 do
    for j = 0, T - 1 do
      local x, y
      if side == "top" then x, y = x0 + j, y0 + k
      elseif side == "bottom" then x, y = x0 + j, y0 + T - 1 - k
      elseif side == "left" then x, y = x0 + k, y0 + j
      else x, y = x0 + T - 1 - k, y0 + j end
      local _, _, _, a = pixel(x, y)
      if (a or 0) > 0 then return k end
    end
  end
  return T
end

-- Whether a box sits on a battle scene's bottom edge: then it hugs the
-- screen's edges, so the scene never shows in a gap under the Pokémon.
-- Only while a scene's showing; round the map the gaps stay, as in Gen 3
-- -Elvie
function windows.hugs(ty, th)
  if ty + th ~= 18 then return false end
  local ok, scenes = pcall(require, "mods.facets.classic_scenes")
  return ok and type(scenes.showing) == "function" and scenes.showing() or false
end

-- The window sets and their styles, from meta.json -Elvie
local function findSets(mod)
  local sets = {}
  local okD, decode = pcall(function() return require("mods.facets.npcs").decodeJson end)
  for _, key in ipairs(mod.assets:list(DIR) or {}) do
    local rel = DIR .. "/" .. key .. "/meta.json"
    if key:match("^[%w_%-]+$") and key ~= "fr" and okD and mod.assets:info(rel) then
      local ok, meta = pcall(decode, mod:read(rel))
      if ok and type(meta) == "table" and type(meta.styles) == "table" then
        sets[#sets + 1] = { key = key, styles = meta.styles, short = meta.short == true,
          label = type(meta.label) == "string" and meta.label ~= "" and meta.label or key:upper() }
      end
    end
  end
  table.sort(sets, function(a, b) return a.label < b.label end)
  return sets
end

function windows.init(mod, rows)
  local sets = findSets(mod)
  local byKey = {}
  local choices = { { "GAME", GAME } }
  local texts = { { "MATCH", "match" }, { "GAME", GAME }, { "FIRERED", "fr" } }
  for n = 1, windows.FRAMES do choices[#choices + 1] = { "FIRERED " .. n, "fr:" .. n } end
  for n = 1, windows.EM_FRAMES do choices[#choices + 1] = { "EMERALD " .. n, "em:" .. n } end
  for _, n in ipairs(windows.RS_FRAMES) do choices[#choices + 1] = { "R/S " .. n, "rs:" .. n } end
  for _, set in ipairs(sets) do
    byKey[set.key] = set
    local frames, boxes = windows.setChoices(set)
    for _, c in ipairs(frames) do choices[#choices + 1] = c end
    for _, c in ipairs(boxes) do texts[#texts + 1] = c end
  end
  rows[#rows + 1] = { key = "classicWindows", type = "choice", label = "WINDOWS", choices = choices, default = GAME }
  rows[#rows + 1] = { key = "classicTextBox", type = "choice", label = "TEXT BOX", choices = texts, default = "match" }

  return function()
    local okF, Font = pcall(require, "src.render.Font")
    if not (okF and type(Font) == "table" and type(Font.drawBox) == "function") then
      mod.log:warn("Font.drawBox not found; WINDOWS is off")
      return
    end

    local images, quads, datas = {}, {}, {}
    -- (games: where to look, first found; its paper map, from
    -- assets/windows/game3, goes with it) -Elvie
    local function fromGame(rel, w, h, games)
      games = games or GAMES
      local id = "game:" .. table.concat(games, ",") .. ":" .. rel
      if images[id] ~= nil then return images[id] or nil end
      images[id] = false
      for _, game in ipairs(games) do
        local data = gba.image(gba.read(game, rel), w, h)
        if data then
          local img = love.graphics.newImage(data)
          img:setFilter("nearest", "nearest")
          images[id] = img
          datas[img] = data
          local file = rel:match("([^/]+)%.rgba$")
          local okM, mask = pcall(love.image.newImageData,
            mod.assets:path(DIR .. "/game3/" .. game .. "/" .. tostring(file) .. ".paper.png"))
          local okF, filter = pcall(require, "mods.facets.filter")
          if okM and mask and okF and type(filter.setArtMask) == "function" then filter.setArtMask(img, mask) end
          return img
        end
      end
      return nil
    end
    local FROM = { fr = GAMES, em = { "emerald", "ruby", "sapphire" }, rs = { "ruby", "sapphire" } }
    local function fromSet(key, file)
      local id = key .. "/" .. tostring(file)
      if images[id] ~= nil then return images[id] or nil end
      images[id] = false
      if type(file) ~= "string" or not file:match("^[%w_%-%.]+%.png$") then return nil end
      local okD, data = pcall(love.image.newImageData, mod.assets:path(DIR .. "/" .. key .. "/" .. file))
      if not okD then return nil end
      local ok, img = pcall(love.graphics.newImage, data)
      if not ok then return nil end
      img:setFilter("nearest", "nearest")
      images[id] = img
      datas[img] = data
      -- its paper map, if it has one (filter.darkArt) -Elvie
      local okM, mask = pcall(love.image.newImageData, mod.assets:path(DIR .. "/" .. key .. "/" .. file:gsub("%.png$", ".paper.png")))
      local okF, filter = pcall(require, "mods.facets.filter")
      if okM and mask and okF and type(filter.setArtMask) == "function" then filter.setArtMask(img, mask) end
      return img
    end
    local function quad(img, i)
      local byImg = quads[img]
      if not byImg then byImg = {}; quads[img] = byImg end
      local q = byImg[i]
      if not q then
        local w, h = img:getDimensions()
        q = love.graphics.newQuad((i % (w / T)) * T, math.floor(i / (w / T)) * T, T, T, w, h)
        byImg[i] = q
      end
      return q
    end

    local hugOf
    -- each text box's side shifts, worked out once from its pixels -Elvie
    local shifts = {}
    local function shift(img, a)
      local got = shifts[img]
      if got then return got[1], got[2] end
      local l, r = 0, 0
      local ok = pcall(function()
        local data = datas[img]
        if not data then return end
        local c = a.fill
        l, r = windows.sideShift(function(x, y)
          local pr, pg, pb, pa = data:getPixel(x, y)
          return pr * 255, pg * 255, pb * 255, pa * 255
        end, { c[1] * 255, c[2] * 255, c[3] * 255 })
      end)
      if not ok then l, r = 0, 0 end
      shifts[img] = { l, r }
      return l, r
    end

    -- how far each box's edges are from its cells' edges, for hugging:
    -- a text box's top edge (cell 2, its bottom the same turned over) and
    -- outer sides (cells 10 and 13); a frame's top and bottom edges (cells
    -- 1 and 7) -Elvie
    local hugs = {}
    hugOf = function(img, kind)
      local got = hugs[img]
      if got then return got end
      got = { top = 0, bottom = 0, left = 0, right = 0 }
      pcall(function()
        local data = datas[img]
        if not data then return end
        local cols = math.floor(data:getWidth() / T)
        local function pixel(x, y) return data:getPixel(x, y) end
        if kind == "dialogue" then
          got.top = windows.clearLines(pixel, cols, 2, "top")
          got.bottom = got.top
          got.left = windows.clearLines(pixel, cols, 10, "left")
          got.right = windows.clearLines(pixel, cols, 13, "right")
        else
          got.top = windows.clearLines(pixel, cols, 1, "top")
          got.bottom = windows.clearLines(pixel, cols, 7, "bottom")
          got.left = windows.clearLines(pixel, cols, 3, "left")
          got.right = windows.clearLines(pixel, cols, 5, "right")
        end
        for k, v in pairs(got) do if v >= T then got[k] = 0 end end
      end)
      hugs[img] = got
      return got
    end

    -- each frame's inside, as a white picture laid out like the frame, to
    -- tint with the box's fill under it -Elvie
    local masks = {}
    local function maskFor(img)
      local got = masks[img]
      if got ~= nil then return got or nil end
      masks[img] = false
      local data = datas[img]
      if not data then return nil end
      local w, h = data:getDimensions()
      local ok, mask = pcall(function()
        local inside = windows.insideMask(function(x, y)
          local _, _, _, a = data:getPixel(x, y)
          return a < 0.5
        end, w, h)
        local out = love.image.newImageData(w, h)
        out:mapPixel(function(x, y)
          if inside[y * w + x] then return 1, 1, 1, 1 end
          return 0, 0, 0, 0
        end)
        local image = love.graphics.newImage(out)
        image:setFilter("nearest", "nearest")
        return image
      end)
      if ok and mask then masks[img] = mask end
      return masks[img] or nil
    end

    -- The art for the chosen WINDOWS and TEXT BOX: { frame, dialogue,
    -- fill }, either may be missing; nil when neither changes anything -Elvie
    local function styleOf(key, n)
      local set = byKey[key]
      local st = set and set.styles[n]
      return type(st) == "table" and st or nil
    end
    local function art()
      local value = mod.options:get("classicWindows")
      local out = {}
      local kind, key, n = windows.parse(value)
      -- a set without frames (TITO's, from before TEXT BOX) goes back to
      -- the game's own, as its row shows -Elvie
      if kind == "set" then
        local st = styleOf(key, n)
        if not (st and type(st.frame) == "string") then kind, value = nil, "game" end
      end
      if kind == "fr" then
        out.frame = fromGame("chrome/user_frame_" .. (n - 1) .. ".rgba", 24, 24, FROM[key])
      elseif kind == "set" then
        out.frame = fromSet(key, styleOf(key, n).frame)
        -- (the frame's own style's colour, for a frame with one of its own) -Elvie
        local fc = styleOf(key, n).fill
        if type(fc) == "table" then
          out.frameFill = { (tonumber(fc[1]) or 255) / 255, (tonumber(fc[2]) or 255) / 255, (tonumber(fc[3]) or 255) / 255 }
        end
      end
      local tkind, tkey, tn = windows.textParse(mod.options:get("classicTextBox"), value)
      -- (FireRed's text box goes with its frames; Emerald's and Ruby and
      -- Sapphire's frames, whose text boxes are laid out another way, make
      -- the text box themselves, so it matches) -Elvie
      if tkind == "fr" and tkey == "fr" then
        out.dialogue, out.fill = fromGame("chrome/menu_message_rgba.rgba", 48, 24), { 1, 1, 1 }
      elseif tkind == "fr" then
        out.textFrame, out.fill = true, { 1, 1, 1 }
      elseif tkind == "set" then
        local st = styleOf(tkey, tn)
        if st then
          local c = type(st.fill) == "table" and st.fill or { 255, 255, 255 }
          out.dialogue = fromSet(tkey, st.dialogue)
          out.fill = { (tonumber(c[1]) or 255) / 255, (tonumber(c[2]) or 255) / 255, (tonumber(c[3]) or 255) / 255 }
        end
      end
      if not (out.frame or out.dialogue) then return nil end
      return out
    end

    -- PRECACHE: the frame and text box art for these settings -Elvie
    do
      local okF, f = pcall(require, "mods.facets.filter")
      if okF and type(f.precacheAdd) == "function" then
        f.precacheAdd(function()
          local a = art()
          if not a then return {} end
          local out = {}
          if type(a.frame) == "userdata" then out[#out + 1] = { img = a.frame } end
          if type(a.dialogue) == "userdata" then out[#out + 1] = { img = a.dialogue, also = a.fill } end
          return out
        end)
      end
    end

    local okP, PaletteFX = pcall(require, "src.render.PaletteFX")
    local function grey()
      if not (okP and type(PaletteFX) == "table") then return true end
      local m = PaletteFX.mode
      if m == "og" or m == "og_inv" or m == "classic" then return true end
      local ok, raw = pcall(function() return PaletteFX.forcesRawGrays() end)
      return ok and raw or false
    end

    -- the frame's own colour, for SURROUND: WINDOWS (classic_surround):
    -- its commonest colour that isn't near white or near black, or nil
    -- with the game's own frame -Elvie
    local colours = {}
    windows.colour = function()
      local a = art()
      local img = a and a.frame
      local data = img and datas[img]
      if not data then return nil end
      if colours[img] ~= nil then return colours[img] or nil end
      colours[img] = false
      pcall(function()
        local count, best, bestN = {}, nil, 0
        local w, h = data:getDimensions()
        for y = 0, h - 1 do
          for x = 0, w - 1 do
            local r, g, b, al = data:getPixel(x, y)
            local hi, lo = math.max(r, g, b), math.min(r, g, b)
            if al > 0.9 and lo < 0.9 and hi > 0.15 then
              local key = math.floor(r * 255) * 65536 + math.floor(g * 255) * 256 + math.floor(b * 255)
              local n = (count[key] or 0) + 1
              count[key] = n
              if n > bestN then best, bestN = { r, g, b }, n end
            end
          end
        end
        colours[img] = best or false
      end)
      return colours[img] or nil
    end

    windows.styled = function() return art() ~= nil end
    windows.textStyled = function() local a = art(); return a ~= nil and a.dialogue ~= nil end

    local own = Font.drawBox
    Font.drawBox = function(tx, ty, tw, th, fill, ...)
      local kind = windows.boxKind(ty, tw, th)
      local a = kind and art()
      -- the text box only ever takes TEXT BOX's art: with the game's own
      -- text box and a set's frames, it isn't drawn with the frame (that
      -- left it with no inside colour and stopped the game) -Elvie
      local img
      if a then
        if kind == "dialogue" then img = a.fill and a.dialogue or nil else img = a.frame end
        if kind == "dialogue" and not img and a.textFrame and a.frame then kind, img = "frame", a.frame end
      end
      if not img then return own(tx, ty, tw, th, fill, ...) end
      local G = love.graphics
      local r, g, b, al = G.getColor()
      -- Gold/Silver/Crystal draw boxes through a palette shader; the frame
      -- is in its own colours -Elvie
      local shader = G.getShader and G.getShader() or nil
      if shader then G.setShader() end
      -- (a frame whose style has a colour of its own, PAPER WOOD's, is
      -- filled with it) -Elvie
      local f0 = kind == "dialogue" and a.fill or a.frameFill
      local ownFill = type(f0) == "table" and f0[1] and not (math.min(f0[1], f0[2], f0[3]) > 0.9
        and math.max(f0[1], f0[2], f0[3]) - math.min(f0[1], f0[2], f0[3]) < 0.04) and f0 or nil
      local inside = kind == "dialogue" and a.fill or ownFill
        or (type(fill) == "table" and fill[1] and { fill[1] / 255, fill[2] / 255, fill[3] / 255 }) or { 1, 1, 1 }
      local sl, sr = 0, 0
      if kind == "dialogue" then sl, sr = shift(img, a) end
      local ht, hb, hl, hr = 0, 0, 0, 0
      if windows.hugs(ty, th) then
        local h = hugOf(img, kind)
        ht, hb = h.top, h.bottom
        -- the screen's sides: 20 tiles across, or Red, Blue and Yellow's
        -- wide battle's 38 -Elvie
        local atLeft, atRight = tx == 0, tx + tw == 20 or tx + tw == 38
        if kind == "dialogue" then
          if atLeft then sl = math.max(sl, h.left) end
          if atRight then sr = math.max(sr, h.right) end
        else
          if atLeft then hl = h.left end
          if atRight then hr = h.right end
        end
      end
      -- DARK: a white inside is the paper's colour, the frame's own white
      -- inside it too, and the box is owned (kept as drawn, its letters
      -- inked) -Elvie
      local okF0, filter0 = pcall(require, "mods.facets.filter")
      local pp = okF0 and type(filter0.paperNow) == "function" and filter0.paperNow() or nil
      local dark = false
      -- (a box Font.drawBox's own wrap has already given the paper's
      -- colour counts too) -Elvie
      -- (white, not a pale colour of the box's own: PINK WOOD's pinks and
      -- PAPER WOOD's light colours keep theirs) -Elvie
      local white = math.min(inside[1], inside[2], inside[3]) > 0.9
        and math.max(inside[1], inside[2], inside[3]) - math.min(inside[1], inside[2], inside[3]) < 0.04
      local already = pp and math.abs(inside[1] - pp[1]) + math.abs(inside[2] - pp[2]) + math.abs(inside[3] - pp[3]) < 0.02
      -- a light paper and art with a paper map: drawn too, the inside and
      -- the map's part of the art in the paper's colour, kept as drawn
      -- (papered: owned the same way, its letters black) -Elvie
      local papered = false
      local art0 = img -- (the art as loaded, whose inside shape is known) -Elvie
      local isPicture = windows.isPictureBox(kind, tx, ty, tw, th)
      local lightArt = not pp and white and not isPicture and okF0 and type(filter0.paperArt) == "function" and filter0.paperArt(img) or nil
      if pp and (white or already)
          and filter0.own(tx * T - hl, ty * T - ht, tw * T + hl + hr, th * T + ht + hb) then
        inside, dark = pp, true
        -- (Pikachu's picture box keeps its frame's own white inside, up to
        -- the picture) -Elvie
        if not isPicture then
          img = filter0.darkArt(img, kind == "dialogue" and a.fill or nil) or img
        end
      elseif lightArt and filter0.own(tx * T, ty * T, tw * T, th * T, filter0.paperLight(), true, true) then
        -- (kept where it's drawn, its inside and its art, so what shows
        -- round the art is papered as before) -Elvie
        inside, papered, img = filter0.paperLight(), true, lightArt
      -- a frame light in a colour of its own (PAPER WOOD's): owned as a
      -- light paper's is, so Gold, Silver and Crystal's letters sit on its
      -- colour, black, and what's round its art is papered -Elvie
      elseif ownFill and 0.299 * ownFill[1] + 0.587 * ownFill[2] + 0.114 * ownFill[3] >= 0.35
          and okF0 and filter0.own(tx * T, ty * T, tw * T, th * T, { ownFill[1], ownFill[2], ownFill[3] }, true, true) then
        papered = true
      elseif okF0 and type(filter0.own) == "function"
          and 0.299 * inside[1] + 0.587 * inside[2] + 0.114 * inside[3] < 0.35
          and filter0.own(tx * T - hl, ty * T - ht, tw * T + hl + hr, th * T + ht + hb, { inside[1], inside[2], inside[3] }) then
        -- a dark window of its own (PAPER WOOD's dark ones): its letters
        -- inked on its own colour, whatever PAPER is -Elvie
        dark = true
      end
      -- a battle under the box (its scene, or its own field): what's round
      -- the art's corners is the battle's, not the paper's -Elvie
      local battleUnder = false
      if dark then
        local okS, sur = pcall(require, "mods.facets.classic_surround")
        battleUnder = okS and type(sur.inBattle) == "function" and type(sur.game) == "function"
          and sur.inBattle(sur.game()) or false
      end
      G.setColor(inside[1], inside[2], inside[3], 1)
      local filled = {} -- what's filled, kept after when papered -Elvie
      if kind == "dialogue" then
        -- only inside the border: the text box's own tiles carry their
        -- inside, and round its corners the map shows, as in Gen 3 -Elvie
        local L, Top, W, H = tx + 2, ty + 1, tw - 4, th - 2
        -- (dark: all of what it owns, as a frame, so the white under its
        -- corners and edges, kept with it, is the paper too) -Elvie
        if dark and not battleUnder then G.rectangle("fill", tx * T - hl, ty * T - ht, tw * T + hl + hr, th * T + ht + hb) end
        G.rectangle("fill", L * T - sl, Top * T - ht, W * T + sl + sr, H * T + ht + hb)
        filled[#filled + 1] = { L * T - sl, Top * T - ht, W * T + sl + sr, H * T + ht + hb }
        if dark and battleUnder then
          -- (and in from its border on every side, so nothing under the
          -- art's own inside shows through it; its rounded corners are
          -- left to the battle) -Elvie
          local h2 = T / 2
          G.rectangle("fill", L * T - sl, ty * T + h2 - ht, W * T + sl + sr, th * T - 2 * h2 + ht + hb)
          G.rectangle("fill", (tx + 1) * T - sl, Top * T - ht, (tw - 2) * T + sl + sr, H * T + ht + hb)
        end
      else
        -- the middle, then only the frame's own inside under its border
        -- tiles, so its corners show the map -Elvie
        -- (dark: the whole of it, so whatever white is under its corners,
        -- kept with it, is the paper too) -Elvie
        -- (in a battle, only its shape: round its corners the battle shows,
        -- kept as it is) -Elvie
        local mask = (not dark or battleUnder or isPicture) and maskFor(art0) or nil
        if mask then
          G.rectangle("fill", (tx + 1) * T - hl, (ty + 1) * T - ht, (tw - 2) * T + hl + hr, (th - 2) * T + ht + hb)
          filled[#filled + 1] = { (tx + 1) * T - hl, (ty + 1) * T - ht, (tw - 2) * T + hl + hr, (th - 2) * T + ht + hb }
          windows.frameCells(tx, ty, tw, th, function(i, cx, cy, dy, dx)
            G.draw(mask, quad(mask, i), cx * T + dx, cy * T + dy)
            filled[#filled + 1] = { mask, quad(mask, i), cx * T + dx, cy * T + dy }
          end, ht, hb, hl, hr)
        else
          G.rectangle("fill", tx * T, ty * T, tw * T, th * T)
          filled[#filled + 1] = { tx * T, ty * T, tw * T, th * T }
        end
      end
      -- Pikachu's picture box: its inside white and kept, under the frame,
      -- so the paper doesn't show in a gap between the frame and the
      -- picture -Elvie
      if windows.isPictureBox(kind, tx, ty, tw, th) then
        G.setColor(1, 1, 1, 1)
        local okK, fk = pcall(require, "mods.facets.filter")
        local x0, y0, w0, h0 = (tx + 1) * T, (ty + 1) * T, (tw - 2) * T, (th - 2) * T
        G.rectangle("fill", x0, y0, w0, h0)
        if okK and type(fk.keepRect) == "function" then fk.keepRect(x0, y0, w0, h0) end
        -- (and the frame's own inside, under its border tiles) -Elvie
        local m = maskFor(art0)
        if m then
          windows.frameCells(tx, ty, tw, th, function(i, cx, cy, dy, dx)
            G.draw(m, quad(m, i), cx * T + dx, cy * T + dy)
            if okK and type(fk.keepArt) == "function" then fk.keepArt(m, quad(m, i), cx * T + dx, cy * T + dy) end
          end, ht, hb, hl, hr)
        end
      end
      G.setColor(1, 1, 1, 1)
      -- the frame's art, kept from dark paper (its white is the frame's)
      -- -Elvie
      local okF, filter = pcall(require, "mods.facets.filter")
      local keep = okF and (filter.keepFrame or filter.keepDraw) or function() end
      if papered and okF and type(filter.keepArt) == "function" then keep = filter.keepArt end
      -- the box covers whatever was kept under it (another window's frame)
      -- before its own frame is kept -Elvie
      -- (an owned box is already marked, and kept. One that isn't, in a
      -- colour of its own, isn't Font.drawBox's either: marking it clears
      -- what that kept) -Elvie
      if papered then
        -- marked as before, then what this draws kept -Elvie
        if okF and type(filter.markPaper) == "function" then filter.markPaper(tx * T, ty * T, tw * T, th * T) end
        for _, f in ipairs(filled) do
          if type(f[1]) == "number" then filter0.keepRect(f[1], f[2], f[3], f[4])
          elseif okF and type(filter.keepArt) == "function" then filter.keepArt(f[1], f[2], f[3], f[4]) end
        end
      elseif not dark then
        if okF0 and type(filter0.disown) == "function" then filter0.disown(tx * T - hl, ty * T - ht, tw * T + hl + hr, th * T + ht + hb) end
        if isPicture then
          -- (Pikachu's picture box: kept white, never papered) -Elvie
          -- (all of it: the frame's own white inside its border tiles
          -- too) -Elvie
          if okF0 and type(filter0.keepRect) == "function" then filter0.keepRect(tx * T - hl, ty * T - ht, tw * T + hl + hr, th * T + ht + hb) end
        elseif pp and not white and okF0 and type(filter0.keepRect) == "function" then
          -- on dark paper, a box in a pale colour of its own (PINK WOOD's
          -- PEACH) is kept whole, as drawn, black letters and all -Elvie
          filter0.keepRect(tx * T - hl, ty * T - ht, tw * T + hl + hr, th * T + ht + hb)
        elseif okF and type(filter.markPaper) == "function" then
          filter.markPaper(tx * T, ty * T, tw * T, th * T)
        end
      end
      if kind == "dialogue" then
        windows.dialogueCells(tx, ty, tw, th, function(i, cx, cy, flip, dx, dy)
          local x, y = cx * T + (dx or 0), cy * T + (dy or 0)
          if flip then
            G.draw(img, quad(img, i), x, y + T, 0, 1, -1)
            keep(img, quad(img, i), x, y + T, 0, 1, -1)
          else
            G.draw(img, quad(img, i), x, y)
            keep(img, quad(img, i), x, y)
          end
        end, sl, sr, ht, hb)
      else
        windows.frameCells(tx, ty, tw, th, function(i, cx, cy, dy, dx)
          G.draw(img, quad(img, i), cx * T + dx, cy * T + dy)
          keep(img, quad(img, i), cx * T + dx, cy * T + dy)
        end, ht, hb, hl, hr)
      end
      if shader then G.setShader(shader) end
      if kind == "dialogue" then
        local c = a.fill
        -- (drawn dark, its letters are inked instead) -Elvie
        if dark then
          windows.paper = nil
        elseif papered then
          local stats = G.getStats and G.getStats()
          windows.paper = { x = tx * T, y = ty * T, w = tw * T, h = th * T,
            fill = { math.floor(inside[1] * 255 + 0.5), math.floor(inside[2] * 255 + 0.5), math.floor(inside[3] * 255 + 0.5) },
            at = love.timer and love.timer.getTime() or nil, calls = stats and stats.drawcalls or nil }
        elseif c[1] < 1 or c[2] < 1 or c[3] < 1 then
          local stats = G.getStats and G.getStats()
          windows.paper = { x = tx * T, y = ty * T, w = tw * T, h = th * T,
            fill = { math.floor(c[1] * 255 + 0.5), math.floor(c[2] * 255 + 0.5), math.floor(c[3] * 255 + 0.5) },
            at = love.timer and love.timer.getTime() or nil, calls = stats and stats.drawcalls or nil }
        else
          windows.paper = nil
        end
      end
      -- Red/Blue/Yellow recolour the screen afterwards: the box keeps its
      -- own colours, as full-colour pictures do, but in the Game Boy greys
      -- (CLASSIC, OG) -Elvie
      if okP and type(PaletteFX.markTrueColor) == "function" and not grey() then
        pcall(PaletteFX.markTrueColor, tx * T - hl, ty * T - ht, tw * T + hl + hr, th * T + ht + hb)
      end
      G.setColor(r, g, b, al)
    end

    -- Red, Blue and Yellow's move menu: the TYPE/PP box (0,8 11x5) is
    -- drawn first and the move box over it, then the game patches two
    -- border cells where they meet. With a set's frames the boxes don't
    -- meet as the game's do, so the TYPE/PP box is drawn again on top,
    -- after the patches (the second, at 80,96, is the last): it wins the
    -- overlap, and the patches go under it -Elvie
    do
      local typeBox = false
      local ownBox, ownCode = Font.drawBox, Font.drawCode
      -- (Gold, Silver and Crystal draw the whole text box first, then the
      -- move list's box inside it, as all of them do the FIGHT menu's: with
      -- a set's text box the two drew two borders, one over the other, so
      -- what's inside keeps to the text box's) -Elvie
      local textBox, textAt, textArgs = false, 0, nil
      Font.drawBox = function(tx, ty, tw, th, ...)
        if tx == 0 and ty == 8 and tw == 11 and th == 5 then
          typeBox = windows.styled() and { ... } or false
        elseif not (tx == 4 and ty == 12 and tw == 16 and th == 6) then
          typeBox = false
        end
        -- (and the FIGHT menu's, in every game: any six-row box inside the
        -- text box just drawn) -Elvie
        if ty == 12 and th == 6 and type(tx) == "number" and tx > 0 and type(tw) == "number"
            and textBox and tx + tw <= textBox and windows.textStyled()
            and love.graphics.getStats().drawcalls >= textAt then
          return
        end
        -- (only another box on the text box's rows changes it: Red, Blue
        -- and Yellow draw the TYPE/PP box between the two) -Elvie
        if ty == 12 then
          textBox = th == 6 and tx == 0 and type(tw) == "number" and tw >= 20 and tw or false
          textArgs = textBox and { tx, ty, tw, th, ... } or nil
          -- (this frame's: the draw call count starts again each frame) -Elvie
          textAt = love.graphics.getStats().drawcalls
        end
        return ownBox(tx, ty, tw, th, ...)
      end
      if type(ownCode) == "function" and type(Font.BORDER) == "table" then
        Font.drawCode = function(code, x, y, ...)
          -- (the game's other patch, the move box's top line where it meets
          -- the TYPE/PP box: with a set's frames there's no tile line to
          -- join, and on dark paper it showed as a white dash) -Elvie
          -- (the game wipes both cells white first: the text box is drawn
          -- again over them, so no white shows round the TYPE/PP box's
          -- corners) -Elvie
          if x == 32 and y == 96 and code == Font.BORDER.h and windows.styled() then
            if typeBox and textArgs and windows.textStyled() then
              local r, g, b, al = love.graphics.getColor()
              local okI, filterI = pcall(require, "mods.facets.filter")
              local ink = okI and filterI.inkNow or nil
              if okI then filterI.inkNow = nil end
              local keepType = typeBox
              pcall(Font.drawBox, unpack(textArgs))
              typeBox = keepType
              if okI then filterI.inkNow = ink end
              love.graphics.setColor(r, g, b, al)
            end
            return
          end
          local results = { ownCode(code, x, y, ...) }
          if typeBox and x == 80 and y == 96 and code == Font.BORDER.br then
            local again = typeBox
            typeBox = false
            local r, g, b, al = love.graphics.getColor()
            -- (not as a letter: the glyph's inking, on dark paper, would
            -- take the frame's art for a letter's) -Elvie
            local okI, filterI = pcall(require, "mods.facets.filter")
            local ink = okI and filterI.inkNow or nil
            if okI then filterI.inkNow = nil end
            pcall(Font.drawBox, 0, 8, 11, 5, unpack(again))
            if okI then filterI.inkNow = ink end
            love.graphics.setColor(r, g, b, al)
          end
          return unpack(results)
        end
      end
    end

    -- Gold/Silver/Crystal's letters (and the cursor and the more arrow)
    -- carry their own white paper; in a coloured text box it's the box's
    -- colour instead -Elvie
    local okC, Chrome = false, nil
    if require("mods.facets.classic").generation() == 2 then
      okC, Chrome = pcall(require, table.concat({ "src", "ui", "gen2", "Chrome" }, "."))
    end
    if okC and type(Chrome) == "table" and type(Chrome.paletteGlyphs) == "function" then
      local G = love.graphics
      local function fillAt(x, y)
        local paper = windows.paper
        if not paper then return nil end
        local stats = G.getStats and G.getStats()
        return windows.paperAt(paper, x, y, love.timer and love.timer.getTime() or nil, stats and stats.drawcalls or nil)
      end
      local onFill = nil
      local ownThrough, ownRaw = Chrome.throughPalette, Chrome.rawPalette
      Chrome.throughPalette = function(...)
        local pal = ownThrough(...)
        return onFill and windows.onPaper(pal, onFill) or pal
      end
      Chrome.rawPalette = function(...)
        local pal = ownRaw(...)
        return onFill and windows.onPaper(pal, onFill) or pal
      end
      -- text and the cursor printed at a tile -Elvie
      local function atTile(own)
        return function(text, tx, ty, ...)
          local fill = type(tx) == "number" and type(ty) == "number" and fillAt(tx * T, ty * T)
          if not fill then return own(text, tx, ty, ...) end
          onFill = fill
          local results = { pcall(own, text, tx, ty, ...) }
          onFill = nil
          if not results[1] then error(results[2], 0) end
          return unpack(results, 2)
        end
      end
      if type(Chrome.printThrough) == "function" then Chrome.printThrough = atTile(Chrome.printThrough) end
      if type(Chrome.cursorThrough) == "function" then
        local ownCursor = Chrome.cursorThrough
        Chrome.cursorThrough = function(tx, ty, ...)
          return atTile(function(_, x, y, ...) return ownCursor(x, y, ...) end)(nil, tx, ty, ...)
        end
      end
      -- the text box's letters, placed one by one -Elvie
      local ownGlyphs = Chrome.paletteGlyphs
      Chrome.paletteGlyphs = function(palette, invert, raw, ...)
        local previous = G.getShader and G.getShader() or nil
        local pal, drawGlyph, finish = ownGlyphs(palette, invert, raw, ...)
        if not pal or not windows.paper then return pal, drawGlyph, finish end
        local okG, GbcPalette = pcall(require, "src.render.GbcPalette")
        local okFont, Font2 = pcall(require, "src.render.Font")
        if not (okG and okFont) then return pal, drawGlyph, finish end
        local ours = false
        local function glyph(code, x, y)
          local fill = code < (Font2.TTF_BASE or math.huge) and fillAt(x, y)
          if not fill then return drawGlyph(code, x, y) end
          G.setColor(1, 1, 1, 1)
          GbcPalette.useRaw(windows.onPaper(pal, fill))
          Font2.drawCode(code, x, y)
          -- back to the game's own, for its next letter -Elvie
          GbcPalette.useRaw(pal)
          ours = true
        end
        local function done()
          finish()
          if ours then G.setShader(previous) end
        end
        return pal, glyph, done
      end
      -- the more arrow's square -Elvie
      if type(Chrome.paletteFill) == "function" then
        local ownFill = Chrome.paletteFill
        Chrome.paletteFill = function(px, py, pw, ph, palette, ...)
          local fill = type(pw) == "number" and pw <= T and ph == T and fillAt(px, py)
          if not fill then return ownFill(px, py, pw, ph, palette, ...) end
          local shader = G.getShader and G.getShader() or nil
          if shader then G.setShader() end
          G.setColor(fill[1] / 255, fill[2] / 255, fill[3] / 255, 1)
          G.rectangle("fill", px, py, pw, ph)
          if shader then G.setShader(shader) end
          G.setColor(0, 0, 0, 1)
        end
      end
    end

    -- Red/Blue/Yellow's battle draws its text box into a grey layer and
    -- recolours it zone by zone, as the Super Game Boy did, so with COLORS
    -- on RED++ the text area is drawn again, in its own colours, after
    -- that. It's below the Pokémon, so nothing it covers is lost -Elvie
    local gen1 = require("mods.facets.classic").generation() == 1
    local okB, Battle1 = false, nil
    if gen1 then okB, Battle1 = pcall(require, table.concat({ "src", "battle", "BattleState" }, ".")) end
    if okB and type(Battle1) == "table" and type(Battle1.drawZonePass) == "function"
        and type(Battle1.drawTextArea) == "function" then
      local ownZone = Battle1.drawZonePass
      Battle1.drawZonePass = function(self, src, sx, sy, ...)
        local results = { ownZone(self, src, sx, sy, ...) }
        local full = okP and type(PaletteFX.honorsTrueColor) == "function" and PaletteFX.honorsTrueColor()
        if full and not grey() and art() then
          love.graphics.push()
          love.graphics.translate(sx or 0, sy or 0)
          local ok, err = pcall(self.drawTextArea, self)
          love.graphics.pop()
          if not ok then mod.log:warn("the battle text box couldn't be drawn again: %s", tostring(err)) end
        end
        return unpack(results)
      end
    end

    -- Gold, Silver and Crystal's start menu help box ("Party PKMN
    -- status"): the game clears a plain 10x5 patch for it (ClearBox, no
    -- border). With a TEXT BOX of ours it's that text box instead, tucked
    -- into the screen's corner so only its top edge shows, and cut at the
    -- menu, so the words stay where the game puts them -Elvie
    local okSM, StartMenu = false, nil
    if not gen1 then okSM, StartMenu = pcall(require, "src.ui.gen2.StartMenu") end
    local okC2, Chrome2 = pcall(require, "src.ui.gen2.Chrome")
    if okSM and okC2 and type(StartMenu) == "table" and type(StartMenu.draw) == "function"
        and type(Chrome2.paletteFill) == "function" and type(Chrome2.box) == "function" then
      local ownDraw = StartMenu.draw
      StartMenu.draw = function(self, ...)
        if not windows.textStyled() then return ownDraw(self, ...) end
        -- one letter's space on the left, as the text box's own text
        -- has, when both lines leave room for it before the menu (the
        -- help box is 10 letters wide; POKéGEAR's "key device" fills it) -Elvie
        local item = type(self.list) == "table" and type(self.list.current) == "function" and self.list:current()
        local desc = type(item) == "table" and item.desc
        local pad = 0
        if type(desc) == "table" then
          local longest = 0
          for _, line in ipairs({ desc[1] or "", desc[2] or "" }) do
            longest = math.max(longest, windows.letters(tostring(line)))
          end
          if longest <= 9 then pad = 1 end
        end
        local fill = Chrome2.paletteFill
        Chrome2.paletteFill = function(px, py, pw, ph, ...)
          if px == 0 and py == 13 * T and pw == 10 * T and ph == 5 * T then
            local G = love.graphics
            local ok = pcall(function()
              G.push("all")
              local x0, y0 = G.transformPoint(0, 12 * T)
              local x1, y1 = G.transformPoint(10 * T, 18 * T)
              G.intersectScissor(x0, y0, x1 - x0, y1 - y0)
              windows.textBoxAt = 12
              Chrome2.box(-1, 12, 12, 7)
              windows.textBoxAt = nil
              G.pop()
            end)
            windows.textBoxAt = nil
            if ok then return end
          end
          return fill(px, py, pw, ph, ...)
        end
        local print = Chrome2.print
        if pad > 0 and type(print) == "function" then
          Chrome2.print = function(text, tx, ty, ...)
            if tx == 0 and (ty == 14 or ty == 16) then tx = tx + pad end
            return print(text, tx, ty, ...)
          end
        end
        local results = { pcall(ownDraw, self, ...) }
        Chrome2.paletteFill = fill
        Chrome2.print = print
        if not results[1] then error(results[2], 0) end
        return unpack(results, 2)
      end
    end

    if mod.events and type(mod.events.on) == "function" then
      mod.events:on("mod.options_changed", function(change)
        if type(change) == "table" and change.mod == mod.id and (change.key == "classicWindows" or change.key == "classicTextBox") then
          images = {}
          gba.reset()
        end
      end)
    end
  end
end

return windows
