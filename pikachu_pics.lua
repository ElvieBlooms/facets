-- Your Pikachu's pictures in Yellow, when you talk to it: in colour, or
-- LouLillie's. -Elvie
--
-- COLOR: oestranhomundodek's colouring of Yellow's own pictures. Only the
-- colour comes with Facets (atlas.png, the outlines taken out); the lines
-- are Yellow's, from the player's own import, put over it while you play,
-- so nothing of the game's own art is in Facets. A frame the colouring
-- has no picture of keeps Yellow's lines over the colours of its nearest,
-- so its blink or its mouth still moves. -Elvie
-- LOULILLIE: LouLillie's own pictures, from Pokémon Recharged Yellow,
-- 48x48 (the game's 64x64 cut to the part she drew in), in a box made
-- bigger to hold them. -Elvie
-- Not with Pokémon Pink's mods: there the partner is Clefairy. -Elvie
-- --------------------------------------------------

local pics = {}

pics.DIR = "assets/pikachu_pics"
pics.GAME = "game"
pics.CHOICES = { { "GAME", "game" }, { "COLOR", "color" }, { "LOULILLIE", "loulillie" } }

-- Yellow's frames (pikapic_<name>.png) to each set's -Elvie
pics.MAP = {
  -- Yellow frame = { tile in atlas.png, matches it exactly } -Elvie
  color = {
    ["1"] = { 0, true },
    ["1_14"] = { 0, false },
    ["2"] = { 1, false },
    ["2_15"] = { 1, true },
    ["3"] = { 2, false },
    ["3_16"] = { 2, true },
    ["4"] = { 3, true },
    ["4_17"] = { 4, false },
    ["5"] = { 5, false },
    ["5_18"] = { 5, true },
    ["6"] = { 6, false },
    ["6_19"] = { 6, true },
    ["7"] = { 7, false },
    ["7_20"] = { 8, true },
    ["8"] = { 9, true },
    ["8_21"] = { 9, false },
    ["9"] = { 10, true },
    ["9_22"] = { 10, false },
    ["10"] = { 11, false },
    ["10_23"] = { 12, true },
    ["10_24"] = { 13, false },
    ["11"] = { 14, true },
    ["11_25"] = { 15, false },
    ["12"] = { 16, false },
    ["12_26"] = { 17, true },
    ["13"] = { 6, false },
    ["13_27"] = { 6, false },
    ["14"] = { 18, true },
    ["14_28"] = { 19, true },
    ["15"] = { 3, false },
    ["15_29"] = { 20, true },
    ["16"] = { 21, true },
    ["16_30"] = { 16, true },
    ["17"] = { 13, true },
    ["17_31"] = { 22, true },
    ["18"] = { 23, false },
    ["18_32"] = { 1, false },
    ["19"] = { 24, true },
    ["19_33"] = { 12, true },
    ["20"] = { 25, true },
    ["20_34"] = { 12, true },
    ["21"] = { 26, true },
    ["21_9"] = { 13, false },
    ["21_10"] = { 13, false },
    ["21_11"] = { 13, false },
    ["21_12"] = { 27, false },
    ["22"] = { 28, true },
    ["22_36"] = { 29, false },
    ["23"] = { 30, false },
    ["23_37"] = { 31, false },
    ["24"] = { 13, false },
    ["24_38"] = { 32, true },
    ["25"] = { 30, true },
    ["25_9"] = { 33, false },
    ["25_10"] = { 34, false },
    ["26"] = { 14, true },
    ["26_9"] = { 15, false },
    ["26_10"] = { 14, false },
    ["26_11"] = { 35, false },
    ["27"] = { 36, true },
    ["27_9"] = { 37, false },
    ["28"] = { 38, true },
    ["28_9"] = { 13, false },
  },
  loulillie = {
    ["1"] = "04_0",
    ["1_14"] = "04_1",
    ["2"] = "14_0",
    ["2_15"] = "14_1",
    ["3"] = "02_0",
    ["3_16"] = "02_1",
    ["4"] = "03_0",
    ["4_17"] = "03_1",
    ["5"] = "02_0",
    ["5_18"] = "02_1",
    ["6"] = "01_0",
    ["6_19"] = "01_1",
    ["7"] = "13_0",
    ["7_20"] = "13_1",
    ["8"] = "04_0",
    ["8_21"] = "04_1",
    ["9"] = "01_2",
    ["9_22"] = "01_2",
    ["10"] = "12_0",
    ["10_23"] = "12_1",
    ["10_24"] = "12_2",
    ["11"] = "07_0",
    ["11_25"] = "07_1",
    ["12"] = "15_0",
    ["12_26"] = "15_1",
    ["13"] = "01_0",
    ["13_27"] = "01_1",
    ["14"] = "00_0",
    ["14_28"] = "00_1",
    ["15"] = "04_1",
    ["15_29"] = "04_1",
    ["16"] = "05_0",
    ["16_30"] = "05_1",
    ["17"] = "03_0",
    ["17_31"] = "03_1",
    ["18"] = "14_0",
    ["18_32"] = "14_1",
    ["19"] = "06_0",
    ["19_33"] = "06_1",
    ["20"] = "12_3",
    ["20_34"] = "12_4",
    ["21"] = "09_0",
    ["21_9"] = "09_1",
    ["21_10"] = "09_2",
    ["21_11"] = "09_3",
    ["21_12"] = "09_4",
    ["22"] = "13_0",
    ["22_36"] = "13_1",
    ["23"] = "10_0",
    ["23_37"] = "10_1",
    ["24"] = "16_0",
    ["24_38"] = "16_1",
    ["25"] = "02_1",
    ["25_9"] = "13_1",
    ["25_10"] = "00_1",
    ["26"] = "17_0",
    ["26_9"] = "17_1",
    ["26_10"] = "17_2",
    ["26_11"] = "17_3",
    ["27"] = "11_0",
    ["27_9"] = "11_1",
    ["28"] = "02_0",
    ["28_9"] = "02_1",
  },
}

-- The frame's name from the game's path to it: Yellow's own import only,
-- not a port's (Pink's Clefairy) -Elvie
function pics.frameOf(path)
  if type(path) ~= "string" or path:find("mod-derived", 1, true) or path:find("mods/", 1, true) then return nil end
  return path:match("/pikachu/pikapic_([%d_]+)%.png$") or path:match("^pikachu/pikapic_([%d_]+)%.png$")
end

-- One pixel of COLOR: Yellow's line where it has one, the colourist's
-- colour under it (alpha 1: drawn, just under 1: filled in where the
-- outline was) -Elvie
-- inside: false where Yellow's see-through is the open background (reached
-- from the top or the sides without crossing a line), not Pikachu -Elvie
function pics.mix(o, a, exact, inside)
  local or_, og, ob, oa = o[1], o[2], o[3], o[4]
  local ar, ag, ab, aa = a[1], a[2], a[3], a[4]
  local drawn = aa > 0.999
  -- see-through in Yellow's own: its background, and Pikachu's white -Elvie
  if oa == 0 then
    if aa > 0 and (exact or inside) then return ar, ag, ab, 1 end
    return 0, 0, 0, 0
  end
  if or_ + og + ob < 0.25 then
    -- a line: the colourist's own colour for it if they gave it one -Elvie
    if exact and drawn then return ar, ag, ab, 1 end
    return or_, og, ob, oa
  end
  -- Yellow's dark grey (a bucket, a shadow) stays, unless the colourist
  -- coloured this very frame or it's a cheek's dots -Elvie
  local cheek = ar > 0.8 and ag < 0.5
  if not exact and or_ < 0.5 and not cheek then return or_, og, ob, oa end
  if aa > 0 then return ar, ag, ab, 1 end
  return or_, og, ob, oa
end

-- Which of a 40x40 picture's see-through pixels are open background: those
-- reached from the top and the sides (Pikachu runs off the bottom) -Elvie
function pics.outside(o)
  local w, h = o:getWidth(), o:getHeight()
  local out, stack = {}, {}
  local function clear(x, y)
    local _, _, _, a = o:getPixel(x, y)
    return a == 0
  end
  local function push(x, y)
    local k = y * w + x
    if x >= 0 and y >= 0 and x < w and y < h and not out[k] and clear(x, y) then
      out[k] = true; stack[#stack + 1] = k
    end
  end
  for x = 0, w - 1 do push(x, 0) end
  for y = 0, h - 1 do push(0, y); push(w - 1, y) end
  while #stack > 0 do
    local k = table.remove(stack)
    local x, y = k % w, math.floor(k / w)
    push(x + 1, y); push(x - 1, y); push(x, y + 1); push(x, y - 1)
  end
  return out
end

function pics.rows(mod, rows)
  rows[#rows + 1] = { key = "classicPikaPics", type = "choice", label = "  PICTURES", choices = pics.CHOICES,
    default = pics.GAME }
end

function pics.init(mod, rows)
  local classic = require("mods.facets.classic_npcs")
  if not (classic.yellow and classic.yellow()) or (classic.pink and classic.pink(mod)) then return nil end
  pics.rows(mod, rows)
  return function() pics.start(mod) end
end

function pics.start(mod)
  local G = love.graphics
  local function set()
    local v = mod.options:get("classicPikaPics")
    if v == "color" or v == "loulillie" then return v end
    return nil
  end
  local atlas
  local function atlasData()
    if atlas == nil then
      local ok, data = pcall(love.image.newImageData, mod.assets:path(pics.DIR .. "/color/atlas.png"))
      atlas = ok and data or false
      if not ok then mod.log:warn("PICTURES: the colours couldn't be read: %s", tostring(data)) end
    end
    return atlas or nil
  end
  local function filterMark(img)
    local okF, filter = pcall(require, "mods.facets.filter")
    if okF and type(filter) == "table" and type(filter.markPicture) == "function" then filter.markPicture(img) end
  end
  local function made(path, s, ownNewImage)
    local name = pics.frameOf(path)
    local pick = name and pics.MAP[s] and pics.MAP[s][name]
    if not pick then return nil end
    if s == "loulillie" then
      local ok, img = pcall(ownNewImage, mod.assets:path(pics.DIR .. "/loulillie/" .. pick .. ".png"))
      if ok then img:setFilter("nearest", "nearest"); filterMark(img); return img end
      return nil
    end
    local a = atlasData()
    local ok, o = pcall(love.image.newImageData, path)
    if not (a and ok) then return nil end
    local tile, exact = pick[1], pick[2]
    local per = math.floor(a:getWidth() / 40)
    local tx, ty = (tile % per) * 40, math.floor(tile / per) * 40
    local out = love.image.newImageData(40, 40)
    local open = pics.outside(o)
    for y = 0, 39 do
      for x = 0, 39 do
        local ox, oy = math.min(x, o:getWidth() - 1), math.min(y, o:getHeight() - 1)
        out:setPixel(x, y, pics.mix({ o:getPixel(ox, oy) }, { a:getPixel(tx + x, ty + y) }, exact,
          not open[oy * o:getWidth() + ox]))
      end
    end
    local okI, img = pcall(ownNewImage, out)
    if okI then img:setFilter("nearest", "nearest"); filterMark(img); return img end
    return nil
  end
  local ownNewImage = G.newImage
  G.newImage = function(src, ...)
    local s = type(src) == "string" and set()
    if s and pics.frameOf(src) then
      local ok, img = pcall(made, src, s, ownNewImage)
      if ok and img then return img end
      if not ok then mod.log:warn("PICTURES: %s couldn't be made: %s", tostring(src), tostring(img)) end
    end
    return ownNewImage(src, ...)
  end

  -- the box, and the picture's own colours -Elvie
  local okO, Overworld = pcall(require, "src.world.OverworldController")
  local okFn, Font = pcall(require, "src.render.Font")
  local okP, PaletteFX = pcall(require, "src.render.PaletteFX")
  if not (okO and type(Overworld) == "table" and type(Overworld.drawUI) == "function" and okFn) then
    mod.log:warn("PICTURES: the picture box wasn't found")
    return
  end
  local shown = nil
  local ownDrawUI = Overworld.drawUI
  Overworld.drawUI = function(self, ...)
    local s = set()
    -- a change of set: the game's pictures made again -Elvie
    if s ~= shown then self.pikaPicImgs = nil; shown = s end
    if not (s and self.emote and self.emote.pikaPic) then return ownDrawUI(self, ...) end
    local ownBox = Font.drawBox
    if s == "loulillie" then
      -- the game's 7x7 box at (6,5), round its 40x40 picture: for 48x48,
      -- 8x8, round the same middle -Elvie
      Font.drawBox = function(tx, ty, tw, th, ...)
        if tx == 6 and ty == 5 and tw == 7 and th == 7 then return ownBox(5.5, 4.5, 8, 8, ...) end
        return ownBox(tx, ty, tw, th, ...)
      end
    end
    local results = { pcall(ownDrawUI, self, ...) }
    Font.drawBox = ownBox
    if okP and type(PaletteFX) == "table" and type(PaletteFX.markTrueColor) == "function" then
      if s == "loulillie" then PaletteFX.markTrueColor(52, 44, 48, 48)
      else PaletteFX.markTrueColor(56, 48, 40, 40) end
    end
    if not results[1] then error(results[2], 0) end
    return unpack(results, 2)
  end
end

return pics
