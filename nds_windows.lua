-- TEXT BOX on HeartGold and SoulSilver: the border round the game's
-- message box from Facets' frames instead of the DS one. FIRERED, EMERALD
-- and R/S frames come from the player's own imports; the window sets that
-- come with Facets (PINK, TITO, GAME WOOD and the rest) give their text
-- boxes. Set from the launcher. -Elvie
--
-- HeartGold draws its message border through Hud:frame(id), a function
-- that draws 32 tiles across the bottom of the screen round a 27 by 4
-- tile box (rows sets the box's height). Facets' frame takes its place,
-- laid out as Gen 3 lays its own text box round 26 tiles, one tile wider.
-- The box's white inside, the text and the arrow stay the game's. -Elvie
local nds = {}

nds.KEY = "dsTextBox"
nds.DIR = "assets/windows"
nds.T = 8
nds.FRAMES, nds.EM_FRAMES = 10, 20
nds.RS_FRAMES = { 5, 7, 9, 10, 12, 13, 14, 17, 19 }
nds.FROM = { fr = { "firered", "leafgreen", "emerald" }, em = { "emerald", "ruby", "sapphire" }, rs = { "ruby", "sapphire" } }

-- the window sets that come with Facets: key, label and their styles'
-- names and text boxes -Elvie
function nds.sets(mod)
  local out = {}
  local okD, npcs = pcall(require, "mods.facets.npcs")
  local decode = okD and npcs.decodeJson
  if not decode then return out end
  for _, key in ipairs(mod.assets:list(nds.DIR)) do
    local ok, meta = pcall(decode, mod:read(nds.DIR .. "/" .. key .. "/meta.json"))
    if ok and type(meta) == "table" and type(meta.styles) == "table" then
      local set = { key = key, label = tostring(meta.label or key:upper()), styles = {} }
      for i, s in ipairs(meta.styles) do
        if type(s) == "table" and (type(s.dialogue) == "string" or type(s.frame) == "string") then
          set.styles[#set.styles + 1] = { i = i, name = tostring(s.name or i), dialogue = s.dialogue, frame = s.frame }
        end
      end
      if #set.styles > 0 then out[#out + 1] = set end
    end
  end
  table.sort(out, function(a, b) return a.label < b.label end)
  return out
end

function nds.rows(rows, mod)
  local choices = { { "GAME", "game" }, { "FIRERED", "fr:box" } }
  for n = 1, nds.FRAMES do choices[#choices + 1] = { "FIRERED " .. n, "fr:" .. n } end
  for n = 1, nds.EM_FRAMES do choices[#choices + 1] = { "EMERALD " .. n, "em:" .. n } end
  for _, n in ipairs(nds.RS_FRAMES) do choices[#choices + 1] = { "R/S " .. n, "rs:" .. n } end
  for _, set in ipairs(nds.sets(mod)) do
    for _, s in ipairs(set.styles) do
      local label = (s.name == set.label or s.name:find(set.label, 1, true)) and s.name or (set.label .. " " .. s.name)
      choices[#choices + 1] = { label, set.key .. ":" .. s.i }
    end
  end
  rows[#rows + 1] = { key = nds.KEY, type = "choice", label = "TEXT BOX", default = "game", choices = choices,
    description = "The border round the message box: FireRed's, Emerald's or Ruby and Sapphire's from your own imports, or one of Facets' window sets." }
end

-- The art for a choice: { image, kind = "box" (Gen 3's 48x24 text box) or
-- "frame" (a 24x24 window frame) }, or nil -Elvie
function nds.art(mod, value)
  local key, which = tostring(value):match("^([%w_]+):([%w]+)$")
  if not key then return nil end
  local gba = require("mods.facets.classic_gba")
  local function fromGame(rel, w, h, games)
    for _, game in ipairs(games) do
      local data = gba.image(gba.read(game, rel), w, h)
      if data then return data end
    end
  end
  local data, kind
  if key == "fr" and which == "box" then
    data, kind = fromGame("chrome/menu_message_rgba.rgba", 48, 24, nds.FROM.fr), "box"
  elseif nds.FROM[key] then
    local n = tonumber(which)
    if n then data, kind = fromGame("chrome/user_frame_" .. (n - 1) .. ".rgba", 24, 24, nds.FROM[key]), "frame" end
  else
    for _, set in ipairs(nds.sets(mod)) do
      if set.key == key then
        for _, s in ipairs(set.styles) do
          if tostring(s.i) == which then
            local file, k = s.dialogue, "box"
            if type(file) ~= "string" then file, k = s.frame, "frame" end
            local ok, d = pcall(love.image.newImageData, mod.assets:path(nds.DIR .. "/" .. key .. "/" .. file))
            if ok then data, kind = d, k end
          end
        end
      end
    end
  end
  if not data then return nil end
  local image = love.graphics.newImage(data)
  image:setFilter("nearest", "nearest")
  return { image = image, kind = kind }
end

-- The cells of a text box round the message area: HeartGold's box is 27
-- tiles wide starting two in, and `rows` tall ending on row 23 -Elvie
function nds.cells(rows, put)
  rows = rows or 4
  local windows = require("mods.facets.classic_windows")
  local top = 23 - rows
  windows.dialogueCells(0, top - 1, 31, rows + 2, function(cell, cx, cy, flip, dx, dy)
    put(cell, cx, cy, flip, dx or 0, dy or 0)
  end)
end

-- A window frame's nine pieces round the same area -Elvie
function nds.frameCells(rows, put)
  rows = rows or 4
  local top, bottom = 22 - rows, 23
  for cx = 1, 29 do
    local col = cx == 1 and 0 or cx == 29 and 2 or 1
    put(col, cx, top); put(6 + col, cx, bottom)
  end
  for cy = top + 1, bottom - 1 do put(3, 1, cy); put(5, 29, cy) end
end

function nds.drawer(art)
  local g, T = love.graphics, nds.T
  local w, h = art.image:getDimensions()
  local quads = {}
  local function quad(i)
    if not quads[i] then quads[i] = g.newQuad((i % (w / T)) * T, math.floor(i / (w / T)) * T, T, T, w, h) end
    return quads[i]
  end
  return function(rows)
    g.setColor(1, 1, 1, 1)
    if art.kind == "box" then
      nds.cells(rows, function(cell, cx, cy, flip, dx, dy)
        if flip then
          g.draw(art.image, quad(cell), cx * T + dx, (cy + 1) * T + dy, 0, 1, -1)
        else
          g.draw(art.image, quad(cell), cx * T + dx, cy * T + dy)
        end
      end)
    else
      nds.frameCells(rows, function(cell, cx, cy) g.draw(art.image, quad(cell), cx * T, cy * T) end)
    end
  end
end

function nds.start(mod)
  local value = mod.options:get(nds.KEY) or "game"
  if value == "game" or mod.generation ~= 4 then return end
  local okH, Hud = pcall(require, "src.core.game4.Hud")
  if not (okH and type(Hud) == "table" and type(Hud.frame) == "function") then
    mod.log:warn("TEXT BOX: no message frame to change in this version")
    return
  end
  local drawer, tried = nil, false
  local own = Hud.frame
  Hud.frame = function(self, id)
    if not tried then
      tried = true
      local ok, art = pcall(nds.art, mod, value)
      if ok and art then drawer = nds.drawer(art)
      else mod.log:warn("TEXT BOX %s: %s", tostring(value), ok and "not imported" or tostring(art)) end
    end
    if drawer then return drawer end
    return own(self, id)
  end
end

return nds
