-- Facets on the DS games (HeartGold and SoulSilver for now). They run
-- API 3 mods and keep their own engine, so none of the Game Boy or GBA
-- parts load here: each DS part reads only what these games serve. -Elvie
local nds = {}

nds.PARTS = { "nds_npcs", "nds_fonts", "nds_mons", "nds_windows", "nds_hud" }

function nds.start(mod)
  local rows, parts = {}, {}
  for _, name in ipairs(nds.PARTS) do
    local ok, part = pcall(require, "mods.facets." .. name)
    if ok and type(part) == "table" then
      parts[#parts + 1] = part
      if part.rows then part.rows(rows, mod) end
    else
      mod.log:warn("%s couldn't load: %s", name, tostring(part))
    end
  end
  if #rows > 0 then mod.options:define(rows) end
  for _, part in ipairs(parts) do
    local ok, err = pcall(part.start, mod)
    if not ok then mod.log:warn("%s: %s", tostring(part.KEY), tostring(err)) end
  end
end

return nds
