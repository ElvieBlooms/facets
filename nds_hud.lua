-- BATTLE UI on HeartGold and SoulSilver: the battle's HP boxes drawn at a
-- set's own size and in its own layout instead of the DS boxes. The
-- battle box sets that come with Facets (B2W2, BW, DP, PLATINUM and the
-- rest, assets/battleui), FireRed's and Emerald's own boxes from the
-- player's imports, or Crystal's: no box, the bracket under the bar. Set
-- from the launcher. -Elvie
--
-- HeartGold draws a box in one go (a local function in its battle view):
-- the box picture, then the name, level, HP bar, status, the caught
-- Ball and, on the player's side, the HP numbers and EXP bar, each
-- through the battle's widgets. Facets blanks the DS box pictures and
-- watches for a box's name: from there until the box is done, each
-- widget's piece is drawn Facets' way, in the Gen 3 layout of the box
-- the set gives. Where the box sits, when it slides in and out, and
-- what it shows are all still the game's. -Elvie
local nds = {}

nds.KEY = "dsHud"
nds.T = 8
nds.DIR = "assets/battleui"
nds.FROM = { fr = { "firered", "leafgreen" }, em = { "emerald" } }

-- The DS box pictures (HeartGold's obj archive, palette 71): singles foe
-- and ally, doubles foe 1 and 2, ally 1 and 2 -Elvie
nds.BOX_TILES = { [188] = true, [191] = true, [194] = true, [197] = true, [200] = true, [203] = true }
nds.OBJ = "a/0/0/8"

-- The Gen 3 layout, from a box picture's top-left (pokefirered's
-- battle_interface.c, as the engine draws it) -Elvie
nds.LAYOUT = {
  enemy = { name = 8, text = 3, level = 64, bar = { 24, 16 }, status = { 2, 16 }, ball = { -6, 16 } },
  player = { name = 16, text = 3, level = 72, bar = { 32, 16 }, status = { 10, 24 },
    hp = { 60, 21 }, exp = { 32, 32 } },
}
-- Where a box picture's top-left goes, from the DS box's (x, y): the
-- Gen 3 boxes are narrower, so each sits under the DS box's middle -Elvie
nds.AT = { enemy = { 6, 4 }, player = { 20, 6 }, doublesEnemy = { 6, 0 }, doublesPlayer = { 18, 0 } }

-- Gen 3's box text: dark on cream, the signs blue and red -Elvie
local function c5(v) return math.floor(v * 255 / 31 + 0.5) / 255 end
nds.TEXT = { { c5(8), c5(8), c5(8) }, { c5(27), c5(26), c5(22) } }
nds.MALE = { { 65 / 255, 205 / 255, 1 }, { 0, 98 / 255, 148 / 255 } }
nds.FEMALE = { { 1, 156 / 255, 148 / 255 }, { 156 / 255, 65 / 255, 57 / 255 } }
-- Crystal's: black, no shadow to speak of -Elvie
nds.GBC_TEXT = { { 0, 0, 0 }, { 0.75, 0.75, 0.75 } }

local function gbui() return require("mods.facets.gbui") end

function nds.rows(rows, mod)
  local choices = { { "GAME", "game" }, { "GBC", "gbc" }, { "FIRERED", "fr" }, { "EMERALD", "em" } }
  local okU, list = pcall(function() return gbui().loadUiSets(mod) end)
  for _, set in ipairs(okU and list or {}) do
    if set.images.healthbox_player or set.images.healthbox_enemy or set.images.elements then
      choices[#choices + 1] = { set.label, set.key }
    end
  end
  rows[#rows + 1] = { key = nds.KEY, type = "choice", label = "BATTLE UI", default = "game", choices = choices,
    description = "The battle's HP boxes: one of Facets' battle box sets, FireRed's or Emerald's from your own imports, or Crystal's bracket and bars." }
end

-- The pictures for a choice, once: { enemy, player, doublesEnemy,
-- doublesPlayer, elements, exp = Images, text = {fg, shadow} } or
-- { gbc = true }, or false when they can't be had -Elvie
local cache = {}
function nds.art(mod, value)
  if cache[value] ~= nil then return cache[value] end
  cache[value] = false
  if value == "gbc" then
    local a = gbui().art()
    if a and a.hp and a.exp then cache[value] = { gbc = true, text = nds.GBC_TEXT } end
    return cache[value]
  end
  local gba = require("mods.facets.classic_gba")
  local SIZES = { healthbox_player = { 128, 64 }, healthbox_enemy = { 128, 32 },
    healthbox_doubles_player = { 128, 32 }, healthbox_doubles_opponent = { 128, 32 },
    elements = { 320, 24 }, elements_exp = { 320, 24 } }
  local function read(games, name)
    for _, game in ipairs(games) do
      local bytes = gba.read(game, "pokemon/battle/" .. name .. ".rgba")
      if bytes then return bytes end
    end
  end
  local function image(data)
    if not data then return nil end
    local img = love.graphics.newImage(data)
    img:setFilter("nearest", "nearest")
    return img
  end
  local games = nds.FROM[value]
  local out = { text = nds.TEXT, game = games and true or nil }
  if games then
    for name, s in pairs(SIZES) do out[name] = image(gba.image(read(games, name), s[1], s[2])) end
  else
    local U = gbui()
    if not U.UI_SETS[value] then return false end
    -- the set's own pictures, the game's (FireRed's) in its colours
    -- where it has none -Elvie
    local got = U.uiArt(mod, value, function(name) return read(nds.FROM.fr, name) or read(nds.FROM.em, name) end)
    if not got then return false end
    local F = { healthbox_player = "_playerBox", healthbox_enemy = "_enemyBox",
      healthbox_doubles_player = "_doublesPlayerBox", healthbox_doubles_opponent = "_doublesOpponentBox",
      elements = "_elements", elements_exp = "_elementsExp" }
    for name, field in pairs(F) do out[name] = got.images[field] end
    local function mapped(c) return U.mapColour(got.text, c[1], c[2], c[3]) or c end
    out.text = { mapped(nds.TEXT[1]), mapped(nds.TEXT[2]) }
  end
  if not (out.healthbox_player and out.healthbox_enemy and out.elements) then return false end
  out.elements_exp = out.elements_exp or out.elements
  cache[value] = out
  return out
end

-- One 8x8 tile of a 320x24 element sheet -Elvie
local quads = {}
local function tile(sheet, i, x, y)
  local q = quads[i]
  if not q then
    q = love.graphics.newQuad((i % 40) * 8, math.floor(i / 40) * 8, 8, 8, 320, 24)
    quads[i] = q
  end
  love.graphics.draw(sheet, q, x, y)
end

-- pokefirered's HP bar: the HP label (or, with a status, the bar's left
-- edge), then six tiles of eight pixels in the bar's colour -Elvie
nds.HP_BASE = { green = 3, yellow = 47, red = 56 }
function nds.hpPixels(hp, maxHp)
  hp, maxHp = tonumber(hp) or 0, tonumber(maxHp) or 0
  if maxHp <= 0 or hp <= 0 then return 0 end
  return math.max(1, math.min(48, math.floor(math.min(hp, maxHp) * 48 / maxHp)))
end
function nds.hpColour(px, full)
  if full or px > 24 then return "green" end
  if px > 9 then return "yellow" end
  return "red"
end
function nds.hpBar(art, x, y, hp, maxHp, statusBorder)
  local G = love.graphics
  G.setColor(1, 1, 1, 1)
  if art.gbc then return gbui().hpBar(x, y, hp, maxHp) end
  local px = nds.hpPixels(hp, maxHp)
  local base = nds.HP_BASE[nds.hpColour(px, hp >= maxHp)]
  if statusBorder then tile(art.elements, 65, x + 8, y)
  else tile(art.elements, 1, x, y); tile(art.elements, 2, x + 8, y) end
  for i = 0, 5 do tile(art.elements, base + math.max(0, math.min(8, px - i * 8)), x + 16 + i * 8, y) end
end

function nds.expBar(art, x, y, ratio)
  local G = love.graphics
  G.setColor(1, 1, 1, 1)
  ratio = math.max(0, math.min(1, tonumber(ratio) or 0))
  if art.gbc then return gbui().expBar(x, y, ratio) end
  local filled = math.floor(64 * ratio)
  if filled < 1 and ratio > 0 then filled = 1 end
  for i = 0, 7 do tile(art.elements_exp, 12 + math.max(0, math.min(8, filled - i * 8)), x + i * 8, y) end
end

-- HP numbers in the DS's own small digits (8x8, the message printer's),
-- five pixels apart as Gen 3 sets them and in the box's text colours:
-- right-aligned ending at x with a slash after, or from x -Elvie
nds.DIGIT_SHADER = [[
  extern vec3 fg;
  extern vec3 sh;
  vec4 effect(vec4 colour, Image tex, vec2 uv, vec2 at) {
    vec4 c = Texel(tex, uv);
    if (c.a < 0.01) return vec4(0.0);
    float l = dot(c.rgb, vec3(0.3, 0.59, 0.11));
    return vec4(l < 0.5 ? fg : sh, c.a * colour.a);
  }
]]
nds.ADVANCE = 6
local digitShader
function nds.digits(ui, art, text, x, y, slash)
  local G = love.graphics
  if digitShader == nil then
    local ok, sh = pcall(G.newShader, nds.DIGIT_SHADER)
    digitShader = ok and sh or false
  end
  if not (ui.numbers and ui.digits) then return end
  local fg, sh = art.text[1], art.text[2]
  G.push("all")
  if digitShader then
    digitShader:send("fg", { fg[1], fg[2], fg[3] })
    digitShader:send("sh", { sh[1], sh[2], sh[3] })
    G.setShader(digitShader)
  end
  G.setColor(1, 1, 1, 1)
  local left = slash and x - #text * nds.ADVANCE or x
  for i = 1, #text do
    local q = ui.digits[text:byte(i) - 48]
    if q then G.draw(ui.numbers, q, left + (i - 1) * nds.ADVANCE, y) end
  end
  G.setShader()
  if slash then
    -- the slash, a pixel a row up and to the right, with its shadow -Elvie
    for pass = 2, 1, -1 do
      local c = pass == 1 and fg or sh
      G.setColor(c[1], c[2], c[3], 1)
      for r = 0, 6 do G.rectangle("fill", x + 1 + math.floor((6 - r) / 2) + (pass - 1), y + r, 1, 1) end
    end
  end
  G.pop()
end

-- FireRed's and Emerald's box pictures carry placeholder ink where the
-- level and HP numbers go, which the game rubs out with the box's cream
-- (battle_interface.c) -Elvie
nds.CREAM = { c5(31), c5(31), c5(27) }
nds.INK = {
  player = { 64, 10, 8, 6 },
  enemy = { 56, 10, 8, 6 },
}
function nds.rubOut(side, bx, by)
  local r = nds.INK[side]
  local G = love.graphics
  G.setColor(nds.CREAM[1], nds.CREAM[2], nds.CREAM[3], 1)
  G.rectangle("fill", bx + r[1], by + r[2], r[3], r[4])
  if side == "player" then G.rectangle("fill", bx + 56, by + 21, 40, 11) end
  G.setColor(1, 1, 1, 1)
end

-- Where a box's picture goes, from the DS box's (x, y) -Elvie
function nds.boxAt(side, double, x, y)
  local key = double and (side == "player" and "doublesPlayer" or "doublesEnemy") or side
  local at = nds.AT[key]
  return x + at[1], y + at[2]
end

-- HeartGold's battle view with Facets' boxes in it -Elvie
function nds.start(mod)
  local function value()
    local ok, v = pcall(mod.options.get, mod.options, nds.KEY)
    return ok and v or "game"
  end
  local function current()
    local v = value()
    if v == "game" then return nil end
    local ok, art = pcall(nds.art, mod, v)
    return ok and art or nil
  end
  local okV, View = pcall(require, "src.core.game4.battle.View")
  local okA, Animation = pcall(require, "src.core.game4.battle.Animation")
  local okW, Widgets = pcall(require, "src.core.game4.battle.Widgets")
  local okU, Art = pcall(require, "src.core.game4.UiArt")
  local okH, Hud = pcall(require, "src.core.game4.Hud")
  if not (okV and okA and okW and okU and type(View.draw) == "function" and type(Art.tiles) == "function") then
    mod.log:warn("HeartGold's battle view wasn't found; BATTLE UI stays the game's")
    return
  end

  -- the DS box pictures, blank while a set is in use (read once a
  -- battle, as it begins) -Elvie
  local blank
  local ownTiles = Art.tiles
  Art.tiles = function(cart, path, id, pal, w, h, ...)
    if path == nds.OBJ and nds.BOX_TILES[id] and pal == 71 and w == 8 and h == 8 and current() then
      if not blank then
        blank = love.graphics.newImage(love.image.newImageData(64, 64))
        blank:setFilter("nearest", "nearest")
      end
      return blank
    end
    return ownTiles(cart, path, id, pal, w, h, ...)
  end

  local battle, art, box -- the battle being drawn, its art, the box at hand -Elvie
  local function close() box = nil end

  -- a box starts with its name: draw its picture, the name and, on the
  -- player's side, the EXP bar -Elvie
  local function begin(ui, ownDraw, font, mon, left, ny)
    local b = battle
    local ally = b:isAlly(mon)
    local side = ally and "player" or "enemy"
    local double = b.double and true or false
    local pad = ally and (double and 16 or 24) or 8
    local x, y = left - pad, ny - 16
    local bx, by = nds.boxAt(side, double, x, y)
    local L = nds.LAYOUT[(double and "enemy") or side]
    if double and ally then L = { name = 16, text = 3, level = 72, bar = { 32, 16 }, status = { 10, 16 } } end
    box = { x = bx, y = by, L = L, side = side, double = double, mon = mon, numbers = 0,
      statused = Animation.status(b, mon) and true or false }
    local G = love.graphics
    G.setColor(1, 1, 1, 1)
    if not art.gbc then
      local pic = double and (ally and art.healthbox_doubles_player or art.healthbox_doubles_opponent)
        or (ally and art.healthbox_player or art.healthbox_enemy)
      if pic then G.draw(pic, bx, by) end
      if art.game and not double then nds.rubOut(side, bx, by) end
    else
      local bar = L.bar
      if ally and not double then gbui().playerBracket(bx + bar[1], by + bar[2])
      else gbui().enemyBracket(bx + bar[1], by + bar[2]) end
    end
    local name = ui:species(mon)
    local tx, ty = bx + L.name, by + L.text - 2
    ownDraw(font, name, tx, ty, { color = art.text[1], shadow = art.text[2] })
    local gender = Widgets.gender(mon)
    if gender then
      local ink = gender == 1 and nds.FEMALE or nds.MALE
      ownDraw(font, gender == 1 and "♀" or "♂", tx + font:width(name), ty, { color = ink[1], shadow = ink[2] })
    end
    if ally and not double and L.exp then
      local m, experience = Animation.expStatus(b)
      local ratio = 0
      if m and experience and m.level and m.level < 100 and m.growth then
        local base = m.growth.u32(4 * m.level)
        local top = m.growth.u32(4 * (m.level + 1))
        if top > base then ratio = (experience - base) / (top - base) end
      end
      nds.expBar(art, bx + L.exp[1], by + L.exp[2], ratio)
    end
  end

  -- the battle's widgets, Facets' way while a box is at hand -Elvie
  local function install(ui)
    if ui.__facetsHud then return end
    ui.__facetsHud = true
    local font = ui.normal
    local ownDraw = font.draw
    font.draw = function(self, text, x, y, opts, ...)
      if art and battle and type(opts) == "table" and opts.color == ui.hp[14] and opts.shadow == ui.hp[2] then
        for _, mon in ipairs({ battle.foe, battle.ally, battle.foes and battle.foes[1], battle.foes and battle.foes[2],
            battle.allies and battle.allies[1], battle.allies and battle.allies[2], battle.pendingExp }) do
          if mon and ui:species(mon) == text then
            begin(ui, ownDraw, self, mon, x, y)
            return
          end
        end
      end
      if box then close() end
      return ownDraw(self, text, x, y, opts, ...)
    end
    local function wrap(name, fn)
      local own = ui[name]
      ui[name] = function(self, ...)
        if not box then return own(self, ...) end
        return fn(self, own, ...)
      end
    end
    wrap("level", function(self, own, mon, x, y, where)
      local L = box.L
      local text = "Lv" .. tostring(mon.level or 1)
      ownDraw(font, text, box.x + L.level + 24, box.y + L.text - 3,
        { color = art.text[1], shadow = art.text[2], align = "right" })
    end)
    wrap("hpBar", function(self, own, x, y, mon, fill)
      local L = box.L
      nds.hpBar(art, box.x + L.bar[1], box.y + L.bar[2], fill, mon.maxHp, box.side == "enemy" and box.statused)
    end)
    wrap("status", function(self, own, s, x, y)
      local at = box.L.status
      return own(self, s, box.x + at[1], box.y + at[2])
    end)
    wrap("hpPiece", function(self, own, id, x, y)
      if id == 59 and box.L.ball then return own(self, id, box.x + box.L.ball[1], box.y + box.L.ball[2]) end
    end)
    wrap("number", function(self, own, number, x, y, right)
      local L = box.L
      if not L.hp then return end
      box.numbers = box.numbers + 1
      if box.numbers == 1 then
        nds.digits(self, art, tostring(number), box.x + L.hp[1] + 16, box.y + L.hp[2] + 2, true)
      else
        nds.digits(self, art, tostring(number), box.x + L.hp[1] + 23, box.y + L.hp[2] + 2)
      end
    end)
    wrap("expBar", function() end)
    -- anything else the battle writes ends the box -Elvie
    for _, name in ipairs({ "partyMessage" }) do
      local own = ui[name]
      if type(own) == "function" then ui[name] = function(...) close() return own(...) end end
    end
  end

  -- the message box ends a box too -Elvie
  if okH and type(Hud) == "table" and type(Hud.message) == "function" then
    local own = Hud.message
    Hud.message = function(...) close() return own(...) end
  end

  local ownView = View.draw
  View.draw = function(b, ...)
    art = current()
    if not art then battle = nil; return ownView(b, ...) end
    battle, box = b, nil
    if not b.ui then b.ui = Widgets.new(b.cart) end
    install(b.ui)
    if b.safari and type(b.safari.box) == "function" and not b.safari.__facetsHud then
      b.safari.__facetsHud = true
      local own = b.safari.box
      b.safari.box = function(...) close() return own(...) end
    end
    local results = { pcall(ownView, b, ...) }
    battle, box = nil, nil
    if not results[1] then error(results[2], 0) end
    return (table.unpack or unpack)(results, 2)
  end
  mod.log:info("BATTLE UI ready on the DS games")
end

return nds
