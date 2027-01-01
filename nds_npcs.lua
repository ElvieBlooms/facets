-- NPCS on HeartGold and SoulSilver: the DS games' people swapped for
-- Crystal's, read from the player's own Crystal import and coloured in
-- Crystal's daytime overworld colours. Nothing from either game comes with
-- Facets: the list below is only which HeartGold person (by its event
-- sprite number) becomes which of Crystal's. Anyone not on it keeps the
-- DS look, and so do the player and the rival: that's Emerald Lens' side.
--
-- The DS games draw a person from a sprites record keyed by its sprite
-- number, so Facets registers one per person at entry time (the registries
-- close after that), each pointing at a picture the engine builds on first
-- use through Assets.compose. A Game Boy person is 16 pixels to a DS one's
-- 32, so the picture is grown by half to stand near a DS person's height. -Elvie
local nds = {}

nds.KEY = "dsNpcs"
nds.CHOICES = { { "GAME", "game" }, { "GBC", "gbc" } }

nds.CRYSTAL_DIR = "crystal/assets/generated/sprites/"
-- how big a Game Boy person stands next to a DS one -Elvie
nds.SCALE = 1.5
nds.CRYSTAL_DATA = "crystal/data/generated/"

-- HeartGold's sprite name (its texture, for reading the list) to Crystal's
-- sprite. One name can stand for several sprite numbers (gs* copies,
-- repeats) -Elvie
nds.BY_NAME = {
  babyboy1 = "YOUNGSTER", gsbabyboy1 = "YOUNGSTER",
  babygirl1 = "TWIN", gsbabygirl1 = "TWIN",
  boy1 = "YOUNGSTER", boy2 = "YOUNGSTER", gsboy2 = "YOUNGSTER",
  boy3 = "BUG_CATCHER", gsboy3 = "BUG_CATCHER",
  girl1 = "LASS", gsgirl1 = "LASS", girl2 = "TWIN", gsgirl2 = "TWIN",
  girl3 = "LASS", gsgirl3 = "LASS",
  man1 = "COOLTRAINER_M", gsman1 = "COOLTRAINER_M", man2 = "SUPER_NERD", gsman2 = "SUPER_NERD",
  man3 = "POKEFAN_M", gsman3 = "POKEFAN_M", man5 = "ROCKER",
  woman1 = "COOLTRAINER_F", gswoman1 = "COOLTRAINER_F", woman2 = "BEAUTY", gswoman2 = "BEAUTY",
  woman3 = "TEACHER", gswoman3 = "TEACHER", woman5 = "POKEFAN_F", gswoman6 = "BEAUTY",
  middleman1 = "POKEFAN_M", gsmiddleman1 = "POKEFAN_M", middlewoman1 = "TEACHER",
  oldman1 = "GRAMPS", gsoldman1 = "GRAMPS", oldwoman1 = "GRANNY", gsoldwoman1 = "GRANNY",
  bigman = "POKEFAN_M", gsbigman = "POKEFAN_M", mount = "POKEFAN_M",
  shopm1 = "CLERK", counterm = "CLERK", shopw1 = "RECEPTIONIST",
  pcwoman1 = "NURSE", pcwoman2 = "RECEPTIONIST", pcwoman3 = "LINK_RECEPTIONIST",
  assistantm = "SCIENTIST", gsassistantm = "SCIENTIST", assistantw = "TEACHER", doctor = "SCIENTIST",
  badman = "ROCKER", gang = "ROCKER", skierw = "COOLTRAINER_F", boarder = "COOLTRAINER_M",
  policeman = "OFFICER", idol = "BEAUTY", lady = "BEAUTY", ambrella = "BEAUTY",
  gentleman = "GENTLEMAN", gsgentleman = "GENTLEMAN", suit = "GENTLEMAN", waiter = "GENTLEMAN",
  gorggeousm = "GENTLEMAN", gorggeousw = "BEAUTY", waitress = "TEACHER",
  cyclem = "BIKER", cyclew = "COOLTRAINER_F", sportsman = "COOLTRAINER_M",
  workman = "POKEFAN_M", explore = "POKEFAN_M", farmer = "GRAMPS", cowgirl = "LASS",
  fighter = "BLACK_BELT", gsfighter = "BLACK_BELT", campboy = "YOUNGSTER", picnicgirl = "LASS",
  fishing = "FISHER", seaman = "SAILOR", captain = "CAPTAIN",
  gsswimmerm = "SWIMMER_GUY", gsswimmerw = "SWIMMER_GIRL",
  itako = "GRANNY", itako_ = "GRANNY", bozu = "SAGE", chourou = "ELDER",
  rocketm = "ROCKET", rocketw = "ROCKET_GIRL", rkanbum = "ROCKET", rkanbum2 = "ROCKET",
  rkanbum3 = "ROCKET", rkanbuw = "ROCKET_GIRL",
  dancer = "KIMONO_GIRL", mania = "SUPER_NERD", juggrer = "SUPER_NERD",
  gantetsu = "KURT", masaki = "BILL", red = "RED", gsmama = "MOM", redmama = "REDS_MOM",
  ookido = "OAK", nanami = "DAISY", wataru = "LANCE",
  gsleader1 = "FALKNER", gsleader2 = "BUGSY", gsleader3 = "WHITNEY", gsleader4 = "MORTY",
  gsleader5 = "CHUCK", gsleader6 = "JASMINE", gsleader7 = "PRYCE", gsleader8 = "CLAIR",
  gsleader9 = "BROCK", gsleader10 = "MISTY", gsleader11 = "SURGE", gsleader12 = "ERIKA",
  gsleader13 = "JANINE", gsleader14 = "SABRINA", gsleader15 = "BLAINE", gsleader16 = "BLUE",
  gsbigfour1 = "WILL", gsbigfour2 = "KOGA", gsbigfour3 = "BRUNO", gsbigfour4 = "KAREN",
  kabigon = "BIG_SNORLAX", yadon = "SLOWPOKE", usokky = "SUDOWOODO", rapurasu = "BIG_LAPRAS",
  monstarball = "POKE_BALL", rock = "BOULDER", breakrock = "ROCK",
}

-- HeartGold's event sprite numbers and their names (the names only pick a
-- line above; the engine keys people by number). From HeartGold's people
-- archive, a/0/8/1, through the engine's sprite to texture table. Player,
-- rival and Pokémon aren't listed -Elvie
nds.SPRITES = {
  [1] = "babyboy1", [2] = "babygirl1", [3] = "boy1", [4] = "boy2", [5] = "boy3", [6] = "girl1",
  [7] = "girl2", [8] = "girl3", [9] = "man1", [10] = "man2", [11] = "man3", [12] = "woman1",
  [13] = "woman2", [14] = "woman3", [15] = "middleman1", [16] = "middlewoman1", [17] = "oldman1",
  [18] = "oldwoman1", [19] = "bigman", [20] = "mount", [24] = "shopm1", [25] = "shopw1",
  [29] = "assistantm", [30] = "assistantw", [31] = "badman", [33] = "skierw", [34] = "policeman",
  [35] = "idol", [36] = "gentleman", [37] = "lady", [38] = "cyclem", [39] = "cyclew",
  [40] = "workman", [41] = "farmer", [42] = "cowgirl", [45] = "sportsman", [50] = "explore",
  [51] = "fighter", [52] = "campboy", [53] = "picnicgirl", [54] = "fishing", [55] = "ambrella",
  [56] = "seaman", [59] = "waiter", [60] = "waitress", [62] = "gorggeousm", [63] = "gorggeousw",
  [68] = "man5", [69] = "woman5", [84] = "rock", [85] = "breakrock", [87] = "monstarball",
  [99] = "doctor", [193] = "delivery", [211] = "red", [219] = "itako", [220] = "bozu",
  [221] = "rocketw", [222] = "rocketm", [223] = "rkanbuw", [224] = "rkanbum", [225] = "boarder",
  [229] = "gang", [232] = "dancer", [233] = "gantetsu", [235] = "masaki", [236] = "captain",
  [250] = "itako_", [293] = "rkanbum2", [294] = "rkanbum3",
  [315] = "gsbabyboy1", [316] = "gsbabygirl1", [317] = "gsboy2", [318] = "gsboy3", [319] = "gsgirl1",
  [320] = "gsgirl2", [321] = "gsgirl3", [322] = "gsman1", [323] = "gsman2", [324] = "gsman3",
  [325] = "gswoman1", [326] = "gswoman2", [327] = "gswoman3", [328] = "gsmiddleman1",
  [329] = "middlewoman1", [330] = "gsoldman1", [331] = "gsoldwoman1", [332] = "gsbigman",
  [333] = "mount", [334] = "shopm1", [335] = "pcwoman1", [336] = "pcwoman2", [337] = "pcwoman3",
  [338] = "gsassistantm", [341] = "gsgentleman", [342] = "gsswimmerm", [343] = "gsswimmerw",
  [344] = "gsfighter", [345] = "campboy", [346] = "picnicgirl", [347] = "fishing", [348] = "seaman",
  [352] = "gsleader1", [353] = "gsleader2", [354] = "gsleader3", [355] = "gsleader4",
  [356] = "gsleader5", [357] = "gsleader6", [358] = "gsleader7", [359] = "gsleader8",
  [360] = "gsbigfour1", [361] = "gsbigfour2", [362] = "gsbigfour3", [363] = "gsbigfour4",
  [364] = "wataru", [365] = "gsmama", [366] = "ookido", [368] = "gsleader9", [369] = "gsleader10",
  [370] = "gsleader11", [371] = "gsleader12", [372] = "gsleader13", [373] = "gsleader14",
  [374] = "gsleader15", [375] = "gsleader16", [377] = "mania", [378] = "juggrer",
  [381] = "usokky", [386] = "suit", [387] = "chourou", [390] = "rapurasu", [392] = "nanami",
  [393] = "redmama", [394] = "counterm", [395] = "kabigon", [414] = "yadon", [427] = "gswoman6",
}

local function decode(text)
  if type(text) ~= "string" then return nil end
  local chunk = load(text, "crystal data", "t", {})
  if not chunk then return nil end
  local ok, value = pcall(chunk)
  return ok and type(value) == "table" and value or nil
end

local function readGame(rel)
  local ok, text = pcall(love.filesystem.read, rel)
  return ok and text or nil
end

-- Crystal's sprite records and daytime object colours, or nil when Crystal
-- isn't imported -Elvie
function nds.crystal()
  if nds._crystal ~= nil then return nds._crystal or nil end
  local sprites = decode(readGame(nds.CRYSTAL_DATA .. "sprites.lua"))
  local palettes = decode(readGame(nds.CRYSTAL_DATA .. "palettes.lua"))
  local objects = palettes and type(palettes.objects) == "table" and (palettes.objects.DAY or palettes.objects.MORN)
  nds._crystal = (sprites and objects) and { sprites = sprites, colours = objects } or false
  return nds._crystal or nil
end

-- Crystal's greys to one of its object palettes, at a DS size: white is
-- clear, the three others take the palette's light, dark and black. The
-- size can be 1.5, each Game Boy pixel one or two wide -Elvie
function nds.paint(grey, colours, scale)
  scale = scale or nds.SCALE
  local w, h = grey:getDimensions()
  local ow, oh = math.floor(w * scale + 0.5), math.floor(h * scale + 0.5)
  local out = love.image.newImageData(ow, oh)
  local c2, c3, c4 = colours[2], colours[3], colours[4]
  for y = 0, oh - 1 do
    local sy = math.min(h - 1, math.floor(y / scale))
    for x = 0, ow - 1 do
      local sx = math.min(w - 1, math.floor(x / scale))
      local r, _, _, a = grey:getPixel(sx, sy)
      local v = math.floor(r * 255 + 0.5)
      if a > 0 and v < 213 then
        local c = v >= 128 and c2 or v >= 43 and c3 or c4
        out:setPixel(x, y, c[1] / 255, c[2] / 255, c[3] / 255, 1)
      end
    end
  end
  return out
end

-- The records for the GBC set: sprite number to a record the DS games
-- draw, and the picture builders behind them -Elvie
function nds.records(crystal)
  local out, builds = {}, {}
  for number, name in pairs(nds.SPRITES) do
    local id = nds.BY_NAME[name]
    local def = id and crystal.sprites["SPRITE_" .. id]
    if def and type(def.image) == "string" then
      local file = "crystal/" .. def.image
      local pal = crystal.colours[(tonumber(def.paletteId) or 0) + 1] or crystal.colours[1]
      local path = "facets-ds/gbc/" .. id .. ".png"
      if not builds[path] then
        builds[path] = function()
          return nds.paint(love.image.newImageData(file), pal, nds.SCALE)
        end
      end
      local frames = tonumber(def.frames) or 3
      local size = math.floor(16 * nds.SCALE + 0.5)
      out[tostring(number)] = {
        image = path, frames = frames, frameWidth = size, frameHeight = size,
        frameColumns = 1, walker = def.walker == true, anchorX = size / 2, anchorY = size,
        trueColor = true,
      }
    end
  end
  return out, builds
end

function nds.rows(rows)
  rows[#rows + 1] = { key = nds.KEY, type = "choice", label = "NPCS", default = "game",
    choices = nds.CHOICES,
    description = "The people of HeartGold and SoulSilver. GBC: Crystal's, from your own Crystal import." }
end

-- At entry time: register the set's records if it's chosen -Elvie
function nds.start(mod)
  local choice = mod.options:get(nds.KEY) or "game"
  if choice ~= "gbc" or mod.generation ~= 4 then return end
  local crystal = nds.crystal()
  if not crystal then
    mod.log:warn("NPCS GBC needs Crystal imported")
    return
  end
  local okA, Assets = pcall(require, "src.render.Assets")
  if not (okA and type(Assets) == "table" and type(Assets.compose) == "function") then
    mod.log:warn("NPCS GBC: no picture builder in this version")
    return
  end
  local records, builds = nds.records(crystal)
  for path, build in pairs(builds) do Assets.compose(path, build) end
  local n = 0
  for id, record in pairs(records) do
    local ok, err = pcall(function() return mod.content.sprites:register(id, record) end)
    if ok then n = n + 1 else mod.log:warn("NPCS %s: %s", id, tostring(err)) end
  end
  mod.log:info("NPCS GBC: %d people", n)
end

return nds
