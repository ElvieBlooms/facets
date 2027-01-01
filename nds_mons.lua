-- POKEMON on HeartGold and SoulSilver: battle pictures from the player's
-- other games, through the DS games' pokemon.sprite hook. GBA is
-- Emerald's own pictures (the first 386), GBC is Crystal's (the first
-- 251) in Crystal's colours. Anyone a set hasn't got keeps the DS
-- picture. Nothing from any game comes with Facets. -Elvie
local nds = {}

nds.KEY = "dsMons"
nds.CHOICES = { { "GAME", "game" }, { "GBA", "gba" }, { "GBC", "gbc" } }

nds.EMERALD = "emerald/data/generated/gba/pokemon/"
nds.CRYSTAL = "crystal/assets/generated/battle/"
nds.CRYSTAL_DATA = "crystal/data/generated/"

local function decode(text)
  if type(text) ~= "string" then return nil end
  local chunk = load(text, "game data", "t", {})
  if not chunk then return nil end
  local ok, value = pcall(chunk)
  return ok and type(value) == "table" and value or nil
end

local function read(rel)
  local ok, text = pcall(love.filesystem.read, rel)
  return ok and text or nil
end

local function exists(rel)
  local ok, info = pcall(love.filesystem.getInfo, rel)
  return ok and info ~= nil
end

-- Emerald's name and dex tables, once -Elvie
function nds.emerald()
  if nds._emerald ~= nil then return nds._emerald or nil end
  local names = decode(read(nds.EMERALD .. "names.lua"))
  local national = decode(read(nds.EMERALD .. "national.lua"))
  local byName = {}
  if names then for i, n in pairs(names) do if type(n) == "string" then byName[n] = i end end end
  nds._emerald = (names and national) and { byName = byName, toSpecies = national.toSpecies or {} } or false
  return nds._emerald or nil
end

function nds.crystalPalettes()
  if nds._pal ~= nil then return nds._pal or nil end
  local p = decode(read(nds.CRYSTAL_DATA .. "palettes.lua"))
  nds._pal = p and type(p.pokemon) == "table" and p.pokemon or false
  return nds._pal or nil
end

-- The species' name and national number from the hook's species -Elvie
function nds.species(value, ctx)
  local name, number
  if type(value) == "number" then number = value
  elseif type(value) == "string" then name = value:upper() end
  return name, number
end

-- Crystal's file name for a species -Elvie
function nds.crystalFile(name)
  return (name:lower():gsub("[^%w]", ""))
end

-- Crystal's greys in the species' two colours. The white round the
-- Pokémon is clear and white inside it stays white: only white that
-- reaches the picture's edge is background -Elvie
function nds.paintMon(grey, two)
  local w, h = grey:getDimensions()
  local out = love.image.newImageData(w, h)
  local light, dark = two[1], two[2]
  local shade, outside = {}, {}
  for y = 0, h - 1 do
    for x = 0, w - 1 do
      local r, _, _, a = grey:getPixel(x, y)
      local v = math.floor(r * 255 + 0.5)
      shade[y * w + x] = (a == 0 or v >= 213) and 0 or v >= 128 and 1 or v >= 43 and 2 or 3
    end
  end
  local stack = {}
  local function push(x, y)
    if x < 0 or y < 0 or x >= w or y >= h then return end
    local i = y * w + x
    if outside[i] or shade[i] ~= 0 then return end
    outside[i] = true
    stack[#stack + 1] = i
  end
  for x = 0, w - 1 do push(x, 0); push(x, h - 1) end
  for y = 0, h - 1 do push(0, y); push(w - 1, y) end
  while #stack > 0 do
    local i = table.remove(stack)
    local x, y = i % w, math.floor(i / w)
    push(x - 1, y); push(x + 1, y); push(x, y - 1); push(x, y + 1)
  end
  for y = 0, h - 1 do
    for x = 0, w - 1 do
      local i = y * w + x
      local k = shade[i]
      if not outside[i] then
        local c = k == 0 and { 255, 255, 255 } or k == 1 and light or k == 2 and dark or { 0, 0, 0 }
        out:setPixel(x, y, (c[1] or 0) / 255, (c[2] or 0) / 255, (c[3] or 0) / 255, 1)
      end
    end
  end
  return out
end

-- SIZE: TRUE keeps a picture's own pixels; DS grows its frame (Emerald's
-- 64, Crystal's 56 for a front and 48 for a back) to the DS games' 80,
-- each old pixel one or two new ones wide -Elvie
nds.SIZE_KEY = "dsMonsSize"
nds.SIZES = { { "DS", "ds" }, { "TRUE", "true" } }
nds.DS_FRAME = 80

-- a picture set in its game's frame (centred, feet on the bottom) and
-- grown by scale -Elvie
function nds.framed(img, frame, scale)
  local w, h = img:getDimensions()
  local size = math.max(frame, w, h)
  local left, top = math.floor((size - w) / 2), size - h
  local out = math.floor(size * scale + 0.5)
  local data = love.image.newImageData(out, out)
  for y = 0, out - 1 do
    local sy = math.floor(y / scale) - top
    if sy >= 0 and sy < h then
      for x = 0, out - 1 do
        local sx = math.floor(x / scale) - left
        if sx >= 0 and sx < w then data:setPixel(x, y, img:getPixel(sx, sy)) end
      end
    end
  end
  return data
end

function nds.scaleFor(size, frame)
  if size == "true" then return 1 end
  return nds.DS_FRAME / frame
end

function nds.picture(choice, name, number, side, shiny, Assets, size)
  if choice == "gba" then
    local e = nds.emerald()
    if not e then return nil end
    local index = (name and e.byName[name]) or (number and e.toSpecies[number])
    if not index then return nil end
    local folder = side == "back" and (shiny and "back_shiny" or "back") or (shiny and "front_still_shiny" or "front_still")
    local rel = nds.EMERALD .. folder .. "/" .. index .. ".rgba"
    if not exists(rel) then return nil end
    local scale = nds.scaleFor(size, 64)
    local path = "facets-ds/mons/gba/" .. folder .. "/" .. index .. (scale ~= 1 and "_ds" or "") .. ".png"
    Assets.compose(path, function()
      local raw = love.data.decompress("string", "zlib", love.filesystem.read(rel))
      local img = love.image.newImageData(64, 64, "rgba8", raw:sub(1, 64 * 64 * 4))
      return scale ~= 1 and nds.framed(img, 64, scale) or img
    end)
    return path
  elseif choice == "gbc" then
    if not name then return nil end
    local pal = nds.crystalPalettes()
    local two = pal and pal[name] and pal[name][shiny and "shiny" or "normal"]
    local file = nds.crystalFile(name)
    local rel = nds.CRYSTAL .. (side == "back" and ("back/" .. file .. "_back.png") or ("front/" .. file .. ".png"))
    if not (two and exists(rel)) then return nil end
    local frame = side == "back" and 48 or 56
    local scale = nds.scaleFor(size, frame)
    local path = "facets-ds/mons/gbc/" .. side .. "/" .. file .. (shiny and "_s" or "") .. (scale ~= 1 and "_ds" or "") .. ".png"
    Assets.compose(path, function()
      local img = nds.paintMon(love.image.newImageData(rel), two)
      return scale ~= 1 and nds.framed(img, frame, scale) or img
    end)
    return path
  end
end

function nds.rows(rows)
  rows[#rows + 1] = { key = nds.KEY, type = "choice", label = "POKEMON", default = "game", choices = nds.CHOICES,
    description = "Battle pictures from your other games: GBA is Emerald's, GBC is Crystal's. Pokémon a set hasn't got keep the DS picture." }
  rows[#rows + 1] = { key = nds.SIZE_KEY, type = "choice", label = "POKEMON SIZE", default = "ds", choices = nds.SIZES,
    description = "DS grows GBA and GBC pictures to the DS games' size. TRUE keeps their own pixels, smaller." }
end

function nds.start(mod)
  local choice = mod.options:get(nds.KEY) or "game"
  if choice == "game" then return end
  local size = mod.options:get(nds.SIZE_KEY) or "ds"
  local okA, Assets = pcall(require, "src.render.Assets")
  if not (okA and type(Assets) == "table" and type(Assets.compose) == "function") then return end
  mod.hooks:wrap("pokemon.sprite", function(nextFn, path, ctx)
    ctx = type(ctx) == "table" and ctx or {}
    local name, number = nds.species(ctx.species, ctx)
    local ok, own = pcall(nds.picture, choice, name, number, ctx.side, ctx.shiny, Assets, size)
    if ok and own then return own end
    if not ok then mod.log:warn("POKEMON: %s", tostring(own)) end
    return nextFn(path, ctx)
  end)
end

return nds
