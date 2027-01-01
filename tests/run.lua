-- Facets headless tests
-- Runs the mod against the engine's real ow_sprites.lua and graphics id
-- tables, with love, the mod API and the sprite cache stubbed. -Elvie
--
--   GEN1RECOMP_SRC=<unzipped .love> GEN1RECOMP_DATA=<game data folder> lua tests/run.lua
--
-- GEN1RECOMP_DATA is the folder holding firered/, ruby/, emerald/ (the
-- install folder); it's read for sprite sizes only. Needs lfs
-- (texlua has it built in, or luarocks install luafilesystem).

local lfs = require("lfs")
local ROOT = (arg[0]:match("^(.*)/tests/[^/]*$") or ".")
local SRC = assert(os.getenv("GEN1RECOMP_SRC"), "set GEN1RECOMP_SRC to an unzipped gen1recomp .love")
local DATA = assert(os.getenv("GEN1RECOMP_DATA"), "set GEN1RECOMP_DATA to the install folder")
local OUT = ROOT .. "/tests/out"

-- Module loading: mods.facets.* from this folder, src.* from the engine.
-- The engine modules ow_sprites needs to stream from the cache are stubbed. -Elvie
-- --------------------------------------------------
package.path = SRC .. "/?.lua;" .. package.path
local searchers = package.searchers or package.loaders
table.insert(searchers, 2, function(name)
  local rest = name:match("^mods%.facets%.(.+)$")
  if not rest then return nil end
  local path = ROOT .. "/" .. rest:gsub("%.", "/") .. ".lua"
  local f = io.open(path)
  if not f then return "\n\tno file " .. path end
  f:close()
  return assert(loadfile(path))
end)

local currentVersion = "firered"
local LAYOUT = { firered = "frlg", leafgreen = "frlg", ruby = "rse", sapphire = "rse", emerald = "rse" }
package.preload["src.core.GameVersion"] = function()
  return {
    get = function() return currentVersion end,
    layout = function(v) return LAYOUT[v] end,
  }
end
package.preload["src.import.gba.extract_island1"] = function() return { CACHE_ROOT = "x" } end
package.preload["src.import.gba.ow_extract"] = function() return { ready = function() return true end } end
package.preload["src.import.gba.versions"] = function() return { OW_RENDER = true } end
package.preload["src.core.game3.asset_stream"] = function()
  return { new = function() return { get = function() return nil end, prefetch = function() end, cancel = function() end } end }
end

-- love stubs: PNG sizes are read from the file header. -Elvie
-- --------------------------------------------------
local function pngSize(path)
  local f = assert(io.open(path, "rb"))
  local head = f:read(24)
  f:close()
  assert(head and head:sub(2, 4) == "PNG", path .. " isn't a PNG")
  local function u32(i)
    local a, b, c, d = head:byte(i, i + 3)
    return ((a * 256 + b) * 256 + c) * 256 + d
  end
  return u32(17), u32(21)
end
-- Pixel ImageData for Game Boy sheets (no PNG decoding headless: the
-- cached Game Boy sprites are fixtures below, handed out by a CacheFs stub). -Elvie
local function pixelData(w, h)
  local px = {}
  return {
    getDimensions = function() return w, h end,
    getPixel = function(_, x, y) local p = px[y * w + x] or { 0, 0, 0, 0 }; return p[1], p[2], p[3], p[4] end,
    setPixel = function(_, x, y, r, g, b, a)
      assert(x >= 0 and x < w and y >= 0 and y < h, ("setPixel %d,%d outside %dx%d"):format(x, y, w, h))
      px[y * w + x] = { r, g, b, a }
    end,
    paste = function(self, src, dx, dy, sx, sy, sw, sh)
      for y = 0, sh - 1 do for x = 0, sw - 1 do
        local r, g, b, a = src:getPixel(sx + x, sy + y)
        if dx + x >= 0 and dx + x < w and dy + y >= 0 and dy + y < h then px[(dy + y) * w + dx + x] = { r, g, b, a } end
      end end
    end,
    -- raw RGBA bytes, as ImageData:getString gives them -Elvie
    getString = function()
      local out = {}
      for i = 0, w * h - 1 do
        local p = px[i] or { 0, 0, 0, 0 }
        local function b(v) return string.char(math.max(0, math.min(255, math.floor((v or 0) * 255 + 0.5)))) end
        out[#out + 1] = b(p[1]) .. b(p[2]) .. b(p[3]) .. b(p[4])
      end
      return table.concat(out)
    end,
  }
end
-- A 16x96 strip of 6 frames: frame f (0-5) has a black pixel at (f, 15)
-- and a skin pixel (grey 170) at (15, f); the rest is white (see-through). -Elvie
local function gbStrip(frames, drawn)
  local d = pixelData(16, 16 * frames)
  for y = 0, 16 * frames - 1 do for x = 0, 15 do d:setPixel(x, y, 1, 1, 1, 1) end end
  for f = 0, (drawn or frames) - 1 do
    d:setPixel(f, f * 16 + 15, 0, 0, 0, 1)
    d:setPixel(15, f * 16 + f, 170 / 255, 170 / 255, 170 / 255, 1)
  end
  return d
end
local GB_FILES = {
  ["crystal/assets/generated/sprites/gbnurse.png"] = function() return gbStrip(3) end,
  ["red/assets/generated/sprites/gbkid.png"] = function() return gbStrip(6) end,
  ["crystal/assets/generated/sprites/gbbiker.png"] = function() return gbStrip(6) end,
  ["crystal/assets/generated/sprites/gbcaptain.png"] = function() return gbStrip(6, 3) end,
  ["red/assets/generated/sprites/gbyoung.png"] = function() return gbStrip(6) end,
  ["crystal/assets/generated/sprites/gbyoung.png"] = function() return gbStrip(6) end,
  ["crystal/assets/generated/icons/gen2/pikachu.png"] = function() return gbStrip(2) end,
  ["crystal/assets/generated/sprites/big_snorlax.png"] = function() return gbStrip(3) end,
}
-- Strips shipped in a set: the same layout in their own colours, with
-- alpha for see-through. Frame f has a red pixel at (f, 15). -Elvie
local function colourStrip(frames)
  local d = pixelData(16, 16 * frames)
  for f = 0, frames - 1 do d:setPixel(f, f * 16 + 15, 200 / 255, 10 / 255, 10 / 255, 1) end
  return d
end
STRIP_FILES = {
  SWIMMER = function() return colourStrip(6) end,
  SITTER = function() return colourStrip(3) end,
}
-- Text files from the install (Crystal's palettes.lua), as-is. -Elvie
local GB_TEXT = {}
package.preload["src.import.CacheFs"] = function()
  return { readAt = function(rel)
    if GB_TEXT[rel] then return GB_TEXT[rel] end
    return GB_FILES[rel] and ("bytes:" .. rel) or nil
  end }
end
love = {
  data = { newByteData = function(str) return { bytes = str } end },
  image = {
    newImageData = function(a, b, fmt, bytes)
      if type(a) == "number" then
        local d = pixelData(a, b)
        -- raw RGBA bytes (Gen 3 .rgba pictures) -Elvie
        if type(bytes) == "string" then
          for i = 0, a * b - 1 do
            local r, g, bl, al = bytes:byte(i * 4 + 1, i * 4 + 4)
            if al and al > 0 then d:setPixel(i % a, math.floor(i / a), r / 255, g / 255, bl / 255, al == 255 and 1 or al / 255) end
          end
        end
        return d
      end
      if type(a) == "table" and a.bytes then
        local make = GB_FILES[a.bytes:sub(7)]
        assert(make, "no fixture for " .. a.bytes)
        return make()
      end
      local path = a
      if path:find("/assets/mons/", 1, true) then
        -- a Pokémon picture: its size from the header, one red pixel at (10, 40) -Elvie
        local w, h = pngSize(path)
        local d = pixelData(w, h)
        d:setPixel(10, 40, 1, 0, 0, 1)
        return d
      end
      if path:find("/assets/trainers/", 1, true) then
        -- a trainer picture: its size from the header, one blue pixel at (32, 50) -Elvie
        local w, h = pngSize(path)
        local d = pixelData(w, h)
        d:setPixel(32, 50, 0, 0, 1, 1)
        return d
      end
      local strip = path:match("/strips/([%w_]+)%.png$")
      if strip and STRIP_FILES[strip] then return STRIP_FILES[strip]() end
      local w, h = pngSize(path)
      return { path = path, getDimensions = function() return w, h end }
    end,
  },
  graphics = {
    newImage = function(data) return { data = data, setFilter = function() end } end,
    newQuad = function(x, y, w, h, sw, sh) return { x = x, y = y, w = w, h = h, sw = sw, sh = sh } end,
    setColor = function() end,
    draw = function(...) love.graphics.lastDraw = { ... } end,
  },
}

-- The game's own sprite records, sized from the cache manifest. -Elvie
local manifests = {}
local function vanillaRecords(version)
  local key = ({ leafgreen = "firered", sapphire = "ruby" })[version] or version
  if not manifests[key] then
    local f = assert(io.open(DATA .. "/" .. key .. "/data/generated/gba/ow/manifest.lua"))
    local m = load(f:read("a"), "manifest", "t", {})()
    f:close()
    manifests[key] = m.sprites
  end
  local out = {}
  for id, s in pairs(manifests[key]) do
    out[id] = { width = s.width, height = s.height, frameCount = s.frameCount,
      inanimate = s.inanimate, paletteSlot = 3, drawOffX = 0, drawOffY = 0, image = "vanilla" .. id }
  end
  return out
end

-- A mod object over a real folder, with options and events. -Elvie
-- --------------------------------------------------
local function newMod(root)
  local mod = { id = "facets", logs = {}, handlers = {} }
  mod.log = {
    warn = function(_, fmt, ...) table.insert(mod.logs, "warn: " .. fmt:format(...)) end,
    info = function(_, fmt, ...) table.insert(mod.logs, "info: " .. fmt:format(...)) end,
  }
  mod.assets = {
    info = function(_, rel)
      local a = lfs.attributes(root .. "/" .. rel)
      return a and { type = a.mode == "directory" and "directory" or "file" } or nil
    end,
    list = function(_, rel)
      local out = {}
      if lfs.attributes(root .. "/" .. rel, "mode") ~= "directory" then return out end
      for name in lfs.dir(root .. "/" .. rel) do
        if name ~= "." and name ~= ".." then out[#out + 1] = name end
      end
      table.sort(out)
      return out
    end,
    path = function(_, rel) return root .. "/" .. rel end,
  }
  function mod.read(_, rel)
    local f = assert(io.open(root .. "/" .. rel))
    local s = f:read("a")
    f:close()
    return s
  end
  local values, rowsByKey = {}, {}
  mod.options = {
    define = function(_, rows)
      mod.rows = rows
      for _, row in ipairs(rows) do rowsByKey[row.key] = row end
    end,
    get = function(_, key)
      if values[key] ~= nil then return values[key] end
      return rowsByKey[key] and rowsByKey[key].default
    end,
    set = function(_, key, v)
      values[key] = v
      for _, h in ipairs(mod.handlers) do h({ mod = "facets", key = key, value = v }) end
    end,
  }
  mod.on = {}
  mod.events = { on = function(_, name, fn)
    if name == "mod.options_changed" then table.insert(mod.handlers, fn) end
    mod.on[name] = mod.on[name] or {}
    table.insert(mod.on[name], fn)
  end }
  function mod.fire(name, ...) for _, fn in ipairs(mod.on[name] or {}) do fn(...) end end
  return mod
end

-- Fresh engine and mod modules for each scenario. -Elvie
local function fresh(version)
  currentVersion = version
  for name in pairs(package.loaded) do
    if name:match("^mods%.facets") or name:match("^src%.core%.game3%.ow_sprites")
        or name == "src.core.game3.constants" then
      package.loaded[name] = nil
    end
  end
  local Ow = require("src.core.game3.ow_sprites")
  Ow._loaded = vanillaRecords(version)
  Ow._manifestAttempted = true
  return Ow
end

-- Test folders
-- --------------------------------------------------
local function sh(cmd) assert(os.execute(cmd)) end
local function copy(from, to)
  sh(("mkdir -p '%s' && cp '%s' '%s'"):format(to:match("^(.*)/"), from, to))
end
local TF = ROOT .. "/assets/npcs/test_frames/gen3/"
sh("rm -rf '" .. OUT .. "' && mkdir -p '" .. OUT .. "'")

-- A: the mod as shipped (test_frames only)
local MOD_A = ROOT
-- B: two sets: "aaa" (selected, label AAA) has a badly sized LASS and
-- the player and rival's files; "zzz" has NURSE for the fallback. -Elvie
local MOD_B = OUT .. "/modB"
copy(TF .. "frlg/YOUNGSTER.png", MOD_B .. "/assets/npcs/aaa/gen3/frlg/RED_NORMAL.png")
copy(TF .. "frlg/YOUNGSTER.png", MOD_B .. "/assets/npcs/aaa/gen3/frlg/BLUE.png")
copy(TF .. "frlg/YOUNGSTER.png", MOD_B .. "/assets/npcs/aaa/gen3/frlg/rs_brendan.png")
copy(TF .. "frlg/BROCK.png", MOD_B .. "/assets/npcs/aaa/gen3/frlg/Lass.png")
copy(TF .. "frlg/NURSE.png", MOD_B .. "/assets/npcs/aaa/gen3/frlg/ITEM_BALL.png")
copy(TF .. "frlg/NURSE.png", MOD_B .. "/assets/npcs/zzz/gen3/frlg/NURSE.png")
copy(TF .. "rse/YOUNGSTER.png", MOD_B .. "/assets/npcs/aaa/gen3/rse/BRENDAN_NORMAL.png")
copy(TF .. "rse/YOUNGSTER.png", MOD_B .. "/assets/npcs/aaa/gen3/rse/RIVAL_MAY_NORMAL.png")
copy(TF .. "rse/YOUNGSTER.png", MOD_B .. "/assets/npcs/aaa/gen3/rse/LINK_BRENDAN.png")
copy(TF .. "rse/YOUNGSTER.png", MOD_B .. "/assets/npcs/aaa/gen3/rse/LINK_RS_MAY.png")
copy(TF .. "rse/YOUNGSTER.png", MOD_B .. "/assets/npcs/aaa/gen3/rse/LINK_RECEPTIONIST.png")
do
  local f = io.open(MOD_B .. "/assets/npcs/aaa/meta.json", "w"); f:write('{"label":"AAA"}'); f:close()
  f = io.open(MOD_B .. "/assets/npcs/zzz/meta.json", "w"); f:write('{"label":"ZZZ"}'); f:close()
end

-- Assertions
-- --------------------------------------------------
local passed, failed = 0, 0
local function check(cond, what)
  if cond then passed = passed + 1 else failed = failed + 1; print("FAIL: " .. what) end
end
local function eq(a, b, what) check(a == b, ("%s (got %s, want %s)"):format(what, tostring(a), tostring(b))) end

local function initGen3(mod, setKeys)
  return require("mods.facets.gen3").init(mod, setKeys and { setKeys = setKeys, npcsDir = "assets/npcs" } or nil)
end

-- FireRed
-- --------------------------------------------------
do
  local Ow = fresh("firered")
  local vanilla = {}
  for id, r in pairs(Ow._loaded) do vanilla[id] = r end
  local mod = newMod(MOD_A)
  local h = initGen3(mod, { "test_frames" })
  check(h ~= nil, "frlg: init returns a handle")
  eq(h.family, "frlg", "frlg: family")

  local nurse = Ow.get(64)
  check(nurse ~= vanilla[64], "frlg: NURSE (64) replaced")
  eq(nurse.width, 32, "frlg: NURSE width"); eq(nurse.height, 32, "frlg: NURSE height")
  eq(nurse.frameCount, 10, "frlg: NURSE keeps 10 frames")
  eq(nurse.paletteSlot, 3, "frlg: NURSE keeps paletteSlot")
  eq(#nurse.quads, 9, "frlg: NURSE quads 0..9"); eq(nurse.quads[9].y, 9 * 32, "frlg: NURSE quad 9 offset")
  eq(Ow.get(64), nurse, "frlg: NURSE built once")
  eq((Ow.pose(nurse, "down", 0, false, { bow = true })), 9, "frlg: NURSE bows on frame 9")

  local young = Ow.get(18)
  eq(young.frameCount, 9, "frlg: YOUNGSTER 9 frames")
  eq((Ow.pose(young, "down", 0, false, { bow = true })), 0, "frlg: YOUNGSTER hand raise falls back to standing")
  eq((Ow.pose(vanilla[18], "down", 0, false, { bow = true })), 9, "frlg: game's YOUNGSTER raises on frame 9")
  local f, flip = Ow.pose(young, "right", 1, true, {})
  eq(f, 7, "frlg: YOUNGSTER walking right uses the left frames"); eq(flip, true, "frlg: ...mirrored")

  local kid = Ow.get(16)
  eq(vanilla[16].height, 16, "frlg: game's LITTLE_BOY is 16 tall")
  eq(kid.width, 32, "frlg: LITTLE_BOY 32 wide"); eq(kid.height, 32, "frlg: LITTLE_BOY 32 tall")

  local brock = Ow.get(80)
  check(brock ~= vanilla[80], "frlg: BROCK replaced")
  eq(brock.width, 16, "frlg: BROCK same size"); eq(brock.frameCount, 9, "frlg: BROCK 9 frames")
  local bug = Ow.get(20)
  eq(bug.width, 16, "frlg: BUG_CATCHER same size"); eq(bug.frameCount, 10, "frlg: BUG_CATCHER keeps the hand raise")
  eq((Ow.pose(bug, "down", 0, false, { bow = true })), 9, "frlg: BUG_CATCHER raises on frame 9")

  eq(Ow.get(22), vanilla[22], "frlg: LASS untouched (no file)")
  eq(Ow.get(0), vanilla[0], "frlg: player untouched")
  eq(Ow.get(9999), nil, "frlg: unknown id still nil")
  eq(Ow.getDraw(64), nurse, "frlg: getDraw goes through the wrap")
  eq(Ow.draw(64, 48, 32, 0, 0, "down", 0, false, {}), true, "frlg: draw runs")
  local d = love.graphics.lastDraw
  eq(d[1], nurse.image, "frlg: draw uses our image")
  eq(d[3], 48 + (16 - 32) / 2, "frlg: 32-wide frame centred on the tile")
  eq(d[4], 32 + 16 - 32, "frlg: feet on the tile's bottom edge")

  -- turning it off
  Ow._reflectionLoaded[64] = "stale"
  Ow._reflectionLoaded[22] = "keep"
  h.configure(nil)
  eq(Ow.get(64), vanilla[64], "frlg: OFF gives the game's NURSE")
  eq(Ow._reflectionLoaded[64], nil, "frlg: OFF drops NURSE's reflection cache")
  eq(Ow._reflectionLoaded[22], "keep", "frlg: OFF leaves other reflection caches")
  h.configure({ setKeys = { "test_frames" }, npcsDir = "assets/npcs" })
  check(Ow.get(64) ~= vanilla[64], "frlg: back ON replaces NURSE again")
  eq(#mod.logs, 0, "frlg: nothing logged for good files")
end

-- Skip list, wrong sizes, fallback chain
-- --------------------------------------------------
do
  local Ow = fresh("firered")
  local vanilla = {}
  for id, r in pairs(Ow._loaded) do vanilla[id] = r end
  local mod = newMod(MOD_B)
  initGen3(mod, { "aaa", "zzz" })
  eq(Ow.get(0), vanilla[0], "skip: RED_NORMAL never replaced")
  eq(Ow.get(72), vanilla[72], "skip: BLUE never replaced")
  eq(Ow.get(14), vanilla[14], "skip: RS_BRENDAN never replaced (any case)")
  check(Ow.get(64) ~= vanilla[64], "chain: NURSE comes from the second set")
  eq(Ow.get(64).image.data.path:match("/(zzz)/"), "zzz", "chain: ...from zzz")
  eq(Ow.get(92), vanilla[92], "size: ITEM_BALL (inanimate) not replaced")
  Ow.get(92); Ow.get(92)
  local warns = 0
  for _, l in ipairs(mod.logs) do if l:match("ITEM_BALL") then warns = warns + 1 end end
  eq(warns, 1, "size: refusal logged once")
  check(Ow.get(22) ~= vanilla[22], "case: Lass.png matches LASS")
end

-- A wrong-size file
do
  local Ow = fresh("firered")
  local vanilla = Ow._loaded[18]
  local MOD_C = OUT .. "/modC"
  copy(TF .. "frlg/NURSE.png", MOD_C .. "/assets/npcs/c/gen3/frlg/LITTLE_BOY.png") -- 10 frames over a 9-frame sprite
  copy(ROOT .. "/tests/run.lua", MOD_C .. "/assets/npcs/c/gen3/frlg/notes.txt")
  copy(TF .. "frlg/BUG_CATCHER.png", MOD_C .. "/assets/npcs/c/gen3/frlg/YOUNGSTER.png")
  local mod = newMod(MOD_C)
  initGen3(mod, { "c" })
  eq(Ow.get(16), Ow._loaded[16], "size: 10 frames over a 9-frame sprite refused")
  eq(Ow.get(18).frameCount, 10, "size: 16x32x10 over YOUNGSTER accepted")
  check(vanilla ~= Ow.get(18), "size: YOUNGSTER replaced")
  local found = false
  for _, l in ipairs(mod.logs) do found = found or l:match("LITTLE_BOY%.png is 32x320") ~= nil end
  check(found, "size: the refusal names the file and size")
end

-- Stacking with an Emerald Lens-style wrapper, both orders
-- --------------------------------------------------
for _, order in ipairs({ "lens first", "facets first" }) do
  local Ow = fresh("firered")
  local vanilla = {}
  for id, r in pairs(Ow._loaded) do vanilla[id] = r end
  local mine = { width = 16, height = 32, frameCount = 20, image = "lens" }
  local function lens()
    local orig = Ow.get
    Ow.get = function(id) if tonumber(id) == 0 then return mine end return orig(id) end
  end
  if order == "lens first" then lens() end
  initGen3(newMod(MOD_A), { "test_frames" })
  if order == "facets first" then lens() end
  eq(Ow.get(0), mine, order .. ": player from the lens")
  check(Ow.get(64) ~= vanilla[64] and Ow.get(64).width == 32, order .. ": NURSE from Facets")
  eq(Ow.get(22), vanilla[22], order .. ": LASS from the game")
end

-- Ruby, Sapphire, Emerald
-- --------------------------------------------------
for _, version in ipairs({ "ruby", "sapphire", "emerald" }) do
  local Ow = fresh(version)
  local vanilla = {}
  for id, r in pairs(Ow._loaded) do vanilla[id] = r end
  local h = initGen3(newMod(MOD_A), { "test_frames" })
  eq(h.family, "rse", version .. ": family")
  local nurse = Ow.get(58)
  eq(nurse.frameCount, 10, version .. ": NURSE (58) 10 frames")
  -- id 15 is BOY_4 in Ruby/Sapphire and RICH_BOY in Emerald: one file
  check(Ow.get(15) ~= vanilla[15], version .. ": id 15 replaced from RICH_BOY.png")
  eq(Ow.get(15).width, 32, version .. ": id 15 is 32 wide")
  eq(Ow.get(0), vanilla[0], version .. ": Brendan untouched")
end
do
  local Ow = fresh("emerald")
  local vanilla = {}
  for id, r in pairs(Ow._loaded) do vanilla[id] = r end
  initGen3(newMod(MOD_B), { "aaa" })
  eq(Ow.get(0), vanilla[0], "emerald skip: BRENDAN_NORMAL")
  eq(Ow.get(105), vanilla[105], "emerald skip: RIVAL_MAY_NORMAL")
  eq(Ow.get(216), vanilla[216], "emerald skip: LINK_BRENDAN")
  eq(Ow.get(236), vanilla[236], "emerald skip: LINK_RS_MAY")
  check(Ow.get(28) ~= vanilla[28], "emerald: LINK_RECEPTIONIST is an ordinary NPC")
end

-- npcs.lua: sets, options rows, live switching
-- --------------------------------------------------
do
  local Ow = fresh("firered")
  local vanilla = {}
  for id, r in pairs(Ow._loaded) do vanilla[id] = r end
  local mod = newMod(MOD_B)
  require("mods.facets.npcs").init(mod)
  local keys = {}
  for _, row in ipairs(mod.rows) do keys[#keys + 1] = row.key end
  eq(table.concat(keys, ","), "sectionFrlg,setFrlg,sectionRse,setRse", "options: rows")
  eq(mod.rows[2].default, "aaa", "options: first set by label is the default")
  eq(mod.rows[2].choices[#mod.rows[2].choices][1], "OFF", "options: OFF is last")
  check(Ow.get(64) ~= vanilla[64], "options: NURSE replaced through the chain")
  mod.options:set("setFrlg", "__off")
  eq(Ow.get(64), vanilla[64], "options: OFF applies live")
  mod.options:set("setFrlg", "zzz")
  check(Ow.get(64) ~= vanilla[64], "options: ZZZ applies live")
  check(Ow.get(22) ~= vanilla[22], "options: ZZZ selected, AAA still fills LASS")
end

-- A test set (TEST FRAMES) goes last, is never the default, and never
-- fills gaps in another set. -Elvie
do
  local Ow = fresh("firered")
  local vanilla = {}
  for id, r in pairs(Ow._loaded) do vanilla[id] = r end
  local MOD_D = OUT .. "/modD"
  copy(TF .. "frlg/NURSE.png", MOD_D .. "/assets/npcs/aaa_test/gen3/frlg/NURSE.png")
  copy(TF .. "frlg/YOUNGSTER.png", MOD_D .. "/assets/npcs/real/gen3/frlg/YOUNGSTER.png")
  local f = io.open(MOD_D .. "/assets/npcs/aaa_test/meta.json", "w"); f:write('{"label":"AAA TEST","test":true}'); f:close()
  f = io.open(MOD_D .. "/assets/npcs/real/meta.json", "w"); f:write('{"label":"REAL"}'); f:close()
  local mod = newMod(MOD_D)
  require("mods.facets.npcs").init(mod)
  local row = mod.rows[2]
  eq(row.default, "real", "test set: not the default, though its label sorts first")
  eq(row.choices[1][2], "real", "test set: real sets listed first")
  eq(row.choices[2][2], "aaa_test", "test set: listed after them")
  check(Ow.get(18) ~= vanilla[18], "test set: REAL's YOUNGSTER used")
  eq(Ow.get(64), vanilla[64], "test set: doesn't fill REAL's gaps")
  mod.options:set("setFrlg", "aaa_test")
  check(Ow.get(64) ~= vanilla[64], "test set: used when picked")
  check(Ow.get(18) ~= vanilla[18], "test set: real sets still fill its gaps")
end

-- Game Boy sets: sprites read from the player's install (gb.lua)
-- --------------------------------------------------
do
  local Ow = fresh("firered")
  local vanilla = {}
  for id, r in pairs(Ow._loaded) do vanilla[id] = r end
  local MOD_G = OUT .. "/modG"
  copy(TF .. "frlg/BROCK.png", MOD_G .. "/assets/npcs/real/gen3/frlg/LASS.png")
  sh(("mkdir -p '%s'"):format(MOD_G .. "/assets/npcs/gb"))
  local f = io.open(MOD_G .. "/assets/npcs/gb/meta.json", "w"); f:write('{"label":"AAA GB","source":"gb"}'); f:close()
  f = io.open(MOD_G .. "/assets/npcs/gb/gb.json", "w")
  f:write([[{"frlg": {"NURSE": {"sprite": "gbnurse", "palette": "PAL_OW_RED"},
    "YOUNGSTER": {"sprite": "gbyoung", "palette": "PAL_OW_BLUE"},
    "LITTLE_BOY": {"sprite": "gbkid", "palette": "PAL_OW_GREEN"},
    "BIKER": {"sprite": "gbbiker", "palette": "PAL_OW_BROWN"},
    "LASS": {"sprite": "nobody_has_this", "palette": "PAL_OW_RED"},
    "CAPTAIN": {"sprite": "gbcaptain", "palette": "PAL_OW_BROWN"},
    "SWIMMER_M_LAND": {"strip": "SWIMMER"},
    "SITTING_BOY": {"strip": "SITTER"},
    "WORKER_M": {"strip": "NOT_SHIPPED"},
    "PIKACHU": {"icon": "pikachu", "palette": "PAL_OW_RED"},
    "SNORLAX": {"sprite": "big_snorlax", "palette": "PAL_OW_BLUE", "big": true},
    "RED_NORMAL": {"sprite": "gbyoung", "palette": "PAL_OW_RED"}}}]]); f:close()
  sh(("mkdir -p '%s'"):format(MOD_G .. "/assets/npcs/gb/strips"))
  copy(TF .. "frlg/NURSE.png", MOD_G .. "/assets/npcs/gb/strips/SWIMMER.png")
  copy(TF .. "frlg/NURSE.png", MOD_G .. "/assets/npcs/gb/strips/SITTER.png")
  f = io.open(MOD_G .. "/assets/npcs/real/meta.json", "w"); f:write('{"label":"REAL"}'); f:close()
  sh(("mkdir -p '%s'"):format(MOD_G .. "/assets/npcs/gb2"))
  f = io.open(MOD_G .. "/assets/npcs/gb2/meta.json", "w"); f:write('{"label":"AAA GB 2X","source":"gb","scale":2,"map":"gb"}'); f:close()
  local mod = newMod(MOD_G)
  require("mods.facets.npcs").init(mod)
  eq(mod.rows[2].default, "gb", "gb: a Game Boy set is offered for FR/LG")
  local function px(spr, frame, x, y)
    local r, g, b, a = spr.imageData:getPixel(x, frame * spr.height + y)
    return math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5), a
  end

  local nurse = Ow.get(64)
  check(nurse ~= vanilla[64], "gb: NURSE built from Crystal's sprite")
  eq(nurse.width, 16, "gb: NURSE 16 wide (the game's size)"); eq(nurse.height, 32, "gb: NURSE 32 tall")
  eq(nurse.frameCount, 9, "gb: 9 frames")
  local r, g, b = px(nurse, 0, 0, 30)
  eq(r + g + b, 0, "gb: black marker on the feet row (row 30)")
  r, g, b = px(nurse, 0, 15, 15)
  eq(("%d,%d,%d"):format(r, g, b), "255,156,82", "gb: grey 170 becomes Crystal's skin colour")
  local _, _, _, a0 = px(nurse, 0, 5, 20)
  eq(a0, 0, "gb: white is see-through")
  local r3, g3, b3, a3 = px(nurse, 3, 0, 29)
  local _, _, _, feet3 = px(nurse, 3, 0, 30)
  check(a3 == 1 and r3 + g3 + b3 == 0 and feet3 == 0, "gb: standing-only sprite: walk frames are the stand frames, a pixel up (a hop)")
  local _, _, _, still0 = px(nurse, 0, 0, 30)
  eq(still0, 1, "gb: ...and its standing frames stay on the feet row")

  local young = Ow.get(18)
  eq(young.imageData:getDimensions(), 16, "gb: YOUNGSTER built")
  r = px(young, 3, 3, 30); eq(r, 0, "gb: frame 3 is the walk-down frame")
  r = px(young, 4, 12, 30); eq(r, 0, "gb: frame 4 is the walk-down frame mirrored")
  -- both left steps are the walk-left frame (marker at x 5), not the stand
  -- frame (x 2), or every other step stands still -Elvie
  local _, _, _, a7 = px(young, 7, 5, 30)
  local _, _, _, a8 = px(young, 8, 5, 30)
  local _, _, _, s8 = px(young, 8, 2, 30)
  check(a7 == 1 and a8 == 1 and s8 == 0, "gb: frames 7 and 8 (walk left, both steps) are the walk-left frame")
  r, g, b = px(young, 0, 15, 15)
  eq(("%d,%d,%d"):format(r, g, b), "255,156,82", "gb: Crystal's copy used before Red's")

  local kid = Ow.get(16)
  eq(kid.height, 16, "gb: LITTLE_BOY stays 16x16"); r = px(kid, 0, 0, 15); eq(r, 0, "gb: 16x16 feet on row 15")
  local biker = Ow.get(53)
  eq(biker.width, 32, "gb: BIKER 32 wide"); r = px(biker, 0, 8, 30); eq(r, 0, "gb: centred in a 32-wide frame")

  local cap = Ow.get(63)
  local _, _, _, ca = px(cap, 3, 0, 29); eq(ca, 1, "gb: 6-frame strip with blank walk frames hops on its stand frames")

  check(Ow.get(22) ~= vanilla[22], "gb: LASS (not in any install) falls through to the next set")
  eq(Ow.get(22).image.data.path:match("/(real)/"), "real", "gb: ...REAL's sheet")
  eq(Ow.get(0), vanilla[0], "gb: the player is never replaced, even when mapped")
  eq(Ow.get(80), vanilla[80], "gb: unmapped BROCK is the game's own")
  -- Overworld Pokémon: a party icon, and a big doll -Elvie
  local pika = Ow.get(120)
  check(pika ~= vanilla[120], "gb: PIKACHU from Crystal's party icon")
  r = px(pika, 0, 0, 15); eq(r, 0, "icon: facing frames show the icon's first frame")
  r = px(pika, 3, 1, 15); eq(r, 0, "icon: walk steps show its second")
  local stepsOk = true
  for f = 3, 8 do if px(pika, f, 1, 15) ~= 0 then stepsOk = false end end
  check(stepsOk, "icon: every walk step (frames 3-8) shows its second frame, so each step bobs")
  r = px(pika, 1, 0, 15); eq(r, 0, "icon: no mirrored or turned frames")
  local lax = Ow.get(109)
  eq(lax.width .. "x" .. lax.height, "32x32", "big: SNORLAX 32x32")
  r = px(lax, 0, 0, 15); eq(r, 0, "big: left half as drawn")
  r = px(lax, 0, 31, 15); eq(r, 0, "big: right half mirrored")
  r = px(lax, 0, 30, 31); eq(r, 0, "big: both of its 16-row frames used")
  r = px(lax, 5, 31, 15); eq(r, 0, "big: the same picture in every frame")

  -- Strips: the set's own art, in its own colours -Elvie
  local idOf = {}
  for id, full in pairs(require("src.core.game3.constants").of("firered"):raw("event_objects").byId.OBJ_EVENT_GFX_) do
    idOf[full:sub(15)] = tonumber(id)
  end
  local swim = Ow.get(idOf.SWIMMER_M_LAND)
  check(swim ~= vanilla[idOf.SWIMMER_M_LAND], "strip: SWIMMER_M_LAND built from the set's strip")
  eq(swim.frameCount, 9, "strip: 9 frames")
  r, g, b = px(swim, 0, 0, 30)
  eq(("%d,%d,%d"):format(r, g, b), "200,10,10", "strip: own colour kept, feet on row 30")
  r = px(swim, 4, 12, 30); eq(r, 200, "strip: walk frames mirrored like Game Boy sprites")
  local _, _, _, sa = px(swim, 0, 5, 20); eq(sa, 0, "strip: alpha 0 is see-through")
  r = px(Ow.get(idOf.SITTING_BOY), 3, 0, 29); eq(r, 200, "strip: a 3-frame strip hops on its stand frames")
  eq(Ow.get(idOf.WORKER_M), vanilla[idOf.WORKER_M], "strip: a missing strip leaves the game's own")
  local warns = 0
  for _, l in ipairs(mod.logs) do
    if l:match("^warn") and not l:match("NOT_SHIPPED") then warns = warns + 1 end
  end
  eq(warns, 0, "gb: nothing else logged")

  -- 2x: the same map (borrowed), every pixel a 2x2 block, 32x32 frames -Elvie
  local labels = {}
  for _, c in ipairs(mod.rows[2].choices) do labels[#labels + 1] = c[2] end
  eq(table.concat(labels, ","), "gb,gb2,real,__off", "gb2: a 2x set with a borrowed map is offered")
  mod.options:set("setFrlg", "gb2")
  local n2 = Ow.get(64)
  eq(n2.width, 32, "gb2: NURSE 32 wide"); eq(n2.height, 32, "gb2: NURSE 32 tall"); eq(n2.frameCount, 9, "gb2: 9 frames")
  local ok2 = true
  for _, p in ipairs({ { 0, 30 }, { 1, 30 }, { 0, 31 }, { 1, 31 } }) do
    local rr, gg, bb, aa = px(n2, 0, p[1], p[2]); ok2 = ok2 and aa == 1 and rr + gg + bb == 0
  end
  check(ok2, "gb2: the black marker is a 2x2 block on the bottom rows")
  r, g, b = px(n2, 0, 30, 0)
  eq(("%d,%d,%d"):format(r, g, b), "255,156,82", "gb2: skin pixel scaled to the top-right corner")
  local k2 = Ow.get(16)
  eq(k2.width .. "x" .. k2.height, "32x32", "gb2: LITTLE_BOY 32x32 over the game's 16x16")
  local lax2 = Ow.get(109)
  eq(lax2.width .. "x" .. lax2.height, "32x32", "gb2: a big doll stays 1x (2x wouldn't fit)")
  r = px(lax2, 0, 31, 15); eq(r, 0, "gb2: ...drawn as at 1x")
  local b2 = Ow.get(53)
  eq(b2.width .. "x" .. b2.height, "32x32", "gb2: BIKER 32x32")
  r = px(Ow.get(18), 4, 24, 31); eq(r, 0, "gb2: mirrored walk frame scaled too")
  check(Ow.get(22) ~= vanilla[22], "gb2: LASS still falls through to the next set")
  mod.options:set("setFrlg", "real")
  eq(Ow.get(16), vanilla[16], "gb: a Game Boy set doesn't fill gaps when another set is picked")
  check(Ow.get(22) ~= vanilla[22], "gb: ...the picked set still works")
  mod.options:set("setFrlg", "gb2")
  local s2 = Ow.get(idOf.SWIMMER_M_LAND)
  eq(s2.width .. "x" .. s2.height, "32x32", "gb2: strips borrowed from the map's set, at 2x")
  r = px(s2, 0, 1, 31); eq(r, 200, "gb2: strip pixel a 2x2 block")
end

-- The repo's own sets: labels in the options, GBC 2X borrowing GBC's map -Elvie
do
  fresh("firered")
  local mod = newMod(ROOT)
  require("mods.facets.npcs").init(mod)
  local labels = {}
  for _, c in ipairs(mod.rows[2].choices) do labels[c[2]] = c[1] end
  if labels.gbc then
    eq(labels.gbc, "GBC", "shipped: GBC is offered")
    eq(labels.gbc_2x, "GBC 2X", "shipped: GBC 2X is offered (borrowing GBC's map)")
  end
  eq(mod.rows[2].choices[#mod.rows[2].choices - 1][1], "TEST FRAMES", "shipped: TEST FRAMES listed last")
end

-- Pokémon pictures (mons.lua)
-- --------------------------------------------------
do
  fresh("firered")
  -- Crystal-style battle sprite: w x w, see-through outside, a black pixel
  -- at the bottom-left, grey 170 at the top-right, inner white at (5,5). -Elvie
  local function battleSprite(w)
    local d = pixelData(w, w)
    d:setPixel(0, w - 1, 0, 0, 0, 1)
    d:setPixel(w - 1, 0, 170 / 255, 170 / 255, 170 / 255, 1)
    d:setPixel(5, 5, 1, 1, 1, 1)
    return d
  end
  local B = "assets/generated/battle/"
  GB_FILES["crystal/" .. B .. "front/charizard.png"] = function() return battleSprite(56) end
  GB_FILES["crystal/" .. B .. "back/charizard_back.png"] = function() return battleSprite(48) end
  -- Unown comes with no see-through pixels: a white square with a black dot -Elvie
  GB_FILES["crystal/" .. B .. "front/unown_c.png"] = function()
    local d = pixelData(40, 40)
    for y = 0, 39 do for x = 0, 39 do d:setPixel(x, y, 1, 1, 1, 1) end end
    d:setPixel(20, 39, 0, 0, 0, 1)
    return d
  end
  GB_FILES["gold/" .. B .. "front/pikachu.png"] = function() return battleSprite(40) end
  GB_FILES["crystal/" .. B .. "front/egg.png"] = function() return battleSprite(40) end
  GB_TEXT["crystal/data/generated/palettes.lua"] = table.concat({
    "return {", "  objects = {", "  },", "  pokemon = {",
    "    CHARIZARD = {", "      normal = {", "        {", "          200,", "          100,", "          50,", "        },",
    "        {", "          20,", "          40,", "          60,", "        },", "      },",
    "      shiny = {", "        {", "          1,", "          2,", "          3,", "        },",
    "        {", "          4,", "          5,", "          6,", "        },", "      },", "    },",
    "    PIKACHU = {", "      normal = {", "        {", "          255,", "          255,", "          0,", "        },",
    "        {", "          9,", "          9,", "          9,", "        },", "      },",
    "      shiny = {", "        {", "          7,", "          7,", "          7,", "        },",
    "        {", "          8,", "          8,", "          8,", "        },", "      },", "    },",
    "    UNOWN = {", "      normal = { { 10, 10, 10 }, { 11, 11, 11 } },", "      shiny = { { 12, 12, 12 }, { 13, 13, 13 } },", "    },",
    "    EGG = {", "      normal = { { 30, 30, 30 }, { 31, 31, 31 } },", "      shiny = { { 32, 32, 32 }, { 33, 33, 33 } },", "    },",
    "  },", "  roofs = {", "  },", "}" }, "\n")

  -- Engine stubs: the Pokemon module's two pic functions, Unown and the
  -- egg, pic offsets and Emerald's frame pics. -Elvie
  local calls = {}
  -- packs["front6"] = a picture another mod's hook supplied -Elvie
  local packs = {}
  local Pokemon = {
    SPECIES_EGG = 412,
    frontPic = function(sp) calls[#calls + 1] = "front" .. tostring(sp); return packs["front" .. tostring(sp)] or { vanilla = "front" .. tostring(sp) } end,
    icon = function(sp) return packs["icon" .. tostring(sp)] or { vanilla = "icon" .. tostring(sp) } end,
    backPic = function(sp) calls[#calls + 1] = "back" .. tostring(sp); return packs["back" .. tostring(sp)] or { vanilla = "back" .. tostring(sp) } end,
    picBaseSpecies = function(sp)
      if sp == 201 then return 201, 0 end
      if sp >= 413 and sp < 440 then return 201, sp - 412 end
      return sp, nil
    end,
    national = function(sp) if sp == 277 then return 252 end; return sp end,
    deoxysFormSuffix = function(sp) if sp == 386 and Pokemon_handled then return "_handled" end; return "" end,
  }
  package.loaded["src.core.game3.pokemon"] = Pokemon
  package.loaded["src.core.game3.battle.pic_coords"] = { front = { [6] = 1, [25] = 9 }, back = { [6] = 4 } }
  local MonAnim = { framePic = function(sp, frame) return { vanilla = "frame" .. frame } end }
  package.loaded["src.core.game3.mon_anim"] = MonAnim
  -- Gen 3 animation data: the game's own cache, Emerald's two-frame lists -Elvie
  local resets = 0
  -- its folder paths are the real module's: Facets reads them from it -Elvie
  package.loaded["src.core.game3.mon_anim_data"] = nil
  local realAnim = require("src.core.game3.mon_anim_data")
  local AnimData = {
    FRONT = realAnim.FRONT, SHEET = realAnim.SHEET, SHEET_SHINY = realAnim.SHEET_SHINY,
    cache = function() return "own" end,
    anims = function(sp) return { [0] = { "still" }, [1] = { "emerald" .. tostring(sp) } } end,
    reset = function() resets = resets + 1 end,
  }
  package.loaded["src.core.game3.mon_anim_data"] = AnimData
  -- Crystal's Charizard anim: frame 1 for 3 ticks, on a 2-picture sheet whose
  -- second picture is one black pixel at (30, 10). -Elvie
  GB_TEXT["crystal/data/generated/pokemon.lua"] = table.concat({
    "return {", "  CHARIZARD = {", "    anim = {", "      count = 1,", "      frames = {},",
    "      play = {", "        { 0, 2, },", "        { 1, 3, },", "        { 255, 0, },", "      },",
    '      sheet = "assets/generated/battle/anim/charizard.png",', "      tiles = 7,", "    },",
    '    name = "CHARIZARD",', "  },", "}" }, "\n")
  GB_FILES["crystal/" .. B .. "anim/charizard.png"] = function()
    local d = battleSprite(56)
    local sheet = pixelData(56, 112)
    for y = 0, 55 do for x = 0, 55 do local r, g, b2, a = d:getPixel(x, y); if a and a > 0 then sheet:setPixel(x, y, r, g, b2, a) end end end
    sheet:setPixel(30, 66, 0, 0, 0, 1)
    return sheet
  end
  -- FR/LG's own fronts and Emerald's: Bulbasaur the same, Ivysaur redrawn -Elvie
  local G = "data/generated/gba/pokemon/"
  GB_TEXT["firered/" .. G .. "front/1.rgba"] = "AAAA"
  GB_TEXT["emerald/" .. G .. "front_anim/1.rgba"] = "AAAABBBB"
  GB_TEXT["firered/" .. G .. "front/2.rgba"] = "CCCC"
  -- Emerald's two 64x64 frames: frame 1 red at (10, 40), frame 2 red at (20, 40) -Elvie
  local function rgbaFrames(points)
    local out = {}
    for f, p in ipairs(points) do
      local frame = {}
      for i = 0, 64 * 64 - 1 do frame[#frame + 1] = "\0\0\0\0" end
      frame[p[2] * 64 + p[1] + 1] = "\255\0\0\255"
      out[f] = table.concat(frame)
    end
    return table.concat(out)
  end
  GB_TEXT["emerald/" .. G .. "front_anim/2.rgba"] = rgbaFrames({ { 10, 40 }, { 20, 40 } })
  GB_TEXT["emerald/" .. G .. "front_anims.lua"] = "EMERALD"

  -- Crystal's party icons: 16x32 greyscale, white all round (no
  -- see-through), a black dot at (8, 15) and grey 170 at (15, 0). -Elvie
  local function iconSprite()
    local d = pixelData(16, 32)
    for y = 0, 31 do for x = 0, 15 do d:setPixel(x, y, 1, 1, 1, 1) end end
    d:setPixel(8, 15, 0, 0, 0, 1)
    d:setPixel(15, 0, 170 / 255, 170 / 255, 170 / 255, 1)
    d:setPixel(7, 4, 85 / 255, 85 / 255, 85 / 255, 1)
    return d
  end
  local I = "assets/generated/icons/gen2/"
  GB_FILES["crystal/" .. I .. "bigmon.png"] = iconSprite
  GB_FILES["crystal/" .. I .. "egg.png"] = iconSprite
  GB_FILES["crystal/" .. I .. "unown.png"] = iconSprite
  GB_TEXT["crystal/data/generated/icons.lua"] = table.concat({
    "return {", "  icons = {",
    "    ICON_BIGMON = {", '      image = "' .. I .. 'bigmon.png",', "    },",
    "    ICON_EGG = {", '      image = "' .. I .. 'egg.png",', "    },",
    "    ICON_UNOWN = {", '      image = "' .. I .. 'unown.png",', "    },",
    "  },", "  species = {", '    BULBASAUR = "ICON_BIGMON",', '    CHARIZARD = "ICON_BIGMON",', '    UNOWN = "ICON_UNOWN",', "  },", "}" }, "\n")

  local MOD_M = OUT .. "/modM"
  sh(("mkdir -p '%s/assets/mons/gbc' '%s/assets/mons/zzz/front'"):format(MOD_M, MOD_M))
  local f = io.open(MOD_M .. "/assets/mons/gbc/meta.json", "w"); f:write('{"label":"GBC","source":"gb"}'); f:close()
  f = io.open(MOD_M .. "/assets/mons/zzz/meta.json", "w"); f:write('{"label":"ZZZ"}'); f:close()
  -- PNG headers only: the love stub reads sizes from them. -Elvie
  local function fakePng(path, w, h)
    local function u32(n) return string.char(math.floor(n / 16777216) % 256, math.floor(n / 65536) % 256, math.floor(n / 256) % 256, n % 256) end
    local out = io.open(path, "wb"); out:write("\137PNG\r\n\26\n\0\0\0\13IHDR" .. u32(w) .. u32(h) .. "\8\6\0\0\0"); out:close()
  end
  sh(("mkdir -p '%s/assets/mons/gbc/icons'"):format(MOD_M))
  fakePng(MOD_M .. "/assets/mons/gbc/icons/252.png", 32, 64)
  fakePng(MOD_M .. "/assets/mons/gbc/icons/001.png", 32, 64)
  -- GBC ANIM-style set: its own Hoenn front and animation, the rest from
  -- gbc (its fallback) -Elvie
  sh(("mkdir -p '%s/assets/mons/gbca/front' '%s/assets/mons/gbca/anim'"):format(MOD_M, MOD_M))
  f = io.open(MOD_M .. "/assets/mons/gbca/meta.json", "w"); f:write('{"label":"GBCA","source":"gb","fallback":"gbc"}'); f:close()
  fakePng(MOD_M .. "/assets/mons/gbca/front/252.png", 64, 64)
  fakePng(MOD_M .. "/assets/mons/gbca/anim/252.png", 40, 80)
  f = io.open(MOD_M .. "/assets/mons/gbca/anim/252.json", "w"); f:write('{"tiles":5,"play":[[1,3],[255,0]]}'); f:close()
  fakePng(MOD_M .. "/assets/mons/zzz/front/001.png", 64, 64)
  fakePng(MOD_M .. "/assets/mons/zzz/front/002.png", 80, 80)
  fakePng(MOD_M .. "/assets/mons/zzz/front/327.png", 64, 64)
  fakePng(MOD_M .. "/assets/mons/zzz/front/351.png", 64, 64)
  fakePng(MOD_M .. "/assets/mons/zzz/front/351_sunny.png", 64, 64)
  fakePng(MOD_M .. "/assets/mons/zzz/front/386.png", 64, 64)
  fakePng(MOD_M .. "/assets/mons/zzz/front/386_attack.png", 64, 64)

  local mod = newMod(MOD_M)
  local rows = {}
  -- the battle's animation starter, as the engine has it -Elvie
  local battleCalls = {}
  local BattleAnim = { _active = {} }
  function BattleAnim.start(key, kind, opts)
    battleCalls[#battleCalls + 1] = { key = key, kind = kind, noCry = opts and opts.noCry }
    return { species = 6 }
  end
  function BattleAnim.apply(p, sprite) p.ox, p.rotation = 3, 0.5 end
  package.loaded["src.core.game3.battle.mon_anim_battle"] = BattleAnim
  local start = require("mods.facets.mons").init(mod, rows)
  check(start ~= nil, "mons: init returns a start function")
  mod.options:define(rows)
  eq(rows[1].label, "POKEMON", "mons: POKEMON heading")
  eq(rows[2].key, "setMons", "mons: SET row")
  eq(rows[2].default, "__off", "mons: OFF by default")
  local labels = {}
  for _, c in ipairs(rows[2].choices) do labels[#labels + 1] = c[2] end
  eq(table.concat(labels, ","), "gbc,gbca,zzz,__off", "mons: sets in label order, then OFF")
  eq(rows[3].key .. "," .. rows[3].default, "sizeMons,fit", "mons: SIZE row under SET, FIT by default")
  eq(rows[4].key, "animMons", "mons: FR/LG ANIMS row")
  eq(rows[4].default, "__off", "mons: FR/LG ANIMS off by default")
  start()
  eq(Pokemon.frontPic(6).vanilla, "front6", "mons: OFF leaves the game's own")

  mod.options:set("setMons", "gbc")
  local function px(e, x, y)
    local r, g, b, a = e.imageData:getPixel(x, y)
    return ("%d,%d,%d,%s"):format(math.floor(r * 255 + .5), math.floor(g * 255 + .5), math.floor(b * 255 + .5), tostring(a))
  end
  local zard = Pokemon.frontPic(6, nil, false, 0, "dex")
  check(zard and zard.image and not zard.vanilla, "gbc: Charizard front from Crystal")
  eq(zard.w .. "x" .. zard.h, "64x64", "gbc: 64x64")
  -- 56 wide: x 4..59; lowest row on 64 - 1 - 1 = row 62 (y offset 1) -Elvie
  eq(px(zard, 4, 62), "0,0,0,1", "gbc: black, bottom-left, on the game's own bottom row")
  eq(px(zard, 59, 7), "200,100,50,1", "gbc: grey 170 is the palette's first colour")
  eq(px(zard, 9, 12), "255,255,255,1", "gbc: inner white stays white")
  local _, _, _, a = zard.imageData:getPixel(20, 30)
  eq(a, 0, "gbc: outside is see-through")
  eq(Pokemon.frontPic(6), zard, "gbc: cached")
  local shiny = Pokemon.frontPic(6, nil, true)
  eq(px(shiny, 59, 7), "1,2,3,1", "gbc: shiny uses Crystal's shiny palette")
  local back = Pokemon.backPic(6, nil, false)
  check(back and not back.vanilla, "gbc: back from <name>_back.png")
  eq(px(back, 8, 59), "0,0,0,1", "gbc: back bottom on 64 - 4 - 1 (y offset 4)")
  local pika = Pokemon.frontPic(25)
  check(pika and not pika.vanilla, "gbc: Gold's copy used when Crystal's is missing")
  eq(px(pika, 12, 54), "0,0,0,1", "gbc: Pikachu's bottom on row 54 (y offset 9)")
  local unown = Pokemon.frontPic(414)
  check(unown and not unown.vanilla, "gbc: Unown C from unown_c.png")
  local _, _, _, ua = unown.imageData:getPixel(12, 10)
  eq(ua, 0, "gbc: a sprite with no see-through: the white round the edge is cleared")
  eq(px(unown, 32, 63), "0,0,0,1", "gbc: ...and the rest is drawn (bottom on row 63, no offset)")
  eq(Pokemon.frontPic(413).vanilla, "front413", "gbc: Unown B missing from the install: the game's own")
  eq(Pokemon.frontPic(439).vanilla, "front439", "gbc: Unown ? (no Game Boy letter): the game's own")
  check(not Pokemon.frontPic(412).vanilla, "gbc: the egg")
  eq(Pokemon.backPic(412).vanilla, "back412", "gbc: no egg back")
  eq(Pokemon.frontPic(277).vanilla, "front277", "gbc: Hoenn Pokémon stay the game's own")
  eq(Pokemon.frontPic(6, 1).vanilla, "front6", "gbc: forms stay the game's own")
  eq(MonAnim.framePic(25, 1, false), pika, "gbc: with no Crystal anim, the second frame is the same picture")
  eq(MonAnim.framePic(277, 1).vanilla, "frame1", "gbc: unreplaced frames are the game's own")

  -- Party icons -Elvie
  local icon = Pokemon.icon(6)
  check(icon and icon.image and not icon.vanilla, "gbc icons: Charizard's icon from Crystal's BIGMON")
  eq(icon.w .. "x" .. icon.h .. ":" .. icon.frames, "32x32:2", "gbc icons: two 32x32 frames, like Gen 3's")
  check(icon.quads[0] and icon.quads[1], "gbc icons: a quad per frame")
  -- 16x16 at (8, 16) in each 32x32 frame: grey 170 at (15, 0) -> (23, 16) -Elvie
  eq(px(icon, 23, 16), "255,156,82,1", "gbc icons: grey 170 is the party menu's orange, at the bottom-centre")
  eq(px(icon, 15, 20), "255,58,33,1", "gbc icons: grey 85 is the party menu's red")
  eq(px(icon, 16, 31), "0,0,0,1", "gbc icons: black stays black, on the frame's bottom row")
  local _, _, _, da = icon.imageData:getPixel(31, 1)
  eq(da, 0, "gbc icons: Game Boy size, nothing doubled")
  local _, _, _, ia = icon.imageData:getPixel(0, 0)
  eq(ia, 0, "gbc icons: the white round the icon is see-through")
  eq(Pokemon.icon(6), icon, "gbc icons: cached")
  local own = Pokemon.icon(277)
  check(own and not own.vanilla and own ~= icon, "gbc icons: Hoenn from the set's icons/252.png")
  eq(px(own, 10, 40), "255,0,0,1", "gbc icons: a 32x64 file is used as it is")
  check(not Pokemon.icon(412).vanilla, "gbc icons: the egg from Crystal's")
  check(not Pokemon.icon(414).vanilla, "gbc icons: Unown letters from Crystal's Unown")
  eq(Pokemon.icon(25).vanilla, "icon25", "gbc icons: not in Crystal's table: the game's own")
  eq(px(Pokemon.icon(1), 10, 40), "255,0,0,1", "gbc icons: the set's own Kanto icon beats Crystal's")
  eq(#rows, 7, "mons: no icon size row (POKEMON, SET, SIZE, ANIMS, ANIMATION, YOUR SIDE, MIRROR)")

  -- Crystal's animations on Game Boy fronts -Elvie
  local zanims = AnimData.anims(6)
  eq(zanims[0][1], "still", "crystal anim: anim 0 is left alone")
  local hasF1 = false
  for _, c in ipairs(zanims[1]) do if c.frame == 1 and c.duration == 3 then hasF1 = true end end
  check(hasF1, "crystal anim: anim 1 plays Crystal's frame 1 for 3 ticks")
  eq(zanims[1][#zanims[1]].op, "end", "crystal anim: ...and ends")
  eq(AnimData.anims(277)[1][1], "emerald277", "crystal anim: Hoenn keeps Emerald's list")
  local f1 = MonAnim.framePic(6, 1, false)
  check(f1 and f1 ~= zard and f1.gb, "crystal anim: frame 1 is Crystal's second picture")
  -- placed like the front (x + 4, y + 7), not stood on the ground line -Elvie
  eq(px(f1, 34, 17), "0,0,0,1", "crystal anim: the frame sits where the front does")
  eq(MonAnim.framePic(6, 2, false), Pokemon.frontPic(6, nil, false), "crystal anim: a frame past the sheet is the front")
  check(MonAnim.framePic(6, 1, true) ~= f1, "crystal anim: shiny frames are their own")

  -- A set's own animation, and its fallback -Elvie
  mod.options:set("setMons", "gbca")
  local hf = Pokemon.frontPic(277)
  check(hf and hf.set and hf.set.key == "gbca", "anim set: Hoenn front from the set's own file")
  local hc = AnimData.anims(277)[1]
  check(hc and hc[1] and hc[1].frame ~= nil, "anim set: anim 1 is the set's own script")
  local has1 = false
  for _, c in ipairs(hc or {}) do if c.frame == 1 and c.duration == 3 then has1 = true end end
  check(has1, "anim set: ...frame 1 for 3 ticks, from anim/252.json")
  local hf1 = MonAnim.framePic(277, 1, false)
  check(hf1 and hf1 ~= hf, "anim set: frame 1 is the sheet's second picture")
  -- the sheet's red pixel (10, 40) is frame 1's (10, 0): at (22, 24) in the
  -- 64x64 frame, moved by the front's spot (0, 23) to (22, 47) -Elvie
  eq(px(hf1, 22, 47), "255,0,0,1", "anim set: the frame sits where its front does")
  check(not Pokemon.frontPic(6).vanilla, "anim set: Kanto from Crystal (source gb), like GBC")
  local hi = Pokemon.icon(277)
  check(hi and not hi.vanilla, "anim set: an icon it doesn't have comes from its fallback (gbc)")

  mod.options:set("setMons", "zzz")
  local own = Pokemon.frontPic(1)
  check(own and not own.vanilla and own.w == 64, "folder set: front/001.png used")
  eq(px(own, 10, 63), "255,0,0,1", "folder set: stood on the game's ground line (row 63 with no offset)")
  local _, _, _, oa = own.imageData:getPixel(10, 40)
  eq(oa, 0, "folder set: ...moved down from where it was drawn")
  eq(Pokemon.frontPic(327).vanilla, "front327", "folder set: Spinda's front stays the game's own (spots)")
  local cast = Pokemon.frontPic(351)
  check(cast and not cast.vanilla, "folder set: Castform")
  local sunny = Pokemon.frontPic(351, 1)
  check(sunny and not sunny.vanilla and sunny ~= cast, "folder set: Castform's sunny form from 351_sunny")
  eq(Pokemon.frontPic(351, 2).vanilla, "front351", "folder set: a form without a file is the game's own")
  local deo = Pokemon.frontPic(386)
  check(deo and not deo.vanilla, "folder set: Deoxys")
  Pokemon_handled = true
  local atk = Pokemon.frontPic(386)
  check(atk and not atk.vanilla and atk ~= deo, "folder set: FireRed's Deoxys is 386_attack when the game asks for its own form")
  Pokemon_handled = nil
  eq(Pokemon.frontPic(2).vanilla, "front2", "folder set: an 80x80 file is skipped")
  eq(Pokemon.frontPic(6).vanilla, "front6", "folder set: no file, no Game Boy source: the game's own")
  eq(Pokemon.frontPic(1, nil, true).vanilla, "front1", "folder set: no shiny file: the game's own")
  mod.options:set("setMons", "__off")
  eq(Pokemon.frontPic(1).vanilla, "front1", "mons: back to OFF")
  eq(Pokemon.icon(6).vanilla, "icon6", "mons: OFF leaves icons alone")
  eq(AnimData.anims(6)[1][1], "emerald6", "crystal anim: OFF keeps Emerald's list")

  -- Emerald's animations in FR/LG -Elvie
  eq(AnimData.cache(), "own", "fr/lg anims: off reads the game's own data")
  local before = resets
  mod.options:set("animMons", "emerald")
  check(resets > before, "fr/lg anims: the engine's animation data is reloaded")
  eq(AnimData.cache():read(G .. "front_anims.lua"), "EMERALD", "fr/lg anims: on reads Emerald's")
  eq(MonAnim.framePic(1, 1).vanilla, "frame1", "fr/lg anims: same picture as Emerald's, Emerald's frame")
  local emFront = Pokemon.frontPic(2)
  check(emFront and emFront.emerald, "fr/lg anims: redrawn in FR/LG, the front is Emerald's art")
  eq(px(emFront, 10, 63), "255,0,0,1", "fr/lg anims: ...stood on FR/LG's ground line")
  local emF2 = MonAnim.framePic(2, 1)
  check(emF2 and emF2.emerald and emF2 ~= emFront, "fr/lg anims: ...and its second frame is Emerald's")
  eq(px(emF2, 20, 63), "255,0,0,1", "fr/lg anims: ...in the same spot")
  eq(Pokemon.frontPic(1).vanilla, "front1", "fr/lg anims: same art in both games: FR/LG's own")
  currentVersion = "emerald"
  eq(AnimData.cache(), "own", "fr/lg anims: Emerald reads its own")
  currentVersion = "firered"
  mod.options:set("animMons", "__off")
  eq(AnimData.cache(), "own", "fr/lg anims: off again")
  eq(Pokemon.frontPic(2).vanilla, "front2", "fr/lg anims: off, FR/LG's own art again")
  eq(MonAnim.framePic(2, 1).vanilla, "frame1", "fr/lg anims: off leaves frames alone")

  -- Game Boy pictures made from the game's own, for what a Game Boy set
  -- has no art for -Elvie
  local monsG = require("mods.facets.mons")
  local px = {}
  for i = 1, 100 do
    -- 12 darkest, then dark to the middle, light, and the 7 brightest -Elvie
    local v = i <= 12 and 10 or i <= 55 and 100 or i <= 93 and 180 or 250
    -- the middle shades: mostly one colour each, a few strays -Elvie
    local c = { v, v, v, 255 }
    if v == 100 then c = (i % 10 == 0) and { 90, 40, 40, 255 } or { 40, 60, 120, 255 } end
    if v == 180 then c = (i % 10 == 0) and { 200, 160, 160, 255 } or { 120, 200, 90, 255 } end
    px[i] = c
  end
  px[101] = { 0, 0, 0, 0 }
  local out = monsG.toGbc(px)
  eq(table.concat(out[1], ","), "0,0,0,255", "to gbc: the darkest pixels go black")
  eq(table.concat(out[99], ","), "248,248,248,255", "to gbc: the brightest go white")
  eq(table.concat(out[20], ","), "40,56,120,255", "to gbc: dark: its most-used colour, in 5 bits")
  eq(table.concat(out[61], ","), "120,200,88,255", "to gbc: light: its most-used colour, in 5 bits")
  eq(table.concat(out[70], ","), "120,200,88,255", "to gbc: a light stray too")
  eq(table.concat(out[30], ","), "40,56,120,255", "to gbc: a stray takes its shade's colour")
  eq(out[101][4], 0, "to gbc: see-through stays see-through")
  local shinyPx = {}
  for i, c in ipairs(px) do shinyPx[i] = (c[1] == 40) and { 200, 40, 200, 255 } or c end
  local sOut = monsG.toGbc(px, shinyPx)
  eq(table.concat(sOut[20], ","), "200,40,200,255", "to gbc: a shiny takes the shiny's colours...")
  eq(table.concat(sOut[1], ",") .. "|" .. table.concat(sOut[99], ","), "0,0,0,255|248,248,248,255",
    "to gbc: ...on the normal picture's shading")
  -- 8 and 16 shades: more middles, still black and white at the ends -Elvie
  local ramp = {}
  for i = 1, 200 do local v = math.floor(i * 255 / 200); ramp[i] = { v, math.floor(v / 2), 255 - v, 255 } end
  for _, n in ipairs({ 4, 8, 16 }) do
    local got, distinct = monsG.toGbc(ramp, ramp, n), {}
    for _, c in ipairs(got) do distinct[table.concat(c, ",")] = true end
    local count = 0
    for _ in pairs(distinct) do count = count + 1 end
    eq(count, n, ("to gbc: %d shades on a smooth ramp"):format(n))
    eq(table.concat(got[1], ",") .. "|" .. table.concat(got[200], ","), "0,0,0,255|248,248,248,255", ("to gbc: %d shades: black to white"):format(n))
  end
  eq(#monsG.toGbc(ramp, ramp, 5), 200, "to gbc: another count falls back to 4")
  -- an animation's other frames reuse the first frame's plan -Elvie
  local f0, plan0 = monsG.toGbc(px, px, 4)
  check(plan0 and #plan0.cuts == 3 and plan0.pal[2], "to gbc: returns its plan (cut points, colours)")
  local moved = {}
  for i, c in ipairs(px) do moved[i] = px[((i + 4) % #px) + 1] end
  local f1 = monsG.toGbc(moved, nil, 8, plan0)
  local same = true
  for i = 1, #moved do
    local want = f0[((i + 4) % #px) + 1]
    if table.concat(f1[i], ",") ~= table.concat(want, ",") then same = false end
  end
  check(same, "to gbc: a frame with the same pixels moved gets the same shades and colours (the plan wins over shades)")

  -- Unown ! (no art in GBC, none in Crystal): made from the game's own -Elvie
  local gbM = require("mods.facets.gb")
  local function rgbaOf(pixels)
    local t = {}
    for i = 1, 64 * 64 do
      local c = pixels[i] or { 0, 0, 0, 0 }
      t[i] = string.char(c[1], c[2], c[3], c[4])
    end
    return table.concat(t)
  end
  GB_TEXT["firered/" .. gbM.path("monData", "back/438.rgba")] = rgbaOf(px)
  mod.options:set("setMons", "gbc")
  local excl = Pokemon.backPic(438, nil, false)
  check(excl and not excl.vanilla and excl.imageData, "gbc: Unown ! back made from the game's own picture")
  local r1, g1, b1 = excl.imageData:getPixel(19, 0)
  eq(("%d,%d,%d"):format(math.floor(r1 * 255 + 0.5), math.floor(g1 * 255 + 0.5), math.floor(b1 * 255 + 0.5)), "40,56,120",
    "gbc: ...in Game Boy shades, where the game's stands")
  eq(Pokemon.backPic(439).vanilla, "back439", "gbc: no picture in the install: the game's own")
  mod.options:set("setMons", "__off")
  GB_TEXT["firered/" .. gbM.path("monData", "back/438.rgba")] = nil

  -- YOUR SIDE: FRONT, and MIRROR FRONTS -Elvie
  local monsM = require("mods.facets.mons")
  eq(monsM.frontAsBackShift({ front = { [6] = 10 }, back = { [6] = 4 }, elev = { [6] = 3 } }, 6), 3,
    "your side: front offset, less its float, less the back offset")
  eq(monsM.frontAsBackShift(nil, 6), 0, "your side: no offsets, no move")
  eq(monsM.keptShift(-4, 0, 63), 0, "your side: a front that fills the frame (Skarmory) isn't lifted out of it")
  eq(monsM.keptShift(-4, 2, 50), -2, "your side: ...only as far as its top allows")
  eq(monsM.keptShift(-4, 10, 50), -4, "your side: room above: the full lift")
  -- feet above the text box (row 112): FR/LG and Emerald's frame starts at 52 -Elvie
  eq(monsM.sideFrameTop({ back = { [25] = 6 } }, 25, false), 58, "your side: frame top, 52 plus the back offset")
  eq(monsM.sideFrameTop(nil, 25, true), 48, "your side: R/S's frame top is 48")
  eq(monsM.aboveBoxShift(0, 52, 63), -5, "your side: feet on row 63 lift 5 to clear the box, and its bob")
  eq(monsM.aboveBoxShift(-8, 52, 63), -8, "your side: ...never lower than the back's ground line")
  eq(monsM.keptShift(monsM.aboveBoxShift(0, 60, 63), 2, 63), -2, "your side: too tall to clear it: the top stays, the feet go behind")
  eq(monsM.keptShift(3, 5, 62), 1, "your side: moved down only as far as its feet allow")
  eq(monsM.keptShift(3, 5, 40), 3, "your side: room below: the full move")
  eq(monsM.keptShift(-4, nil, nil), -4, "your side: an unreadable picture keeps the full move")
  local probe = pixelData(4, 4)
  probe:setPixel(1, 1, 1, 1, 1, 1)
  probe:setPixel(2, 2, 1, 1, 1, 1)
  local t, l = monsM.drawnRows(probe)
  eq(t .. "," .. l, "1,2", "your side: the first and last drawn rows")
  eq(monsM.drawnRows(pixelData(4, 4)), nil, "your side: an empty picture has none")
  eq(rows[5].key .. "," .. rows[5].default, "animMode,loop", "animation: row, LOOP by default")
  eq(rows[6].key .. "," .. rows[6].default, "backMons,back", "your side: row, BACK by default")
  eq(rows[7].key .. "," .. rows[7].default, "mirrorMons,on", "mirror fronts: row, ON by default")
  mod.options:set("setMons", "gbc")
  mod.options:set("backMons", "front")
  check(not Pokemon.backPic(6).vanilla and Pokemon.backPic(6).imageData, "your side: no canvas (headless): the set's back, as before")
  local G = love.graphics
  local saved = { newCanvas = G.newCanvas, push = G.push, pop = G.pop, setCanvas = G.setCanvas, clear = G.clear,
    origin = G.origin, setShader = G.setShader, draw = G.draw }
  local drawn, made = nil, 0
  local canvasOpts
  G.newCanvas = function(w, h, opts)
    made = made + 1
    canvasOpts = opts
    return { newImageData = function() return { w = w, h = h } end, release = function() end }
  end
  for _, k in ipairs({ "push", "pop", "setCanvas", "clear", "origin", "setShader" }) do G[k] = function() end end
  G.draw = function(img, x, y, r, sx, sy) drawn = { img = img, x = x, y = y, sx = sx } end
  local zardFront = Pokemon.frontPic(6)
  local asBack = Pokemon.backPic(6, nil, false)
  check(asBack and asBack.imageData and asBack.imageData.w == 64, "your side: FRONT draws a 64x64 picture")
  eq(drawn and drawn.img, zardFront.image, "your side: ...from the front picture (the set's)")
  eq(drawn and (drawn.x .. "," .. drawn.y .. "," .. drawn.sx), "64,-7,-1", "your side: lifted until its feet clear the text box, mirrored by default")
  eq(canvasOpts and canvasOpts.dpiscale, 1, "your side: drawn at 1 pixel per pixel, whatever the screen's DPI")
  eq(Pokemon.backPic(6, nil, false), asBack, "your side: kept")
  eq(made, 1, "your side: drawn once")
  mod.options:set("mirrorMons", "__off")
  Pokemon.backPic(6, nil, false)
  eq(drawn and (drawn.x .. "," .. drawn.sx), "0,1", "mirror fronts off: as drawn")
  eq(made, 2, "mirror fronts: drawn again when changed")
  -- front animations on your side -Elvie
  local sprite = BattleAnim.start("player", "back", { st = 1 })
  eq(battleCalls[#battleCalls].kind .. "," .. tostring(battleCalls[#battleCalls].noCry), "front,true",
    "your side: FRONT starts the front animation, without a second cry")
  check(sprite.facetsSide, "your side: ...marked as yours")
  BattleAnim.start(1, "front", {})
  eq(battleCalls[#battleCalls].kind .. "," .. tostring(battleCalls[#battleCalls].noCry), "front,nil", "your side: the foe's untouched")
  local pres = {}
  BattleAnim.apply(pres, sprite)
  eq(pres.ox .. "," .. pres.rotation, "3,0.5", "your side: not mirrored, moves as they are")
  mod.options:set("mirrorMons", "on")
  BattleAnim.apply(pres, sprite)
  eq(pres.ox .. "," .. pres.rotation, "-3,-0.5", "your side: mirrored, its moves mirrored too")
  local foePres = {}
  BattleAnim.apply(foePres, { species = 6 })
  eq(foePres.ox, 3, "your side: the foe's moves untouched")
  local savedFrame = MonAnim.framePic
  MonAnim.framePic = function(sp, frame) return { image = "frame" .. frame } end
  pres.monFrame = 1
  BattleAnim._active[pres] = sprite
  eq(require("mods.facets.mons").sideFrame(6), 1, "your side: the animation's frame is found")
  Pokemon.backPic(6, nil, false)
  eq(drawn and drawn.img, "frame1", "your side: its picture follows the frame")
  BattleAnim._active[pres] = nil
  Pokemon.backPic(6, nil, false)
  eq(drawn and drawn.img, zardFront.image, "your side: back to the still picture when it's done")
  MonAnim.framePic = savedFrame
  mod.options:set("backMons", "back")
  BattleAnim.start("player", "back", {})
  eq(battleCalls[#battleCalls].kind, "back", "your side: BACK keeps the back animation")
  local plainBack = Pokemon.backPic(6, nil, false)
  check(plainBack and plainBack ~= asBack and not plainBack.vanilla, "your side: BACK again: the set's back")
  mod.options:set("mirrorMons", "__off")

  -- Sprite packs: another mod's picture (through the engine's hook) comes
  -- first, Pokémon by Pokémon; Facets fills in the rest -Elvie
  eq(monsM.fromHook({ image = 1, path = "mods/st_pack/assets/pokemon/front/normal/CHARIZARD.png" }), true, "packs: a hook's file is a pack's")
  eq(monsM.fromHook({ image = 1, path = "data/generated/gba/pokemon/front/6.rgba" }), false, "packs: the game's own file isn't")
  eq(monsM.fromHook({ image = 1 }), false, "packs: no file, not a pack's")
  eq(monsM.fromHook({ blank = true }), true, "packs: a hidden icon is the hook's")
  eq(monsM.fromHook(nil), false, "packs: nothing, not a pack's")
  local packZard = { image = "packzard", path = "mods/st_pack/assets/pokemon/front/normal/CHARIZARD.png" }
  local packBack = { image = "packback", path = "mods/st_pack/assets/pokemon/back/normal/CHARIZARD.png" }
  local packIcon = { image = "packicon", path = "mods/st_pack/assets/pokemon/icons/normal/CHARIZARD.png" }
  packs.front6, packs.back6, packs.icon6 = packZard, packBack, packIcon
  check(not Pokemon.frontPic(25).vanilla, "packs: a set is on")
  eq(Pokemon.frontPic(6), packZard, "packs: the pack's front beats the set's")
  eq(Pokemon.backPic(6, nil, false), packBack, "packs: the pack's back beats the set's")
  eq(Pokemon.icon(6), packIcon, "packs: the pack's icon beats the set's")
  check(not Pokemon.frontPic(25).vanilla and Pokemon.frontPic(25) ~= packZard, "packs: what the pack leaves out is still the set's")
  eq(MonAnim.framePic(6, 1, false), packZard, "packs: every frame is the pack's picture, not the set's")
  eq(AnimData.anims(6)[1][1], "emerald6", "packs: no Crystal script for a pack's Pokémon")
  eq(monsM.packFront(6, false), packZard, "packs: the screen can tell a pack is showing")
  mod.options:set("setMons", "__off")
  eq(monsM.packFront(6, false), nil, "packs: Facets off, nothing to step aside from")
  eq(Pokemon.frontPic(6), packZard, "packs: Facets off, the pack shows as before")
  packs.front6, packs.back6, packs.icon6 = nil, nil, nil

  -- PREBUILD: the work list builds what the game will ask for, and the
  -- install cache gives it back on the next start -Elvie
  local disk = require("mods.facets.diskcache")
  local files = {}
  local store = {
    read = function(_, rel) return files[rel] end,
    write = function(_, rel, bytes) files[rel] = bytes; return true end,
    delete = function(_, rel) files[rel] = nil; return true end,
  }
  disk.setup(store, "facets test", nil)
  disk.enable(true)
  mod.options:set("setMons", "gbc")
  local units = monsM.prebuildUnits()
  check(#units > 1000, "prebuild: a picture list for every Pokémon (" .. #units .. ")")
  for _, u in ipairs(units) do pcall(u) end
  check(disk.dirty(), "prebuild: built pictures wait to be kept")
  local zardBuilt = Pokemon.frontPic(6)
  check(zardBuilt and not zardBuilt.vanilla, "prebuild: Charizard built by the list")
  eq(disk.flush() > 0, true, "prebuild: kept pictures written")
  check(files["index.txt"] and files["index.txt"]:find("file pics%-"), "prebuild: the index lists them")
  -- next start: the install's copy, with nothing read from Crystal -Elvie
  local gbMod = require("mods.facets.gb")
  local savedRead, savedImage = gbMod.readAt, gbMod.readImage
  gbMod.readAt = function() return nil end
  gbMod.readImage = function() return nil end
  mod.options:set("setMons", "__off")
  mod.options:set("setMons", "gbc")
  disk.setup(store, "facets test", nil)
  disk.enable(true)
  local zardKept = Pokemon.frontPic(6)
  check(zardKept and not zardKept.vanilla and zardKept ~= zardBuilt, "prebuild: Charizard from the install, not rebuilt")
  local function pix(e, x, y) return table.concat({ e.imageData:getPixel(x, y) }, ",") end
  eq(pix(zardKept, 4, 62), pix(zardBuilt, 4, 62), "prebuild: ...the same picture")
  eq(pix(zardKept, 59, 7), pix(zardBuilt, 59, 7), "prebuild: ...the same colours")
  check(MonAnim.framePic(6, 1, false) and not MonAnim.framePic(6, 1, false).vanilla, "prebuild: its animation frame too")
  check(not Pokemon.icon(6).vanilla, "prebuild: and its icon")
  -- a new Facets or engine: a new stamp, the old files go -Elvie
  disk.setup(store, "facets test 2", nil)
  local left = 0
  for rel in pairs(files) do if rel:find("^pics%-") then left = left + 1 end end
  eq(left, 0, "prebuild: a new stamp deletes the old pictures")
  mod.options:set("setMons", "__off")
  mod.options:set("setMons", "gbc")
  disk.enable(true)
  eq(Pokemon.frontPic(6).vanilla, "front6", "prebuild: nothing kept and nothing to build from: the game's own")
  gbMod.readAt, gbMod.readImage = savedRead, savedImage
  disk.reset()
  mod.options:set("setMons", "__off")
  for k, fn in pairs(saved) do G[k] = fn end
  package.loaded["src.core.game3.pokemon"] = nil
  package.loaded["src.core.game3.battle.pic_coords"] = nil
  package.loaded["src.core.game3.mon_anim"] = nil
  package.loaded["src.core.game3.battle.mon_anim_battle"] = nil
  package.loaded["src.core.game3.mon_anim_data"] = nil
end

-- main.lua: NPC rows, then the POKEMON rows -Elvie
do
  fresh("firered")
  local Pokemon = { frontPic = function() return nil end, backPic = function() return nil end }
  package.loaded["src.core.game3.pokemon"] = Pokemon
  local mod = newMod(ROOT)
  local f = assert(loadfile(ROOT .. "/main.lua"))
  f()(mod)
  local keys = {}
  for _, r in ipairs(mod.rows) do keys[#keys + 1] = r.key end
  eq(table.concat(keys, ","), "sectionFrlg,setFrlg,sectionRse,setRse,setItems,sizeItems,sectionTrainers,setTrainers,sizeTrainers,sectionMons,setMons,sizeMons,animMons,animMode,backMons,mirrorMons,sectionScreen,gbcFrame,gbcTextBox,gbcHud,gbcBattleBg,bgColour,sceneTime,battleTextBox,sceneBorders,clearHud,font,sectionSpeed,prebuild,surround", "main: NPC rows, ITEMS, TRAINERS, POKEMON rows, then SPEED, then SURROUND")
  local trainerSets = {}
  for _, c in ipairs(mod.rows[8].choices) do trainerSets[#trainerSets + 1] = c[1] end
  eq(table.concat(trainerSets, ","), "DS,GAME BOY,GBC-ISH,OFF", "shipped: trainer sets DS, GAME BOY and GBC-ISH, then OFF")
  eq(mod.rows[8].default, "__off", "TRAINERS: OFF by default")
  local monSets = {}
  for _, c in ipairs(mod.rows[11].choices) do monSets[#monSets + 1] = c[1] end
  eq(table.concat(monSets, ","), "DS,GB EMERALD,GBC ANIM,GBC-ISH,OFF", "shipped: Pokémon sets DS, GB EMERALD, GBC ANIM and GBC-ISH, then OFF")
  package.loaded["src.core.game3.pokemon"] = nil
end


-- The FACETS screen (menu.lua, screen.lua) -Elvie
-- --------------------------------------------------
for _, version in ipairs({ "firered", "emerald" }) do
  fresh(version)
  local frlg = version == "firered"
  local Pokemon = { frontPic = function(sp) return { image = "pic" .. tostring(sp) } end, backPic = function() return nil end }
  package.loaded["src.core.game3.pokemon"] = Pokemon
  local layers = {}
  package.loaded["src.ui.game3.stack"] = {
    has = function(name) return layers[name] ~= nil end,
    push = function(name, s) layers[name] = s end,
    pop = function(name) layers[name] = nil end,
  }
  local mod = newMod(ROOT)
  local wraps = {}
  mod.hooks = { wrap = function(_, name, fn) wraps[name] = fn end }
  local f = assert(loadfile(ROOT .. "/main.lua"))
  f()(mod)
  local M = require("mods.facets.menu").current
  local tag = "screen (" .. version .. "): "
  local keys = {}
  for _, r in ipairs(M.allRows()) do keys[#keys + 1] = r.label end
  eq(table.concat(keys, ","), frlg and "PRESETS,NPCS,ITEMS,SIZE,TRAINERS,POKéMON,ANIMS,ANIMATION,YOUR SIDE,CREDITS" or "PRESETS,NPCS,ITEMS,SIZE,TRAINERS,POKéMON,ANIMATION,YOUR SIDE,CREDITS",
    tag .. "the running game's rows only")
  -- YOUR SIDE: one row here for both options -Elvie
  local side
  local function sideRow()
    for _, r in ipairs(M.allRows()) do if r.key == "backMons" then return r end end
  end
  side = sideRow()
  eq(side and side.valueLabel, "BACK", tag .. "YOUR SIDE starts BACK")
  local sets = {}
  local sideGame = { options = {}, mods = { events = { emit = function(_, _, c) sets[#sets + 1] = c.key .. "=" .. tostring(c.value) end } } }
  side.set(sideGame, "mirrored")
  eq(table.concat(sets, ","), "backMons=front,mirrorMons=on", tag .. "YOUR SIDE MIRRORED sets both options")
  sets = {}
  side.set(sideGame, "front")
  eq(table.concat(sets, ","), "backMons=front,mirrorMons=__off", tag .. "YOUR SIDE FRONT: front, not mirrored")
  sets = {}
  side.set(sideGame, "back")
  eq(table.concat(sets, ","), "backMons=back", tag .. "YOUR SIDE BACK: MIRROR FRONTS left as it was")
  mod.options:set("backMons", "front"); mod.options:set("mirrorMons", "on")
  eq(sideRow().valueLabel, "MIRRORED", tag .. "both options on show as MIRRORED")
  mod.options:set("mirrorMons", "__off")
  eq(sideRow().valueLabel, "FRONT", tag .. "...front alone as FRONT")
  mod.options:set("backMons", "back")
  local top = {}
  for _, r in ipairs(M.rows()) do top[#top + 1] = r.label end
  eq(table.concat(top, ","), "PRESETS,PEOPLE,POKéMON,BATTLE,MENUS,CREDITS", tag .. "the screen: PRESETS, its topics, CREDITS")
  local rows = M.allRows()
  eq(rows[1].key, "style", tag .. "STYLE first")
  eq(rows[1].valueLabel, "CUSTOM", tag .. "...CUSTOM with the settings mixed")
  eq(rows[2].key, frlg and "setFrlg" or "setRse", tag .. "NPCS is this family's SET")
  eq(rows[2].valueLabel, "COMMUNITY", tag .. "NPCS shows the set's label")
  eq(rows[3].valueLabel, "GAME", tag .. "ITEMS starts GAME")
  eq(rows[4].valueLabel, "MEDIUM", tag .. "ITEMS' SIZE starts MEDIUM")
  eq(rows[5].valueLabel, "OFF", tag .. "TRAINERS starts OFF")
  eq(rows[6].valueLabel, "OFF", tag .. "POKEMON starts OFF")

  -- START menu: PRISM above MODS, with FACETS and PERFORMANCE; OPTION
  -- menu: PRISM last -Elvie
  local items = wraps["ui.start_menu.items"](function()
    return { { id = "pokedex" }, { id = "mods" }, { id = "exit" } }
  end, {}, nil)
  eq(items[2].label .. "," .. items[3].id, "PRISM,mods", tag .. "PRISM goes above MODS")
  eq(items[2].id, "prism", tag .. "...as the shared PRISM item")
  eq(items[2].entries[1].label .. "," .. items[2].entries[2].label, "FACETS,PERFORMANCE", tag .. "...listing FACETS and PERFORMANCE")
  local orows = wraps["ui.options.rows"](function() return { { id = "text_speed" } } end, {}, nil)
  eq(orows[2].label, "PRISM", tag .. "PRISM on the OPTION menu")
  eq(items[2].entries[1].value(), "COMMUNITY", tag .. "FACETS shows the NPC set")
  eq(items[2].entries[2].value(), "OFF", tag .. "PERFORMANCE shows PREBUILD")

  -- Opening it and changing a row the way the mod settings screen does -Elvie
  local emitted = {}
  local game = { options = {}, mods = { events = { emit = function(_, name, change)
    emitted[#emitted + 1] = change
    mod.options:set(change.key, change.value)
  end } } }

  -- Sharing PRISM with another visuals mod (Emerald Lens), whichever
  -- hooks first -Elvie
  local lensOpened = 0
  local V = require("mods.facets.prism")
  local lensEntry = { id = "emerald_lens", label = "EMERALD LENS", short = "LENS", order = 10,
    value = function() return "KRIS" end, open = function() lensOpened = lensOpened + 1 end }
  local lensPicker = V.picker()
  local base = function() return { { id = "pokedex" }, { id = "mods" }, { id = "exit" } } end
  -- Lens hooked first (inner), Facets outer -Elvie
  local both = wraps["ui.start_menu.items"](function() return V.addStart(base(), lensEntry, lensPicker, {}) end, {}, nil)
  eq(#both, 4, tag .. "with Lens: still one item added")
  eq(both[2].label, "PRISM", tag .. "with Lens: the item is PRISM")
  eq(both[2].entries[1].label .. "," .. both[2].entries[2].label .. "," .. both[2].entries[3].label,
    "EMERALD LENS,FACETS,PERFORMANCE", tag .. "with Lens: all listed, by label")
  local fe = both[2].entries[2]
  eq(table.concat(fe.colour, ","), "130,60,170", tag .. "FACETS brings its gem colour (amethyst)")
  check(type(fe.draw) == "function", tag .. "...and its live preview for PRISM's corner")
  -- Facets inner, Lens outer -Elvie
  local other = V.addStart(wraps["ui.start_menu.items"](base, {}, nil), lensEntry, lensPicker, {})
  -- (SCREEN's rows are on FACETS' topics now, not an entry) -Elvie
  eq(#other .. ":" .. other[2].label .. ":" .. #other[2].entries, "4:PRISM:3", tag .. "with Lens the other way round: the same")
  local orBoth = wraps["ui.options.rows"](function() return V.addOption({ { id = "text_speed" } }, lensEntry, lensPicker, {}) end, {}, nil)
  eq(#orBoth .. ":" .. orBoth[2].label, "2:PRISM", tag .. "with Lens: one PRISM row on the OPTION menu")
  -- PRISM opens the list; A opens the picked mod's screen on top -Elvie
  both[2].onSelect(game)
  check(layers.prism ~= nil, tag .. "PRISM opens the list")
  local function pressV(key) layers.prism.handleInput({ wasPressed = function(_, k) return k == key end }) end
  pressV("a")
  eq(lensOpened, 1, tag .. "A on EMERALD LENS opens Lens's screen")
  pressV("down"); pressV("a")
  check(layers.facets ~= nil, tag .. "A on FACETS opens the FACETS screen")
  layers.facets.close()
  check(layers.prism ~= nil, tag .. "closing it comes back to the list")
  -- PERFORMANCE: its own screen, from the list -Elvie
  pressV("down"); pressV("a")
  check(layers.facets_performance ~= nil, tag .. "A on PERFORMANCE opens its screen")
  local P = layers.facets_performance
  local function pressP(key) P.handleInput({ wasPressed = function(_, k) return k == key end }) end
  local perfModel = require("mods.facets.prebuild")
  pressP("right")
  eq(game.options.modOptions.facets.prebuild, "on", tag .. "PERFORMANCE: right turns PREBUILD on")
  pressP("left")
  eq(game.options.modOptions.facets.prebuild, "__off", tag .. "PERFORMANCE: and off")
  pressP("down"); pressP("a")
  eq(game.options.modOptions.facets.prebuild, "on", tag .. "BUILD NOW turns PREBUILD on")
  check(perfModel.status().forcing, tag .. "BUILD NOW builds everything now")
  P.close()
  check(layers.prism ~= nil, tag .. "closing PERFORMANCE comes back to the list")
  pressV("b")
  check(layers.prism == nil, tag .. "B closes the list")
  items[2].onSelect(game)
  pressV("a")
  check(layers.facets ~= nil and layers.facets.isOpen(), tag .. "START > PRISM > FACETS opens the screen")
  layers.prism.close()
  emitted = {}
  mod.options:set("prebuild", "__off")
  local function press(key) layers.facets.handleInput({ wasPressed = function(_, k) return k == key end }) end
  press("down")
  eq(layers.facets.state().index, 2, tag .. "down picks the next row")
  press("down")
  press("a")
  check(layers.facets_pokemon ~= nil, tag .. "A on POKéMON opens its topic page")
  local TP = layers.facets_pokemon
  TP.handleInput({ wasPressed = function(_, k) return k == "right" end })
  eq(emitted[1] and emitted[1].key, "setMons", tag .. "right changes POKEMON")
  eq(emitted[1].value, "ds", tag .. "...to the next set")
  eq(game.options.modOptions.facets.setMons, "ds", tag .. "...saved with the options")
  TP.handleInput({ wasPressed = function(_, k) return k == "b" end })
  check(layers.facets_pokemon == nil and layers.facets ~= nil, tag .. "B on a topic page comes back to FACETS")
  press("up"); press("up")
  emitted = {}
  press("right")
  eq(emitted[1] and emitted[1].key .. "=" .. tostring(emitted[1].value), "style=original", tag .. "right on STYLE picks the next style")
  press("up")
  eq(layers.facets.state().index, #M.rows(), tag .. "up from the top wraps to CREDITS")
  press("a")
  check(layers.facets.state().credits ~= nil, tag .. "A on CREDITS opens the credits page")
  press("b")
  check(layers.facets.state().credits == nil, tag .. "B leaves the credits page")
  press("b")
  check(layers.facets == nil, tag .. "B closes the screen")
  mod.options:set("setMons", "__off")

  -- Preview lines and credits -Elvie
  eq(M.preview("npcs").lines[1].text:sub(1, 17), "Overworld sprites", tag .. "NPCS shows the set's credit")
  -- what a set needs imported, said first -Elvie
  local gbM = require("mods.facets.gb")
  local markers = {}
  package.loaded["src.import.CacheContract"] = { readMarker = function(g) return markers[g] end }
  gbM.resetImported()
  local npcKey = frlg and "setFrlg" or "setRse"
  mod.options:set(npcKey, "gbc")
  eq(M.preview("npcs").lines[1].text, "No Gen 1/2 game imported.", tag .. "GBC NPCs with no Gen 1/2 game: says so")
  check(M.preview("npcs").lines[1].red, tag .. "...in red")
  markers.yellow = "rom-cache-v17-yellow:x"
  gbM.resetImported()
  check(M.preview("npcs").lines[1].text ~= "No Gen 1/2 game imported.", tag .. "...not once one is")
  mod.options:set("setMons", "gbcish")
  eq(M.preview("mons").lines[1].text, "No Crystal imported.", tag .. "GBC-ISH with no Crystal or Emerald")
  eq(M.preview("mons").lines[2].text, "No Emerald imported.", tag .. "...and no Emerald")
  markers.emerald = "rom-cache-v17-emerald:x"
  gbM.resetImported()
  eq(M.preview("mons").lines[1].text, "No Crystal imported.", tag .. "GBC-ISH with Emerald but no Crystal")
  eq(M.preview("mons").lines[2].red, nil, tag .. "...and nothing about Emerald")
  markers.crystal = "rom-cache-v17-crystal8:x"
  gbM.resetImported()
  check(not M.preview("mons").lines[1].red, tag .. "GBC-ISH with both: just the credit")
  mod.options:set("setMons", "ds")
  check(not M.preview("mons").lines[1].red, tag .. "DS needs nothing imported")
  mod.options:set("setMons", "__off")
  mod.options:set(npcKey, "community")
  package.loaded["src.import.CacheContract"] = nil
  gbM.resetImported()
  eq(M.preview("mons").lines[1].text, "The game's own POKéMON.", tag .. "POKEMON OFF")
  if frlg then eq(M.preview("anims").lines[1].text, "FR/LG's still pictures.", tag .. "ANIMS OFF") end
  local heads = {}
  for _, e in ipairs(M.credits()) do if e.heading then heads[#heads + 1] = e.text end end
  local all = table.concat(heads, "|")
  check(all:find("NPCS: COMMUNITY", 1, true) and all:find("POKEMON: GBC", 1, true) and all:find("FACETS", 1, true),
    tag .. "credits: NPC sets, Pokémon sets, then Facets")
  check(not all:find("TEST FRAMES", 1, true), tag .. "credits: no test set")

  -- The preview draws an NPC through OwSprites and a Pokémon picture -Elvie
  local drawn = {}
  local saved = love.graphics.draw
  love.graphics.draw = function(img, ...) drawn[#drawn + 1] = img end
  M.draw(0)
  love.graphics.draw = saved
  local seen = table.concat((function() local t = {} for _, d in ipairs(drawn) do t[#t + 1] = tostring(type(d) == "table" and (d.path or d.data or "tbl") or d) end return t end)(), " ")
  check(seen:find("pic1", 1, true), tag .. "preview draws Bulbasaur's front first")
  check(#drawn == 2, tag .. "...and one NPC")
  package.loaded["src.core.game3.pokemon"] = nil
  package.loaded["src.ui.game3.stack"] = nil
end

-- Preview timing -Elvie
do
  local npcs = require("mods.facets.npcs")
  local who, frame, flip = npcs.walkAt(0, 3)
  eq(who .. ":" .. frame .. ":" .. tostring(flip), "1:0:false", "walk preview: the first NPC standing, facing down")
  who, frame, flip = npcs.walkAt(npcs.TURN_TIME * 3 + 0.01, 3)
  eq(tostring(flip), "true", "walk preview: the fourth facing is right (left, flipped)")
  who = npcs.walkAt(npcs.TURN_TIME * 4 + 0.01, 3)
  eq(who, 2, "walk preview: the next NPC after all four facings")
  local mons = require("mods.facets.mons")
  local cmds = { { frame = 0, duration = 2 }, { frame = 1, duration = 3 }, { op = "end" } }
  eq(mons.frameAt(cmds, 1) .. mons.frameAt(cmds, 2) .. mons.frameAt(cmds, 4) .. mons.frameAt(cmds, 5), "0110",
    "mon preview: frames by tick, then the base picture")
  local sp, fr = mons.showcaseAt(mons.SLOT_TIME + 0.5 + 3 / 60, function() return { [1] = cmds } end)
  eq(sp .. ":" .. fr, "4:1", "mon preview: Charmander second, playing its anim")
  sp, fr = mons.showcaseAt(0.1, nil)
  eq(sp .. ":" .. fr, "1:0", "mon preview: no animation data, the still picture")
end


-- The engine's folders, read from its own modules (MK301) -Elvie
do
  fresh("firered")
  package.loaded["src.core.game3.mon_anim_data"] = nil
  local gb = require("mods.facets.gb")
  gb.resetRoots()
  local roots = gb.roots()
  eq(roots.assets, "assets/generated/", "roots: the art folder, from AssetTransform")
  eq(roots.data, "data/generated/", "roots: the data folder, from MonAnimData")
  eq(roots.monData, "data/generated/gba/pokemon/", "roots: Gen 3's Pokémon data folder, from MonAnimData")
  eq(gb.path("assets", "sprites/x.png"), "assets/generated/sprites/x.png", "roots: a path under a folder")
  -- an engine that doesn't say: nothing is read -Elvie
  package.loaded["src.core.game3.mon_anim_data"] = {}
  gb.resetRoots()
  eq(gb.path("data", "palettes.lua"), nil, "roots: no data folder from the engine, no path")
  eq(gb.readAt(gb.path("data", "palettes.lua")), nil, "roots: ...and nothing read")
  package.loaded["src.core.game3.mon_anim_data"] = nil
  gb.resetRoots()
end


-- The GB filter (filter.lua) -Elvie
do
  fresh("firered")
  local Pipelines = require("src.render.Pipelines")
  local registered, wraps = {}, {}
  local mod = newMod(ROOT)
  mod.content = { render_pipelines = { register = function(_, id, def) registered[id] = def end } }
  mod.hooks = { wrap = function(_, name, fn) wraps[name] = fn end }
  local rows = {}
  local filter = require("mods.facets.filter")
  local start = filter.init(mod, rows)
  check(start ~= nil, "filter: init returns a start function")
  local def = registered[filter.ID]
  check(def and type(def.present) == "function", "filter: registered as a render pipeline with a present pass")
  check(type(wraps["render.compose"]) == "function", "filter: wraps render.compose for MAP")
  local keys = {}
  for _, r in ipairs(rows) do keys[#keys + 1] = r.key .. "=" .. tostring(r.default) end
  eq(table.concat(keys, ","), "sectionScreen=_,filter=off,filterOn=screen,dots=off,shades=4,paper=off,paperDetail=full,paperPrecache=off", "filter: SCREEN rows and defaults")
  local looks = {}
  for _, c in ipairs(rows[2].choices) do looks[#looks + 1] = c[1] end
  eq(table.concat(looks, ","), "OFF,GRAY,GREEN,YELLOW,GOLD,CRYSTAL,RUBY,SAPPHIRE,EMERALD,GBC", "filter: the looks")
  for _, k in ipairs({ "gray", "green", "ruby", "sapphire", "emerald" }) do
    check(filter.SHADES[k] and #filter.SHADES[k] == 4, "filter: " .. k .. " has four shades, lightest first")
  end
  mod.options:define(rows)
  Pipelines.install({ render_pipelines = { [filter.ID] = def } })
  start()
  eq(Pipelines.level(filter.ID), 0, "filter: all off, the pipeline is off")
  local game = { options = {} }
  mod.game = game
  mod.options:set("filter", "green")
  eq(Pipelines.level(filter.ID), 1, "filter: GREEN on the screen turns the pipeline on")
  eq(game.options.pipelines and game.options.pipelines[filter.ID], 1, "filter: ...kept with the game's options")
  mod.options:set("filterOn", "map")
  eq(Pipelines.level(filter.ID), 0, "filter: MAP only, no whole-screen pass")
  mod.options:set("dots", "on")
  eq(Pipelines.level(filter.ID), 1, "filter: DOTS needs the whole-screen pass")
  -- a load restores levels from the options; game.ready sets it again -Elvie
  Pipelines.applyOptions({})
  mod.fire("game.ready")
  eq(Pipelines.level(filter.ID), 1, "filter: game.ready sets the level again")
  -- the game's own GB FILTER row moves FILTER and DOTS with it, so OFF
  -- there lasts past the next load -Elvie
  mod.options:set("filterOn", "screen")
  Pipelines.cycle(filter.ID, 1)
  eq(Pipelines.level(filter.ID), 0, "filter: the game's GB FILTER row turns the pass off")
  eq(mod.options:get("filter") .. "," .. mod.options:get("dots"), "off,off", "filter: ...and FILTER and DOTS with it")
  Pipelines.applyOptions({ pipelines = { [filter.ID] = 0 } })
  mod.fire("save.loaded")
  eq(Pipelines.level(filter.ID), 0, "filter: ...so the next load leaves it off")
  Pipelines.cycle(filter.ID, 1)
  eq(mod.options:get("filter"), "green", "filter: ON there brings back the last look")
  eq(Pipelines.level(filter.ID), 1, "filter: ...and the pass")
  -- no shader support (headless): the frame goes through untouched -Elvie
  local frame = { getDimensions = function() return 240, 160 end }
  eq(def.present(frame, {}), frame, "filter: no shader, the frame itself")
  -- render.compose always carries on to the engine's own composite -Elvie
  -- the dot grid: the engine's scale is already screen pixels; only the
  -- origin (LÖVE units) takes the DPI -Elvie
  local cell, origin = filter.gridFor({ scale = 6, dpiX = 2, dpiY = 2, ox = 10, oy = 4, worldActive = true })
  eq(cell[1] .. "x" .. cell[2] .. ":" .. origin[1] .. "," .. origin[2], "6x6:20,8", "filter: on a 2x screen, a 6-pixel grid from (20, 8)")
  cell = filter.gridFor({ scale = 4, ox = 0, oy = 0 })
  eq(cell[1] .. "x" .. cell[2], "4x4", "filter: 1x screen, the scale itself")
  -- a GBA game stretched more down than across (a phone held upright):
  -- the grid's rows its own height, Sy, in screen pixels -Elvie
  cell = filter.gridFor({ scale = 7.5, Sx = 3.75, Sy = 7.9, dpiX = 2, dpiY = 2, ox = 0, oy = 0, worldActive = true })
  eq(cell[1] .. "x" .. cell[2], "7.5x15.8", "filter: a game stretched upright, its rows their own height")
  local rects = { Up = 6.75, uox = 3, uoy = 1 }
  cell, origin = filter.gridFor({ scale = 6, dpiX = 2, ox = 10, oy = 4, worldActive = false,
    renderer = { frameRects = function() return rects end } })
  eq(cell[1] .. "x" .. cell[2] .. ":" .. origin[1] .. "," .. origin[2], "6.75x6.75:6,2", "filter: a battle filling the screen uses the UI's scale and origin")
  local carried = wraps["render.compose"](function() return "next" end, {}, { worldActive = true, scale = 3, ox = 10, oy = 4 })
  eq(carried, "next", "filter: render.compose hands on to the composite")
  check(filter.screenOn("off", "screen", "off") == false and filter.screenOn("gbc", "screen", "off") == true
    and filter.screenOn("gbc", "map", "off") == false, "filter: whole-screen pass only when it has work")
  check(filter.screenOn("off", "screen", "off", "4", "mint") == true and filter.screenOn("off", "screen", "off", "4", "off") == false,
    "filter: PAPER runs the whole-screen pass on its own")
  for _, c in ipairs(filter.PAPERS) do
    check(c[2] == "off" or filter.PAPER[c[2]] ~= nil, "filter: PAPER " .. c[1] .. " has a colour")
  end
  eq(select(5, filter.settings(function(k) return k == "paper" and "lilac" or nil end)), "lilac", "filter: PAPER setting read")
  eq(select(5, filter.settings(function(k) return k == "paper" and "plaid" or nil end)), "off", "filter: unknown PAPER is white")
  for _, v in ipairs({ "dark", "wine", "navy", "forest", "plum", "cocoa", "olive", "rust" }) do
    check(filter.isDark(v) and filter.PAPER[v] ~= nil, "filter: PAPER " .. v .. " is a dark paper")
  end
  check(not filter.isDark("mint") and not filter.isDark("off"), "filter: the light papers aren't dark")
  -- GAME WOOD's papers: each box's own colour, dark where its letters
  -- are white -Elvie
  do
    local f = io.open("assets/windows/gamewood/meta.json", "rb")
    local meta = f and require("mods.facets.npcs").decodeJson(f:read("*a"))
    if f then f:close() end
    check(meta and #meta.styles == 16, "paper: GAME WOOD's sixteen read")
    for _, st in ipairs(meta and meta.styles or {}) do
      local key = st.name:gsub(" WOOD$", ""):lower():gsub(" ", "_")
      local c, fc = filter.PAPER[key], st.fill
      check(c and c[1] == fc[1] and c[2] == fc[2] and c[3] == fc[3], "paper: " .. key .. " matches its wood")
      local dark = (0.299 * fc[1] + 0.587 * fc[2] + 0.114 * fc[3]) / 255 < 0.35
      eq(filter.isDark(key), dark, "paper: " .. key .. (dark and " is dark" or " is light"))
    end
  end
  local look, where, dots = filter.settings(function(k) return ({ filter = "bogus", filterOn = "map", dots = "on" })[k] end)
  eq(look .. where .. dots, "offmapon", "filter: an unknown value is OFF")
  local _, _, _, steps = filter.settings(function(k) return ({ shades = "16" })[k] end)
  eq(steps, "16", "filter: 16 shades")
  _, _, _, steps = filter.settings(function(k) return ({ shades = "12" })[k] end)
  eq(steps, "4", "filter: an unknown shade count is 4")
  -- no render pipelines in the engine: nothing added -Elvie
  local bare = newMod(ROOT)
  local none = {}
  check(filter.init(bare, none) == nil and #none == 0, "filter: no pipelines, no rows")
end

-- Trainer battle pictures (foes.lua) -Elvie
-- --------------------------------------------------
do
  fresh("firered")
  local T = require("mods.facets.foes")
  eq(T.normal("TRAINER_PIC_RS_YOUNGSTER"), "YOUNGSTER", "trainers: FR/LG's RS_ pictures share Gen 3's names")
  eq(T.normal("TRAINER_PIC_RS_BRENDAN_1"), "RS_BRENDAN_1", "trainers: ...but the player's keep theirs")
  local pals = T.parsePalettes(table.concat({ "return {", "  trainers = {", "    YOUNGSTER = {",
    "      {", "        200,", "        100,", "        50,", "      },", "      {", "        20,", "        30,", "        40,", "      },",
    "    },", "  },", "}" }, "\n"))
  eq(pals and table.concat(pals.YOUNGSTER[1], ",") .. "/" .. table.concat(pals.YOUNGSTER[2], ","), "200,100,50/20,30,40",
    "trainers: Crystal's two colours per trainer")
  -- a Crystal-style trainer: white all round, a black box from (20, 20) to
  -- the bottom edge, grey 170 inside, one white pixel enclosed -Elvie
  local function trainerSprite()
    local d = pixelData(56, 56)
    for y = 0, 55 do for x = 0, 55 do
      local edge = x == 20 or x == 35 or y == 20
      local inside = x > 20 and x < 35 and y > 20
      if edge and x >= 20 and x <= 35 and y >= 20 then d:setPixel(x, y, 0, 0, 0, 1)
      elseif inside then d:setPixel(x, y, 170 / 255, 170 / 255, 170 / 255, 1)
      else d:setPixel(x, y, 1, 1, 1, 1) end
    end end
    d:setPixel(27, 40, 1, 1, 1, 1)
    return d
  end
  local out = T.outside(trainerSprite())
  check(out[0] and out[55 * 56 + 2], "trainers: the white round the trainer is outside")
  check(not out[40 * 56 + 27], "trainers: enclosed white is the trainer's")
  check(not out[55 * 56 + 27], "trainers: the bottom edge isn't flooded from")
  local function rgbaWith(points)
    local px = {}
    for i = 1, 64 * 64 do px[i] = "\0\0\0\0" end
    for _, p in ipairs(points) do px[p[2] * 64 + p[1] + 1] = string.char(p[3], p[4], p[5], 255) end
    return table.concat(px)
  end
  eq(T.bottomOf(rgbaWith({ { 30, 60, 1, 2, 3 } })), 61, "trainers: the game's picture ends on row 60")
  eq(T.bottomOf(nil), 64, "trainers: no picture, the frame's bottom")

  GB_FILES["crystal/assets/generated/battle/trainers/youngster.png"] = trainerSprite
  GB_TEXT["crystal/data/generated/palettes.lua"] = table.concat({ "return {", "  trainers = {", "    YOUNGSTER = {",
    "      {", "        200,", "        100,", "        50,", "      },", "      {", "        20,", "        30,", "        40,", "      },",
    "    },", "  },", "}" }, "\n")
  local R = "x/trainers/front/"
  GB_TEXT["firered/" .. R .. "82.rgba"] = rgbaWith({ { 30, 60, 1, 2, 3 } })
  -- Archie: red, blue and dark pixels, for the Game Boy build -Elvie
  GB_TEXT["firered/" .. R .. "0.rgba"] = rgbaWith({ { 10, 50, 250, 10, 10 }, { 11, 50, 10, 10, 250 }, { 12, 50, 5, 5, 5 },
    { 13, 50, 240, 240, 240 } })
  local TP = { _front = {} }
  function TP.front(id)
    local n = tonumber(id)
    TP._front[n] = TP._front[n] or { image = "vanilla" .. n, w = 64, h = 64 }
    return TP._front[n]
  end
  package.loaded["src.core.game3.trainer_pic"] = TP
  local mod = newMod(ROOT)
  local rows = {}
  local start = T.init(mod, rows)
  mod.options:define(rows)
  start()
  eq(rows[2].key .. ":" .. rows[2].default, "setTrainers:__off", "trainers: SET row, OFF by default")
  eq(TP.front(82).image, "vanilla82", "trainers: OFF, the game's own")
  eq(T.nameOf(82), "YOUNGSTER", "trainers: picture names from the game")
  mod.options:set("setTrainers", "gbcish")
  local y = TP.front(82)
  check(y.imageData, "trainers: GBC-ISH's Youngster is Crystal's")
  local function at(x, yy)
    local r, g, b, a = y.imageData:getPixel(x, yy)
    return ("%d,%d,%d,%s"):format(math.floor(r * 255 + .5), math.floor(g * 255 + .5), math.floor(b * 255 + .5), tostring(a))
  end
  -- 56 wide, centred: x + 4; lowest row 55 on row 60: y + 5 -Elvie
  eq(at(24, 60), "0,0,0,1", "trainers: black stays black, standing on the game's own bottom row")
  eq(at(30, 50), "200,100,50,1", "trainers: grey 170 is Crystal's first colour for the Youngster")
  eq(at(31, 45), "255,255,255,1", "trainers: enclosed white stays white")
  local _, _, _, oa = y.imageData:getPixel(4, 5)
  eq(oa, 0, "trainers: the white outside is see-through")
  eq(TP.front(82), y, "trainers: kept")
  -- a GBC-ISH file of its own (eli76's Archie) beats making one -Elvie
  local gArchie = TP.front(0)
  local ar, ag, ab, aa = gArchie.imageData:getPixel(36, 50) -- 56 wide: x + 4, on Archie's row 50 -Elvie
  eq(("%d,%d,%d,%s"):format(ar * 255, ag * 255, ab * 255, tostring(aa)), "0,0,255,1", "trainers: GBC-ISH's own Archie")
  for _, n in ipairs({ "LEADER_ROXANNE", "LEADER_TATE_AND_LIZA", "CHAMPION_WALLACE", "CHAMPION_STEVEN", "ELITE_FOUR_DRAKE",
    "PALACE_MAVEN_SPENSER", "SALON_MAIDEN_ANABEL", "MAGMA_LEADER_MAXIE", "MAGMA_GRUNT_M", "AQUA_GRUNT_M",
    "BATTLE_GIRL", "POKEMON_BREEDER", "RUNNING_TRIATHLETE_F", "TUBER_M", "CUE_BALL", "TAMER" }) do
    check(lfs.attributes(ROOT .. "/assets/trainers/gbcish/" .. n .. ".png"), "trainers: GBC-ISH ships " .. n)
  end
  -- the Brains' GBC overworld strips (sirwhibbles'): six 16x16 frames -Elvie
  for _, n in ipairs({ "ANABEL", "BRANDON", "GRETA", "LUCY", "NOLAND", "SPENSER", "TUCKER" }) do
    local w, h = pngSize(ROOT .. "/assets/npcs/gbc/strips/" .. n .. ".png")
    eq(w .. "x" .. h, "16x96", "gbc: " .. n .. "'s strip, six frames")
  end
  eq(TP.front(135).image, "vanilla135", "trainers: the player (RED) is left to Emerald Lens")
  -- another mod (Emerald Lens) swapped the rival: it stays -Elvie
  local lensRival = { image = "lens-rival", w = 64, h = 64 }
  local inner = TP.front
  local wrapped = TP.front
  TP.front = function(id) if tonumber(id) == 106 then TP._front[106] = TP._front[106] or { image = "vanilla106" }; return lensRival end return inner(id) end
  -- Facets' wrapper sits over Lens's here: re-run start so it wraps this -Elvie
  package.loaded["src.core.game3.trainer_pic"] = TP
  local rows2 = {}
  local start2 = T.init(mod, rows2)
  start2()
  eq(TP.front(106), lensRival, "trainers: a picture another mod swapped stays theirs")
  TP.front = wrapped
  mod.options:set("setTrainers", "gameboy")
  local archie = TP.front(0)
  check(archie.imageData and archie.image ~= "vanilla0", "trainers: GAME BOY makes Archie from the game's own")
  local seen = {}
  for xx = 10, 13 do
    local r, g, b, a = archie.imageData:getPixel(xx, 50)
    if a > 0 then seen[#seen + 1] = ("%d,%d,%d"):format(math.floor(r * 255 + .5), math.floor(g * 255 + .5), math.floor(b * 255 + .5)) end
  end
  eq(#seen, 4, "trainers: ...every drawn pixel kept, in place")
  eq(TP.front(5).image, "vanilla5", "trainers: no picture to build from: the game's own")
  -- DS: the set's own pictures, by name; what it lacks stays the game's -Elvie
  mod.options:set("setTrainers", "ds")
  local dsY = TP.front(82)
  check(dsY.imageData and dsY.image ~= "vanilla82", "trainers: DS has its own Youngster")
  local r, g, b, a = dsY.imageData:getPixel(32, 60)
  eq(("%d,%d,%d,%s"):format(r * 255, g * 255, b * 255, tostring(a)), "0,0,255,1", "trainers: ...standing on the game's own bottom row")
  check(TP.front(132).image ~= "vanilla132", "trainers: DS has its own Oak")
  check(TP.front(116).image ~= "vanilla116", "trainers: DS has its own Brock")
  for _, n in ipairs({ "YOUNGSTER", "LASS", "HIKER", "ROCKET_GRUNT_M", "LEADER_GIOVANNI", "AQUA_GRUNT_M", "COOL_COUPLE",
    "LEADER_TATE_AND_LIZA", "OLD_COUPLE", "ELITE_FOUR_LANCE", "CHAMPION_RIVAL", "PIKE_QUEEN_LUCY",
    "PROFESSOR_OAK", "PALACE_MAVEN_SPENSER" }) do
    check(lfs.attributes(ROOT .. "/assets/trainers/ds/" .. n .. ".png"), "trainers: DS ships " .. n)
  end
  local runner = require("mods.facets.prebuild").runner(nil)
  runner.reach("start")
  eq(runner.total, 148, "trainers: PREBUILD lists every FR/LG trainer picture")
  require("mods.facets.prebuild").reset()
  package.loaded["src.core.game3.trainer_pic"] = nil
end

-- foes.lua: Ruby and Sapphire's trainer names find the sets' pictures -Elvie
do
  local F = require("mods.facets.foes")
  eq(F.normal("TRAINER_PIC_ARCHIE"), "AQUA_LEADER_ARCHIE", "trainers: R/S's ARCHIE is Emerald's AQUA_LEADER_ARCHIE")
  eq(F.normal("TRAINER_PIC_WALLACE"), "LEADER_WALLACE", "trainers: R/S's Wallace is the gym leader")
  eq(F.normal("TRAINER_PIC_COOL_TRAINER_F"), "COOLTRAINER_F", "trainers: R/S's COOL_TRAINER_F")
  eq(F.normal("TRAINER_PIC_RS_MAY_1"), "RS_MAY_1", "trainers: the player's own stay as they are")
  for _, set in ipairs({ "ds" }) do
    for rs, name in pairs(F.RS_NAMES) do
      check(lfs.attributes(ROOT .. "/assets/trainers/" .. set .. "/" .. name .. ".png"), "trainers: " .. set .. " has R/S's " .. rs)
    end
  end
end

-- gbui.lua: Crystal's windows, HP boxes and white battle background -Elvie
-- --------------------------------------------------
do
  local G = require("mods.facets.gbui")
  local function boxes(b) local t = {} for _, x in ipairs(b) do t[#t + 1] = x[1] .. ":" .. x[2] end return table.concat(t, " ") end
  eq(boxes(G.panelBoxes("none")), "0:30", "gbc ui: the message box is the whole row")
  eq(boxes(G.panelBoxes("menu")), "0:15 15:15", "gbc ui: FR/LG's menu, two halves")
  eq(boxes(G.panelBoxes("moves")), "0:20 20:10", "gbc ui: the move list and PP box")
  eq(boxes(G.panelBoxes("menu", { { 18, 15, 11, 4 } })), "0:17 17:13", "gbc ui: R/S's menu, from its own frame")
  eq(G.hpPixels(23, 37), 29, "gbc ui: HP bar pixels, Gen 2's maths")
  eq(G.hpPixels(1, 500), 1, "gbc ui: alive is never an empty bar")
  eq(G.hpPixels(0, 37), 0, "gbc ui: fainted is empty")
  eq(G.hpColour(24) .. G.hpColour(23) .. G.hpColour(10) .. G.hpColour(9), "greenyellowyellowred", "gbc ui: bar colour by pixels, as GetHPPal")
  local bars = G.parseBars(table.concat({ "return {", "  expBar = {", "    {", "      1,", "      2,", "      3,", "    },",
    "    {", "      4,", "      5,", "      6,", "    },", "  },", "  hpBar = {",
    "    green = {", "      {", "        10,", "        11,", "        12,", "      },", "      {", "        13,", "        14,", "        15,", "      },", "    },",
    "    yellow = {", "      {", "        20,", "        21,", "        22,", "      },", "      {", "        23,", "        24,", "        25,", "      },", "    },",
    "    red = {", "      {", "        30,", "        31,", "        32,", "      },", "      {", "        33,", "        34,", "        35,", "      },", "    },",
    "  },", "}" }, "\n"))
  eq(bars and (bars.exp[2][3] .. "," .. bars.green[1][1] .. "," .. bars.red[2][3]), "6,10,35", "gbc ui: HP and EXP bar colours from palettes.lua")
  eq(G.lightText({ fg = { 1, 1, 1, 1 } }), true, "gbc ui: white battle text is swapped")
  eq(G.lightText({ fg = { 0.3, 0.3, 0.3, 1 } }), false, "gbc ui: dark text is left alone")

  -- window sets from assets/windows, after Crystal's eight -Elvie
  local wmod = newMod(ROOT)
  local list = G.loadSets(wmod)
  check(G.SETS.tito, "gbc ui: Tito Seich's window set is found")
  eq(G.WINDOWS[2][1] .. "," .. G.WINDOWS[9][1], "GBC 1,GBC 8", "gbc ui: Crystal's frames first")
  local seen, frames = {}, {}
  for _, c in ipairs(G.TEXTBOX) do seen[c[2]] = c[1] end
  for _, c in ipairs(G.WINDOWS) do frames[c[2]] = c[1] end
  eq(seen["tito:1"], "TITO CHECKERED", "gbc ui: a set's text boxes by name")
  eq(seen["tito:10"], "TITO WOODY", "gbc ui: ...all ten")
  eq(frames["tito:1"], nil, "gbc ui: TITO has no frames, so it's not a WINDOWS choice")
  eq(frames["libertytwins:1"] .. "," .. frames["libertytwins:10"], "LIBERTY 1,LIBERTY 10", "gbc ui: LIBERTY's ten frames are WINDOWS")
  eq(seen["libertytwins:1"], "LIBERTY", "gbc ui: its one text box is just LIBERTY")
  eq(seen["libertytwins:2"], nil, "gbc ui: ...listed once")
  eq(G.TEXTBOX[1][2] .. "," .. G.TEXTBOX[2][2] .. "," .. G.TEXTBOX[3][1], "match,game,GBC 1", "gbc ui: TEXT BOX starts MATCH, GAME, Crystal's")
  -- TEXT BOX: MATCH follows WINDOWS; its own choice wins -Elvie
  local function tv(frame, text) return G.textValue(function(k) if k == "gbcFrame" then return frame elseif k == "gbcTextBox" then return text end end) end
  eq(tv("3", nil), "3", "gbc ui: MATCH takes Crystal's frame for the text box")
  eq(tv("libertytwins:4", "match"), "libertytwins:4", "gbc ui: MATCH takes a set's text box")
  eq(tv("3", "tito:2"), "tito:2", "gbc ui: TEXT BOX on its own")
  eq(tv("libertytwins:4", "game"), "game", "gbc ui: LIBERTY frames, the game's text box")
  eq(tv("game", "nope:1"), "game", "gbc ui: an unknown TEXT BOX is MATCH")
  local st = G.style("tito:10")
  eq(st and st.dialogue, "dialogue_woody.png", "gbc ui: a style's dialogue box")
  eq(st and table.concat(st.fill, ","), "248,200,120", "gbc ui: ...filled with its colour 1")
  eq(G.settings(function(k) return k == "gbcFrame" and "libertytwins:3" or nil end), "libertytwins:3", "gbc ui: a set's style is a WINDOWS value")
  eq(G.settings(function(k) return k == "gbcFrame" and "tito:3" or nil end), "game",
    "gbc ui: ...but one with no frame (TITO's, from before TEXT BOX) is the game's")
  eq(G.settings(function(k) return k == "gbcFrame" and "nope:3" or nil end), "game", "gbc ui: an unknown one is GAME")
  check(G.SETS.libertytwins, "gbc ui: LibertyTwins' window set is found")
  eq(frames["libertytwins:1"] .. "," .. frames["libertytwins:10"], "LIBERTY 1,LIBERTY 10", "gbc ui: LIBERTY's ten frames")
  for _, key in ipairs({ "tito", "libertytwins" }) do
    for _, style in ipairs(G.SETS[key].styles) do
      for _, kind in ipairs({ "frame", "dialogue", "sign" }) do
        if style[kind] then check(lfs.attributes(ROOT .. "/assets/windows/" .. key .. "/" .. style[kind]), "gbc ui: " .. key .. " ships " .. style[kind]) end
      end
    end
  end

  -- battle background sets, after GAME and WHITE -Elvie
  G.loadBgSets(wmod)
  local bset = G.BG_SETS.scenery
  check(bset, "gbc ui: the SCENERY battle backgrounds are found")
  eq(G.BG[3] and (G.BG[3][1] .. "," .. G.BG[3][2]), "COLORS,colours", "gbc ui: COLORS after WHITE")
  eq(G.BG[4] and (G.BG[4][1] .. "," .. G.BG[4][2]), "SCENERY,scenery", "gbc ui: ...as a BATTLE BG choice")
  eq(bset and (bset.keys.cave .. "," .. bset.keys.champion .. "," .. bset.keys.leader), "cave,space,gym", "gbc ui: the games' backgrounds map to scenes")
  local n = 0
  for name, file in pairs(bset and bset.scenes or {}) do
    n = n + 1
    check(lfs.attributes(ROOT .. "/assets/battlebg/scenery/" .. file), "gbc ui: SCENERY ships " .. file)
  end
  eq(n, 20, "gbc ui: ...all twenty scenes")
  for _, name in ipairs({ "grass", "sea", "beach", "desert" }) do
    check(lfs.attributes(ROOT .. "/assets/battlebg/scenery/" .. name .. ".sky.png"), "scene time: " .. name .. " has a sky map")
  end
  for key, scene in pairs(bset and bset.keys or {}) do check(bset.scenes[scene], "gbc ui: " .. key .. " has a scene") end
  eq(select(3, G.settings(function(k) return k == "gbcBattleBg" and "scenery" or nil end)), "scenery", "gbc ui: a set is a BATTLE BG value")

  -- battle box sets, after GAME and GBC -Elvie
  G.loadUiSets(wmod)
  eq(G.HUD[1][2] .. "," .. G.HUD[2][2], "game,gbc", "gbc ui: GAME and GBC first in BATTLE UI")
  local hudSeen = {}
  for _, c in ipairs(G.HUD) do hudSeen[c[2]] = c[1] end
  for key, label in pairs({ xy = "XY", gaia = "GAIA", texbox = "TEX BOX", plain = "PLAIN", zeke_blue = "ZEKE BLUE", zeke_green = "ZEKE GREEN", b2w2 = "B2W2", dp = "DP", platinum = "PLATINUM", hgss = "HGSS", bw = "BW", b2w2_black = "B2W2 BLACK", b2w2_white = "B2W2 WHITE" }) do
    eq(hudSeen[key], label, "gbc ui: the " .. label .. " battle boxes are a choice")
  end
  for key, set in pairs(G.UI_SETS) do
    for name, file in pairs(set.images) do
      check(lfs.attributes(ROOT .. "/assets/battleui/" .. key .. "/" .. file), "gbc ui: " .. key .. " ships " .. file)
    end
    check(type(set.credit) == "table" and type(set.credit[1]) == "string", "gbc ui: " .. key .. " has a credit")
    for name, p in pairs(set.palettes) do
      eq(#p.from .. "," .. #p.to, "16,16", "gbc ui: " .. key .. "'s " .. name .. " palette is a whole palette")
    end
  end
  eq(G.UI_SETS.xy and #G.UI_SETS.xy.textboxKeep > 0, true, "gbc ui: XY's text box keeps the game's menus")
  eq(select(2, G.settings(function(k) return k == "gbcHud" and "xy" or nil end)), "xy", "gbc ui: a set is a BATTLE UI value")
  eq(select(2, G.settings(function(k) return k == "gbcHud" and "nope" or nil end)), "game", "gbc ui: ...an unknown one is GAME")
  local cmap = G.colourMap({ 0, 31, 31, 992, 5 }, { 1, 31744, 32767, 992, 5 })
  eq(cmap[0], nil, "gbc ui: see-through isn't recoloured")
  eq(cmap[31] and (cmap[31][1] + cmap[31][2] == 0 and cmap[31][3] == 1), true, "gbc ui: a colour maps to the set's")
  eq(cmap[992], nil, "gbc ui: unchanged colours are left out")
  local hit = G.mapColour(cmap, 1, 0, 0)
  eq(hit and hit[3], 1, "gbc ui: the game's red finds its new colour")
  eq(G.mapColour(cmap, 0, 1, 0), nil, "gbc ui: ...others are left alone")
  -- another game's palette: only what the set changed from FireRed's moves -Elvie
  local other = G.colourMap({ 0, 31, 992, 5 }, { 0, 31744, 31775, 5 }, nil, { 0, 31, 31775, 5 })
  eq(other[31] and other[31][3], 1, "gbc ui: a colour the set changed moves on another game")
  eq(other[992], nil, "gbc ui: ...one it kept from FireRed doesn't take FireRed's")

  -- the wraps: off, and on without a Gen 2 game, both draw the game's own -Elvie
  local drawn = {}
  local Chrome = { stdFrame = function() drawn[#drawn + 1] = "std" end, dialogueFrame = function() drawn[#drawn + 1] = "dlg" end }
  local BC = { drawPanel = function(m) drawn[#drawn + 1] = "panel:" .. tostring(m) end,
    drawEnemyBox = function() drawn[#drawn + 1] = "ebox" end }
  local Bg = { draw = function() drawn[#drawn + 1] = "bg"; return true end }
  local saved = {}
  for name, m in pairs({ ["src.ui.game3.chrome"] = Chrome, ["src.ui.game3.battle_chrome"] = BC, ["src.core.game3.battle.bg"] = Bg }) do
    saved[name] = package.loaded[name]; package.loaded[name] = m
  end
  package.loaded["mods.facets.gb"] = nil
  local mod = newMod(ROOT)
  local rows = {}
  local start = G.init(mod, rows, nil)
  mod.options:define(rows)
  eq(rows[1].key .. "," .. rows[2].key .. "," .. rows[3].key .. "," .. rows[4].key, "sectionScreen,gbcFrame,gbcTextBox,gbcHud",
    "gbc ui: rows under a SCREEN heading of their own when the filter isn't there")
  eq(rows[2].default .. "," .. rows[3].default .. "," .. rows[4].default .. "," .. rows[5].default, "game,match,game,game", "gbc ui: all the game's own by default, TEXT BOX matching")
  start()
  Chrome.stdFrame(1, 1, 4, 2); Chrome.dialogueFrame(); BC.drawPanel("menu"); BC.drawEnemyBox(0, 0); Bg.draw()
  eq(table.concat(drawn, ","), "std,dlg,panel:menu,ebox,bg", "gbc ui: GAME draws the game's own")
  drawn = {}
  mod.options:set("gbcFrame", "3"); mod.options:set("gbcHud", "gbc")
  Chrome.stdFrame(1, 1, 4, 2); BC.drawPanel("none"); BC.drawEnemyBox(0, 0)
  eq(table.concat(drawn, ","), "std,panel:none,ebox", "gbc ui: no Gen 2 game imported: still the game's own")
  drawn = {}
  local filled = {}
  local LG = love.graphics
  local savedRect, savedSet = LG.rectangle, LG.setColor
  LG.rectangle = function(mode, x, y, w, h) filled[#filled + 1] = mode .. ":" .. x .. "," .. y .. "," .. w .. "," .. h end
  LG.setColor = LG.setColor or function() end
  mod.options:set("gbcBattleBg", "white")
  eq(Bg.draw(), true, "gbc ui: WHITE draws the battle background itself")
  eq(table.concat(filled, ";") .. "|" .. table.concat(drawn, ","), "fill:0,0,240,160|", "gbc ui: ...plain white, not the scenery")
  LG.rectangle, LG.setColor = savedRect, savedSet
  for name, m in pairs(saved) do package.loaded[name] = m end
end

-- mons.lua: SPRITE SWAPPER's shared settings -Elvie
do
  local M = require("mods.facets.mons")
  local ex = { spritepack = "FACETS DS", backspritescale = 1 }
  local smod = { find = function(id) return id == "ST_SPRITESWAPPER" and { exports = ex } or nil end }
  eq(M.packName(smod), "FACETS DS", "swapper: the pack picked in SPRITE SWAPPER")
  ex.spritepack = ""
  eq(M.packName(smod), nil, "swapper: none picked")
  eq(M.packName({ find = function() return nil end }), nil, "swapper: not installed")
  eq(M.packName({}), nil, "swapper: no mod.find")
end

-- achievements.lua: the looks, and a stand-in Recomp Achievements -Elvie
-- --------------------------------------------------
do
  local A = require("mods.facets.achievements")
  local ids = {}
  for _, d in ipairs(A.LIST) do
    check(#d.title <= 32, "achievements: " .. d.id .. "'s title fits (32)")
    check(#d.description <= 160, "achievements: " .. d.id .. "'s description fits (160)")
    check(d.id:match("^[a-z0-9_%-]+$") and #d.id <= 48, "achievements: " .. d.id .. " is a valid id")
    check(not ids[d.id], "achievements: " .. d.id .. " is unique")
    ids[d.id] = true
  end
  local gbc = { npcs = "gbc", trainers = "gbcish", mons = "gbc_anim", frame = "4", hud = "gbc", bg = "white",
    look = "off", where = "screen", dots = "off", shades = "4", side = "back", gen2 = true }
  eq(A.isGbc(gbc), true, "achievements: the full GBC look")
  local noGen2 = {}
  for k, v in pairs(gbc) do noGen2[k] = v end
  noGen2.gen2 = false
  eq(A.isGbc(noGen2), false, "achievements: ...but not without a Gen 2 game to draw it")
  local scenery = {}
  for k, v in pairs(gbc) do scenery[k] = v end
  scenery.bg = "scenery"
  eq(A.isGbc(scenery), false, "achievements: ...and not with SCENERY behind it")
  local ds = { npcs = "community", trainers = "ds", mons = "ds", frame = "game", hud = "b2w2_black", bg = "scenery",
    look = "off", where = "screen", dots = "off", shades = "4", side = "front", gen2 = false }
  eq(A.isModern(ds), true, "achievements: a Gen 4+ look")
  ds.hud = "gaia"
  eq(A.isModern(ds), false, "achievements: ...not with Gaia's boxes")
  ds.hud = "xy"
  local e = A.earned(ds, "trainer", "beach")
  eq((e.ids.to_the_future and "y" or "n") .. (e.ids.go_back and "y" or "n") .. tostring(e.side) .. tostring(e.scene),
    "yntruebeach", "achievements: a trainer win in it earns To the Future!, counts YOUR SIDE and the scene")
  eq(A.earned(ds, "wild").ids.to_the_future, nil, "achievements: ...a wild one doesn't")
  local green = { look = "green", where = "screen", dots = "on", shades = "4", side = "back" }
  eq(A.earned(green, "wild").ids.original_recipe, true, "achievements: GREEN, 4 shades, DOTS: Original Recipe")
  green.shades = "16"
  eq(A.earned(green, "wild").ids.original_recipe, nil, "achievements: ...not at 16 shades")
  eq(A.earned({ look = "ruby", where = "map", dots = "off", shades = "8", side = "back" }, "wild").gem, "ruby",
    "achievements: a gem filter counts toward Gem Collector anywhere")

  -- the part, against a stand-in framework -Elvie
  local unlocked, progress, registered = {}, {}, nil
  local handle = {}
  function handle:registerMany(list) registered = list; return #list, {} end
  function handle:unlock(id) unlocked[id] = true; return true end
  function handle:isUnlocked(id) return unlocked[id] or false end
  function handle:getProgress(id) return progress[id] or 0, 10 end
  function handle:setProgress(id, n) progress[id] = n; return true end
  function handle:addProgress(id, n) progress[id] = (progress[id] or 0) + (n or 1); return true end
  local fake = { apiVersion = "1.3.0", events = { ready = "ach.ready", unlocked = "ach.unlocked", progress = "ach.progress" },
    connect = function(_, opts) handle.tab = opts and opts.tab; return handle end }
  local amod = newMod(ROOT)
  amod.find = function(id) return id == "recomp_achievements" and { exports = fake } or nil end
  local stored
  amod.storage = { read = function() return stored end, write = function(_, _, _, v) stored = v; return true end }
  local arows = {}
  local gbuiM = require("mods.facets.gbui")
  gbuiM.loadBgSets(amod)
  A.init(amod)()
  eq(handle.tab, "FACETS", "achievements: its own FACETS tab")
  eq(registered and #registered, #A.LIST, "achievements: all registered")
  local function fire(name, ev) for _, fn in ipairs(amod.on[name] or {}) do fn(ev) end end
  fire("ach.ready", {})
  amod.options:set("backMons", "front")
  amod.options:set("filter", "sapphire")
  amod.options:set("gbcBattleBg", "scenery")
  fire("battle.started", { kind = "wild" })
  gbuiM.lastTerrain = "sand"
  fire("battle.ended", { result = "win" })
  eq(progress.face_to_face, 1, "achievements: a win with YOUR SIDE on FRONT counts")
  eq(progress.gem_collector, 1, "achievements: ...and SAPPHIRE for Gem Collector")
  eq(progress.scenic_route, 1, "achievements: ...and the beach for Scenic Route")
  eq(stored and stored.scenes and stored.scenes.beach, true, "achievements: the scene is kept with the save")
  fire("battle.started", { kind = "wild" })
  gbuiM.lastTerrain = "sand"
  fire("battle.ended", { result = "win" })
  eq(progress.scenic_route, 1, "achievements: the same scene twice counts once")
  fire("battle.started", { kind = "wild" })
  fire("battle.ended", { result = "lost" })
  eq(progress.face_to_face, 2, "achievements: a lost battle earns nothing")
  amod.options:set("setTrainers", "ds"); amod.options:set("setMons", "ds"); amod.options:set("gbcHud", "hgss")
  fire("battle.started", { kind = "trainer" })
  fire("battle.ended", { result = "win" })
  eq(unlocked.to_the_future, nil, "achievements: To the Future! needs the NPCs too")
  unlocked.go_back = true; unlocked.to_the_future = true
  fire("battle.started", { kind = "wild" })
  fire("battle.ended", { result = "win" })
  eq(unlocked.time_traveler, true, "achievements: both looks earn Time Traveler")
  -- the Game Boy games' own -Elvie
  local gb = { classic = true, npcs = "__off", trainers = "__off", mons = "gb_crystal", side = "back",
    look = "off", where = "screen", dots = "off", shades = "4", icons = "crystal", pikachu = "game",
    windows = "game", size = "fit" }
  eq(A.earned(gb, "trainer").ids.crystal_clear, true, "achievements: Crystal's Pokemon and icons on Gen 1: Crystal Clear")
  eq(A.earned(gb, "wild").ids.crystal_clear, nil, "achievements: ...in a trainer battle")
  gb.icons = "game"
  eq(A.earned(gb, "trainer").ids.crystal_clear, nil, "achievements: ...with the icons too")
  gb.pikachu, gb.windows, gb.size = "ash", "tito:10", "1"
  local g = A.earned(gb, "wild", "cave")
  eq(tostring(g.pikachu) .. g.windows .. tostring(g.ids.big_picture), "truetito:10true",
    "achievements: a PIKACHU look, a WINDOWS style and 1X with a scene count")
  eq(A.earned(gb, "wild").ids.big_picture, nil, "achievements: The Big Picture needs a scene")
  local byId = {}
  for _, d in ipairs(A.LIST) do byId[d.id] = d end
  eq(byId.go_back.games[1], "ruby", "achievements: We have to go Back... is Gen 3's")
  eq(byId.pika_pika.games[1] .. #byId.pika_pika.games, "yellow1", "achievements: Pika Pika! is Yellow's")
  local cr = require("mods.facets.classic_credits")
  local cmod = newMod(ROOT)
  cmod.find = function(id) return id == "recomp_achievements" and { exports = fake } or nil end
  A.init(cmod, nil, nil, true)()
  cr.onEnd()
  eq(unlocked.roll_credits, true, "achievements: the CREDITS page's end earns Roll the Credits")
  cr.onEnd = nil

  local none = newMod(ROOT)
  none.find = function() return nil end
  A.init(none)()
  eq(none.on["battle.ended"], nil, "achievements: without Recomp Achievements, nothing is listened to")
end

-- prebuild.lua and diskcache.lua on their own -Elvie
-- --------------------------------------------------
do
  local prebuild = require("mods.facets.prebuild")
  prebuild.reset()
  local ran = {}
  prebuild.provide("a", function() return { function() ran[#ran + 1] = "a1" end, function() ran[#ran + 1] = "a2" end } end, "start")
  prebuild.provide("b", function() return { function() ran[#ran + 1] = "b1" end } end, "map")
  local now = 0
  local function clock() return now end
  local R = prebuild.runner(nil)
  eq(R.step(clock), false, "prebuild: nothing before the title screen")
  R.reach("start")
  eq(R.total, 2, "prebuild: the title screen queues the start work")
  -- each piece takes 2 ms; a 3 ms budget does two -Elvie
  local slow = function() now = now + 0.002 end
  prebuild.provide("a", function() return { slow, slow, slow, slow, slow } end, "start")
  R.fill()
  R.step(clock, 0.003)
  eq(R.done, 2, "prebuild: a frame's budget, then it stops")
  R.step(clock, 0.0001)
  eq(R.done, 3, "prebuild: at least one piece a frame")
  R.reach("map")
  eq(R.total, 6, "prebuild: the map adds the NPC work")
  prebuild.provide("a", function() error("boom") end, "start")
  R.fill()
  eq(R.total, 1, "prebuild: a failing provider is skipped")
  R.step(clock)
  eq(table.concat(ran, ","), "b1", "prebuild: the work runs")
  check(R.finished(), "prebuild: done")
  prebuild.reset()

  local disk = require("mods.facets.diskcache")
  local entries = { a = { meta = { gb = 1, set = "gbc" }, w = 2, h = 1, blob = "rABCDEFGH" },
    ["frame:6:1"] = { meta = {}, w = 1, h = 1, blob = "r\0\1\2\n" } }
  local back = disk.decode(disk.encode(entries))
  eq(back and back.a.meta.gb, 1, "diskcache: meta kept")
  eq(back and back.a.meta.set, "gbc", "diskcache: meta text kept")
  eq(back and back["frame:6:1"].blob, "r\0\1\2\n", "diskcache: bytes kept exactly")
  eq(disk.decode("nonsense"), nil, "diskcache: a foreign file is ignored")
  eq(disk.decode(disk.encode(entries):sub(1, -3)), nil, "diskcache: a cut-short file is ignored")
  check(disk.hash("a") ~= disk.hash("b") and #disk.hash("x") == 8, "diskcache: short distinct stamps")
  eq(disk.stampText("0.5.2", "0.3.93", { emerald = "m1", crystal = "m2" }),
    "facets 0.5.2\nengine 0.3.93\ncrystal m2\nemerald m1", "diskcache: stamp text in a fixed order")
  do
    -- PAPER's group is kept with PREBUILD off, and cleared on its own -Elvie
    local files = {}
    local store = {
      read = function(_, rel) return files[rel] end,
      write = function(_, rel, bytes) files[rel] = bytes; return true end,
      delete = function(_, rel) files[rel] = nil; return true end,
    }
    disk.setup(store, "paper test", nil)
    disk.enable(false)
    disk.always("paper")
    local d = love.image.newImageData(2, 2)
    d:setPixel(1, 1, 0.2, 0.4, 0.6, 1)
    disk.put("paper", "abc:art:dark", d)
    disk.put("mons", "x", d)
    eq(disk.flush(), 1, "diskcache: PAPER's pictures kept with PREBUILD off, nothing else")
    disk.setup(store, "paper test", nil)
    local back = disk.get("paper", "abc:art:dark")
    eq(back and select(3, back:getPixel(1, 1)) or nil, select(3, d:getPixel(1, 1)), "diskcache: ...and read back next start")
    disk.clearGroup("paper")
    eq(disk.get("paper", "abc:art:dark"), nil, "diskcache: a new PAPER clears them")
    local left = 0
    for rel in pairs(files) do if rel:find("paper%.bin$") then left = left + 1 end end
    eq(left, 0, "diskcache: ...file and all")
    disk.reset()
  end
  check(not disk.setup(nil, "x"), "diskcache: no mod.cache, no cache")
  disk.enable(true)
  check(not disk.enabled(), "diskcache: can't be on without a store")
  eq(disk.get("g", "k"), nil, "diskcache: off, nothing")
  disk.reset()
end


-- Gen 2 Pokémon pictures: cut, fit, mirror and which file -Elvie
do
  local classic = require("mods.facets.classic_mons")
  local d = love.image.newImageData(64, 64)
  -- art at x 4..63, y 2..61: 60 wide, 60 tall, a marker at the bottom left -Elvie
  for y = 2, 61 do for x = 4, 63 do d:setPixel(x, y, 0.5, 0.5, 0.5, 1) end end
  d:setPixel(4, 61, 1, 0, 0, 1)
  local x0, y0, x1, y1 = classic.bounds(d)
  eq(x0 .. "," .. y0 .. "," .. x1 .. "," .. y1, "4,2,63,61", "classic: bounds find the art")
  eq(classic.bounds(love.image.newImageData(4, 4)), nil, "classic: an empty picture has no bounds")
  eq(classic.fitScale(40, 40, 56), 1, "classic: small art isn't grown")
  eq(classic.fitScale(60, 30, 48), 0.8, "classic: big art shrinks by its longer side")
  local cut = classic.build(d, nil, false)
  eq(select(1, cut:getDimensions()) .. "x" .. select(2, cut:getDimensions()), "60x60", "classic: cut to the art")
  local fit = classic.build(d, 56, false)
  eq(select(1, fit:getDimensions()) .. "x" .. select(2, fit:getDimensions()), "56x56", "classic: fit to the front box")
  local r = fit:getPixel(0, 55)
  eq(r, 1, "classic: the bottom row stays the bottom row")
  local m = classic.build(d, 56, true)
  eq((m:getPixel(55, 55)), 1, "classic: mirrored")
  local edged = love.image.newImageData(32, 62)
  for y = 0, 61 do edged:setPixel(31, y, 0, 0, 1, 1); edged:setPixel(0, y, 0, 1, 0, 1) end
  local shrunk = classic.build(edged, nil, false, 0.75)
  eq(select(1, shrunk:getDimensions()) .. "x" .. select(2, shrunk:getDimensions()), "24x47", "classic: 0.75X shrinks by itself")
  eq(select(3, shrunk:getPixel(23, 20)) .. select(2, shrunk:getPixel(0, 20)), "11", "classic: ...keeping the outline on both sides")
  local small = love.image.newImageData(20, 30)
  small:setPixel(0, 29, 1, 0, 0, 1)
  local sq = classic.square(small, 56)
  eq(select(1, sq:getDimensions()) .. "x" .. select(2, sq:getDimensions()), "56x56", "classic: a small picture in the box's square")
  eq((sq:getPixel(18, 55)), 1, "classic: ...centred across, on the bottom row")
  eq(classic.square(fit, 56), fit, "classic: a full box is left as it is")

  local files = { ["assets/mons/ds/front/006.png"] = true, ["assets/mons/ds/back/006.png"] = true,
    ["assets/mons/ds/front_shiny/006.png"] = true }
  local opts = { set = "ds", size = "fit", side = "back", has = function(rel) return files[rel] end }
  local p = classic.choose(opts, 6, "front", "battle", false)
  eq(p and p.rel, "assets/mons/ds/front/006.png", "classic: a front")
  eq(p and p.box, 56, "classic: FIT fits fronts to 56")
  eq(p and p.path, "facets/classic/ds/front/006@56.png", "classic: its own path")
  p = classic.choose(opts, 6, "back", "battle", true)
  eq(p and p.rel, "assets/mons/ds/back/006.png", "classic: no shiny back, the plain one")
  eq(p and p.box, 48, "classic: FIT fits backs to 48")
  eq(classic.choose(opts, 6, "front", "battle_anim", false), nil, "classic: animations stay the game's own")
  local saved = classic.BOX
  classic.BOX = { front = 56, back = 64, hofBack = 28 }
  p = classic.choose(opts, 6, "back", "hof", false)
  eq(p and p.box, 28, "classic: Gen 1's HALL OF FAME back is 28, doubled")
  p = classic.choose(opts, 6, "front", "summary", false)
  eq(p and p.box, 56, "classic: a summary front keeps the front box")
  classic.BOX = saved
  eq(classic.choose(opts, 7, "front", "battle", false), nil, "classic: a missing Pokemon stays the game's own")
  eq(classic.choose(opts, nil, "front", "battle", false), nil, "classic: no dex number, the game's own")
  opts.side = "mirrored"
  p = classic.choose(opts, 6, "back", "battle", true)
  eq(p and p.rel, "assets/mons/ds/front_shiny/006.png", "classic: YOUR SIDE uses the front, shiny too")
  check(p and p.mirror and p.box == 56, "classic: mirrored, at a front's size")
  p = classic.choose(opts, 6, "back", "summary", false)
  check(p and p.rel:find("/back/") and not p.mirror, "classic: YOUR SIDE is battle only")
  opts.size = "0.75"
  p = classic.choose(opts, 6, "front", "battle", false)
  check(p and p.scale == 0.75 and p.box == nil and p.path:find("@cut"), "classic: a fixed scale cuts and scales")
  p = classic.choose(opts, 6, "front", "pokedex", false)
  check(p and p.scale == nil and p.box == 56, "classic: other screens always fit")
  opts.set = "__off"
  eq(classic.choose(opts, 6, "front", "battle", false), nil, "classic: OFF is the game's own")
  local icons = { ["assets/mons/gbcish/icons/025.png"] = true }
  local iconHas = function(rel) return icons[rel] end
  eq(classic.iconFor("minidex", 25, iconHas), "assets/mons/gbcish/icons/025.png", "classic: a Minidex icon")
  eq(classic.iconFor("minidex", 26, iconHas), nil, "classic: no icon, the game's own")
  eq(classic.iconFor("game", 25, iconHas), nil, "classic: ICONS on GAME")
  eq(classic.iconFor("minidex", 300, iconHas), nil, "classic: nothing past Johto")
  local def = { spriteFront = "f.png", spriteBack = "b.png",
    letters = { B = { spriteFront = "fb.png", spriteBack = "bb.png" } } }
  eq(classic.frontFor(def, "b.png"), "f.png", "classic: the game's own front for a back")
  eq(classic.frontFor(def, "bb.png"), "fb.png", "classic: Unown keeps its letter")
  eq(classic.frontFor(nil, "b.png"), nil, "classic: no record, no front")
  local f = require("mods.facets.classic").flip(d)
  eq((f:getPixel(59, 61)), 1, "classic: flipped, same size")
end


-- Gen 2 trainer pictures: by the Gen 2 class, then the Gen 3 stand-in -Elvie
do
  local foes = require("mods.facets.classic_foes")
  local files = { ["assets/trainers/ds/YOUNGSTER.png"] = true, ["assets/trainers/ds/FALKNER.png"] = true,
    ["assets/trainers/ds/LEADER_BROCK.png"] = true, ["assets/trainers/ds/RIVAL_EARLY.png"] = true }
  local opts = { set = "ds", size = "fit", has = function(rel) return files[rel] end }
  local p = foes.choose(opts, "YOUNGSTER")
  eq(p and p.rel, "assets/trainers/ds/YOUNGSTER.png", "classic foes: same name")
  eq(p and p.box, 56, "classic foes: fit to the box")
  eq(p and p.path, "facets/classic/trainers/ds/YOUNGSTER@56.png", "classic foes: its own path")
  eq((foes.choose(opts, "BROCK") or {}).rel, "assets/trainers/ds/LEADER_BROCK.png", "classic foes: the Gen 3 name")
  eq((foes.choose(opts, "FALKNER") or {}).rel, "assets/trainers/ds/FALKNER.png", "classic foes: a Johto file by its own name")
  eq(foes.choose(opts, "BUGSY"), nil, "classic foes: no art, the game's own")
  eq(foes.choose(opts, "RIVAL1"), nil, "classic foes: the rival is Crystal Lens's")
  files["assets/trainers/ds/CAMPER.png"] = true
  eq((foes.choose(opts, "JR_TRAINER_M") or {}).rel, "assets/trainers/ds/CAMPER.png", "classic foes: Gen 1's Jr. Trainer as a Camper")
  eq(foes.choose(opts, "RIVAL3"), nil, "classic foes: Gen 1's rival stays too")
  eq(foes.choose(opts, nil), nil, "classic foes: no class, the game's own")
  opts.size = "0.5"
  p = foes.choose(opts, "YOUNGSTER")
  check(p and p.scale == 0.5 and not p.box, "classic foes: TRAINER SIZE scales")
  opts.set = "__off"
  eq(foes.choose(opts, "YOUNGSTER"), nil, "classic foes: OFF")
  for class, name in pairs(foes.NAMES) do
    check(io.open(ROOT .. "/assets/trainers/ds/" .. name .. ".png") ~= nil, "classic foes: DS has " .. name .. " for " .. class)
  end
end


-- Gen 2 NPCs: which sheet, and the 9 frames cut to 6 -Elvie
do
  local npcs2 = require("mods.facets.classic_npcs")
  local names = npcs2.namesFrom({
    frlg = { YOUNGSTER = { sprite = "youngster" }, BOY = { sprite = "youngster" }, WOMAN_1 = { sprite = "girl" } },
    rse = { EXPERT_M = { sprite = "sage" }, TEALA = "teacher", CAMPER = { sprite = "youngster" } } })
  eq(table.concat(names.YOUNGSTER, ","), "YOUNGSTER,BOY,CAMPER", "classic npcs: the same name first, then the rest")
  eq(table.concat(names.SAGE, ","), "EXPERT_M", "classic npcs: R/S/E names too")
  eq(table.concat(names.TEACHER, ","), "TEALA", "classic npcs: a plain string entry")
  eq(table.concat(npcs2.candidates("SPRITE_GIRL", names), ","), "GIRL,WOMAN_1", "classic npcs: its own name, then Gen 3's")
  eq(table.concat(npcs2.candidates("SPRITE_OFFICER", names), ","), "OFFICER,POLICEMAN", "classic npcs: a stand-in last")
  eq(npcs2.candidates("SPRITE_CHRIS", names), nil, "classic npcs: the player is Crystal Lens's")
  local have = { ["assets/npcs/diego/gen3/rse/TEALA.png"] = true, ["assets/npcs/johto_ds/gen3/johto/TEACHER.png"] = true }
  eq(npcs2.find({ "diego", "johto_ds" }, { "TEACHER", "TEALA" }, function(rel) return have[rel] end),
    "assets/npcs/johto_ds/gen3/johto/TEACHER.png", "classic npcs: the person's own name in any set beats a stand-in")
  eq(npcs2.find({ "diego", "johto_ds" }, { "LASS", "TEALA" }, function(rel) return have[rel] end),
    "assets/npcs/diego/gen3/rse/TEALA.png", "classic npcs: then the stand-ins, chosen set first")
  eq(table.concat(npcs2.candidates("SPRITE_FISHING_GURU", names, 1), ","), "FISHING_GURU,FISHER", "classic npcs: Kanto's Fishing Guru is FireRed's Fisher")
  eq(table.concat(npcs2.candidates("SPRITE_FISHING_GURU", names, 2), ","), "FISHING_GURU,FISHERMAN", "classic npcs: Johto's is Emerald's Fisherman")
  eq(table.concat(npcs2.candidates("SPRITE_WAITER", names), ","), "WAITER,COOK", "classic npcs: the Waiter is Emerald's Cook")
  eq(npcs2.candidates("SPRITE_MOM", names, 2)[1], "MOM_JOHTO", "classic npcs: Crystal's Mom is Johto's")
  eq(npcs2.candidates("SPRITE_MOM", names, 1)[1], "MOM", "classic npcs: Red's is Kanto's")
  eq(npcs2.candidates("SPRITE_RIVAL", names), nil, "classic npcs: so is the rival")
  eq(npcs2.candidates("YOUNGSTER", names), nil, "classic npcs: not a sprite id")
  local files = { ["assets/npcs/taiga/gen3/rse/TEALA.png"] = true, ["assets/npcs/diego/gen3/frlg/WOMAN_1.png"] = true,
    ["assets/npcs/taiga/gen3/frlg/WOMAN_1.png"] = true }
  local has = function(rel) return files[rel] end
  eq(npcs2.find({ "diego", "taiga" }, { "GIRL", "WOMAN_1" }, has), "assets/npcs/diego/gen3/frlg/WOMAN_1.png", "classic npcs: the chosen set first")
  eq(npcs2.find({ "diego", "taiga" }, { "TEACHER", "TEALA" }, has), "assets/npcs/taiga/gen3/rse/TEALA.png", "classic npcs: then the next set, either family")
  eq(npcs2.find({ "diego" }, { "KURT" }, has), nil, "classic npcs: no sheet, the game's own")
  local fw, fh = npcs2.frameSize(32, 288)
  eq(fw .. "x" .. fh, "32x32", "classic npcs: 32x32 frames")
  fw, fh = npcs2.frameSize(16, 320)
  eq(fw .. "x" .. fh, "16x32", "classic npcs: an extra frame still 32 tall")
  local src = love.image.newImageData(16, 288)
  for f = 0, 8 do src:setPixel(f, f * 32 + 31, 1, 0, 0, 1) end
  local out = npcs2.sheet(src)
  eq(select(2, out:getDimensions()), 288, "classic npcs: 6 frames and the 3 second steps")
  local marks = {}
  for i = 0, 8 do
    for x = 0, 15 do
      local _, _, _, a = out:getPixel(x, i * 32 + 31)
      if a > 0 then marks[#marks + 1] = x end
    end
  end
  eq(table.concat(marks, ","), "0,1,2,3,5,7,4,6,8", "classic npcs: stand, one step each way, then the second steps")
end

-- Gen 2 GBA look: FireRed's and Emerald's own pictures, found by name -Elvie
do
  local gba = require("mods.facets.classic_gba")
  check(gba.isChoice("gba_firered") and gba.isChoice("gba_emerald") and not gba.isChoice("ds"), "gba: its two choices")
  eq(gba.ORDER.gba_emerald[1], "emerald", "gba: EMERALD reads Emerald first")
  eq(gba.ORDER.gba_firered[2], "leafgreen", "gba: FIRERED reads LeafGreen next")
  local ids = require("mods.facets.gba_ids")
  check(ids.firered.ow.NURSE and ids.emerald.ow.NURSE and ids.firered.pics.YOUNGSTER, "gba: the id tables have both games")
  eq(gba.image(string.rep("\0", 8), 2, 2), nil, "gba: a picture of the wrong size is refused")
  check(gba.image(string.rep("\0", 16), 2, 2) ~= nil, "gba: raw RGBA becomes a picture")
  eq(gba.monPicture("gba_firered", 300, "front", false), nil, "gba: nothing past Johto")

  local mons2 = require("mods.facets.classic_mons")
  local asked
  local opts = { set = "gba_emerald", size = "fit", side = "back", has = function() return false end,
    gbaFind = function(choice, dex, face, shiny) asked = { choice, dex, face, shiny }
      return { game = "emerald", rel = "pokemon/" .. face .. "/" .. dex .. ".rgba", w = 64, h = 64 } end }
  local p = mons2.choose(opts, 6, "front", "battle", false)
  eq(p and p.path, "facets/classic/gba_emerald/emerald/pokemon/front/6@56.png", "gba: a Pokémon picture's own path")
  check(p and type(p.load) == "function", "gba: it's made from the game's cache")
  eq(asked and table.concat({ asked[1], asked[2], asked[3] }, ","), "gba_emerald,6,front", "gba: asked for the right picture")
  eq(mons2.choose(opts, 201, "front", "battle", false), nil, "gba: Unown stays the game's own")
  opts.side = "mirrored"
  p = mons2.choose(opts, 6, "back", "battle", false)
  check(p and p.mirror and asked[3] == "front", "gba: YOUR SIDE asks for the front")

  local foes2 = require("mods.facets.classic_foes")
  local names
  local fopts = { set = "gba_firered", size = "fit", has = function() return false end,
    gbaFind = function(choice, list) names = list
      return { game = "firered", rel = "trainers/front/3.rgba", w = 64, h = 64 } end }
  p = foes2.choose(fopts, "BROCK")
  eq(names and names[1], "LEADER_BROCK", "gba: a trainer by the Gen 3 picture name")
  eq(p and p.path, "facets/classic/trainers/gba_firered/firered/trainers/front/3@56.png", "gba: a trainer picture's own path")
end

-- Gen 2 battle backgrounds: which scene, and the part the screen shows -Elvie
do
  local sc = require("mods.facets.classic_scenes")
  eq(sc.pick({ map = "VIOLET_GYM", environment = "INDOOR", tileset = "TILESET_FACILITY" }), "gym", "scenes: a gym")
  eq(sc.pick({ map = "ROUTE_29", environment = "ROUTE", tileset = "TILESET_JOHTO" }), "grass", "scenes: a wild one on a route")
  eq(sc.pick({ map = "ROUTE_29", environment = "ROUTE", trainer = true }), "route", "scenes: a trainer on a route")
  eq(sc.pick({ map = "ROUTE_40", environment = "ROUTE", surfing = true }), "sea", "scenes: surfing")
  eq(sc.pick({ map = "DARK_CAVE_VIOLET_ENTRANCE", environment = "CAVE", tileset = "TILESET_DARK_CAVE" }), "cave", "scenes: a cave")
  eq(sc.pick({ map = "ICE_PATH_1F", environment = "CAVE", tileset = "TILESET_ICE_PATH" }), "snow_cave", "scenes: the Ice Path")
  eq(sc.pick({ map = "ILEX_FOREST", environment = "DUNGEON", tileset = "TILESET_FOREST" }), "forest", "scenes: a forest")
  eq(sc.pick({ map = "SILVER_CAVE_ROOM_3", environment = "CAVE" }), "snow_mountain", "scenes: Mt. Silver")
  eq(sc.pick({ map = "LANCES_ROOM", environment = "INDOOR", tileset = "TILESET_CHAMPIONS_ROOM" }), "space", "scenes: the champion")
  eq(sc.pick({ map = "NEW_BARK_TOWN", environment = "TOWN" }), "town", "scenes: a town")
  eq(sc.pick({ map = "OAKS_LAB", tileset = "DOJO" }), "lab", "scenes: Oak's Lab in Red, Blue and Yellow")
  eq(sc.pick({ map = "ELMS_LAB", environment = "INDOOR", tileset = "TILESET_LAB" }), "lab", "scenes: Elm's Lab")
  eq(sc.pick({ map = "ELMS_LAB", environment = "INDOOR", tileset = "TILESET_LAB" }), "lab", "scenes: a lab")
  eq(sc.pick({}), "neutral", "scenes: nowhere in particular")
  local x, y, w, h = sc.crop(240, 112)
  eq(table.concat({ x, y, w, h }, ","), "40,16,160,96", "scenes: the middle, keeping the ground")
  x, y, w, h = sc.crop(240, 112, 240)
  eq(table.concat({ x, y, w, h }, ","), "0,16,240,96", "scenes: the whole width in a wide battle")
end

-- Gen 2 OPTION menu: the FACETS page's rows and stepping -Elvie
do
  local cm = require("mods.facets.classic_menu")
  local rows = {
    { key = "sectionClassicNpcs", label = "NPCS", choices = { { "", "_" } } },
    { key = "classicNpcs", label = "  SET", choices = { { "DIEGO", "diego" }, { "OFF", "__off" } } },
    { key = "classicSide", label = "  YOUR SIDE", choices = { { "BACK", "back" }, { "FRONT", "front" } } },
    { key = "classicBattleBg", label = "BATTLE BG", choices = { { "GAME", "game" }, { "SCENERY", "scenery" } } },
  }
  local e = cm.entries(rows)
  eq(#e, 3, "options page: headings aren't rows")
  eq(e[1].label .. "," .. e[2].label .. "," .. e[3].label, "NPCS,YOUR SIDE,BATTLE BG", "options page: a SET is named by its heading")
  eq(cm.step(e[1].choices, "diego", 1), "__off", "options page: the next choice")
  eq(cm.step(e[1].choices, "__off", 1), "diego", "options page: wraps round")
  eq(cm.step(e[1].choices, "diego", -1), "__off", "options page: and back")
  local sized = {}
  require("mods.facets.classic").sizeRow(sized, "classicSize")
  local se = cm.entries({ { key = "sectionClassicTrainers", label = "TRAINERS", choices = { { "", "_" } } },
    { key = "classicTrainerSize", label = "  SIZE", choices = sized[1].choices },
    { key = "sectionClassicMons", label = "POKEMON", choices = { { "", "_" } } },
    { key = "classicSize", label = "  SIZE", choices = sized[1].choices } })
  eq(se[1].label .. "," .. se[2].label, "TRAINER SIZE,POKEMON SIZE", "options page: each SIZE named by its heading")
  local names = {}
  for _, c in ipairs(sized[1].choices) do names[#names + 1] = c[1] .. "=" .. c[2] end
  eq(table.concat(names, " "), "FIT=fit FULL=1 SMALL=0.75 TINY=0.5", "options page: FIT, FULL, SMALL, TINY")
end

-- ANIMATION: LOOP for the GBA games' own animations (gba_loop.lua) -Elvie
do
  local L = require("mods.facets.gba_loop")
  eq(L.ownLoop("ds_hgss") and L.ownLoop("bw_anim") and not L.ownLoop("gbc_anim") and not L.ownLoop("__off"), true,
    "gba loop: DS and BW loop on their own; the game's and GBC's don't")
  eq(L.due("loop", "command", 3.2, 3), true, "gba loop: again after the rest, at the command menu")
  eq(L.due("loop", "actions", 9, 3), false, "gba loop: ...never while moves play")
  eq(L.due("intro", "command", 9, 3), false, "gba loop: ...nor on INTRO")
  eq(L.due("loop", "command", 1, 3), false, "gba loop: ...nor before the rest's over")
end

-- SURROUND on the Game Boy games (classic_surround.lua) -Elvie
do
  local sur = require("mods.facets.classic_surround")
  local function count(kind)
    local n = 0
    for _, row in ipairs(sur.tile(kind)) do for _, v in ipairs(row) do n = n + v end end
    return n
  end
  eq(count("dots") .. "," .. count("checks") .. "," .. count("stripes"), "4,32,24", "surround: each pattern's ink")
  local m = sur.mix({ 1, 1, 1 }, { 0, 0.5, 1 }, 0.5)
  eq(string.format("%g,%g,%g", m[1], m[2], m[3]), "0.5,0.75,1", "surround: colours mix")
  eq(sur.draw({ ww = 100, wh = 100 }), false, "surround: GAME leaves the window to the game")
  local a, b = sur.lights(10, 640, 360), sur.lights(10.5, 640, 360)
  eq(#a, sur.LIGHTS, "surround: GLOW's lights")
  local moved, far = 0, 0
  for i = 1, #a do
    local d = math.sqrt((a[i].x - b[i].x) ^ 2 + (a[i].y - b[i].y) ^ 2)
    if d > 0 then moved = moved + 1 end
    if d > 20 then far = far + 1 end
  end
  check(moved >= #a - 1 and far <= 1, "surround: GLOW's lights drift, slowly")
  eq(sur.lights(10, 640, 360)[3].x, a[3].x, "surround: ...the same lights every time")
end

-- FACETS on the Game Boy games: topics, STYLE and ABOUT -Elvie
do
  local cm = require("mods.facets.classic_menu")
  local entries = {
    { key = "classicNpcs", label = "NPCS", choices = { { "DIEGO", "diego" }, { "FIRERED", "gba_firered" }, { "OFF", "__off" } } },
    { key = "classicTrainers", label = "TRAINERS", choices = { { "DS", "ds" }, { "FIRERED", "gba_firered" }, { "OFF", "__off" } } },
    { key = "classicMons", label = "POKEMON", choices = { { "DS", "ds" }, { "FIRERED", "gba_firered" }, { "OFF", "__off" } } },
    { key = "animMode", label = "ANIMATION", choices = { { "LOOP", "loop" }, { "OFF", "off" } } },
    { key = "classicBattleBg", label = "BATTLE BG", choices = { { "GAME", "game" }, { "SCENERY", "scenery" }, { "FRLG", "gba_frlg" } } },
    { key = "filter", label = "FILTER", choices = { { "OFF", "off" }, { "GRAY", "gray" } } },
    { key = "somethingNew", label = "NEW", choices = { { "A", "a" }, { "B", "b" } } },
  }
  local t = cm.topics(entries)
  local names = {}
  for _, topic in ipairs(t) do names[#names + 1] = topic.label .. "=" .. #topic.entries end
  eq(table.concat(names, ","), "PEOPLE=2,POKEMON=2,BATTLE=1,EFFECTS=2",
    "facets page: topics with this game's settings, and a stray one on the last")
  local ds = cm.styleValues("ds", entries)
  eq(ds.classicMons .. "," .. ds.classicNpcs .. "," .. tostring(ds.classicBattleUi), "ds,diego,nil",
    "style: the best value the game offers, and nothing it doesn't")
  local now = { classicNpcs = "diego", classicTrainers = "ds", classicMons = "ds", classicBattleBg = "scenery" }
  local function get(k) return now[k] end
  eq(cm.styleOf(get, entries), "ds", "style: these settings are DS")
  now.classicNpcs = "gba_firered"
  eq(cm.styleOf(get, entries), "custom", "style: change one and it's CUSTOM")
  for k, v in pairs(cm.styleValues("original", entries)) do now[k] = v end
  eq(cm.styleOf(get, entries), "original", "style: ORIGINAL puts it all back")

  local help = require("mods.facets.help")
  for _, key in ipairs({ "classicNpcs", "classicTrainers", "classicMons", "animMode", "classicSide", "classicBattleBg",
      "sceneBorders", "classicWindows", "classicTextBox", "classicColors", "filter", "dots", "setMons", "setTrainers",
      "setFrlg", "backMons", "prebuild", "style" }) do
    check(help.TEXT[key] and (help.TEXT[key].about or "") ~= "", "help: " .. key .. " says what it does")
  end
  eq(help.choiceLine("classicWindows", "pink:3"), "One of the PINK frames.", "help: a window set's line by its prefix")
  eq(help.needsOf("classicMons", "ds_hgss"), "hgss", "help: HGSS needs its dump")
  eq(help.needsOf("classicBattleBg", "gba_rs"), "rs", "help: R/S needs Ruby or Sapphire")
  eq(help.have("hgss", nil), false, "help: no Prism Importer, no dump")
  local missing = help.page({ key = "classicMons", label = "POKEMON", value = "__off",
    choices = { { "HGSS", "ds_hgss" }, { "OFF", "__off" } } })
  eq(tostring(missing.choices[1].have), "false", "help: a dump that isn't there is false, not unknown")
  local needLine
  for _, l in ipairs(help.lines(missing, 30)) do if l.kind == "need" then needLine = l end end
  eq(needLine and needLine.missing, true, "help: ...so its page says it's needed")
  -- the menus step past a choice whose game isn't imported -Elvie
  do
    local ownHave = help.have
    help.have = function(need) if need == "rs" then return false end return true end
    local list = { { "GAME", "game" }, { "R/S 1", "rs:1" }, { "R/S 2", "rs:2" }, { "EMERALD 1", "em:1" } }
    eq(help.step(list, "classicWindows", "game", 1), "em:1", "imports: R/S skipped without Ruby or Sapphire")
    eq(help.step(list, "classicWindows", "em:1", -1), "game", "imports: ...going back too")
    eq(help.step(list, nil, "game", 1), "rs:1", "imports: no setting, nothing skipped")
    eq(help.available("classicBattleBg", "gba_rs"), false, "imports: R/S scenes unavailable too")
    help.have = ownHave
  end
  local page = help.page({ key = "animMode", label = "ANIMATION", value = "off",
    choices = { { "LOOP", "loop" }, { "OFF", "off" } } })
  local lines = help.lines(page, 16)
  local current
  for _, l in ipairs(lines) do if l.current then current = l.text end end
  eq(current, "OFF", "help: the page marks the current choice")
  for _, l in ipairs(lines) do check(#l.text <= 17, "help: every line fits the Game Boy page: " .. l.text) end
end

-- PRISM on the Game Boy games: where the item goes, and the lens first -Elvie
do
  local P = require("mods.facets.prism")
  local mod = { ui = { push = function() end } }
  local a = { id = "facets", label = "FACETS", short = "FACETS", order = 20, open = function() end }
  local b = { id = "crystal_lens", label = "CRYSTAL LENS", short = "LENS", order = 10, open = function() end }
  local out = P.addStartGb(mod, { { label = "SAVE" }, { label = "OPTION" }, { label = "MODS" }, { label = "QUIT" } }, a, {}, "s")
  eq(out[3].label .. "," .. out[4].label, "FACETS,MODS", "prism gb: just above MODS")
  out = P.addStartGb(mod, { { label = "SAVE" }, { label = "QUIT" } }, a, {}, "s")
  eq(out[2].label, "FACETS", "prism gb: above QUIT with no MODS")
  out = P.addStartGb(mod, out, b, {}, "t")
  eq(#out .. "," .. out[2].label .. "," .. out[2].entries[1].label .. "," .. out[2].screen, "3,PRISM,CRYSTAL LENS,s",
    "prism gb: a second mod makes it PRISM, the lens first, on the first screen")
  out = P.addStartGb(mod, { { label = "SAVE" }, { label = "LENS", onSelect = function() end }, { label = "MODS" } }, a, {}, "s")
  eq(out[3].label, "FACETS", "prism gb: just under another mod's own LENS")
  local rows = P.addOptionGb(mod, { { id = "text_speed" }, { label = "BACK", cancel = true } }, a, {}, "s")
  eq(rows[2].label .. "," .. rows[3].label, "FACETS,BACK", "prism gb: OPTION row before BACK")
  rows = P.addOptionGb(mod, rows, b, {}, "t")
  eq(#rows .. "," .. rows[2].label, "3,PRISM", "prism gb: one PRISM row")
end

-- Game Boy trainer art in a set's gb/ folder comes first, and Gen 3 never
-- looks there -Elvie
do
  local foes = require("mods.facets.classic_foes")
  local files = { ["assets/trainers/ds/gb/FALKNER.png"] = true, ["assets/trainers/ds/gb/FIREBREATHER.png"] = true,
    ["assets/trainers/ds/KINDLER.png"] = true, ["assets/trainers/ds/CAMPER.png"] = true }
  local opts = { set = "ds", size = "fit", has = function(rel) return files[rel] end }
  eq(foes.choose(opts, "FALKNER").rel, "assets/trainers/ds/gb/FALKNER.png", "foes: a Johto leader from gb/")
  eq(foes.choose(opts, "FIREBREATHER").rel, "assets/trainers/ds/gb/FIREBREATHER.png", "foes: gb/ art beats a stand-in")
  eq(foes.choose(opts, "JR_TRAINER_M").rel, "assets/trainers/ds/CAMPER.png", "foes: stand-ins still work")
  eq(foes.gen1Class({ picJessieJames = "x" }, "OPP_ROCKET", 42), "JESSIE_JAMES", "foes: Yellow's Jessie and James aren't Grunts")
  local gopts = { set = "gba_firered", size = "fit", has = opts.has, gbaFind = function() return nil end }
  eq(foes.choose(gopts, "FALKNER").rel, "assets/trainers/ds/gb/FALKNER.png", "foes: FIRERED falls back to the DS set's gb/")
  files["assets/trainers/ds/gb_hns/FALKNER.png"] = true
  files["assets/trainers/ds/gb_hns/SKIER.png"] = true
  eq(foes.choose(gopts, "FALKNER").rel, "assets/trainers/ds/gb_hns/FALKNER.png", "foes: ...Heart & Soul's GBA-style one first")
  eq(foes.choose(opts, "FALKNER").rel, "assets/trainers/ds/gb/FALKNER.png", "foes: DS keeps its own")
  eq(foes.choose(opts, "SKIER").rel, "assets/trainers/ds/gb_hns/SKIER.png", "foes: DS falls back to Heart & Soul")
  eq(foes.choose(gopts, "NOBODY"), nil, "foes: a class with no picture anywhere stays the game's")
  eq(foes.gen1Class({ picJessieJames = "x" }, "OPP_ROCKET", 3), "ROCKET", "foes: an ordinary Rocket is")
  eq(foes.choose(opts, "JESSIE_JAMES"), nil, "foes: no picture of them, so the game's own")
end

-- Big pictures under Gen 2's move animations: the part outside the box
-- moves as the box's edge line did -Elvie
do
  local b = require("mods.facets.classic_bands")
  local lines = {}
  for row = 0, 143 do
    -- the player's half (rows 48-95) drawn 8 lower, shifted 2 left -Elvie
    if row >= 56 and row < 104 then lines[#lines + 1] = { src = row - 8, dest = row, dx = -2 }
    elseif row < 48 or row >= 104 then lines[#lines + 1] = { src = row, dest = row, dx = 0 } end
  end
  local dx, dy = b.edge(lines, 48, b.BOX.player, false)
  eq(dx .. "," .. dy, "-2,8", "bands: above the box moves with the box's top line")
  dx, dy = b.edge(lines, 0, b.BOX.enemy, false)
  eq(dx .. "," .. dy, "0,0", "bands: the enemy's box didn't move")
  eq(b.edge({}, 48, b.BOX.player, false), nil, "bands: nothing of the box shows")
  local slide = b.slideLines(200, 8)
  eq(slide[1].dx .. "," .. slide[0x41].dx .. "," .. slide[0x61].dx, "56,-8,0", "bands: the intro slide's three bands")
  eq(b.signed(0xF8), -8, "bands: a register byte as signed")
end

-- Tall grass on Red, Blue and Yellow: strips go round tall people -Elvie
do
  local g = require("mods.facets.classic_grass")
  eq(g.body({ frameWidth = 16, frameHeight = 16 }, 0, 0), nil, "grass: a Game Boy sprite gets no box")
  local b = g.body({ frameWidth = 32, frameHeight = 32 }, 64, 64)
  eq(table.concat(b, ","), "56,44,88,68", "grass: a 32-pixel person's body above its feet")
  local own = { 56, 68, 88, 76 }
  local pieces = {}
  g.around({ b }, 1, own[1], own[2], own[3], own[4], function(...) pieces[#pieces + 1] = { ... } end)
  eq(#pieces .. ":" .. table.concat(pieces[1], ","), "1:56,68,88,76", "grass: their own feet still get grass")
  pieces = {}
  g.around({ b }, 1, 64, 52, 80, 60, function(...) pieces[#pieces + 1] = { ... } end)
  eq(#pieces, 0, "grass: someone's grass behind them is kept off their body")
  -- a random check: the pieces cover the strip minus the boxes, each pixel once -Elvie
  local seed = 7
  local function rnd(n) seed = (seed * 1103515245 + 12345) % 2147483648 return seed % n end
  local okAll = true
  for _ = 1, 300 do
    local boxes = {}
    for k = 1, rnd(3) + 1 do
      local x, y = rnd(40), rnd(40)
      boxes[k] = { x, y, x + rnd(20) + 1, y + rnd(20) + 1 }
    end
    local x0, y0 = rnd(40), rnd(40)
    local x1, y1 = x0 + rnd(20) + 1, y0 + rnd(10) + 1
    local count = {}
    g.around(boxes, 1, x0, y0, x1, y1, function(a, bb, c, d)
      for y = bb, d - 1 do for x = a, c - 1 do count[y * 100 + x] = (count[y * 100 + x] or 0) + 1 end end
    end)
    for y = y0, y1 - 1 do for x = x0, x1 - 1 do
      local inside = false
      for _, bx in ipairs(boxes) do if x >= bx[1] and x < bx[3] and y >= bx[2] and y < bx[4] then inside = true end end
      local want = inside and 0 or 1
      if (count[y * 100 + x] or 0) ~= want then okAll = false end
    end end
  end
  check(okAll, "grass: 300 random strips are covered exactly once outside the boxes")
end

-- WINDOWS on the Game Boy games: which art a box gets, and where the
-- text box's tiles go -Elvie
do
  local w = require("mods.facets.classic_windows")
  eq(w.kind(20, 6), "dialogue", "windows: the six-row box is the text box")
  eq(w.kind(11, 5), "frame", "windows: other boxes get the frame")
  eq(w.kind(20, 2), nil, "windows: a box under 3 tiles stays the game's")
  local k, key, n = w.parse("fr:4")
  eq(k .. key .. n, "frfr4", "windows: FireRed frame 4")
  eq(w.parse("fr:11"), nil, "windows: FireRed has ten frames")
  k, key, n = w.parse("tito:2")
  eq(k .. key .. n, "settito2", "windows: a set's style")
  local cells, minX, maxX, minY, maxY = 0, 99, -1, 99, -1
  w.dialogueCells(0, 12, 20, 6, function(_, cx, cy)
    cells = cells + 1
    minX, maxX = math.min(minX, cx), math.max(maxX, cx)
    minY, maxY = math.min(minY, cy), math.max(maxY, cy)
  end)
  eq(table.concat({ minX, maxX, minY, maxY }, ","), "0,19,12,17", "windows: the text box's border fills the box's edge")
  eq(cells, 2 * 20 + 4 * 4, "windows: two rows of 20, four rows of 4 side tiles")
  local ring = 0
  w.frameCells(11, 0, 9, 3, function() ring = ring + 1 end)
  eq(ring, 2 * 9 + 2 * 1, "windows: a frame round its box's border ring")
  w.textBoxAt = 12
  eq(w.boxKind(12, 20, 4), "dialogue", "windows: the WINDOWS row's box is the text box")
  eq(w.boxKind(8, 20, 4), "frame", "windows: the other rows keep the frame")
  eq(w.boxKind(12, 5, 4), "frame", "windows: too narrow for the text box")
  w.textBoxAt = nil
  eq(w.boxKind(12, 20, 4), "frame", "windows: only while the page marks it")
  local paper = { x = 0, y = 96, w = 160, h = 48, fill = { 248, 200, 120 }, at = 10, calls = 50 }
  eq(w.paperAt(paper, 8, 112, 10.001, 60), paper.fill, "windows: text in a coloured text box takes its colour")
  eq(w.paperAt(paper, 8, 80, 10.001, 60), nil, "windows: text above it keeps its white")
  eq(w.paperAt(paper, 8, 112, 10.5, 60), nil, "windows: a box from an earlier frame doesn't count")
  eq(w.paperAt(paper, 8, 112, 10.001, 3), nil, "windows: nor one from before the last present")
  local pal = w.onPaper({ { 255, 255, 255 }, { 1, 1, 1 }, { 2, 2, 2 }, { 0, 0, 0 } }, paper.fill)
  eq(table.concat(pal[1], ","), "248,200,120", "windows: the letters' paper is the box's colour")
  eq(pal[4][1], 0, "windows: the ink stays")
end

-- Emerald's cable car takes 15 colours at most: a sheet with more is cut
-- down to 15 for it -Elvie
do
  local gen3 = require("mods.facets.gen3")
  local d = love.image.newImageData(20, 1)
  for x = 0, 19 do d:setPixel(x, 0, x / 31, 0, 0, 1) end
  d:setPixel(19, 0, 0, 0, 0, 0)
  local out = gen3.fifteen(d)
  local seen, n, clear = {}, 0, true
  for x = 0, 19 do
    local r, g, b, al = out:getPixel(x, 0)
    if al > 0 then
      local k = math.floor(r * 31 + 0.5)
      if not seen[k] then seen[k] = true; n = n + 1 end
    elseif x ~= 19 then clear = false end
  end
  eq(n, 15, "cable car: 19 colours become 15")
  eq(clear and select(4, out:getPixel(19, 0)) == 0, true, "cable car: see-through stays see-through")
  local few = love.image.newImageData(4, 1)
  eq(gen3.fifteen(few), few, "cable car: a sheet already under 15 is left alone")
end

-- The GBA look takes FireRed's small walking sheets too -Elvie
do
  local gba = require("mods.facets.classic_gba")
  eq(gba.walks({ 16, 144, false }), true, "gba: a 16x16 walker (Little Boy)")
  eq(gba.walks({ 16, 288, false }), true, "gba: a 16x32 walker")
  eq(gba.walks({ 32, 32, false }), false, "gba: one frame isn't a walker")
  eq(gba.walks({ 16, 144, true }), false, "gba: a thing isn't a walker")
  local npcsK = require("mods.facets.classic_npcs")
  eq(select(2, npcsK.frameSize(16, 160)), 16, "gba: ten 16x16 frames are still 16 tall")
  eq(select(2, npcsK.frameSize(16, 288)), 32, "gba: a 16x32 sheet is 32 tall")
end

-- CREDITS on the Game Boy games -Elvie
do
  local cr = require("mods.facets.classic_credits")
  eq(cr.plain("HEART & SOUL theo#7722"), "HEART and SOUL theo-7722", "credits: letters the Game Boy font hasn't got")
  local lines = cr.wrap("Overworld sprites by PurpleZaffre (Zaffre's Overworlds)", 17)
  local long = 0
  for _, l in ipairs(lines) do long = math.max(long, #l) end
  eq(long <= 17, true, "credits: no line past the box")
  eq(#cr.wrap(string.rep("x", 40), 17), 3, "credits: a word longer than a line is cut")
  local metas = {
    ["assets/npcs/community/meta.json"] = { label = "COMMUNITY", credit = { "By KyleDove" } },
    ["assets/npcs/hns/meta.json"] = { label = "HEART & SOUL", credit = "Heart & Soul team" },
    ["assets/windows/tito/meta.json"] = { label = "TITO", credit = { "By Tito" } },
  }
  local rows = {
    { key = "classicNpcs", choices = { { "OFF", "__off" }, { "COMMUNITY", "community" }, { "FIRERED", "firered" } } },
    { key = "classicWindows", choices = { { "GAME", "game" }, { "FIRERED 1", "fr:1" }, { "TITO 1", "tito:1" }, { "TITO 2", "tito:2" } } },
  }
  local got = {}
  for _, e in ipairs(cr.entries(rows, function(rel) return metas[rel] end)) do
    if e.heading then got[#got + 1] = e.text end
  end
  metas["assets/npcs/kalarie/meta.json"] = { label = "KALARIE", credit = "By kalarie" }
  local withFills = {}
  for _, e in ipairs(cr.entries(rows, function(rel) return metas[rel] end, { "hns", "kalarie" })) do
    if e.heading then withFills[#withFills + 1] = e.text end
  end
  eq(withFills[4], "NPCS: KALARIE", "credits: every fill-in set")
  eq(table.concat(got, "|"), "FACETS|NPCS: COMMUNITY|NPCS: HEART & SOUL|WINDOWS: TITO|YOUR OWN GAMES",
    "credits: each set once, Heart & Soul with the NPCs, own games last")
end

-- WINDOWS and TEXT BOX on the Game Boy games -Elvie
do
  local W = require("mods.facets.classic_windows")
  local a, b, c = W.textParse("match", "fr:3")
  eq(tostring(a) .. "," .. tostring(c), "fr,3", "gb text box: MATCH with a FIRERED frame is FireRed's")
  a, b, c = W.textParse(nil, "libertytwins:5")
  eq(a .. "," .. b .. "," .. c, "set,libertytwins,5", "gb text box: MATCH with LIBERTY is its text box")
  eq(W.textParse("game", "fr:3"), nil, "gb text box: GAME is the game's")
  eq(W.textParse("fr", "game"), "fr", "gb text box: FIRERED on its own")
  a, b, c = W.textParse("tito:2", "fr:1")
  eq(b .. "," .. c, "tito,2", "gb text box: a set's on its own")
  eq(W.textParse("match", "game"), nil, "gb text box: MATCH with GAME is the game's")
  local frames, boxes = W.setChoices({ key = "libertytwins", label = "LIBERTY", styles = {
    { name = "1", frame = "f1.png", dialogue = "d.png" }, { name = "2", frame = "f2.png", dialogue = "d.png" } } })
  eq(#frames .. "," .. #boxes .. "," .. boxes[1][1], "2,1,LIBERTY", "gb windows: LIBERTY gives two frames, one text box")
  frames, boxes = W.setChoices({ key = "tito", label = "TITO", styles = {
    { name = "RED", dialogue = "r.png" }, { name = "WOODY", dialogue = "w.png" } } })
  eq(#frames .. "," .. boxes[2][1], "0,TITO WOODY", "gb windows: TITO gives text boxes only, by name")
end

-- COLORS on the Game Boy games: when Facets holds the full-colour mode -Elvie
do
  local c = require("mods.facets.classic_colors")
  local defaults = { classicNpcs = "__off", filter = "off", classicSize = "fit" }
  eq(c.holds("full", { classicNpcs = "__off", filter = "off" }, defaults), false, "colors: nothing on, the game's own")
  eq(c.holds("full", { classicNpcs = "community", filter = "off" }, defaults), true, "colors: a look on holds full colour")
  eq(c.holds("full", { classicNpcs = "__off", filter = "gray" }, defaults), true, "colors: the filter counts")
  eq(c.holds("game", { classicNpcs = "community" }, defaults), false, "colors: GAME never holds")
  eq(c.holds("full", { classicSize = "0.5" }, defaults), false, "colors: a SIZE row alone doesn't count")
end

-- Gen 2 BATTLE UI in wide battles: FireRed's text, HP bar and colours -Elvie
do
  local hud = require("mods.facets.classic_hud")
  eq(table.concat(hud.glyphs("Ab9"), ","), table.concat({ 0xBB, 0xD6, 0xAA }, ","), "battle ui: letters and digits in FireRed's charmap")
  eq(#hud.glyphs("A\xe2\x99\x82"), 2, "battle ui: the male mark is one glyph")
  eq(#hud.glyphs("A~B"), 2, "battle ui: anything else is left out")
  local px, colour = hud.hpBar(100, 100)
  eq(px .. colour, "48green", "battle ui: full HP")
  px, colour = hud.hpBar(40, 100)
  eq(px .. colour, "19yellow", "battle ui: under half is yellow")
  px, colour = hud.hpBar(1, 200)
  eq(px .. colour, "1red", "battle ui: never less than a pixel")
  px, colour = hud.hpBar(0, 100)
  eq(px .. colour, "0red", "battle ui: fainted")
  local c = hud.colours({ palettes = { healthbox = { from = { 0, 8456, 28671, 23387 }, to = { 0, 32767, 0, 31 } } } })
  eq(("%d,%d,%d"):format(c.text[1], c.cream[1], c.shadow[1]), "1,0,1", "battle ui: a set's palette recolours the text")
  c = hud.colours({})
  eq(math.floor(c.cream[3] * 31 + 0.5), 27, "battle ui: FireRed's own cream without one")
end

-- Achievements on the Game Boy games -Elvie
do
  local a = require("mods.facets.achievements")
  local opts = { classicNpcs = "community", classicTrainers = "ds", classicMons = "ds", classicSide = "mirrored",
    filter = "off" }
  local s = a.readClassic(function(k) return opts[k] end)
  check(s.classic and s.side == "front", "achievements: Gen 1/2 settings, MIRRORED counts as front")
  local e = a.earned(s, "trainer", nil)
  check(e.ids.to_the_future and not e.ids.advanced_class, "achievements: To the Future! without battle boxes on Gen 1/2")
  opts.classicNpcs, opts.classicTrainers, opts.classicMons = "gba_firered", "gba_emerald", "gba_firered"
  s = a.readClassic(function(k) return opts[k] end)
  e = a.earned(s, "trainer", "grass")
  check(e.ids.advanced_class and not e.ids.to_the_future, "achievements: Advanced Class with the GBA look")
  eq(e.scene, "grass", "achievements: the scene counts for Scenic Route")
  check(not a.earned(s, "wild", nil).ids.advanced_class, "achievements: a trainer battle only")
  local listed = false
  for _, row in ipairs(a.LIST) do if row.id == "advanced_class" then listed = true end end
  check(listed, "achievements: Advanced Class is registered")
end

-- Fixes from Emerald Lens: meta.json with a BOM or \u escapes, and the red
-- info line kept when room is short -Elvie
do
  local decode = require("mods.facets.npcs").decodeJson
  local got = decode("\239\187\191" .. '{"label": "X"}')
  eq(got and got.label, "X", "json: a BOM is skipped")
  eq(decode('{"a": "Pok\\u00e9mon"}').a, "Pok\195\169mon", "json: \\u00e9 is UTF-8")
  eq(decode('{"a": "\\u2764"}').a, "\226\157\164", "json: a three-byte character")
  eq(decode('{"a": "\\ud83d\\ude00"}').a, "\240\159\152\128", "json: a surrogate pair is one character")
  eq(decode('{"a": 1.5}').a, 1.5, "json: decimals")
  local screen = require("mods.facets.screen")
  local lines = { { text = "a" }, { text = "b", red = true }, { text = "c" } }
  local fit = screen.fitting(lines, 1)
  eq(#fit .. fit[1].text, "1b", "screen: the red line takes the only room")
  fit = screen.fitting(lines, 2)
  eq(fit[1].text .. fit[2].text, "ab", "screen: the rest keep their order")
  eq(#screen.fitting(lines, 5), 3, "screen: everything when it fits")
end

-- PERFORMANCE: Prism Importer's dumps, when it's installed -Elvie
do
  local P = require("mods.facets.prebuild")
  local all = { dppt = { state = "ready" }, bw2 = { state = "running", done = 42, total = 100 } }
  local pmod = { find = function(id)
    return id == "prism_importer" and { exports = { status = function() return all end } } or nil
  end }
  local got = P.imports(pmod)
  local text = {}
  for _, d in ipairs(got) do text[#text + 1] = d.name .. "=" .. d.label end
  eq(table.concat(text, ","), "DPPT=IMPORTED,HGSS=MISSING,B2W2=42%", "imports: imported, missing and importing")
  all.hgss, all.bw2 = { state = "failed" }, { state = "queued" }
  got = P.imports(pmod)
  eq(got[2].label .. ":" .. tostring(got[2].red) .. "," .. got[3].label, "FAILED:true,QUEUED", "imports: failed in red, and queued")
  all.dppt = { state = "needed" }
  eq(P.imports(pmod)[1].label, "NOT YET", "imports: picked but not imported yet")
  eq(P.imports({ find = function() return nil end }), nil, "imports: nothing without Prism Importer")
  eq(P.imports({}), nil, "imports: no mod.find")
  local broken = { find = function() return { exports = { status = function() error("x") end } } end }
  eq(P.imports(broken)[1].label, "MISSING", "imports: a failing status reads as missing")
end

-- WINDOWS on the Game Boy: a text box whose border sits on its inner side
-- tiles moves out so it clears the text; one drawn on the outer tiles
-- stays -Elvie
do
  local W = require("mods.facets.classic_windows")
  local FILL = { 248, 248, 248 }
  -- rows of the 16-pixel strips (outer to inner on the left, inner to
  -- outer on the right): "." clear, "f" fill, "b" border -Elvie
  local function atlas(leftStrip, rightStrip)
    return function(x, y)
      local cell = math.floor(y / 8) * 6 + math.floor(x / 8)
      local px = x % 8
      local ch
      if cell == 10 then ch = leftStrip:sub(px + 1, px + 1)
      elseif cell == 11 then ch = leftStrip:sub(9 + px, 9 + px)
      elseif cell == 12 then ch = rightStrip:sub(px + 1, px + 1)
      elseif cell == 13 then ch = rightStrip:sub(9 + px, 9 + px)
      else ch = "." end
      if ch == "." then return 0, 0, 0, 0 end
      if ch == "f" then return 248, 248, 248, 255 end
      return 59, 59, 59, 255
    end
  end
  -- LIBERTY: border at pixel 7 to 14 on the left, 1 to 8 on the right
  local l, r = W.sideShift(atlas(".......bbbbbbbbf", "fbbbbbbbb......."), FILL)
  eq(l .. "," .. r, "7,7", "windows: LIBERTY's sides move out 7 pixels")
  -- TITO: border from the outer edge, fill-coloured inside
  l, r = W.sideShift(atlas("bbbbbbbbbbbfffff", "fffffbbbbbbbbbbb"), FILL)
  eq(l .. "," .. r, "0,0", "windows: an outer border stays put")
  -- a border reaching in but no room outside: as far as the empty pixels go
  l, r = W.sideShift(atlas("...bbbbbbbbbbbbf", "fbbbbbbbbbbbbb.."), FILL)
  eq(l .. "," .. r, "3,2", "windows: never past the empty edge")
  -- the text box's sides take the nudge, and the top and bottom reach out
  local seen = {}
  W.dialogueCells(0, 12, 20, 6, function(cell, cx, cy, flip, dx)
    seen[#seen + 1] = cell .. "@" .. cx .. "," .. cy .. ":" .. dx
  end, 7, 7)
  local text = table.concat(seen, " ")
  check(text:find("0@0,12:-7", 1, true) and text:find("2@1,12:0", 1, true) and text:find("4@19,12:7", 1, true)
    and text:find("11@1,14:-7", 1, true) and text:find("12@18,14:7", 1, true), "windows: shifted cells")
end

-- YOUR SIDE in Crystal: which part of the animation sheet a frame is -Elvie
do
  local A = require("mods.facets.classic_side_anim")
  eq(A.frameRect(0, 56, 56, 224), nil, "side anim: frame 0 is the still picture")
  local x, y, w, h = A.frameRect(2, 56, 56, 224)
  eq(x .. "," .. y .. "," .. w .. "," .. h, "0,112,56,56", "side anim: frame 2 is the third picture down")
  eq(A.frameRect(4, 56, 56, 224), nil, "side anim: nothing past the sheet")
  eq(A.install({}, {}, function() return "front" end), false, "side anim: stays out without the battle's functions")
end

-- WINDOWS on the Game Boy: only a frame's own inside gets the fill -Elvie
do
  local W = require("mods.facets.classic_windows")
  -- 6x6: "." see-through, "#" border. The corner is open to the outside,
  -- the middle is closed in by the border -Elvie
  local rows = { "..####", ".#...#", "#....#", "#....#", "#....#", "######" }
  local inside = W.insideMask(function(x, y) return rows[y + 1]:sub(x + 1, x + 1) == "." end, 6, 6)
  eq(inside[0] and "in" or "out", "out", "frame mask: the rounded corner is outside")
  eq(inside[1] and "in" or "out", "out", "frame mask: ...all of it")
  eq(inside[2 * 6 + 2] and "in" or "out", "in", "frame mask: inside the border takes the fill")
  eq(inside[1 * 6 + 1] and "in" or "out", "out", "frame mask: the border itself isn't filled")
end

-- POKEMON from the DS games (ds.lua, through Prism Importer) -Elvie
do
  local D = require("mods.facets.ds")
  eq(D.monId("dppt", "front", false, 25, nil, ""), "normal/025/front", "ds: a plain front")
  eq(D.monId("hgss", "back", true, 6, nil, ""), "shiny/006/back", "ds: a shiny back")
  eq(D.monId("dppt", "front", false, 201, 1, ""), "normal/201/front/form/b", "ds: Unown B by letter in Gen 4")
  eq(D.monId("dppt", "front", false, 201, 27, ""), "normal/201/front/form/question_mark", "ds: Unown ?")
  eq(D.monId("bw2", "front", false, 201, 1, ""), "normal/201/front/form/1", "ds: Unown B by number in Black 2/White 2")
  eq(D.monId("dppt", "front", false, 351, nil, "_rainy"), "normal/351/front/form/rain", "ds: Castform's rain form")
  eq(D.monId("bw2", "front", false, 386, nil, "_speed"), "normal/386/front/form/3", "ds: Deoxys Speed in Black 2/White 2")
  eq(D.monId("dppt", "front", false, "egg"), "normal/egg/normal", "ds: the egg")
  eq(D.monId("bw2", "front", false, "egg"), nil, "ds: Black 2/White 2 has no egg picture")
  local keep, k = D.fitPlan(60, 50, false)
  eq(keep .. "," .. k, "50,1", "ds: a picture that fits stays as it is")
  keep, k = D.fitPlan(80, 80, false)
  eq(keep .. "," .. k, "80,0.8", "ds: a big front shrinks whole")
  keep, k = D.fitPlan(60, 78, true)
  eq(keep .. "," .. k, "64,1", "ds: a tall back keeps its top 64 rows")
  keep, k = D.fitPlan(80, 78, true)
  eq(keep .. "," .. k, "64,0.8", "ds: a wide back is cropped, then shrinks")
  eq(D.altFrame("dppt", 2), 1, "ds: Gen 4's second frame")
  eq(D.altFrame("bw2", 24), 12, "ds: the middle of Black 2/White 2's idle")
  eq(D.altFrame("bw2", 1), nil, "ds: a single frame has no second")
  local api = { apiVersion = 1, status = function() return { dppt = { state = "ready" }, hgss = { state = "needed" } } end }
  local mod = { find = function(id) return id == "prism_importer" and { exports = api } or nil end }
  local got = {}
  for _, g in ipairs(D.picked(D.api(mod))) do got[#got + 1] = g.label end
  eq(table.concat(got, ","), "DPPT,HGSS", "ds: a choice for each dump picked, imported or not")
  eq(D.state(D.api(mod), "bw2"), "absent", "ds: a dump not picked")
  eq(D.api({ find = function() return nil end }), nil, "ds: nothing without Prism Importer")
end

-- ITEMS (classic_items.lua): what an item ball shows, and its icon's
-- names in FireRed and HeartGold -Elvie
do
  local I = require("mods.facets.classic_items")
  local data = { items = { POTION = { index = 18 }, TM_FIRE_PUNCH = { index = 200, teaches = "FIRE_PUNCH" },
    TM_CURSE = { index = 192, teaches = "CURSE" } },
    moves = { FIRE_PUNCH = { type = "FIRE" }, BLIZZARD = { type = "ICE" }, PSYCHIC_M = { type = "PSYCHIC_TYPE" },
      CURSE = { type = "CURSE_TYPE" } } }
  eq(I.what({ item = "POTION" }, data, "SPRITE_POKE_BALL").name, "POTION", "items: Red's item ball")
  eq(I.what({ item = "TM_BLIZZARD" }, data, "SPRITE_POKE_BALL").tm, "ICE", "items: Red's TM by its move's type")
  eq(I.what({ itemball = { item = 18 } }, data, "SPRITE_POKE_BALL").name, "POTION", "items: Gold's item ball by number")
  eq(I.what({ itemball = { item = 200 } }, data, "SPRITE_POKE_BALL").tm, "FIRE", "items: Gold's TM by what it teaches")
  eq(I.what({ itemball = { item = 192 } }, data, "SPRITE_POKE_BALL").tm, "NORMAL", "items: Curse's ??? type is a Normal disc")
  local gift = I.what({ item = "0" }, data, "SPRITE_POKE_BALL")
  check(gift.gift and gift.name == "POKE_BALL", "items: a ball with a Pokemon in it is a Poke Ball")
  eq(I.what({ item = "POTION" }, data, "SPRITE_YOUNGSTER"), nil, "items: only balls")
  eq(I.what({ itemball = { item = 999 } }, data, "SPRITE_POKE_BALL"), nil, "items: an unknown item stays the ball")
  local fr = { POTION = 13, ELIXIR = 36, TM05 = 293, TM35 = 323, TM24 = 312 }
  eq(I.gbaNumber({ name = "POTION" }, fr), 13, "items: FireRed's Potion")
  eq(I.gbaNumber({ name = "ELIXER" }, fr), 36, "items: Red's ELIXER is FireRed's ELIXIR")
  eq(I.gbaNumber({ tm = "FIRE" }, fr), 323, "items: a Fire TM is FireRed's TM35 disc")
  eq(I.gbaNumber({ tm = "BUG" }, fr), 293, "items: no Bug TM in FireRed, a Normal disc")
  eq(I.gbaNumber({ name = "LEVEL_BALL" }, fr), nil, "items: FireRed has no Level Ball")
  eq(I.dsName({ name = "LEVEL_BALL" }), "level_ball", "items: HeartGold's Level Ball")
  eq(I.dsName({ name = "MIRACLEBERRY" }), "lum_berry", "items: MIRACLEBERRY is a Lum Berry")
  eq(I.dsName({ tm = "BUG" }), "tm89", "items: HeartGold's Bug disc")
  local fs, fw, fh = I.fit(20, 18)
  eq(fw .. "x" .. fh, "16x14", "items: an icon's art shrunk to fit the tile")
  eq(I.fit(14, 12), 1, "items: ...and art that fits stays as it is")
  local _, sw, sh = I.fit(20, 18, I.BOX.small)
  eq(sw .. "x" .. sh, "12x11", "items: SMALL fits the art in 12x12")
  eq(I.BOX.big, nil, "items: BIG keeps the icon as it is")
  local x, y = I.place(100, 50, 24, 24, { 2, 3, 22, 21 })
  eq(x .. "," .. y, "96,45", "items: an icon centred on its tile, its foot on the tile's foot")
end

-- ITEMS on the GBA games (items3.lua): the item an item ball's script
-- gives, and its names -Elvie
do
  local I3 = require("mods.facets.items3")
  local CI = require("mods.facets.classic_items")
  local ball = { { 32768, 34, op = "setorcopyvar" }, { 32769, 1, op = "setorcopyvar" }, { op = "callstd", std = 1 } }
  eq(I3.itemOf(ball), 34, "items3: an item ball's item, from its script")
  local names = I3.names({ NONE = 0, POTION = 13, POKE_BALL = 4, EXP_SHARE = 182, TM05 = 293 })
  eq(I3.what(ball, { [34] = "CARBOS" }).name, "CARBOS", "items3: ...by name")
  local trap = { { op = "lock" }, { 101, 34, op = "setwildbattle" } }
  local w = I3.what(trap, names)
  check(w.gift and w.number == 4 and w.name == "POKE_BALL", "items3: a ball with a Pokemon in it is a Poke Ball")
  eq(names[0], nil, "items3: no item 0")
  eq(I3.dsName({ name = "EXP_SHARE" }, CI.ALIASES), "exp__share", "items3: HeartGold's Exp. Share")
  eq(I3.dsName({ name = "TM05" }, CI.ALIASES), "tm05", "items3: HeartGold's TM05")
  eq(I3.dsName({ name = "TWISTED_SPOON" }, CI.ALIASES), "twistedspoon", "items3: one word in HeartGold")
  eq(CI.dsName({ name = "TWISTEDSPOON" }), "twistedspoon", "items: Gold's TWISTEDSPOON in HeartGold")
  eq(CI.gbaNumber({ name = "TWISTEDSPOON" }, { TWISTED_SPOON = 214 }), 214, "items: ...and in FireRed")
  local strip = string.rep("a", 2304) .. string.rep("b", 2304)
  eq(I3.slice(strip, 1):sub(1, 1), "b", "items3: Emerald's second icon")
  eq(I3.slice(strip, 2), nil, "items3: ...and none past the end")
end

-- Thrown balls (classic_balls.lua, gbc_ball.lua): how the game's ball is
-- turned, where it is, and Crystal's ball colours -Elvie
do
  local B = require("mods.facets.classic_balls")
  eq(B.gen1Pose({ { tile = 2 }, { tile = 18 } }), "closed", "balls: Red's closed ball")
  local p, d = B.gen1Pose({ { tile = 7, xf = true }, { tile = 6, xf = true } })
  eq(p .. d, "tilt-1", "balls: Red's ball tipped the other way")
  eq(select(2, B.gen1Pose({ { tile = 6 }, { tile = 7 } })), 1, "balls: ...and the first way")
  eq(B.gen2Pose({ { index = 0 }, { index = 1 } }), "closed", "balls: Crystal's closed ball")
  p, d = B.gen2Pose({ { index = 2, xflip = true }, { index = 3 } })
  eq(p .. d, "tilt-1", "balls: Crystal's tipped ball, mirrored")
  eq(B.gen2Pose({ { index = 7 }, { index = 7, xflip = true } }), "open", "balls: Crystal's open ball")
  local cx, cy = B.middle({ { x = 40, y = 60 }, { x = 48, y = 60 }, { x = 40, y = 68 }, { x = 48, y = 68 } })
  eq(math.floor(cx) .. "," .. math.floor(cy), "40,52", "balls: the middle of the ball's four tiles")
  local G = require("mods.facets.gbc_ball")
  local pals = G.parsePalettes("return {\n  battleObjects = {\n    PAL_BATTLE_OB_RED = {\n      { 255, 255, 255 },\n      { 248, 120, 80 },\n      { 200, 0, 0 },\n      { 0, 0, 0 },\n    },\n  },\n  other = {\n  },\n}")
  eq(pals and pals.PAL_BATTLE_OB_RED[3][1], 200, "gbc ball: Crystal's ball colours read")
  eq(G.COLOURS[3], "PAL_BATTLE_OB_YELLOW", "gbc ball: an Ultra Ball is yellow")
end

-- MAP TIME (filter.lua): the light fades in and out -Elvie
do
  local F = require("mods.facets.filter")
  local night = { 0.58, 0.64, 0.9 }
  eq(F.mapBlend(night, 0), nil, "map time: no light at 0")
  eq(F.mapBlend(night, 1), night, "map time: the hour's light at 1")
  local half = F.mapBlend(night, 0.5)
  eq(math.floor(half[1] * 100 + 0.5), 79, "map time: halfway between white and the light")
  eq(F.mapBlend(nil, 1), nil, "map time: no light when there's none to fade")
end

-- CLEAR HUD on the GBA games (clearhud3.lua): what's taken out -Elvie
do
  local C = require("mods.facets.clearhud3")
  eq(select(2, C.parts("all")), true, "clear hud: ALL clears the text boxes")
  eq(table.concat({ tostring(C.parts("on")), tostring(select(2, C.parts("on"))) }, ","), "true,false", "clear hud: an early ON is HUD")
  eq(C.parts("off"), false, "clear hud: OFF clears nothing")
  local lc = C.lightColours({ fg = { 0.26, 0.26, 0.26, 1 }, shadow = { 0.8, 0.8, 0.8, 1 }, bg = { 1, 1, 1, 0 } })
  eq(lc.fg, C.LIGHT, "clear hud: ALL's dark words go light")
  eq(lc.shadow, C.DARK, "clear hud: ...their shadow dark")
  eq(lc.bg[4], 0, "clear hud: ...the paper left alone")
  local red = C.lightColours({ fg = { 0.9, 0.2, 0.2, 1 } }).fg
  check(red[1] > red[2] + 0.3, "clear hud: a red word stays red, lightened")
  check(C.isPaper(1, 1, 27 / 31), "clear hud: FireRed's cream is paper")
  check(C.isPaper(27 / 31, 26 / 31, 22 / 31), "clear hud: ...and the letters' pale shadow")
  check(C.isPaper(0, 0, 0, 0), "clear hud: nothing is paper")
  check(not C.isPaper(8 / 31, 8 / 31, 8 / 31), "clear hud: the letters stay")
  check(not C.isPaper(0.3, 0.9, 0.3), "clear hud: the HP bar's green stays")
end

-- OmniUI (omni.lua): on while it's running and its MODERN HIGH-RES UI is,
-- and Facets steps aside for it -Elvie
do
  local O = require("mods.facets.omni")
  local game = { mods = { modOptions = {} } }
  local there = { find = function(id) return id == "omni_ui" and { id = id, exports = {} } or nil end, game = game }
  check(O.on(there), "omni: OmniUI running, its UI on by default")
  game.mods.modOptions.omni_ui = { overlay = false }
  check(not O.on(there), "omni: ...and off with MODERN HIGH-RES UI off")
  game.mods.modOptions.omni_ui = { overlay = true }
  check(O.on(there, game), "omni: ...and on again")
  check(not O.on({ find = function() return nil end, game = game }), "omni: nothing without OmniUI")
  check(not O.on(nil), "omni: nothing without a mod")
end

-- WoobleView (wooble.lua): Facets' battle pictures tagged for its Battle
-- Fit, once each, with their side, height and art; never another mod's -Elvie
do
  local W = require("mods.facets.wooble")
  local tags, fit = {}, true
  local ex = {
    isActive = function() return true end,
    fitEnabled = function() return fit end,
    tag = function(img, spec) tags[#tags + 1] = { img = img, spec = spec } end,
    tagOf = function(img) return img.packs and {} or nil end,
  }
  local fakeMod = { find = function(id) return id == "gen3-hd-sprites" and { exports = ex } or nil end }
  check(W.fitting(fakeMod), "wooble: Battle Fit seen on")
  check(not W.fitting({ find = function() return nil end }), "wooble: ...and not without WoobleView")
  local data = { getDimensions = function() return 8, 8 end,
    getPixel = function(_, x, y) return 0, 0, 0, (x >= 2 and x <= 5 and y >= 3 and y <= 6) and 1 or 0 end }
  eq(table.concat(W.artBox(data), ","), "2,3,6,7", "wooble: the art's box in the picture")
  local img = { getDimensions = function() return 64, 64 end }
  local realHeight = W.height
  W.height = function(sp) return sp == 16 and 0.3 or nil end
  W.tag(fakeMod, { image = img, imageData = data }, "enemy", 16)
  W.tag(fakeMod, { image = img, imageData = data }, "enemy", 16)
  eq(#tags, 1, "wooble: a picture tagged once")
  local t = tags[1] and tags[1].spec or {}
  eq(string.format("%s %g %s %d", t.side, t.height or 0, tostring(t.texture == img), t.top or -1), "enemy 0.3 true 3",
    "wooble: its side, height, texture and art's top")
  W.tag(fakeMod, { image = { getDimensions = function() return 64, 64 end, packs = true } }, "player", 16)
  eq(#tags, 1, "wooble: a picture another mod tagged is left to it")
  W.tag(fakeMod, { image = { getDimensions = function() return 64, 64 end } }, "player", 999)
  eq(#tags, 1, "wooble: no height, no tag")
  fit = false
  W.tag(fakeMod, { image = { getDimensions = function() return 64, 64 end } }, "player", 16)
  eq(#tags, 1, "wooble: nothing without Battle Fit")
  W.height = realHeight
end

-- WoobleView's Field HD (wooble.lua): an NPC sheet tagged to stand as tall
-- as the game's own, its copies in other colours tagged with it
do
  local W = require("mods.facets.wooble")
  -- frames of fw x fh stacked in a column, frame i drawn on rows art[i][1]..art[i][2]
  local function sheet(fw, fh, art)
    return { getDimensions = function() return fw, fh * #art end,
      getPixel = function(_, x, y)
        local a = art[math.floor(y / fh) + 1]
        local r = y % fh
        return 0, 0, 0, (x == math.floor(fw / 2) and r >= a[1] and r <= a[2]) and 1 or 0
      end }
  end
  eq(W.artHeight(sheet(4, 4, { { 1, 2 }, { 0, 3 } }), 4, 4, 2), 4, "wooble npc: the tallest frame's art")
  eq(W.artHeight(sheet(4, 4, { { 1, 2 }, { 0, 3 } }), 4, 4, 1), 2, "wooble npc: ...in the first n frames")
  local function rec(fw, fh, top, n)
    local art = {}
    for i = 1, n do art[i] = { top, fh - 1 } end
    return { imageData = sheet(fw, fh, art), width = fw, height = fh, frameCount = n }
  end
  local vanilla = rec(16, 32, 12, 9)   -- the game's: 20 tall
  local ours = rec(32, 32, 6, 9)       -- the set's: 26 tall
  eq(string.format("%.3f", W.npcScale(vanilla, ours)), "0.769", "wooble npc: drawn at the game's height over ours")
  eq(W.npcScale(vanilla, rec(32, 32, 12, 9)), nil, "wooble npc: as tall as the game's, left as it is")
  eq(W.npcScale(rec(16, 32, 22, 9), rec(32, 32, 2, 9)), W.NPC_MIN, "wooble npc: never below half")
  local tags = {}
  local ex = { isActive = function() return true end, features = { frame = true },
    tag = function(img, spec) tags[#tags + 1] = { img = img, spec = spec } end }
  local fakeMod = { find = function(id) return id == "gen3-hd-sprites" and { exports = ex } or nil end }
  ours.image, ours.quads = {}, {}
  W.tagNpc(fakeMod, ours, vanilla, 77)
  local t = tags[1] and tags[1].spec or {}
  eq(string.format("%.3f %s %s", t.scale or 0, tostring(t.anchor), table.concat(t.frame or {}, "x")), "0.769 feet 32x32",
    "wooble npc: its size, standing on its feet, by its frames")
  W.followCopy(fakeMod, { image = {}, quads = ours.quads })
  eq(#tags, 2, "wooble npc: a copy sharing its quads (a palette swap) tagged too")
  eq(tags[2] and tags[2].spec, t, "wooble npc: ...the same way")
  W.followCopy(fakeMod, { image = {}, quads = {} })
  eq(#tags, 2, "wooble npc: another sheet's copy left alone")
  -- Ruby to Emerald's reflections: copies kept by id and colours as they're made
  local fx = { _images = {} }
  local was = package.loaded["src.core.game3.field_effects_rse"]
  package.loaded["src.core.game3.field_effects_rse"] = fx
  W.watchReflections(fakeMod, 77)
  local kept = fx._images[77]
  check(type(kept) == "table", "wooble npc: its reflection copies watched")
  kept[4359] = { image = {}, width = 32, height = 32 }
  eq(#tags, 3, "wooble npc: a reflection copy tagged as it's kept")
  eq(kept[4359].width, 32, "wooble npc: ...and kept as it was")
  W.watchReflections(fakeMod, 12)
  eq(fx._images[12], nil, "wooble npc: nothing for a sheet that isn't tagged")
  package.loaded["src.core.game3.field_effects_rse"] = was
  ex.features = {}
  local other = rec(32, 32, 6, 9)
  other.image, other.quads = {}, {}
  W.tagNpc(fakeMod, other, vanilla, 78)
  eq(#tags, 3, "wooble npc: nothing with a WoobleView that can't grow a reflection with its frame")
  W.forgetNpcs()
end

-- BW ANIM (bw.lua): which frame of Black/White's idle is showing -Elvie
do
  local B = require("mods.facets.bw")
  local sp = { durations = { 10, 10, 10, 10 }, loopStartFrame = 1 }
  eq(B.frameAt(sp, 0), 0, "bw: starts on frame 0")
  eq(B.frameAt(sp, 25), 2, "bw: 25 ticks in is the third frame")
  eq(B.frameAt(sp, 40), 1, "bw: after the end it loops from loopStartFrame")
  eq(B.frameAt(sp, 75), 1, "bw: ...and keeps looping there")
  eq(B.frameAt({ durations = { 5 } }, 99), 0, "bw: a single frame stays")
  eq(B.frameAt({}, 10), 0, "bw: no timings, the first frame")
  eq(B.external({ find = function(id) return id == "BW-Animated-Sprites" and {} or nil end }), true, "bw: DarkHeros' mod found")
  eq(B.external({ find = function() return nil end }), false, "bw: ...or not")
  -- a Gen 4 sheet: two 8x8 frames, drawn at (2,3) in one and (5,6) in the
  -- other -Elvie
  local sheet = love.image.newImageData(16, 8)
  sheet:setPixel(2, 3, 1, 0, 0, 1)
  sheet:setPixel(8 + 5, 6, 0, 1, 0, 1)
  local api = { imageData = function(game, pack, id)
    return sheet, { sprite = { width = 8, height = 8, columns = 2, frames = 2 } }
  end }
  local src = B.dsSource(api, "dppt")
  local data, sprite = src.load("normal/006/front")
  eq(table.concat(sprite.durations, ","), "60,20", "bw: Gen 4's two frames get the beat")
  eq(B.frameAt(sprite, 70), 1, "bw: ...the second frame after the still one")
  eq(B.frameAt(sprite, 85), 0, "bw: ...and round again")
  eq(table.concat(B.box(data, sprite), ","), "2,3,4,4", "bw: the box takes in both frames' drawing")
  local cut = B.cut(data, sprite, 1, false, B.box(data, sprite))
  local w, h = cut:getDimensions()
  eq(w .. "x" .. h, "4x4", "bw: each frame is cut to the shared box")
  local _, g = cut:getPixel(3, 3)
  eq(g, 1, "bw: ...the second frame's pixel where it belongs")
end

-- Pokémon animations on Red, Blue and Yellow (classic_gen1_anim.lua):
-- a frame out of a column sheet, tinted like the game's own -Elvie
do
  local G1 = require("mods.facets.classic_gen1_anim")
  local sheet = love.image.newImageData(8, 24)
  sheet:setPixel(1, 8 + 2, 0.6, 0.6, 0.6, 1)
  local f = G1.slot(sheet, 8, 1)
  local w, h = f:getDimensions()
  eq(w .. "x" .. h, "8x8", "gen1 anim: a frame is one square")
  local r = f:getPixel(1, 2)
  eq(r, 0.6, "gen1 anim: ...the second one's pixel")
  eq(G1.slot(sheet, 8, 3), nil, "gen1 anim: past the sheet's end, nothing")
  G1.tint(f, { { 255, 255, 255 }, { 255, 0, 0 }, { 0, 0, 255 }, { 0, 0, 0 } })
  local tr, tg, tb = f:getPixel(1, 2)
  eq(("%d,%d,%d"):format(tr, tg, tb), "1,0,0", "gen1 anim: a light grey takes the palette's second colour")
  -- ANIMATION: LOOP plays Crystal's script, rests on the still, and
  -- starts again -Elvie
  local Fake = {}
  Fake.__index = Fake
  function Fake.new() return setmetatable({ t = 0 }, Fake) end
  function Fake:update() self.t = self.t + 1 end
  function Fake:finished() return self.t >= 3 end
  function Fake:currentFrame() return self.t end
  local at = G1.loop(Fake, {}, 1 / 60 * 2)
  local seen = {}
  for tick = 1, 9 do seen[#seen + 1] = at(tick / 60) end
  eq(table.concat(seen, ","), "1,2,0,0,1,2,0,0,1", "gen1 anim: a loop rests on the still, then plays again")
  local once = G1.once(Fake, {})
  eq(once(2 / 60), 2, "gen1 anim: once plays...")
  eq(once(5 / 60), nil, "gen1 anim: ...and ends")
end

-- Pokémon Pink's Clefairy (classic_npcs.lua): Pink found by its partner
-- mod -Elvie
do
  local C = require("mods.facets.classic_npcs")
  eq(C.pink({ find = function(id) return id == "pink_partner" and {} or nil end }), true, "pink: found by its partner mod")
  eq(C.pink({ find = function() return nil end }), false, "pink: ...not without it")
  eq(C.pink({}), false, "pink: ...nor without a way to look")
end

-- Gen 3's woods take the forest scene (gbui.lua) -Elvie
do
  local U = require("mods.facets.gbui")
  eq(U.forestKey("grass", 59), "long_grass", "woods: Petalburg Woods' grass is the forest")
  eq(U.forestKey("grass", 126), "long_grass", "woods: ...and Viridian Forest's")
  eq(U.forestKey("grass", 16), "grass", "woods: a route's grass stays grass")
  eq(U.forestKey("cave", 59), "cave", "woods: anything but grass stays itself")
  eq(U.forestKey("grass", nil), "grass", "woods: no map, no change")
end

-- Boxes hugging a battle scene (classic_windows.lua): the see-through
-- lines round a border, and a frame's edges moved out to the screen's -Elvie
do
  local W = require("mods.facets.classic_windows")
  -- one 8x8 cell (cols 1) drawn from row 3 and column 2 down/right -Elvie
  local function pixel(x, y) return 0, 0, 0, (y >= 3 and x >= 2 and x <= 6) and 1 or 0 end
  eq(W.clearLines(pixel, 1, 0, "top"), 3, "hug: clear lines on top")
  eq(W.clearLines(pixel, 1, 0, "left"), 2, "hug: ...on the left")
  eq(W.clearLines(pixel, 1, 0, "right"), 1, "hug: ...on the right")
  eq(W.clearLines(pixel, 1, 0, "bottom"), 0, "hug: ...none at the bottom")
  local got = {}
  W.frameCells(0, 13, 4, 5, function(i, cx, cy, dy, dx)
    got[#got + 1] = ("%d@%d,%d%+d%+d"):format(i, cx, cy, dx, dy)
  end, 3, 2, 2, 1)
  local all = table.concat(got, " ")
  check(all:find("0@0,13-2-3", 1, true) ~= nil, "hug: the top-left corner goes up and out")
  check(all:find("8@3,17+1+2", 1, true) ~= nil, "hug: the bottom-right corner goes down and out")
  check(all:find("1@0,13+0-3", 1, true) ~= nil, "hug: the top edge runs on to the moved corner")
  check(all:find("3@0,14-2-3", 1, true) ~= nil, "hug: the side runs up to the moved top")
end

-- Scenes in the light of the hour (classic_scenes.lua): outdoors only,
-- on the Game Boy games' own hours -Elvie
do
  local S = require("mods.facets.classic_scenes")
  eq(table.concat({ S.daytime(3), S.daytime(4), S.daytime(9), S.daytime(10), S.daytime(16), S.daytime(17),
    S.daytime(19), S.daytime(20) }, ","), "NITE,MORN,MORN,DAY,DAY,EVE,EVE,NITE",
    "scenes: morning 4 to 10, day to 17, evening to 20, night after")
  eq(S.lightFor("town", 18), S.LIGHT.EVE, "scenes: ...in the evening, evening's")
  eq(S.lightFor("grass", 22), S.LIGHT.NITE, "scenes: outdoors at night, night's light")
  eq(S.lightFor("route", 7), S.LIGHT.MORN, "scenes: ...in the morning, morning's")
  eq(S.lightFor("grass", 13), nil, "scenes: by day, as drawn")
  eq(S.lightFor("cave", 22), nil, "scenes: indoors and underground, as drawn")
  eq(S.lightFor(nil, 22), nil, "scenes: no scene, nothing")
end

-- Kanto Reforged's strips on YOUR SIDE (classic_kr.lua): only while it's
-- loaded, played twice through like the foe's, mirrored when asked -Elvie
do
  local K = require("mods.facets.classic_kr")
  package.loaded[K.MODULE] = nil
  eq(K.owns({}, { species = "TREECKO" }), false, "kr: without Kanto Reforged, nothing is its")
  local meta = { frameCount = 2, frontW = 4, frontH = 4, durations = { 1000 / 60, 1000 / 60 } }
  package.loaded[K.MODULE] = {
    prefersKrAnim = function(species) return species == "TREECKO" end,
    meta = function() return meta end,
    stripPath = function() return "strip.png" end,
    stepState = function(st, m)
      st.timer = st.timer + 1
      if st.timer < 1 then return end
      st.timer = 0
      if st.frame + 1 > m.frameCount then
        st.cycles = st.cycles + 1
        if st.cycles >= 2 then st.done = true; st.frame = 1; return end
        st.frame = 1
      else
        st.frame = st.frame + 1
      end
    end,
  }
  eq(K.owns({}, { species = "TREECKO" }), true, "kr: its own Pokémon are its")
  eq(K.owns({}, { species = "PIDGEY" }), false, "kr: ...and the game's aren't")
  local strip = K.strip({}, { species = "TREECKO" })
  eq(strip and strip.path, "strip.png", "kr: the strip it plays")
  local p = K.player(strip.meta)
  local seen = {}
  for _ = 1, 6 do seen[#seen + 1] = tostring(p.step()) end
  eq(table.concat(seen, ","), "2,1,2,nil,nil,nil", "kr: twice through, then done")
  local data = love.image.newImageData(8, 4)
  data:setPixel(4, 1, 1, 0, 0, 1)
  local f = K.cut(data, meta, 2, true)
  local r = f:getPixel(3, 1)
  eq(r, 1, "kr: the second frame, mirrored")
  eq(K.cut(data, meta, 3, false), nil, "kr: past the strip's end, nothing")
  -- ANIMATION: LOOP goes round for good, OFF stops on the still at once -Elvie
  K.mode = function() return "loop" end
  local looping = K.player(strip.meta)
  local run = {}
  for _ = 1, 8 do run[#run + 1] = tostring(looping.step()) end
  eq(table.concat(run, ","), "2,1,2,1,2,1,2,1", "kr: LOOP, round and round")
  K.mode = function() return "off" end
  eq(K.player(strip.meta).step(), nil, "kr: OFF, the still from the start")
  K.mode = function() return "intro" end
  package.loaded[K.MODULE] = nil
end

-- Yellow's partner as HeartGold's walking Pikachu: standing frames as
-- they are, steps a pixel higher -Elvie
do
  local N = require("mods.facets.classic_npcs")
  local sheet = love.image.newImageData(256, 32)
  sheet:setPixel(2 * 32 + 5, 20, 1, 1, 0, 1) -- down, first frame
  sheet:setPixel(3 * 32 + 5, 20, 0, 1, 1, 1) -- down, second frame
  local col = N.hgssPikachu({ imageData = function() return sheet end })
  local _, _, _, a = col:getPixel(5, 20)
  eq(a, 1, "hgss pikachu: down stands on its first frame, where it was")
  local r, g, b = col:getPixel(5, 3 * 32 + 19)
  eq(("%d,%d,%d"):format(r, g, b), "0,1,1", "hgss pikachu: its first step is the second frame, a pixel up")
  local r2, g2, b2 = col:getPixel(5, 4 * 32 + 19)
  eq(("%d,%d,%d"):format(r2, g2, b2), "0,1,1", "hgss pikachu: its second step the second frame too, so it changes feet every step")
end

-- The start menu help box: letters in a line of game text -Elvie
do
  local W = require("mods.facets.classic_windows")
  eq(W.letters("Party <PK><MN>"), 8, "help box: <PK><MN> are a letter each")
  eq(W.letters("POKéMON"), 7, "help box: é is one letter")
  eq(W.letters("key device"), 10, "help box: key device fills the box")
end

-- Full-colour art in four greys for Gen 1: outline black, near-white
-- white, each colour area one flat shade -Elvie
do
  local C = require("mods.facets.classic")
  local src = love.image.newImageData(5, 1)
  src:setPixel(0, 0, 0.05, 0.05, 0.05, 1) -- outline
  src:setPixel(1, 0, 0.95, 0.95, 0.95, 1) -- white
  src:setPixel(2, 0, 0.9, 0.8, 0.1, 1)    -- yellow
  src:setPixel(3, 0, 0.92, 0.82, 0.12, 1) -- the same yellow, a touch lighter
  src:setPixel(4, 0, 0.6, 0.2, 0.1, 1)    -- dark red
  local out = C.shades(src)
  local function v(x) local r = out:getPixel(x, 0) return ("%.2f"):format(r) end
  eq(v(0), "0.00", "shades: the outline stays black")
  eq(v(1), "1.00", "shades: near-white stays white")
  eq(v(2) == v(3), true, "shades: one colour area is one shade")
  eq(v(4), "0.33", "shades: a dark red is the darker grey, not the outline")
  eq(v(2), "0.67", "shades: the yellow is the lighter grey")
end

-- The DS games on the Game Boy games (classic_ds.lua) -Elvie
do
  local C = require("mods.facets.classic_ds")
  eq(C.game("ds_dppt"), "dppt", "classic ds: a dump's choice")
  eq(C.game("ds"), nil, "classic ds: ...not the shipped DS set")
  eq(C.game("ds_nope"), nil, "classic ds: ...nor a dump that isn't one")
  -- two 8x8 frames, drawn at (2,3) and (5,6) -Elvie
  local sheet = love.image.newImageData(16, 8)
  sheet:setPixel(2, 3, 1, 0, 0, 1)
  sheet:setPixel(8 + 5, 6, 0, 1, 0, 1)
  local sprite = { width = 8, height = 8, columns = 2, frames = 2 }
  local fr = C.frames(sheet, sprite, false, false)
  eq(#fr, 2, "classic ds: one picture per frame")
  local w, h = fr[1]:getDimensions()
  eq(w .. "x" .. h, "4x4", "classic ds: each cut to the box round both")
  local _, g = fr[2]:getPixel(3, 3)
  eq(g, 1, "classic ds: ...the second frame's pixel in place")
  local m = C.frames(sheet, sprite, false, true)
  local r = m[1]:getPixel(3, 0)
  eq(r, 1, "classic ds: mirrored for MIRRORED")
end

-- SCENERY on the Game Boy games: the window round the screen, and GBC
-- colours -Elvie
do
  local Sc = require("mods.facets.classic_scenes")
  eq(Sc.coverScale(160, 144, 1024, 768, 1), 6.4, "scenes: the backdrop covers the window's width")
  eq(Sc.coverScale(240, 160, 800, 720, 1), 4.5, "scenes: ...or its height, whichever needs more")
  eq(Sc.coverScale(100, 100, 200, 100, 1.5), 3, "scenes: ...zoomed in a little more")
  do
    -- the GBA games' battle backgrounds -Elvie
    local GB = require("mods.facets.gba_bg")
    eq(table.concat(GB.candidates("forest"), ","), "forest,long_grass,grass,building", "gba bg: a forest is tall grass")
    eq(table.concat(GB.candidates("lorelei"), ","), "lorelei,glacia,leader,building,grass", "gba bg: Lorelei's room is Glacia's in Hoenn")
    eq(GB.candidates("grass")[1], "grass", "gba bg: grass is grass")
    eq(table.concat({ GB.core(240 + 2 * GB.PAD, 112 + 2 * GB.PAD) }, ","), GB.PAD .. "," .. GB.PAD .. ",240,112",
      "gba bg: the scene sits inside its surroundings")
    eq(table.concat({ GB.core(240, 112) }, ","), "0,0,240,112", "gba bg: a plain scene is all scene")
    eq(GB.sceneName("long_grass") .. "," .. GB.sceneName("building"), "forest,indoors", "gba bg: SCENE TIME reads them as scenes")
    -- Gen 3 SIZE -Elvie
    local Size = require("mods.facets.gen3_size")
    eq(Size.scaleOf("fit"), nil, "size: FIT leaves pictures be")
    eq(Size.scaleOf("0.5"), 0.5, "size: TINY is half")
    eq(Size.scaleOf("1"), nil, "size: ...and nothing grows")
    -- an 8x8 dark-outlined block standing on row 63, middle of the slot -Elvie
    local d = love.image.newImageData(64, 64)
    for y = 56, 63 do
      for x = 28, 35 do
        local edge = y == 56 or y == 63 or x == 28 or x == 35
        if edge then d:setPixel(x, y, 0, 0, 0, 1) else d:setPixel(x, y, 1, 0.5, 0, 1) end
      end
    end
    eq(Size.standsAt(d), 64, "size: stands on its lowest drawn row")
    local small = Size.shrink(d, 0.5, 32, 64)
    local drawn, x0, x1, y0, y1 = 0
    for y = 0, 63 do
      for x = 0, 63 do
        local _, _, _, a = small:getPixel(x, y)
        if a > 0 then
          drawn = drawn + 1
          x0, x1 = math.min(x0 or x, x), math.max(x1 or x, x)
          y0, y1 = math.min(y0 or y, y), math.max(y1 or y, y)
        end
      end
    end
    eq(drawn .. ":" .. x0 .. "," .. y0 .. "-" .. x1 .. "," .. y1, "16:30,60-33,63",
      "size: TINY halves it about its feet and the middle")
    local r, g = small:getPixel(30, 60)
    eq(r .. "," .. g, "0,0", "size: the outline stays dark")
    local r2, g2 = small:getPixel(31, 61)
    eq(r2 .. "," .. g2, "1,0.5", "size: the inside keeps its colour")
    local sized = Size.sizer()
    local e = { image = {}, imageData = d, w = 64, h = 64 }
    local got = sized(e, 0.5)
    check(got ~= e and got.facetsSized and got.w == 64, "size: a sized copy of the entry")
    eq(sized(e, 0.5), got, "size: made once")
    eq(sized(got, 0.5), got, "size: never shrunk twice")
    eq(sized(e, nil), e, "size: FIT hands it back")
    -- FULL -Elvie
    check(Size.isFull("1") and not Size.isFull("fit"), "size: FULL is its own value")
    local M = require("mods.facets.mons")
    local wide = love.image.newImageData(80, 70)
    for x = 0, 79 do wide:setPixel(x, 69, 0, 0, 0, 1) end
    wide:setPixel(40, 0, 0, 0, 0, 1)
    local own = function(r, g, b, a) if a > 0 then return { r * 255, g * 255, b * 255, 255 } end end
    eq(M.layOut(wide, 60, own), nil, "full: too big for the slot without it")
    local big = M.layOut(wide, 60, own, nil, true)
    local bw_, bh_ = big:getDimensions()
    eq(bw_ .. "x" .. bh_, "84x84", "full: the picture grows on every side by its furthest overhang (10 above)")
    eq(M.bigMargin(bw_, bh_), 10, "full: ...so the slot sits 10 in")
    local _, _, _, a = big:getPixel(-8 + 10, 59 + 10)
    check(a > 0, "full: feet still on the ground line, the middle still the middle")
    eq(M.bigMargin(64, 64), 0, "full: a slot-sized picture runs nowhere")
    local q = setmetatable({}, {})
    eq(table.concat({ select(2, Size.drawArgs(5, 10, 20, 0, 1, 1, 32, 32)) }, ","), "20,0,1,1,37,37",
      "full: drawn from its middle")
    local a1, _, _, _, _, _, ox, oy = Size.drawArgs(5, q, 10, 20, 0, 1, 1, 32, 0)
    eq(tostring(a1 == q) .. "," .. ox .. "," .. oy, "true,37,5", "full: ...row by row too")
  end
  do
    local cv = {}
    local r = Sc.screenRect({ canvas = cv, screen = { 10.4, 3.6, 777.6, 699.8 } }, cv)
    eq(r and string.format("%g,%g,%g,%g", r[1], r[2], r[3], r[4]), "10.4,3.6,777.6,699.8", "scenes: the screen as drawn")
    eq(string.format("%g,%g,%g,%g", Sc.borderEdges(10.4, 3.6, 777.6, 699.8, 1)), "11,4,776,698",
      "scenes: the borders run over the pixels the screen's edges cut through, and one more right and below")
    eq(string.format("%g,%g,%g,%g", Sc.borderEdges(250.3, 0, 500.2, 400, 2)), "250.5,0,499.5,399.5",
      "scenes: ...counted in the screen's own pixels at high DPI")
    -- a unit more pixels across than down (the AYN Thor): each way by its own -Elvie
    eq(string.format("%g,%g,%g,%g", Sc.borderEdges(16.2, 41.3, 600, 300, 2.5, 2)), "16.4,41.5,599.2,299",
      "borders: each edge by its own axis's pixels")
    -- a border is the part of the picture under it, drawn without a scissor -Elvie
    local drawn
    local realQuad, realDraw = love.graphics.newQuad, love.graphics.draw
    love.graphics.newQuad = function(x, y, w, h, iw, ih)
      return { v = { x, y, w, h }, setViewport = function(q, a, b, c, d2) q.v = { a, b, c, d2 } end }
    end
    love.graphics.draw = function(img, q, x, y, r, kx, ky) drawn = { q.v, x, y, kx, ky } end
    Sc._partQuads = {}
    Sc.drawPart({}, 100, 50, 0, 0, -20, -10, 4, 4, { 0, 0, 16, 120 })
    love.graphics.newQuad, love.graphics.draw = realQuad, realDraw
    eq(string.format("%g,%g,%g,%g@%g,%g", drawn[1][1], drawn[1][2], drawn[1][3], drawn[1][4], drawn[2], drawn[3]),
      "5,2.5,4,30@0,0", "borders: the picture's part under the border, at the border")
    eq(Sc.screenRect({ canvas = cv, screen = { 0, 0, 160, 144 } }, {}), nil,
      "scenes: ...but not from another canvas")
    eq(Sc.screenRect({ canvas = cv }, cv), nil, "scenes: ...nor when it wasn't noted")
    local px, py, kx = Sc.placed({ x = 2, y = 3, kx = 1, ky = 1, canvas = { getDimensions = function() return 240, 160 end } },
      false, 100, 50, 960)
    eq(string.format("%g,%g,%g", px, py, kx), "108,62,4", "borders: SCENE puts the picture where the screen has it, at its size")
  end
  local bars = Sc.bars(112, 24, 800, 720, 1024, 768)
  local t = {}
  for _, r in ipairs(bars) do t[#t + 1] = table.concat(r, " ") end
  eq(table.concat(t, ","), "0 0 112 768,912 0 112 768,112 0 800 24,112 744 800 24", "scenes: the four borders")
  eq(#Sc.bars(0, 0, 160, 144, 160, 144), 0, "scenes: no borders, nothing drawn")
  eq(Sc.trimEnd("Pancham   "), "Pancham", "scenes: a name's padding isn't printed over a scene")
  eq(Sc.trimEnd("   "), "   ", "scenes: ...but a field cleared with spaces still is")
  eq(Sc.trimEnd(" L12"), " L12", "scenes: ...and leading spaces stay")
  do
    -- Gold's ORIGINAL layout battle with BATTLE SIZE: FILL, bigger than
    -- the letterbox: the borders go round it, not over its edges -Elvie
    local Sur = require("mods.facets.classic_surround")
    local battle = { battlePanelScale = function(_, w, h) return math.min(w / 160, h / 144) end,
      wideLayout = function() return false end }
    local before = Sur.game
    Sur.game = function() return { stack = { top = function() return battle end } } end
    local r = Sc.panelRect(640, 480)
    eq(r and string.format("%g,%g", r[2], r[4]), "0,480", "borders: a FILL battle is as tall as the window")
    battle.wideLayout = function() return true end
    eq(Sc.panelRect(640, 480), nil, "borders: ...and a WIDE one is left to the wide battle")
    Sur.game = function() return { stack = { top = function() return {} end } } end
    eq(Sc.panelRect(640, 480), nil, "borders: ...and no battle, no panel")
    Sur.game = before
  end
  local r, g, b = Sc.gbcColour(0.5, 0.5, 0.5)
  eq(("%.3f"):format(r) .. "," .. ("%.3f"):format(b), "0.516,0.516", "scenes: GBC leaves grey grey, on 32 levels")
  r, g, b = Sc.gbcColour(0.6, 0.5, 0.4)
  check(r - b > 0.2 + 0.01, "scenes: GBC raises the saturation")
  check(math.abs(r * 31 - math.floor(r * 31 + 0.5)) < 1e-9, "scenes: GBC rounds to the Game Boy Color's levels")
end

-- Android draws at the screen's density (often 2.75): a canvas made
-- without dpiscale holds a fractional number of texels per pixel, and
-- one-pixel letters come out uneven. Every canvas Facets makes says its
-- dpiscale -Elvie
do
  local bare = {}
  for file in lfs.dir(ROOT) do
    if file:match("%.lua$") then
      local n = 0
      for line in io.lines(ROOT .. "/" .. file) do
        n = n + 1
        if line:find("newCanvas%s*[(,]") and not line:find("dpiscale") then bare[#bare + 1] = file .. ":" .. n end
      end
    end
  end
  eq(table.concat(bare, " "), "", "canvases: every one has its dpiscale")
end

-- The same for fonts: left to itself LÖVE draws a font at the screen's
-- density, and the fan fonts lost rows on the Thor. Every newFont and
-- newImageFont Facets makes names a density of 1 -Elvie
do
  local bare = {}
  for file in lfs.dir(ROOT) do
    if file:match("%.lua$") then
      local n = 0
      for line in io.lines(ROOT .. "/" .. file) do
        n = n + 1
        local call = line:match("(newFont%s*,.*)") or line:match("(newImageFont%s*,.*)")
        if call and not line:match("^%s*%-%-") and not call:find(",%s*1%)%s*$") then
          bare[#bare + 1] = file .. ":" .. n
        end
      end
    end
  end
  eq(table.concat(bare, " "), "", "fonts: every one made at a density of 1")
end

-- PIKACHU PICS: Yellow's pictures of Pikachu, in colour or LouLillie's -Elvie
do
  package.loaded["mods.facets.pikachu_pics"] = nil
  local pics = dofile(ROOT .. "/pikachu_pics.lua")
  eq(pics.frameOf("assets/generated/pikachu/pikapic_10_23.png"), "10_23", "pics: Yellow's frame from its path")
  eq(pics.frameOf("save/mod-derived/pink_presentation/pikachu/pikapic_1.png"), "1", "pics: a port's too (Pink's Clefairy)")
  eq(pics.frameOf("mods/facets/assets/pikachu/red.png"), nil, "pics: not Facets' own Pikachu looks")
  local n, files = 0, true
  for k, v in pairs(pics.MAP.loulillie) do
    n = n + 1
    local f = io.open(ROOT .. "/assets/pikachu_pics/loulillie/" .. v .. ".png", "rb")
    if f then f:close() else files = false end
  end
  eq(n, 63, "pics: LOULILLIE has a picture for each of Yellow's 63 frames")
  check(files, "pics: every LOULILLIE picture it names is there")
  -- COLOR on a little picture: a black ring with Pikachu's see-through
  -- inside, under open background -Elvie
  local px = {}
  -- (its inside bigger than an eye's white) -Elvie
  local W, H = 9, 9
  for y = 0, H - 1 do for x = 0, W - 1 do
    local ring = (x >= 1 and x <= 7 and (y == 1 or y == 7)) or (y >= 1 and y <= 7 and (x == 1 or x == 7))
    px[y * W + x] = ring and { 0, 0, 0, 1 } or { 1, 1, 1, 0 }
  end end
  local function data(w, h, t)
    return { getWidth = function() return w end, getHeight = function() return h end,
      getPixel = function(_, x, y) local p = t[y * w + x] or { 0, 0, 0, 0 }; return p[1], p[2], p[3], p[4] end,
      setPixel = function(_, x, y, r, g, b, a) t[y * w + x] = { r, g, b, a } end }
  end
  local saved = love
  love = { image = { newImageData = function(w, h) return data(w, h, {}) end } }
  local out = pics.colorize(data(W, H, px), 1)
  love = saved
  local _, _, _, a0 = out:getPixel(0, 0)
  eq(a0, 0, "pics: COLOR leaves the open background clear")
  local r, g, b = out:getPixel(4, 4)
  eq(math.floor(g * 255 + 0.5), pics.PALETTE.body[2], "pics: COLOR makes Pikachu yellow inside his line")
  r, g, b = out:getPixel(1, 1)
  eq(math.floor(r * 255 + 0.5), pics.PALETTE.line[1], "pics: COLOR keeps the line")
end

-- FONT: fitting another font's letters to the game's rows and widths -Elvie
do
  local F = require("mods.facets.fonts")
  -- coloured letters: pale over dark swaps, dark over pale and white stay -Elvie
  local red, pale = { 0.9, 0.03, 0.03, 1 }, { 1, 0.74, 0.45, 1 }
  local a, b = F.letterColours(pale, red)
  eq(a, red, "fonts: an option value's pale letter over red reads red")
  eq(b, pale, "fonts: and its shadow pale")
  a = F.letterColours(red, pale)
  eq(a, red, "fonts: red text keeps its red letter")
  a = F.letterColours({ 1, 1, 1, 1 }, { 0.38, 0.38, 0.38, 1 })
  eq(a[1], 1, "fonts: white letters keep their dark shadow")
  local function fake(rows)
    return { getPixel = function(_, x, y)
      local r = rows[y + 1]
      return 1, 1, 1, (r and r:sub(x + 1, x + 1) == "#") and 1 or 0
    end }
  end
  -- FireRed's 0: nine rows from row 2; brought to seven from row 4 -Elvie
  local zero = fake({ "......", "......", ".###..", "#...#.", "#...#.", "#...#.", "#...#.", "#...#.",
    "#...#.", "#...#.", ".###..", "......", "......", "......" })
  local zrows = { "......", "......", ".###..", "#...#.", "#...#.", "#...#.", "#...#.", "#...#.",
    "#...#.", "#...#.", ".###..", "......", "......", "......" }
  local rows = F.fitRows(zero, 0, 0, 6, 14, 4)
  local first
  for i = 1, 14 do
    if rows[i] and zrows[rows[i] + 1]:find("#") then first = first or i - 1 end
  end
  eq(first, 4, "font: a tall number starts on the capitals' row")
  eq(rows[11], 10, "font: ...and still stands on the line")
  eq(F.fitRows(fake({ "#....", "#....", "#...." }), 0, 0, 5, 3, 4), nil, "font: an accent above the capitals is left alone")
  -- the Game Boy's Y, seven wide, to FireRed's five: the stem kept -Elvie
  local y = fake({ "#.....#.", ".#...#..", "..#.#...", "...#....", "...#....", "...#....", "...#....", "........" })
  local cols = F.fitCols(y, 0, 0, 8, 8, 5)
  eq(#cols, 5, "font: a wide letter brought to FireRed's width")
  local stem = false
  for _, g in ipairs(cols) do if #g == 1 and g[1] == 3 then stem = true end end
  check(stem, "font: ...its stem kept whole")
  eq(F.u8(0xE9), "\195\169", "font: é as UTF-8")
end

-- DS: HeartGold's people to Crystal's -Elvie
do
  local N = require("mods.facets.nds_npcs")
  local nursing = false
  for number, name in pairs(N.SPRITES) do
    check(type(number) == "number" and number > 0, "nds: sprite numbers only")
    check(name ~= "hero" and name ~= "heroine" and name ~= "gsrivel", "nds: the player and rival stay the game's")
    if name == "pcwoman1" then nursing = N.BY_NAME[name] == "NURSE" end
  end
  check(nursing, "nds: the Pokémon Center nurse is Crystal's nurse")
  for name, id in pairs(N.BY_NAME) do check(id:match("^[A-Z_]+$") ~= nil, "nds: Crystal sprite name " .. name) end
  local crystal = { sprites = {
      SPRITE_NURSE = { image = "assets/generated/sprites/nurse.png", frames = 3, paletteId = 0, walker = false },
      SPRITE_LASS = { image = "assets/generated/sprites/lass.png", frames = 6, paletteId = 0, walker = true } },
    colours = { { 1, 1, 1 }, { 2, 2, 2 }, { 3, 3, 3 }, { 0, 0, 0 } } }
  local records, builds = N.records(crystal)
  eq(records["335"] and records["335"].frames, 3, "nds: the nurse stands, three frames")
  eq(records["6"] and records["6"].walker, true, "nds: a lass walks")
  eq(records["6"] and records["6"].frameWidth, 24, "nds: grown by half, near a DS person's size")
  check(builds["facets-ds/gbc/NURSE.png"] ~= nil, "nds: one picture per Crystal sprite")
  eq(records["0"], nil, "nds: no record for the player")
end

-- DS: FONT's records -Elvie
do
  local F = require("mods.facets.nds_fonts")
  local m = F.meta('{ "label": "M5X7", "file": "m5x7.ttf", "size": 16, "credit": ["x"] }')
  eq(m and m.file, "m5x7.ttf", "nds font: the meta's file")
  eq(m and m.size, 16, "nds font: ...and size")
  eq(F.meta("{}"), nil, "nds font: no file, no font")
  local fake = { path = "mods/facets", read = function(_, rel)
    if rel == "assets/fonts/m5x7/meta.json" then return '{ "label": "M5X7", "file": "m5x7.ttf", "size": 16 }' end
  end }
  local rec = F.record(fake, "m5x7")
  eq(rec and rec.file, "mods/facets/assets/fonts/m5x7/m5x7.ttf", "nds font: the TTF inside Facets")
  eq(F.record(fake, "monogram"), nil, "nds font: a font without its meta isn't offered")
  for _, key in ipairs(F.FAN) do
    check(require("mods.facets.fonts").FAN[_] == key, "nds font: the same fonts as FONT, " .. key)
  end
end

-- DS: POKEMON's names -Elvie
do
  local M = require("mods.facets.nds_mons")
  eq(M.crystalFile("HO_OH"), "hooh", "nds mons: Crystal's Ho-Oh file")
  eq(M.crystalFile("FARFETCH_D"), "farfetchd", "nds mons: Crystal's Farfetch'd file")
  eq(M.crystalFile("MR_MIME"), "mrmime", "nds mons: Crystal's Mr. Mime file")
  local name, number = M.species("sentret")
  eq(name, "SENTRET", "nds mons: a species name, capitals")
  name, number = M.species(161)
  eq(number, 161, "nds mons: or a number")
  eq(M.picture("gbc", nil, 25, "front", false, {}), nil, "nds mons: GBC needs a name")
  eq(M.scaleFor("true", 56), 1, "nds mons: TRUE keeps a picture's pixels")
  eq(M.scaleFor("ds", 64), 1.25, "nds mons: DS grows Emerald's 64 to 80")
  eq(M.scaleFor("ds", 48) > M.scaleFor("ds", 56), true, "nds mons: Crystal's smaller backs grow more")
end

-- DS: TEXT BOX layout -Elvie
do
  local W = require("mods.facets.nds_windows")
  local minX, maxX, minY, maxY = 99, -1, 99, -1
  W.cells(4, function(cell, cx, cy)
    minX, maxX = math.min(minX, cx), math.max(maxX, cx)
    minY, maxY = math.min(minY, cy), math.max(maxY, cy)
  end)
  eq(minX, 0, "nds text box: from the screen's left edge")
  eq(maxX, 30, "nds text box: its sides round HeartGold's 27 tiles")
  eq(minY, 18, "nds text box: top row above the two lines")
  eq(maxY, 23, "nds text box: bottom row at the screen's foot")
  local seen = {}
  W.frameCells(4, function(cell, cx, cy) seen[cell] = true; maxX = math.max(maxX, cx) end)
  check(seen[0] and seen[2] and seen[6] and seen[8], "nds text box: a frame's four corners")
  local sets = W.sets({ assets = { list = function() return {} end } })
  eq(#sets, 0, "nds text box: no sets, none offered")
end

-- DS: BATTLE UI -Elvie
do
  local H = require("mods.facets.nds_hud")
  eq(H.hpPixels(21, 21), 48, "nds hud: a full bar is 48 pixels")
  eq(H.hpPixels(1, 200), 1, "nds hud: a little HP still shows a pixel")
  eq(H.hpPixels(0, 21), 0, "nds hud: none when fainted")
  eq(H.hpColour(25), "green", "nds hud: green past half")
  eq(H.hpColour(24), "yellow", "nds hud: yellow at half")
  eq(H.hpColour(9), "red", "nds hud: red under a fifth")
  eq(H.hpColour(3, true), "green", "nds hud: full is green whatever")
  local x, y = H.boxAt("enemy", false, -6, 8)
  eq(x, 0, "nds hud: the foe's box at the screen's left")
  eq(y, 12, "nds hud: under the DS box's top")
  x = H.boxAt("player", false, 128, 84)
  check(x + 106 <= 256, "nds hud: the player's box inside the screen")
  eq(H.art({}, "game"), false, "nds hud: GAME has no art")
  check(H.LAYOUT.player.exp and not H.LAYOUT.enemy.exp, "nds hud: only the player's box has an EXP bar")
end

print(("%d passed, %d failed"):format(passed, failed))
os.exit(failed == 0 and 0 or 1)
