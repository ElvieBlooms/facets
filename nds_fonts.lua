-- FONT on HeartGold and SoulSilver: one of Facets' free pixel fonts for
-- the game's text, through the game's font records (a TTF file and its
-- size). Set from the launcher, like the DS games' other mod options.
-- The game's own letters stay for anything a font doesn't have. -Elvie
local nds = {}

nds.KEY = "dsFont"
nds.DIR = "assets/fonts"
-- the fonts that come with Facets, in FONT's order (fonts.lua's FAN) -Elvie
nds.FAN = { "pressstart", "m5x7", "monogram", "pixeloperator", "kenneypixel", "kenneymini", "kenneyhigh", "kenneyblocks" }

-- a meta.json's few plain fields -Elvie
function nds.meta(text)
  if type(text) ~= "string" then return nil end
  local label = text:match('"label"%s*:%s*"([^"]*)"')
  local file = text:match('"file"%s*:%s*"([^"]*)"')
  local size = tonumber(text:match('"size"%s*:%s*(%d+)'))
  if not file then return nil end
  return { label = label, file = file, size = size or 16 }
end

function nds.fonts(mod)
  local out = {}
  for _, key in ipairs(nds.FAN) do
    local meta = nds.meta(mod:read(nds.DIR .. "/" .. key .. "/meta.json"))
    if meta then meta.key = key; out[#out + 1] = meta end
  end
  return out
end

function nds.rows(rows, mod)
  local choices = { { "GAME", "game" } }
  for _, f in ipairs(nds.fonts(mod)) do choices[#choices + 1] = { f.label or f.key:upper(), f.key } end
  rows[#rows + 1] = { key = nds.KEY, type = "choice", label = "FONT", default = "game", choices = choices,
    description = "The letters for the game's text: one of the free pixel fonts that come with Facets." }
end

-- the record for a font, or nil -Elvie
function nds.record(mod, key)
  for _, f in ipairs(nds.fonts(mod)) do
    if f.key == key then
      local rel = nds.DIR .. "/" .. key .. "/" .. f.file
      local path = (mod.assets and mod.assets.path) and mod.assets:path(rel) or (mod.path .. "/" .. rel)
      return { file = path, size = f.size }
    end
  end
  return nil
end

function nds.start(mod)
  local key = mod.options:get(nds.KEY) or "game"
  if key == "game" then return end
  local record = nds.record(mod, key)
  if not record then return end
  local ok, err = pcall(function() return mod.content.font:register("ttf", record) end)
  if ok then mod.log:info("FONT %s on the DS", key) else mod.log:warn("FONT: %s", tostring(err)) end
end

return nds
