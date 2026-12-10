-- ABOUT: what every setting does
-- SELECT on a row opens its ABOUT page (classic_about.lua on Red to
-- Crystal, screen.lua on the GBA games): what the setting changes, each
-- of its choices, and which of your games a choice needs. The words live
-- here, in one place, for both. -Elvie
-- --------------------------------------------------

local help = {}

local OFF = "__off"

-- Which imported game a choice needs: a name to show and the games that
-- count. ds = a Prism Importer dump instead -Elvie
help.NEEDS = {
  firered = { name = "FireRed or LeafGreen", games = { "firered", "leafgreen" } },
  frames = { name = "FireRed, LeafGreen or Emerald", games = { "firered", "leafgreen", "emerald" } },
  emerald = { name = "Emerald", games = { "emerald" } },
  rs = { name = "Ruby or Sapphire", games = { "ruby", "sapphire" } },
  crystal = { name = "Crystal, Gold or Silver", games = { "crystal", "gold", "silver" } },
  gen12 = { name = "a Game Boy game", games = { "crystal", "gold", "silver", "yellow", "red", "blue" } },
  dppt = { name = "a Diamond, Pearl or Platinum dump (Prism Importer)", ds = "dppt" },
  hgss = { name = "a HeartGold or SoulSilver dump (Prism Importer)", ds = "hgss" },
  bw2 = { name = "a Black 2 or White 2 dump (Prism Importer)", ds = "bw2" },
}

-- What a choice's value needs, for any setting: a help.NEEDS key or nil -Elvie
function help.needsOf(key, value)
  value = tostring(value or "")
  if value == "gba_firered" then return "firered" end
  if value == "gba_emerald" then return "emerald" end
  if value == "gba_frlg" then return "firered" end
  if value == "gba_rs" then return "rs" end
  if value == "ds_dppt" then return "dppt" end
  if value == "ds_hgss" then return "hgss" end
  if value == "ds_bw2" then return "bw2" end
  if value == "gb_crystal" then return "crystal" end
  if key == "classicIcons" and value == "crystal" then return "crystal" end
  if (key == "classicPikachu" or key == "classicClefairy") and value == "hgss" then return "hgss" end
  if key == "classicClefairy" and value == "bw2" then return "bw2" end
  if (key == "classicWindows" or key == "classicTextBox") and (value == "fr" or value:match("^fr:")) then return "frames" end
  if key == "classicWindows" and value:match("^em:") then return "emerald" end
  if key == "classicWindows" and value:match("^rs:") then return "rs" end
  -- its words are in FireRed's small font, from FireRed, LeafGreen or Emerald -Elvie
  if key == "classicBattleUi" and value ~= "game" then return "frames" end
  if key == "animMons" and value == "emerald" then return "emerald" end
  if (key == "setFrlg" or key == "setRse") and (value == "gbc" or value == "gbc_2x") then return "gen12" end
  if key == "setTrainers" and (value == "gameboy" or value == "gbcish") then return "gen12" end
  if key == "setMons" and (value == "gb_emerald") then return "emerald" end
  if key == "setMons" and (value == "gbc_anim" or value == "gbcish") then return "crystal" end
  if (key == "gbcFrame" or key == "gbcTextBox") and value:match("^%d+$") then return "crystal" end
  if key == "gbcHud" and value == "gbc" then return "crystal" end
  if key == "setItems" and value == "gbc" then return "crystal" end
  return nil
end

-- The settings. about: what it changes. choices: a line for a choice,
-- by value; prefix: a line for every value starting with that (window
-- sets and their numbers); other: the line for any choice not named -Elvie
help.TEXT = {
  style = {
    about = "Sets the people, trainers, Pokémon and battle scene together, in one look. Change any of them afterwards and PRESETS shows CUSTOM.",
    choices = {
      custom = "Your own mix. Pick a style to replace it.",
      original = "Everything as the game drew it.",
      firered = "FireRed's people, trainers, Pokémon and battle backgrounds.",
      emerald = "Emerald's people, trainers, Pokémon and battle backgrounds.",
      ds = "DS-style trainers and Pokémon, HeartGold's battle boxes and a scene behind each battle.",
      gbc = "Game Boy Color people, trainers and Pokémon, with Crystal's frames and battle boxes on white.",
    },
  },
  classicNpcs = {
    about = "The people you meet on the map. Anyone a set doesn't have is drawn from the others, so everyone gets new art.",
    choices = {
      community = "Custom sprites by KyleDove, Jext, Hyo and friends.",
      diego = "DiegoWT's Black and White-style people.",
      taiga = "Taiga's ORAS-style people.",
      zaffre = "PurpleZaffre's named characters.",
      gba_firered = "FireRed's own people, from your FireRed.",
      gba_emerald = "Emerald's own people, from your Emerald.",
      [OFF] = "The game's own people.",
    },
  },
  classicPikachu = {
    about = "Your Pikachu, following you on the map.",
    choices = {
      game = "Yellow's own Pikachu.",
      hgss = "HeartGold's walking Pikachu.",
    },
    other = "A dressed-up Pikachu look.",
  },
  classicPikaPics = {
    about = "The pictures of your Pikachu when you talk to it, in Yellow.",
    choices = {
      game = "Yellow's own pictures.",
      color = "Yellow's own, coloured in oestranhomundodek's palette.",
      loulillie = "LouLillie's pictures, from Pokémon Recharged Yellow, in a bigger box.",
    },
  },
  classicClefPics = {
    about = "The pictures of your Clefairy when you talk to it, with Pokémon Pink's mods.",
    choices = {
      game = "Pokémon Pink's own pictures.",
      color = "Pink's own, coloured by Facets.",
    },
  },
  classicClefairy = {
    about = "Your Clefairy, following you on the map, with Pokémon Pink's mods.",
    choices = {
      pink = "Pokémon Pink's own Clefairy.",
      hgss = "HeartGold's walking Clefairy.",
      bw2 = "Black 2 and White 2's walking Clefairy.",
      badassbill = "Badassbill's GBA-style Clefairy.",
    },
  },
  classicTrainers = {
    about = "The trainers you battle, in their battle pictures. Also on the Hall of Fame and trainer card screens.",
    choices = {
      ds = "DS-style pictures for every trainer.",
      gba_firered = "FireRed's own pictures, from your FireRed.",
      gba_emerald = "Emerald's own pictures, from your Emerald.",
      [OFF] = "The game's own trainers.",
    },
  },
  classicTrainerSize = {
    about = "How big trainers stand in battle.",
    choices = {
      fit = "Fits the game's own box.",
      ["1"] = "The art's own size.",
      ["0.75"] = "Three quarters size.",
      ["0.5"] = "Half size.",
    },
  },
  classicSize = {
    about = "How big Pokémon stand in battle.",
    choices = {
      fit = "Fits the game's own box.",
      ["1"] = "The art's own size; big ones run past the box.",
      ["0.75"] = "Three quarters size.",
      ["0.5"] = "Half size.",
    },
  },
  classicMons = {
    about = "Pokémon pictures: in battle, the summary, the Pokédex, the PC and the rest.",
    choices = {
      ds_dppt = "Diamond, Pearl and Platinum's, animated.",
      ds_hgss = "HeartGold and SoulSilver's, animated.",
      ds_bw2 = "Black 2 and White 2's, fully animated.",
      ds = "DS-style pictures, drawn by fans.",
      gb_crystal = "Crystal's own pictures and animations.",
      gba_firered = "FireRed's own pictures.",
      gba_emerald = "Emerald's own pictures.",
      [OFF] = "The game's own Pokémon.",
    },
  },
  classicPikachuBattle = {
    about = "Your Pikachu in battle, its summary and the Hall of Fame.",
    choices = {
      match = "Follows the map look, then POKEMON.",
      game = "Yellow's own Pikachu.",
    },
    other = "That set's Pikachu, or a dressed-up look.",
  },
  classicClefairyBattle = {
    about = "Your Clefairy in battle, with Pokémon Pink's mods.",
    choices = {
      match = "Follows POKEMON, like any Pokémon.",
      game = "Yellow's own Clefairy.",
    },
    other = "That set's Clefairy.",
  },
  animMode = {
    about = "How animated Pokémon pictures move.",
    choices = {
      loop = "Over and over while they're out.",
      intro = "Once as they come out, then still.",
      off = "Never; just the still picture.",
    },
  },
  classicSide = {
    about = "Your own Pokémon in battle: from behind, as usual, or from the front so you see the whole Pokémon.",
    choices = {
      back = "From behind, as usual.",
      mirrored = "From the front, turned to face the foe.",
      front = "From the front.",
    },
  },
  backMons = {
    about = "Your own Pokémon in battle and contests: from behind, as usual, or from the front so you see the whole Pokémon.",
    choices = {
      back = "From behind, as usual.",
      mirrored = "From the front, turned to face the foe.",
      front = "From the front.",
    },
  },
  classicItems = {
    about = "The items lying on the map, which the game draws as Poké Balls: each one drawn as the item it is, a Potion, an Ultra Ball, a TM disc in its move's type's colour. A Poké Ball with a Pokémon in it shows as that look's own Poké Ball lying on the map. The ball you throw in battle is that look's too, Kurt's Apricorn balls and the Park Ball among HeartGold's. An item or ball one look hasn't got comes from the other, or stays the game's.",
    choices = {
      game = "The game's own Poké Balls.",
      gba_firered = "FireRed's bag icons, and its thrown balls.",
      ds_hgss = "HeartGold's bag icons and thrown balls, Kurt's Apricorn balls and the Park Ball among them.",
    },
  },
  setItems = {
    about = "The items lying on the map, which the game draws as Poké Balls: each one drawn as the item it is, a Potion, a Rare Candy, a TM disc in its move's type's colour. A Poké Ball with a Pokémon in it stays the game's ball with GBA, and is HeartGold's own with HGSS. An item one look hasn't got comes from the other, or stays the game's ball. GBC makes every ball Crystal's: the ones on the map, and the ones thrown and sent out in battle, in Crystal's colour for each ball. With GAME, the GBC people bring the Game Boy's Poké Ball with them.",
    choices = {
      game = "The game's own Poké Balls.",
      gba = "The bag's own icons.",
      gbc = "Crystal's Poké Ball for every ball on the map, and Crystal's balls thrown in battle.",
      ds_hgss = "HeartGold's bag icons.",
    },
  },
  classicItemSize = {
    about = "How big ITEMS draws the items lying on the map. A Poké Ball with a Pokémon in it stays the size of the game's own ball.",
    choices = {
      big = "Each icon as big as the bag shows it, standing on its tile.",
      medium = "Shrunk to fit the tile, the size of the ball it replaces.",
      small = "Smaller still, three quarters of the tile.",
    },
  },
  sizeItems = {
    about = "How big ITEMS draws the items lying on the map. A Poké Ball with a Pokémon in it, and GBC's balls, stay the size of the game's own ball.",
    choices = {
      big = "Each icon as big as the bag shows it, standing on its tile.",
      medium = "Shrunk to fit the tile, the size of the ball it replaces.",
      small = "Smaller still, three quarters of the tile.",
    },
  },
  classicClearHud = {
    about = "The battle's boxes over a BATTLE BG without their white, the scene showing through. HUD clears the HP boxes (Gold, Silver and Crystal; Red, Blue and Yellow's are clear already). ALL clears those and takes away the text box and the menus' boxes too, leaving only the battle's words and the menus' choices. A thin white edge stays round the letters and lines so they read.",
    choices = {
      off = "The boxes as the game draws them.",
      hud = "The HP boxes without their white.",
      all = "No boxes at all: just the HP boxes' letters and bars, and the words.",
    },
  },
  clearHud = {
    about = "The battle without its boxes. HUD takes away the HP boxes, leaving the name, level, HP bar, HP numbers and EXP bar standing over the battle on their own. ALL takes away the text box and the menus' frames too, leaving only the battle's words and the menus' choices, the scene carrying on to the bottom of the screen. Every letter and line keeps a thin edge so it reads over the scene. Works with the game's own boxes and with any BATTLE UI set.",
    choices = {
      off = "The boxes as they're drawn.",
      hud = "No HP boxes, just what's in them.",
      all = "No boxes at all: just the words.",
    },
  },
  classicFont = {
    about = "The letters, for all text: talk, menus and battles. Anything a font hasn't got (the arrows, the PK MN pair) stays the game's own. A translation's own font is kept.",
    choices = {
      game = "The game's own letters.",
      bold = "The game's own letters, a pixel bolder, the gap before the next letter kept.",
      gba = "FireRed's letters, from your imported FireRed, LeafGreen or Emerald, brought to the Game Boy's line height.",
      pressstart = "Press Start 2P, by Cody \"CodeMan38\" Boisclair: a square arcade face, every letter eight pixels wide.",
      m5x7 = "m5x7, by Daniel Linssen: small and round.",
      monogram = "monogram, by Vinícius Menézio: neat and even.",
      pixeloperator = "Pixel Operator, by Jayvee Enaguas: clean and easy to read.",
      kenneypixel = "Kenney Pixel, by Kenney: small and plain.",
      kenneyhigh = "Kenney High, by Kenney: tall, narrow capitals.",
      kenneyblocks = "Kenney Blocks, by Kenney: every letter a little block, all capitals.",
    },
  },
  font = {
    about = "The letters, for all text: talk, menus and battles. Each letter keeps FireRed's width, so every line still fits its box. A translation's own font is kept.",
    choices = {
      game = "The game's own letters.",
      bold = "The game's own letters, bolder, the gap before the next letter kept.",
      gbc = "Crystal's letters, from your imported Crystal, Gold, Silver or a Game Boy game.",
      pressstart = "Press Start 2P, by Cody \"CodeMan38\" Boisclair: a square arcade face, every letter eight pixels wide.",
      m5x7 = "m5x7, by Daniel Linssen: small and round.",
      monogram = "monogram, by Vinícius Menézio: neat and even.",
      pixeloperator = "Pixel Operator, by Jayvee Enaguas: clean and easy to read.",
      kenneypixel = "Kenney Pixel, by Kenney: small and plain.",
      kenneymini = "Kenney Mini, by Kenney: round and chunky.",
      kenneyhigh = "Kenney High, by Kenney: tall, narrow capitals.",
      kenneyblocks = "Kenney Blocks, by Kenney: every letter a little block, all capitals.",
    },
  },
  classicIcons = {
    about = "The little Pokémon in your party list.",
    choices = {
      game = "The game's own icons.",
      minidex = "A different icon for every Pokémon.",
      crystal = "Crystal's icons.",
    },
  },
  classicBattleBg = {
    about = "What stands behind the battle.",
    choices = {
      game = "The game's own plain field.",
      scenery = "A painted scene for where you are: caves, forests, gyms, the sea.",
      gba_frlg = "FireRed's battle backgrounds.",
      gba_emerald = "Emerald's battle backgrounds.",
      gba_rs = "Ruby and Sapphire's battle backgrounds.",
      colours = "Plain colour: BG COLOR's.",
    },
  },
  bgColour = {
    about = "BATTLE BG: COLORS's colour.",
    choices = { paper = "PAPER's colour (white when PAPER's off), so a battle matches your menus." },
    other = "That colour, as PAPER has it.",
  },
  classicSceneColours = {
    about = "The colours of the battle scenes.",
    choices = {
      original = "As the art was drawn.",
      gbc = "Brighter and flatter, like a Game Boy Color.",
    },
  },
  sceneBorders = {
    about = "The space round the game screen in battle, when your screen is wider or taller than the game.",
    choices = {
      blur = "The battle scene, soft and blurred.",
      fill = "One big sharp scene filling the screen.",
      off = "The game's own plain border.",
      glow = "SURROUND's GLOW: soft lights drifting, as round your menus.",
      windows = "SURROUND's WINDOWS: your frame's colour.",
      dots = "SURROUND's DOTS, as round your menus.",
      checks = "SURROUND's CHECKS, as round your menus.",
      stripes = "SURROUND's STRIPES, as round your menus.",
      world = "The map you were on, dimmed, as SURROUND's WORLD shows it round your menus (FireRed to Emerald).",
    },
  },
  battleTextBox = {
    about = "FireRed to Emerald's battle boxes, the message and the menu beside it: the game's own, or in WINDOWS' frame, as the action menu is. A BATTLE UI with a box of its own (TEX BOX, XY, PLAIN) keeps it.",
    choices = {
      game = "The game's own battle box.",
      windows = "The battle's boxes in WINDOWS' frame.",
    },
  },
  mapTime = {
    about = "Red, Blue and Yellow's outdoor maps in the light of the hour on your clock, as Gold, Silver and Crystal's are: a soft gold in the morning (4 to 10), as drawn by day, a rose in the evening (17 to 20), deep blue at night. Houses, caves and the rest keep their colours.",
    choices = {
      off = "The map as drawn, all day.",
      on = "The map follows your clock.",
    },
  },
  sceneTime = {
    about = "Outdoor battle scenes follow the hour: SCENERY's skies go peach in the morning, a sunset in the evening and navy at night. The game's clock where it has one, yours on Red, Blue, Yellow, FireRed and LeafGreen.",
    choices = {
      on = "The game's clock, or yours where it has none.",
      system = "Your own clock, whatever the game's says.",
      off = "Always as drawn, by day.",
    },
  },
  classicBattleUi = {
    about = "The battle boxes with each Pokémon's name and health, in GBA style, in wide battles. The normal screen keeps the game's own.",
    choices = {
      game = "The game's own boxes.",
    },
    other = "A set of battle boxes in that game's style.",
  },
  classicWindows = {
    about = "The frame round every menu and box.",
    choices = { game = "The game's own frame." },
    prefix = {
      ["fr:"] = "One of FireRed's own frames.",
      ["em:"] = "One of Emerald's own frames.",
      ["rs:"] = "One of Ruby and Sapphire's own frames, where they differ from Emerald's.",
      ["libertytwins:"] = "One of LibertyTwins' frames.",
      ["pink:"] = "One of the PINK frames.",
    },
  },
  classicTextBox = {
    about = "The box the game's words appear in, at the bottom of the screen.",
    choices = {
      match = "Goes with WINDOWS.",
      game = "The game's own text box.",
      fr = "FireRed's own text box.",
    },
    prefix = {
      ["libertytwins:"] = "LibertyTwins' text box.",
      ["pink:"] = "A PINK text box.",
      ["pinkwood:"] = "Tito's Woody box, in PINK's colours.",
      ["paperwood:"] = "Tito's Woody box, in PAPER's colours, light and dark.",
      ["gamewood:"] = "Tito's Woody box, in a game's own colour: Red, Blue, Yellow, Gold, Silver, Crystal, Emerald or LeafGreen. Pale, or DARK in the game's rich colour, with white or black letters, whichever reads better.",
      ["tito:"] = "One of Tito's text boxes.",
    },
  },
  classicColors = {
    about = "Facets' art is drawn in full colour, so while anything in Facets is on, the game stays in full colour.",
    choices = {
      full = "Full colour while Facets is on.",
      game = "The game's own COLORS setting, always.",
    },
  },
  surround = {
    about = "What fills the space round the game screen, outside battle. On Red to Crystal, OPTION's UI LETTERBOX has plain colours; these are more.",
    choices = {
      game = "The game's own (on Red to Crystal, OPTION's UI LETTERBOX).",
      world = "The map you're on, dimmed round the menu, as BATTLE BG: WORLD does round a battle.",
      glow = "Soft lights drifting slowly, in your menus' colour, on a darker shade of it.",
      scene = "The blurred battle scene for where you are (on the GBA games, for the ground of your last battle).",
      windows = "Your WINDOWS frame's colour.",
      dots = "Soft dots in your colours.",
      checks = "Soft checks in your colours.",
      stripes = "Soft stripes in your colours.",
    },
  },
  filter = {
    about = "Gives the screen an old handheld's colours.",
    choices = {
      off = "The game's own colours.",
      gray = "The Game Boy Pocket's four greys.",
      green = "The first Game Boy's four greens.",
      yellow = "Four shades of yellow.",
      gold = "Four shades of gold.",
      crystal = "Four shades of crystal blue.",
      ruby = "Four shades of ruby.",
      sapphire = "Four shades of sapphire.",
      emerald = "Four shades of emerald.",
      gbc = "Bright, flat Game Boy Color colours.",
    },
  },
  filterOn = {
    about = "Where FILTER goes.",
    choices = {
      screen = "Everything on the screen.",
      map = "Only the map; menus and battles keep their colours.",
    },
  },
  dots = {
    about = "A grid between the pixels, like an old handheld's screen.",
    choices = { off = "No grid.", on = "A dot-matrix grid." },
  },
  shades = {
    about = "How many shades FILTER uses.",
    choices = { ["4"] = "Four, like a Game Boy.", ["8"] = "Eight, a little smoother.", ["16"] = "Sixteen, smoothest." },
  },
  paper = {
    about = "The white of menus, text boxes and battles, in a softer colour. Only the white changes: the map, the letters and the pictures stay as they are.",
    choices = {
      off = "Plain white, as the game draws it.",
      cream = "Warm cream.", lemon = "Pale lemon.", peach = "Soft peach.", rose = "Pale rose.",
      lilac = "Pale lilac.", sky = "Pale sky blue.", mint = "Pale mint.", grey = "Light grey, the dimmest.",
      dark = "Dark paper, with white letters. Pictures keep their white; in a battle, only its boxes go dark.",
      cocoa = "Dark cocoa, as DARK.", olive = "Dark olive, as DARK.", rust = "Dark rust, as DARK.",
      wine = "Rich wine, as DARK.", plum = "Dark plum, as DARK.", navy = "Navy blue, as DARK.",
      forest = "Dark forest green, as DARK.",
      red = "Red's pale colour, matching RED WOOD.",
      dark_red = "Red's rich colour, matching DARK RED WOOD, with white letters.",
      blue = "Blue's pale colour, matching BLUE WOOD.",
      dark_blue = "Blue's rich colour, matching DARK BLUE WOOD, with white letters.",
      yellow = "Yellow's pale colour, matching YELLOW WOOD.",
      dark_yellow = "Yellow's rich colour, matching DARK YELLOW WOOD, with black letters.",
      gold = "Gold's pale colour, matching GOLD WOOD.",
      dark_gold = "Gold's rich colour, matching DARK GOLD WOOD, with black letters.",
      silver = "Silver's pale colour, matching SILVER WOOD.",
      dark_silver = "Silver's rich colour, matching DARK SILVER WOOD, with white letters.",
      crystal = "Crystal's pale colour, matching CRYSTAL WOOD.",
      dark_crystal = "Crystal's rich colour, matching DARK CRYSTAL WOOD, with white letters.",
      emerald = "Emerald's pale colour, matching EMERALD WOOD.",
      dark_emerald = "Emerald's rich colour, matching DARK EMERALD WOOD, with white letters.",
      leafgreen = "LeafGreen's pale colour, matching LEAFGREEN WOOD.",
      dark_leafgreen = "LeafGreen's rich colour, matching DARK LEAFGREEN WOOD, with black letters.",
    },
  },
  paperDetail = {
    about = "How much work dark paper does each frame. POTATO is for small devices: letters turn white without the outline round them, and without checking what's round each letter.",
    choices = {
      full = "Letters white with an outline, pictures' own dark left be.",
      light = "For low-power devices: letters white, no outline, much less work.",
    },
  },
  paperPrecache = {
    about = "Makes PAPER's windows and letters ahead, a little each frame, for the windows you've picked, and keeps them on your install. Again for a new PAPER or new windows.",
    choices = {
      off = "Made the first time each comes up.",
      on = "Made ahead, so menus and battles don't stall.",
    },
  },
  -- the GBA games' own -Elvie
  setTrainers = {
    about = "The trainers you battle, in their battle pictures. Also the Hall of Fame, PokéNav and Battle Dome.",
    choices = {
      ds = "DS-style pictures for every trainer.",
      gameboy = "Game Boy-style pictures.",
      gbcish = "Crystal's and Yellow's trainers, and Gen 2-style art for Hoenn.",
      [OFF] = "The game's own trainers.",
    },
  },
  setMons = {
    about = "Pokémon pictures: in battle, the summary, the Pokédex, the PC and the rest.",
    choices = {
      bw_anim = "Black and White's animated pictures.",
      ds_dppt = "Diamond, Pearl and Platinum's, animated.",
      ds_hgss = "HeartGold and SoulSilver's, animated.",
      ds_bw2 = "Black 2 and White 2's, fully animated.",
      ds = "DS-style pictures, drawn by fans.",
      gb_emerald = "Emerald's pictures in Game Boy shades.",
      gbc_anim = "Crystal's pictures and animations.",
      gbcish = "Crystal's pictures, with Gen 2-style Hoenn.",
      [OFF] = "The game's own Pokémon.",
    },
  },
  animMons = {
    about = "Gives FireRed and LeafGreen Emerald's hops and shakes when a Pokémon comes out.",
    choices = { emerald = "Emerald's animations.", [OFF] = "None, as FireRed has." },
  },
  npcs = {
    about = "The people you meet on the map. Anyone a set doesn't have is drawn from the others, so everyone gets new art.",
    choices = {
      community = "Custom sprites by KyleDove, Jext, Hyo and friends.",
      diego = "DiegoWT's Black and White-style people.",
      taiga = "Taiga's ORAS-style people.",
      zaffre = "PurpleZaffre's named characters.",
      gbc = "Game Boy Color people.",
      gbc_2x = "Game Boy Color people, twice the size.",
      [OFF] = "The game's own people.",
    },
  },
  gbcFrame = {
    about = "The frame round every menu and box.",
    choices = { game = "The game's own frame." },
    other = "A Game Boy Color frame, or a window set's.",
  },
  gbcTextBox = {
    about = "The box the game's words appear in.",
    choices = { match = "Goes with WINDOWS.", game = "The game's own text box." },
    other = "A Game Boy Color text box, or a window set's.",
  },
  gbcHud = {
    about = "The battle boxes with each Pokémon's name and health.",
    choices = { game = "The game's own boxes.", gbc = "Crystal's boxes." },
    other = "That set's battle boxes.",
  },
  gbcBattleBg = {
    about = "What stands behind the battle.",
    choices = { game = "The game's own background.", white = "Plain white, like a Game Boy.",
      colours = "Plain colour: BG COLOR's.",
      scenery = "A painted scene for where you are: caves, forests, gyms, the sea." },
    other = "That game's battle backgrounds.",
  },
  prebuild = {
    about = "Builds Facets' pictures ahead of time, so slower devices don't stutter. Uses more memory.",
    choices = { [OFF] = "Builds each picture when it's first needed.", on = "Builds them in the background, and keeps them." },
  },
  buildNow = {
    about = "Builds everything your settings need, right now, with a progress bar.",
  },
  clearKept = {
    about = "Deletes the pictures PREBUILD kept, so they're built fresh next time. For when anything looks wrong.",
  },
}

-- NPCS on the GBA games has a key per family -Elvie
help.TEXT.setFrlg = help.TEXT.npcs
help.TEXT.setRse = help.TEXT.npcs

-- A choice's line, or nil -Elvie
function help.choiceLine(key, value)
  local t = help.TEXT[key]
  if not t then return nil end
  value = tostring(value)
  if t.choices and t.choices[value] then return t.choices[value] end
  for pre, line in pairs(t.prefix or {}) do
    if value:sub(1, #pre) == pre then return line end
  end
  return t.other
end

-- Whether the player has what a NEEDS entry asks for: true, false, or nil
-- (can't tell). dsApi: Prism Importer's api, if there is one -Elvie
function help.have(need, dsApi)
  local n = help.NEEDS[need]
  if not n then return nil end
  if n.ds then
    if not dsApi then return false end
    local ok, ds = pcall(require, "mods.facets.ds")
    if not ok then return nil end
    return ds.state(dsApi, n.ds) == "ready"
  end
  local ok, gb = pcall(require, "mods.facets.gb")
  if not ok then return nil end
  local okI, got = pcall(gb.imported, n.games)
  if not okI then return nil end
  return got ~= nil
end

-- Whether a choice can be picked: false only when it needs a game you
-- haven't imported (EMERALD frames without Emerald, R/S without Ruby or
-- Sapphire). The menus step past those; ABOUT still lists them, saying
-- what they need. Prism Importer's dumps are only listed once picked, so
-- they're left be. Asked again at most every few seconds -Elvie
local haveCache, haveAt = {}, {}
function help.available(key, value)
  local need = help.needsOf(key, value)
  local n = need and help.NEEDS[need]
  if not n or n.ds then return true end
  local now = os.clock()
  if haveAt[need] == nil or now - haveAt[need] > 3 then
    haveCache[need], haveAt[need] = help.have(need), now
  end
  return haveCache[need] ~= false
end

-- The next choice along from value, wrapping, past any that need a game
-- you haven't imported. key: the setting, or nil to skip none -Elvie
function help.step(choices, key, value, dir)
  local n = #choices
  if n == 0 then return value end
  dir = (dir or 1) < 0 and -1 or 1
  local at = 1
  for i, c in ipairs(choices) do if c[2] == value then at = i end end
  for k = 1, n do
    local c = choices[(at - 1 + dir * k) % n + 1]
    if not key or help.available(key, c[2]) then return c[2] end
  end
  return value
end

-- The ABOUT page's text for a row: { about, choices = { { label, value,
-- line, need, have, current } } } -Elvie
function help.page(row, dsApi)
  local key = row.key
  local t = help.TEXT[key] or {}
  local out = { title = row.label, about = t.about or "", choices = {} }
  for _, c in ipairs(row.choices or {}) do
    local value = c[2]
    local need = help.needsOf(key, value)
    -- have is true, false or nil: an "and ... or nil" would turn false
    -- (not imported) into nil (can't tell) -Elvie
    local have = nil
    if need then have = help.have(need, dsApi) end
    out.choices[#out.choices + 1] = {
      label = c[1], value = value, line = help.choiceLine(key, value),
      need = need and help.NEEDS[need].name or nil,
      have = have,
      current = value == row.value,
    }
  end
  return out
end

-- The page as lines of at most n letters each (measure: a function for
-- the width of a line, or nil for letters). kinds: text (what it does),
-- gap, choice, line (the choice's) and need -Elvie
function help.lines(page, n, measure)
  local wrap = require("mods.facets.classic_credits").wrap
  local function wrapped(text, width)
    if not measure then return wrap(text, width) end
    local out, line = {}, ""
    for word in tostring(text or ""):gmatch("%S+") do
      local try = line == "" and word or (line .. " " .. word)
      if measure(try) <= width then line = try
      else
        if line ~= "" then out[#out + 1] = line end
        line = word
      end
    end
    if line ~= "" then out[#out + 1] = line end
    return out
  end
  local lines = {}
  for _, part in ipairs(wrapped(page.about, n)) do lines[#lines + 1] = { text = part, kind = "text" } end
  for _, c in ipairs(page.choices) do
    lines[#lines + 1] = { text = "", kind = "gap" }
    lines[#lines + 1] = { text = c.label, kind = "choice", current = c.current, value = c.value }
    if c.line then
      for _, part in ipairs(wrapped(c.line, n)) do lines[#lines + 1] = { text = part, kind = "line" } end
    end
    if c.need then
      local text = (c.have == false and "Needs " or "Uses ") .. c.need
        .. (c.have == false and ", not imported yet." or ".")
      for _, part in ipairs(wrapped(text, n)) do
        lines[#lines + 1] = { text = part, kind = "need", missing = c.have == false }
      end
    end
  end
  return lines
end

return help
