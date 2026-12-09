-- Your Pikachu's pictures in Yellow, when you talk to it: in colour, or
-- LouLillie's. -Elvie
--
-- COLOR: Yellow's own pictures, from the player's own import, coloured
-- while you play by the rules below, in oestranhomundodek's palette (after
-- their colouring of these pictures). No picture comes with Facets, only
-- the colours, and every frame is coloured, so every blink still moves. -Elvie
-- LOULILLIE: LouLillie's own pictures, from Pokémon Recharged Yellow,
-- 48x48 (the game's 64x64 cut to the part she drew in), in a box made
-- bigger to hold them. -Elvie
-- With Pokémon Pink's mods the partner is Clefairy: its pictures (Pink's,
-- from its own import) get a row of their own, GAME or COLOR, in Facets'
-- own Clefairy colours. -Elvie
-- --------------------------------------------------

local pics = {}

pics.DIR = "assets/pikachu_pics"
pics.GAME = "game"
pics.CHOICES = { { "GAME", "game" }, { "COLOR", "color" }, { "LOULILLIE", "loulillie" } }
pics.CLEF_CHOICES = { { "GAME", "game" }, { "COLOR", "color" } }

-- Yellow's frames (pikapic_<name>.png) to each set's -Elvie
pics.MAP = {
  -- LOULILLIE: Yellow's frame to her emotion and frame (picked by eye) -Elvie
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

-- The frame's name from the game's path to it: Yellow's import or a port's
-- (Pink's), never Facets' own Pikachu looks -Elvie
function pics.frameOf(path)
  if type(path) ~= "string" or path:find("mods/facets/", 1, true) then return nil end
  return path:match("/pikachu/pikapic_([%d_]+)%.png$") or path:match("^pikachu/pikapic_([%d_]+)%.png$")
end

-- One pixel of COLOR: Yellow's line where it has one, the colourist's
-- colour under it (alpha 1: drawn, just under 1: filled in where the
-- outline was) -Elvie
-- The colours, 0-255: Pikachu's are oestranhomundodek's palette; Clefairy's
-- are Facets' own, for Pokémon Pink's pictures -Elvie
pics.PALETTES = {
  pikachu = {
    body = { 255, 217, 37 }, line = { 9, 9, 9 }, shine = { 255, 255, 255 },
    cheek = { 255, 90, 57 }, cheekDot = { 204, 50, 0 }, throat = { 255, 146, 0 },
    heart = { 255, 78, 88 }, spark = { 255, 146, 0 }, sparkDot = { 255, 146, 0 },
    flash = { 255, 146, 0 }, flashDot = { 204, 50, 0 },
  },
  clefairy = {
    body = { 255, 190, 205 }, line = { 9, 9, 9 }, shine = { 255, 255, 255 },
    cheek = { 245, 110, 140 }, cheekDot = { 205, 70, 105 }, throat = { 235, 150, 175 },
    -- (sparkles in baby blue, Pink's own colour beside the pink) -Elvie
    heart = { 255, 78, 88 }, spark = { 150, 205, 255 }, sparkDot = { 110, 170, 235 },
    flash = { 150, 205, 255 }, flashDot = { 110, 170, 235 },
  },
}
pics.PALETTE = pics.PALETTES.pikachu
-- the emotions whose marks round the head are hearts -Elvie
pics.HEARTS = { [10] = true, [16] = true, [19] = true, [20] = true }
-- the emotions whose lightning flashes behind him -Elvie
pics.FLASHES = { [14] = true, [25] = true }
-- the shine in each eye, where Yellow leaves it open to the yellow round
-- it: frame = { { x, y }, ... } -Elvie
pics.SHINES = {
  ["3"] = { { 12, 24 }, { 24, 24 } }, ["3_16"] = { { 12, 24 }, { 24, 24 } },
  ["6"] = { { 10, 23 } }, ["13"] = { { 11, 23 } }, ["13_27"] = { { 10, 23 } },
  ["14"] = { { 12, 24 }, { 25, 24 } }, ["14_28"] = { { 12, 25 }, { 25, 25 } },
  ["22"] = { { 13, 26 }, { 26, 26 } }, ["23"] = { { 13, 24 }, { 25, 24 } },
  ["28_9"] = { { 13, 31 }, { 24, 31 } },
}
-- Clefairy's tail curl, open at the picture's edge: a pixel of each region
-- to fill pink, frame = { { x, y }, ... } -Elvie
pics.CLEF_TAILS = {
  ["6"] = { { 31, 32 } }, ["6_19"] = { { 31, 32 } }, ["13"] = { { 31, 32 } },
  ["13_27"] = { { 31, 33 } }, ["23_37"] = { { 37, 33 } },
}

-- Clefairy's colours, painted by hand over the rules where they miss: per
-- frame, a part and the pixels for it as "y,x1,x2" runs. body means "this
-- is Clefairy": Pink's white turns body pink, her light grey the shading.
-- keep leaves Pink's own grey -Elvie
pics.CLEF_PAINT = {
  ["1"] = { body = "23,35,35 24,36,36 25,12,12 25,27,27 25,36,37 26,36,37 27,37,38 28,37,38 29,37,38 30,37,38 31,37,38 32,37,38 33,37,38 34,37,38 35,37,38 36,37,37 37,37,37 38,36,37 39,36,36" },
  ["1_14"] = { body = "23,35,35 24,36,36 25,12,12 25,27,27 25,36,37 26,36,37 27,37,38 28,37,38 29,37,38 30,37,38 31,37,38 32,37,38 33,37,38 34,37,38 35,37,38 36,37,37 37,37,37 38,36,37 39,36,36" },
  ["2"] = { body = "25,35,35 26,36,36 27,36,37 28,36,37 29,37,38 30,37,38 31,37,38 32,37,38 33,37,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,37 39,37,37", shine = "30,15,15 30,24,24" },
  ["2_15"] = { body = "25,35,35 26,36,36 27,36,37 28,36,37 29,12,12 29,27,27 29,37,38 30,37,38 31,37,38 32,37,38 33,37,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,37 39,37,37", cheek = "28,20,20", cheekDot = "28,19,19 29,19,20", shine = "31,14,14 31,25,25" },
  ["3"] = { body = "26,35,35 27,36,36 28,12,12 28,27,27 28,36,37 29,36,37 30,37,38 31,37,38 32,37,38 33,37,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,38 39,37,37" },
  ["3_16"] = { body = "26,35,35 27,36,36 28,12,12 28,27,27 28,36,37 29,36,37 30,37,38 31,37,38 32,37,38 33,37,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,38 39,37,37" },
  ["4"] = { body = "24,35,35 25,36,36 26,36,36 27,36,37 28,37,37 29,37,37 30,37,37 31,37,37 32,37,37 33,37,37 34,37,37 35,37,37 36,37,37 37,37,37 38,37,37 39,36,37" },
  ["4_17"] = { body = "25,35,35 26,36,36 27,12,12 27,27,27 27,36,36 28,36,37 29,37,37 30,37,37 31,37,37 32,37,37 33,37,37 34,37,37 35,37,37 36,37,37 37,37,37 38,37,37 39,37,37" },
  ["5"] = { body = "26,35,35 27,36,36 28,12,12 28,27,27 28,36,37 29,36,37 30,37,38 31,37,38 32,37,38 33,37,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,38 39,37,37" },
  ["5_18"] = { body = "26,35,35 27,36,36 28,12,12 28,27,27 28,36,37 29,36,37 30,37,38 31,37,38 32,37,38 33,37,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,38 39,37,37" },
  ["6"] = { dark = "16,30,32 17,31,32", line = "16,26,29 17,28,30 18,29,32 19,30,32 20,30,32 21,31,31 22,31,31" },
  ["6_19"] = { dark = "16,30,32 17,31,32", line = "16,26,29 17,28,30 18,29,32 19,30,32 20,30,32 21,31,31 22,31,31" },
  ["7"] = { body = "24,35,35 25,36,36 26,36,37 27,36,37 28,37,38 29,37,38 30,37,38 31,37,38 32,37,38 33,37,38 34,37,38 35,37,38 36,37,38 37,37,37 38,37,37", cheek = "27,19,20", cheekDot = "28,19,20", shine = "38,12,12 38,27,27" },
  ["7_20"] = { body = "26,35,35 27,36,36 28,36,37 29,36,37 30,37,38 31,37,38 32,37,38 33,37,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,38 39,37,37", cheek = "29,19,20", cheekDot = "30,19,20" },
  ["8"] = { body = "23,35,35 24,36,36 25,12,12 25,27,27 25,36,37 26,36,37 27,37,38 28,37,38 29,37,38 30,37,38 31,37,38 32,37,38 33,37,38 34,37,38 35,37,38 36,37,37 37,37,37", cheek = "26,20,20", cheekDot = "26,19,19 27,19,20" },
  ["8_21"] = { body = "23,35,35 24,36,36 25,36,37 26,36,37 27,37,38 28,37,38 29,37,38 30,37,38 31,37,38 32,37,38 33,37,38 34,37,38 35,37,38 36,37,37 37,37,37" },
  ["9"] = { body = "20,5,7 21,5,5" },
  ["9_22"] = { body = "20,5,7 21,5,6" },
  ["10"] = { body = "31,35,35 32,36,36 33,36,37 34,36,37 35,37,38 36,37,38 37,37,38 38,37,38 39,37,38", shine = "36,15,15 36,24,24" },
  ["10_23"] = { body = "29,35,35 30,36,36 31,36,37 32,36,37 33,37,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,38 39,37,38", cheekDot = "32,19,20", shine = "35,14,14 35,25,25" },
  ["10_24"] = { body = "22,16,16 22,23,23 32,38,38 33,38,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,38 39,37,38", cheek = "28,21,21", cheekDot = "27,19,20 28,18,20", shine = "26,3,3 26,36,36" },
  ["11"] = { body = "31,35,35 32,36,36 33,36,37 34,36,37 35,37,38 36,37,38 37,37,38 38,37,38 39,37,38" },
  ["11_25"] = { body = "32,35,35 33,36,36 34,36,37 35,36,37 36,37,38 37,37,38 38,37,38 39,37,38", spark = "13,16,16 13,20,20 14,16,16 14,20,20 15,16,16 15,20,20 16,17,19" },
  ["12"] = { body = "25,35,35 26,36,36 27,36,37 28,36,37 29,37,38 30,37,38 31,37,38 32,37,38 33,37,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,37 39,37,37" },
  ["12_26"] = { body = "26,35,35 27,36,36 28,36,37 29,36,37 30,37,38 31,37,38 32,37,38 33,37,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,38 39,37,37", cheekDot = "30,19,20 31,19,20" },
  ["13"] = { dark = "16,30,32 17,31,32", line = "16,26,29 17,28,30 18,29,32 19,30,32 20,30,32 21,31,31 22,31,31" },
  ["13_27"] = { dark = "16,30,32 17,31,32", line = "16,26,29 17,28,30 18,29,32 19,30,32 20,30,32 21,31,31 22,31,31" },
  ["14"] = { body = "28,12,12 28,27,27", cheek = "30,20,20", cheekDot = "30,19,19 31,19,20 32,19,20", shine = "28,3,3 28,36,36" },
  ["14_28"] = { body = "29,12,12 29,27,27", cheek = "31,20,20", cheekDot = "31,19,19 32,19,20 33,19,20", shine = "29,3,3 29,36,36" },
  ["15"] = { body = "25,35,35 26,36,36 27,36,37 28,36,37 29,37,38 30,37,38 31,37,38 32,37,38 33,37,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,37 39,37,37", shine = "27,3,3" },
  ["15_29"] = { body = "26,35,35 27,36,36 28,36,37 29,36,37 30,9,9 30,37,38 31,37,38 32,37,38 33,37,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,38 39,37,37", shine = "30,4,4" },
  ["16"] = { body = "27,35,35 28,36,36 29,36,37 30,36,37 31,37,38 32,37,38 33,37,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,38 39,37,38", cheek = "30,20,20", cheekDot = "30,19,19 31,19,20" },
  ["16_30"] = { body = "27,35,35 28,36,36 29,36,37 30,36,37 31,37,38 32,37,38 33,37,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,38 39,37,38" },
  ["17"] = { body = "26,35,35 27,36,36 28,36,37 29,36,37 30,37,38 31,37,38 32,37,38 33,37,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,38 39,37,37" },
  ["17_31"] = { body = "27,35,35 28,36,36 29,36,37 30,36,37 31,37,38 32,37,38 33,37,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,38 39,37,38" },
  ["18"] = { body = "27,35,35 28,36,36 29,12,12 29,27,27 29,36,37 30,36,37 31,37,38 32,37,38 33,37,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,38 39,37,38" },
  ["18_32"] = { body = "25,35,35 26,36,36 27,12,12 27,36,37 28,36,37 29,9,9 29,37,38 30,37,38 31,37,37", shine = "29,4,4" },
  ["19"] = { body = "28,35,35 29,36,36 30,36,37 31,36,37 32,37,38 33,37,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,38 39,37,38", cheek = "31,20,20", cheekDot = "31,19,19 32,19,20", shine = "33,15,15 33,24,24" },
  ["19_33"] = { body = "26,35,35 27,36,36 28,36,37 29,36,37 30,37,38 31,37,38 32,37,38 33,37,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,38 39,37,37", cheek = "29,20,20", cheekDot = "29,19,19 30,19,20", shine = "31,15,15 31,24,24" },
  ["20"] = { body = "30,35,35 31,36,36 32,36,37 33,36,37 34,37,38 35,37,38 36,37,38 37,37,38 38,37,38 39,37,38", heart = "28,36,36 29,36,37", shine = "37,18,18 37,21,21 38,19,20" },
  ["20_34"] = { body = "26,35,35 27,36,36 28,36,37 29,36,37 30,37,38 31,37,38 32,37,38 33,37,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,38 39,37,37", cheek = "29,20,20", cheekDot = "29,19,19 30,19,20", heart = "25,36,36", shine = "31,15,15 31,24,24" },
  ["21_9"] = { body = "32,12,12 32,27,27" },
  ["21_10"] = { body = "28,35,35 29,36,36 30,12,12 30,27,27 30,36,37 31,36,37 32,37,38 33,37,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,38 39,37,38" },
  ["21_11"] = { body = "29,35,35 30,36,36 31,12,12 31,27,27 31,36,37 32,36,37 33,37,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,38 39,37,38" },
  ["21_12"] = { body = "30,35,35 31,36,36 32,12,12 32,27,27 32,36,37 33,36,37 34,37,38 35,37,38 36,37,38 37,37,38 38,37,38 39,37,38", cheek = "33,20,20", cheekDot = "33,19,19 34,19,20" },
  ["22"] = { body = "28,35,35 29,36,36 30,12,12 30,27,27 30,36,37 31,36,37 32,37,38 33,37,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,38 39,37,38" },
  ["22_36"] = { body = "29,35,35 30,36,36 31,36,37 32,36,37 33,37,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,38 39,37,38" },
  ["23"] = { body = "31,35,35 32,36,36 33,12,12 33,27,27 33,36,37 34,36,37 35,37,38 36,37,38 37,37,38 38,37,38 39,37,38" },
  ["23_37"] = { body = "32,36,36 34,13,13 34,28,28", cheekDot = "36,20,21" },
  ["24"] = { body = "25,5,5 25,34,34 26,5,5 26,34,35 27,4,4 27,6,6 27,35,36 28,35,36 29,35,37 30,36,37 31,36,37 32,36,37 33,2,2 33,36,37 34,2,2 34,36,37 35,2,3 35,36,37 36,2,3 36,36,37 37,2,3 37,36,37 38,2,2 38,36,37 39,36,36" },
  ["24_38"] = { body = "25,35,35 26,36,36 27,36,37 28,36,37 29,37,38 30,37,38 31,37,38 32,37,38 33,37,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,37 39,37,37" },
  ["25"] = { body = "26,35,35 27,36,36 28,12,12 28,27,27 28,36,37 29,36,37 30,37,38 31,37,38 32,37,38 33,37,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,38 39,37,37" },
  ["25_9"] = { body = "27,35,35 28,36,36 29,12,12 29,27,27 29,36,37 30,36,37 31,37,38 32,37,38 33,37,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,38 39,37,38", cheekDot = "30,19,20" },
  ["25_10"] = { body = "28,35,35 29,36,36 30,12,12 30,27,27 30,36,37 31,36,37 32,37,38 33,37,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,38 39,37,38", cheek = "31,20,20", cheekDot = "31,19,19 32,19,20", dark = "28,36,36 29,37,37 30,38,38" },
  ["26"] = { body = "31,35,35 32,36,36 33,36,37 34,36,37 35,37,38 36,37,38 37,37,38 38,37,38 39,37,38" },
  ["26_9"] = { body = "32,35,35 33,36,36 34,36,37 35,36,37 36,37,38 37,37,38 38,37,38 39,37,38", spark = "13,16,16 13,20,20 14,16,16 14,20,20 15,16,16 15,20,20 16,17,19" },
  ["26_10"] = { body = "30,35,35 31,36,36 32,36,37 33,36,37 34,37,38 35,37,38 36,37,38 37,37,38 38,37,38 39,37,38", cheekDot = "34,19,20 35,19,20" },
  ["26_11"] = { body = "29,35,35 30,36,36 31,12,12 31,27,27 31,36,37 32,36,37 33,37,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,38 39,37,38" },
  ["27"] = { body = "29,35,35 30,36,36 31,12,12 31,27,27 31,36,37 32,13,13 32,26,26 32,36,37 33,37,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,38 39,37,38", cheek = "32,20,20", cheekDot = "32,19,19 33,19,20", shine = "34,15,15 34,24,24" },
  ["27_9"] = { body = "27,35,35 28,36,36 29,36,37 30,36,37 31,37,38 32,37,38 33,37,38 34,37,38 35,37,38 36,37,38 37,37,38 38,37,38 39,37,38", cheek = "29,20,20", cheekDot = "29,19,19 30,19,20 31,19,20", shine = "32,15,15 32,24,24" },
  ["28"] = { body = "32,13,13 32,26,26 32,35,35 33,36,36 34,36,37 35,36,37 36,37,38 37,37,38 38,37,38 39,37,38" },
  ["28_9"] = { body = "33,35,35 35,12,12 35,27,27" },
}

-- Yellow's picture (an ImageData) coloured: a new ImageData. Its pixels are
-- see-through or white (the background and Pikachu alike), black lines,
-- and two greys -Elvie
-- partner: "pikachu" (Yellow) or "clefairy" (Pokémon Pink) -Elvie
function pics.colorize(o, emotion, frame, partner)
  local w, h = o:getWidth(), o:getHeight()
  local clef = partner == "clefairy"
  local kind = {}
  for y = 0, h - 1 do
    for x = 0, w - 1 do
      local r, g, b, a = o:getPixel(x, y)
      local lum = (r + g + b) / 3 * 255
      local k
      if a == 0 or lum >= 230 then k = "clear"
      elseif lum < 40 then k = "black"
      elseif lum < 128 then k = "dark"
      else k = "light" end
      kind[y * w + x] = k
    end
  end
  local function near(i)
    local x, y = i % w, math.floor(i / w)
    local out = {}
    if x > 0 then out[#out + 1] = i - 1 end
    if x < w - 1 then out[#out + 1] = i + 1 end
    if y > 0 then out[#out + 1] = i - w end
    if y < h - 1 then out[#out + 1] = i + w end
    return out
  end
  -- the regions of pixels that pass(kind) -Elvie
  local function regions(pass)
    local seen, list = {}, {}
    for i = 0, w * h - 1 do
      if not seen[i] and pass(kind[i]) then
        local pts, stack = {}, { i }
        seen[i] = true
        while #stack > 0 do
          local j = table.remove(stack)
          pts[#pts + 1] = j
          for _, n in ipairs(near(j)) do
            if not seen[n] and pass(kind[n]) then seen[n] = true; stack[#stack + 1] = n end
          end
        end
        list[#list + 1] = pts
      end
    end
    return list
  end
  -- the background: reached from the top, or from a side unless it's a big
  -- region that runs off the bottom (Pikachu himself) -Elvie
  local function open(pts)
    local top, side, bottom = false, false, false
    for _, i in ipairs(pts) do
      local x, y = i % w, math.floor(i / w)
      if y == 0 then top = true end
      if x == 0 or x == w - 1 then side = true end
      if y == h - 1 then bottom = true end
    end
    return top or (side and not (bottom and #pts > 200)), bottom
  end
  local outside, loose, direct = {}, {}, {}
  local clears = regions(function(k) return k == "clear" end)
  for _, pts in ipairs(clears) do
    if open(pts) then
      for _, i in ipairs(pts) do outside[i] = true; direct[i] = true end
    end
  end
  -- through the light grey of hearts and bubbles too, for a small pocket
  -- they wall off; never for what runs off the bottom (a bubble on
  -- Clefairy's head) -Elvie
  for _, pts in ipairs(regions(function(k) return k == "clear" or k == "light" end)) do
    if open(pts) then for _, i in ipairs(pts) do loose[i] = true end end
  end
  for _, pts in ipairs(clears) do
    local _, bottom = open(pts)
    if not outside[pts[1]] and loose[pts[1]] and #pts < 200 and not bottom then
      for _, i in ipairs(pts) do outside[i] = true end
    end
  end
  -- Pink's pictures leave their background see-through: an opaque white
  -- reached from the edge is Clefairy (a curl at the edge), and so is her
  -- tail where it's open at the edge -Elvie
  if clef then
    for _, xy in ipairs(frame and pics.CLEF_TAILS[frame] or {}) do
      local seed = xy[2] * w + xy[1]
      for _, pts in ipairs(clears) do
        local has = false
        for _, i in ipairs(pts) do if i == seed then has = true end end
        if has then for _, i in ipairs(pts) do outside[i] = nil end end
      end
    end
    local seeThrough = 0
    for y = 0, h - 1 do for x = 0, w - 1 do
      local _, _, _, a = o:getPixel(x, y)
      if a == 0 then seeThrough = seeThrough + 1 end
    end end
    if seeThrough > 200 then
      for i in pairs(outside) do
        local _, _, _, a = o:getPixel(i % w, math.floor(i / w))
        -- (not a bubble's white inside, walled off by its grey) -Elvie
        if a > 0 and direct[i] then outside[i] = nil end
      end
    end
  end
  local P = pics.PALETTES[partner or "pikachu"] or pics.PALETTES.pikachu
  local col, strip = {}, {}
  for i = 0, w * h - 1 do
    if kind[i] == "clear" and not outside[i] then col[i] = P.body
    elseif kind[i] == "black" then col[i] = P.line end
  end
  -- Pink draws Clefairy's body see-through and the white beside it (the
  -- strip down her side) solid: a region inside the lines drawn all in
  -- solid white stays white -Elvie
  if clef then
    local seeThrough = 0
    for y = 0, h - 1 do for x = 0, w - 1 do
      local _, _, _, a = o:getPixel(x, y)
      if a == 0 then seeThrough = seeThrough + 1 end
    end end
    -- (only where the picture's background is see-through, so solid white
    -- means something; and only a strip's worth) -Elvie
    for _, pts in ipairs(seeThrough > 200 and clears or {}) do
      if not outside[pts[1]] and #pts <= 60 then
        local solid = true
        for _, i in ipairs(pts) do
          local _, _, _, a = o:getPixel(i % w, math.floor(i / w))
          if a == 0 then solid = false; break end
        end
        if solid then for _, i in ipairs(pts) do col[i] = P.shine; strip[i] = true end end
      end
    end
  end
  -- an eye's shine, or a wide eye's white: a little white walled in by
  -- black -Elvie
  for _, pts in ipairs(regions(function(k) return k == "clear" end)) do
    if #pts <= 10 then
      local mine, walled = {}, true
      for _, i in ipairs(pts) do mine[i] = true end
      for _, i in ipairs(pts) do
        for _, n in ipairs(near(i)) do
          if not mine[n] and kind[n] ~= "black" then walled = false end
        end
      end
      if walled then for _, i in ipairs(pts) do col[i] = P.shine end end
    end
  end
  for _, xy in ipairs((not clef and frame and pics.SHINES[frame]) or {}) do
    if xy[1] < w and xy[2] < h then col[xy[2] * w + xy[1]] = P.shine end
  end
  -- the greys, by what they touch -Elvie
  local greys = regions(function(k) return k == "light" or k == "dark" end)
  local hasFlash = false
  for _, pts in ipairs(greys) do if #pts > 250 then hasFlash = true end end
  for _, pts in ipairs(greys) do
    local hasDark, hasLight, touchesOut, touchesBody, edge, byStrip = false, false, false, false, false, false
    local mine = {}
    for _, i in ipairs(pts) do mine[i] = true end
    for _, i in ipairs(pts) do
      if kind[i] == "dark" then hasDark = true else hasLight = true end
      local x, y = i % w, math.floor(i / w)
      if y == 0 or x == 0 or x == w - 1 then edge = true end
      for _, n in ipairs(near(i)) do
        if not mine[n] then
          if outside[n] then touchesOut = true end
          if strip[n] then byStrip = true
          elseif kind[n] == "clear" and not outside[n] then touchesBody = true end
        end
      end
    end
    -- a big grey: the lightning's flash behind him, in the lightning's
    -- orange, or a bucket, staying grey -Elvie
    local flash = #pts > 250 or (#pts > 80 and edge)
      -- (a strip of the flash cut off by the partner, at the edge) -Elvie
      or (hasFlash and pics.FLASHES[emotion] and edge)
    for _, i in ipairs(pts) do
      local light = kind[i] == "light"
      if flash and pics.FLASHES[emotion] then col[i] = light and P.flash or P.flashDot
      -- (the grey of Clefairy's white strip stays Pink's own) -Elvie
      elseif byStrip and not touchesBody then col[i] = nil
      elseif flash then col[i] = nil
      elseif touchesOut and not touchesBody then
        -- round the head: hearts, or sparks and bubbles -Elvie
        if light then col[i] = pics.HEARTS[emotion] and P.heart or P.spark else col[i] = P.sparkDot end
      elseif hasDark and hasLight then
        col[i] = light and P.cheek or P.cheekDot
      elseif light then col[i] = P.throat
      else col[i] = nil end
    end
  end
  -- the hand-painted parts, last, so they win -Elvie
  local keep = {}
  for part, runs in pairs(clef and frame and pics.CLEF_PAINT[frame] or {}) do
    for y, x1, x2 in runs:gmatch("(%d+),(%d+),(%d+)") do
      y, x1, x2 = tonumber(y), tonumber(x1), tonumber(x2)
      for x = x1, x2 do
        if x < w and y < h then
          local i = y * w + x
          local light = kind[i] == "light"
          if part == "body" then col[i] = light and P.throat or P.body
          elseif part == "spark" then col[i] = kind[i] == "dark" and P.sparkDot or P.spark
          elseif part == "keep" then col[i] = nil; keep[i] = true
          elseif part == "dark" then col[i] = { 85, 85, 85 }
          else col[i] = P[part] end
        end
      end
    end
  end
  local out = love.image.newImageData(w, h)
  for i = 0, w * h - 1 do
    local x, y = i % w, math.floor(i / w)
    local c = col[i]
    if c then
      out:setPixel(x, y, c[1] / 255, c[2] / 255, c[3] / 255, 1)
    elseif kind[i] == "dark" or kind[i] == "light" or keep[i] then
      -- a bucket, a mouth, a flash: Yellow's own grey -Elvie
      out:setPixel(x, y, o:getPixel(x, y))
    else
      out:setPixel(x, y, 0, 0, 0, 0)
    end
  end
  return out
end

function pics.rows(mod, rows, pink)
  if pink then
    rows[#rows + 1] = { key = "classicClefPics", type = "choice", label = "  PICTURES", choices = pics.CLEF_CHOICES,
      default = pics.GAME }
  else
    rows[#rows + 1] = { key = "classicPikaPics", type = "choice", label = "  PICTURES", choices = pics.CHOICES,
      default = pics.GAME }
  end
end

function pics.init(mod, rows)
  local classic = require("mods.facets.classic_npcs")
  if not (classic.yellow and classic.yellow()) then return nil end
  local pink = classic.pink and classic.pink(mod) and true or false
  pics.rows(mod, rows, pink)
  return function() pics.start(mod, pink) end
end

function pics.start(mod, pink)
  local partner = pink and "clefairy" or "pikachu"
  local G = love.graphics
  local function set()
    local v = mod.options:get(pink and "classicClefPics" or "classicPikaPics")
    if v == "color" or (v == "loulillie" and not pink) then return v end
    return nil
  end
  local function filterMark(img)
    local okF, filter = pcall(require, "mods.facets.filter")
    if okF and type(filter) == "table" and type(filter.markPicture) == "function" then filter.markPicture(img) end
  end
  local function made(path, s, ownNewImage)
    local name = pics.frameOf(path)
    if not name then return nil end
    if s == "loulillie" then
      local pick = pics.MAP.loulillie[name]
      if not pick then return nil end
      local ok, img = pcall(ownNewImage, mod.assets:path(pics.DIR .. "/loulillie/" .. pick .. ".png"))
      if ok then img:setFilter("nearest", "nearest"); filterMark(img); return img end
      return nil
    end
    -- through the game's own overrides first: Pink's Clefairy lives in her
    -- mod's derived art, under Yellow's path -Elvie
    local okA, Assets = pcall(require, "src.render.Assets")
    local from = path
    if okA and type(Assets) == "table" and type(Assets.resolve) == "function" then
      local okR, r = pcall(Assets.resolve, path)
      if okR and type(r) == "string" then from = r end
    end
    -- (and Pink's own copy, if the game didn't point there) -Elvie
    if pink and from == path then
      local rel = path:match("(pikachu/pikapic_[%d_]+%.png)$")
      local mine = rel and "save/mod-derived/pink_presentation/" .. rel
      if mine and love.filesystem.getInfo(mine) then from = mine end
    end
    local ok, o = pcall(love.image.newImageData, from)
    if not ok then return nil end
    local out = pics.colorize(o, tonumber(name:match("^(%d+)")), name, partner)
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
    -- the picture's box: white inside its frame, all the way to the
    -- picture, so no paper shows between them -Elvie
    local okW, windows = pcall(require, "mods.facets.classic_windows")
    local picture = self.emote and self.emote.pikaPic and okW and type(windows) == "table"
    if picture then windows.pictureBox = { 6, 5, 7, 7 } end
    if not (s and self.emote and self.emote.pikaPic) then
      local results = { pcall(ownDrawUI, self, ...) }
      if picture then windows.pictureBox = nil end
      if not results[1] then error(results[2], 0) end
      return unpack(results, 2)
    end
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
    if picture then windows.pictureBox = nil end
    if okP and type(PaletteFX) == "table" and type(PaletteFX.markTrueColor) == "function" then
      if s == "loulillie" then PaletteFX.markTrueColor(52, 44, 48, 48)
      else PaletteFX.markTrueColor(56, 48, 40, 40) end
    end
    if not results[1] then error(results[2], 0) end
    return unpack(results, 2)
  end
end

return pics
