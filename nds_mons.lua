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

-- Crystal's greys in the species' two colours, white left clear -Elvie
function nds.paintMon(grey, two)
  local w, h = grey:getDimensions()
  local out = love.image.newImageData(w, h)
  local light, dark = two[1], two[2]
  for y = 0, h - 1 do
    for x = 0, w - 1 do
      local r, _, _, a = grey:getPixel(x, y)
      local v = math.floor(r * 255 + 0.5)
      if a > 0 and v < 213 then
        local c = v >= 128 and light or v >= 43 and dark or { 0, 0, 0 }
        out:setPixel(x, y, (c[1] or 0) / 255, (c[2] or 0) / 255, (c[3] or 0) / 255, 1)
      end
    end
  end
  return out
end

function nds.picture(choice, name, number, side, shiny, Assets)
  if choice == "gba" then
    local e = nds.emerald()
    if not e then return nil end
    local index = (name and e.byName[name]) or (number and e.toSpecies[number])
    if not index then return nil end
    local folder = side == "back" and (shiny and "back_shiny" or "back") or (shiny and "front_still_shiny" or "front_still")
    local rel = nds.EMERALD .. folder .. "/" .. index .. ".rgba"
    if not exists(rel) then return nil end
    local path = "facets-ds/mons/gba/" .. folder .. "/" .. index .. ".png"
    Assets.compose(path, function()
      local raw = love.data.decompress("string", "zlib", love.filesystem.read(rel))
      return love.image.newImageData(64, 64, "rgba8", raw)
    end)
    return path
  elseif choice == "gbc" then
    if not name then return nil end
    local pal = nds.crystalPalettes()
    local two = pal and pal[name] and pal[name][shiny and "shiny" or "normal"]
    local file = nds.crystalFile(name)
    local rel = nds.CRYSTAL .. (side == "back" and ("back/" .. file .. "_back.png") or ("front/" .. file .. ".png"))
    if not (two and exists(rel)) then return nil end
    local path = "facets-ds/mons/gbc/" .. side .. "/" .. file .. (shiny and "_s" or "") .. ".png"
    Assets.compose(path, function() return nds.paintMon(love.image.newImageData(rel), two) end)
    return path
  end
end

function nds.rows(rows)
  rows[#rows + 1] = { key = nds.KEY, type = "choice", label = "POKEMON", default = "game", choices = nds.CHOICES,
    description = "Battle pictures from your other games: GBA is Emerald's, GBC is Crystal's. Pokémon a set hasn't got keep the DS picture." }
end

function nds.start(mod)
  local choice = mod.options:get(nds.KEY) or "game"
  if choice == "game" then return end
  local okA, Assets = pcall(require, "src.render.Assets")
  if not (okA and type(Assets) == "table" and type(Assets.compose) == "function") then return end
  mod.hooks:wrap("pokemon.sprite", function(nextFn, path, ctx)
    ctx = type(ctx) == "table" and ctx or {}
    local name, number = nds.species(ctx.species, ctx)
    local ok, own = pcall(nds.picture, choice, name, number, ctx.side, ctx.shiny, Assets)
    if ok and own then return own end
    if not ok then mod.log:warn("POKEMON: %s", tostring(own)) end
    return nextFn(path, ctx)
  end)
end

return nds
