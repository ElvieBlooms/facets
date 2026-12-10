<img width="910" height="568" alt="facets-gem-labelled-logo" src="https://github.com/user-attachments/assets/ff8c5589-1c21-4dc4-95e4-0cfa1d08c593" />

# Facets

New looks for everyone but you, in all eleven of gen1recomp's games: FireRed, LeafGreen, Ruby, Sapphire and Emerald, and Red, Blue, Yellow, Gold, Silver and Crystal. The people on the map, the trainers and Pokémon you battle, party icons, battle scenes and boxes, windows and the whole screen can each get a new look, one option at a time. Anything you don't change stays the game's own.

Facets leaves the player and the rival alone: [Emerald Lens](https://github.com/ElvieBlooms/emerald_lens) draws them in the Gen 3 games and [Crystal Lens](https://github.com/dburton95/crystal) in the Game Boy games. They never touch the same sprites, so they work together in either load order, and share one **PRISM** item on the START and OPTION menus.

**Status: 1.3.2.** Needs gen1recomp 0.3.98 or newer. What's new is in [CHANGELOG.md](CHANGELOG.md).

| | Gen 3 (FireRed, LeafGreen, Ruby, Sapphire, Emerald) | Game Boy (Red, Blue, Yellow, Gold, Silver, Crystal) |
| --- | --- | --- |
| People on the map | COMMUNITY, DIEGO, TAIGA and ZAFFRE (every person, included); GBC and GBC 2X from your Gen 1/2 games | The same four sets, with fill-ins for everyone else (every person); FIRERED and EMERALD from your GBA games |
| Trainer pictures | DS, GBC-ISH, GAME BOY | DS (every class); FIRERED and EMERALD |
| Pokémon pictures | DS, GBC-ISH, GBC ANIM, GB EMERALD; DPPT, HGSS, B2W2 (your own DS games, through Prism Importer); BW ANIM (BW Animated Sprites, or Facets' own); FR/LG ANIMS; ANIMATION: LOOP, INTRO or OFF | DS; DPPT, HGSS, B2W2 (your own DS games, animated); FIRERED and EMERALD (with Crystal's animations); CRYSTAL on Red, Blue, Yellow, Gold and Silver; ANIMATION: LOOP, INTRO or OFF |
| Your side | YOUR SIDE: your Pokémon by their front | The same |
| Party icons | GBC-ISH's Game Boy icons | MINIDEX; CRYSTAL on Red, Blue and Yellow |
| Battle | SCENERY (its skies painted for the time of day), WHITE and COLORS scenes, battle box sets, GBC boxes | SCENERY (its skies painted for the time of day) and COLORS, and battle box sets (box sets in wide battles) |
| Windows | GBC frames, TITO, LIBERTY, PINK, PAPER WOOD, GAME WOOD and other window sets | FireRed's, Emerald's and Ruby and Sapphire's frames, TITO, LIBERTY, PINK, PAPER WOOD, GAME WOOD |
| Screen | The GB filter; PAPER, light or dark; SURROUND | The GB filter; PAPER, light or dark; SURROUND; MAP TIME; COLORS keeps the game in full colour |
| Yellow's Pikachu | | Seven looks, in battle too |

**Contents:** [The Gen 3 games](#the-gen-3-games) · [Options](#options) · [The GB filter](#the-gb-filter) · [Trainer battle pictures](#trainer-battle-pictures) · [Pokémon pictures](#pokémon-pictures) · [Sprite sets](#sprite-sets) · [Converting a sprite pack](#converting-a-sprite-pack) · [Gen 1 and 2](#gen-1-and-2) · [Achievements](#achievements) · [Tools](#tools) · [Testing](#testing) · [Credits](#credits)

## The Gen 3 games

FireRed, LeafGreen, Ruby, Sapphire and Emerald. Four NPC sets ship, all free to use with credit:

- **DIEGO:** DiegoWT's Black/White-style trainers and townsfolk.
- **TAIGA:** Taiga's ORAS-style trainers.
- **ZAFFRE:** PurpleZaffre's named characters (Hoenn's gym leaders, Wallace, Archie and Maxie; Agatha, Lorelei, Mr. Fuji and Giovanni).
- **COMMUNITY:** custom sprites by KyleDove, Jext and Hyo (with some by DiegoWT and Aqua) for everyone else: Kanto's gym leaders, Bruno and Lance, Team Rocket, Oak, Bill and Daisy, Hoenn's Elite Four, Aqua and Magma, Birch, Wally, Steven, the Frontier Brains, Pokémon Center staff and townsfolk.

Together they give **every person in all five games** new art, with no converting needed: 74 NPCs in FireRed/LeafGreen, 104 in Emerald and 98 in Ruby/Sapphire. That's every trainer, townsperson, staff member and story character; checked against the games' sprite tables and pret's maps. Objects keep the game's art, and Pokémon have their own option. HGSS art (Nintendo's) isn't included; its recipe is still there if you'd like HGSS's look for the NPCs it has. A numbered TEST FRAMES set is included for checking frame order; it's only used when picked.

There are also two Game Boy looks, **GBC** and **GBC 2X** (below): Gen 1/2 overworld sprites read from your own imported Crystal, Gold, Silver, Yellow, Red or Blue, with Catwithnojob's Gen 2-style sprites for everyone the Game Boy games never had. With a Gen 1/2 game imported, they cover every person in all five games too.

The trainers you battle get new pictures too: **DS** (Gen 4+ style, every trainer picture in all five games), **GBC-ISH** (Crystal's and Yellow's trainers from your install, plus hand-made Gen 2-style art for Hoenn) and **GAME BOY**. See [Trainer battle pictures](#trainer-battle-pictures).

## Options

In the Gen 3 games, under the mod's options there's a heading per game family (FR/LG, R/S/E) with **SET**: each sprite set you have, or OFF for the game's own NPCs. Changes apply straight away.

If the selected set doesn't have a sheet for someone, the other sets are tried in menu order, then the game's own sprite.

**TRAINERS** has its own **SET** for the pictures of the trainers you battle (also in the Hall of Fame, the PokéNav and the Battle Dome). It's OFF by default; see [Trainer battle pictures](#trainer-battle-pictures).

**ITEMS** is for the items lying on the map, which the games draw as Poké Balls: **GAME** (the default), **GBA** (the game's own bag icons: Emerald's, or FireRed's and LeafGreen's, from your imported game), **GBC** (below) or **HGSS** (HeartGold's, from your own dump through Prism Importer 0.4.0 or newer, when you've picked one). Each item ball shows the item it holds: a Potion, a Rare Candy, a TM disc in the colour of its move's type. A Poké Ball with a Pokémon in it (the starters on Oak's table, the Electrode lying in wait at the Power Plant) stays the game's ball with GBA and is HeartGold's own Poké Ball with HGSS. An item one look hasn't got comes from the other, and stays the game's ball when neither has it. The icons are shrunk to fit their 16x16 tile, standing on it like the ball they replace. With ITEMS: GAME, the GBC and GBC 2X people bring the Game Boy's own Poké Ball with them, so the items on the map are part of the GBC look too. **GBC** makes every ball Crystal's, from your imported Crystal, Gold or Silver: the items and Pokémon lying on the map, and the balls thrown and sent out in battle, each in the colour Crystal gives that ball (the GBA balls Crystal never had take the nearest). The GBC preset picks GBC; the DS preset picks HGSS.

Each SET has a **SIZE** under it, for battles: **FIT** (the default) is how the pictures have always looked, filling the game's own 64x64 slot (DS art shrunk just enough to fit it). **FULL** (Pokémon only) shows the DS choices' and BW ANIM's art at its own size, so a big Pokémon like Steelix or Gyarados runs past the slot instead of being shrunk; the other sets are drawn for the slot, so they look as they do at FIT. **SMALL** shows the set's pictures at three quarters and **TINY** at half. Pokémon keep their feet where they were (your side keeps its line on the text box, and a tall front at FULL keeps its top and lets its feet go behind the box), and trainers stand on the same ground. Outside battle the pictures stay as at FIT, as on the Game Boy games. It does nothing while that SET is OFF.

Below those, **POKEMON** has its own **SET** for Pokémon pictures (battle, summary, Pokédex, PC, evolution, trades and the rest). It's OFF by default, so Facets only changes Pokémon when you ask it to. One choice covers all five games.

**FR/LG ANIMS** gives FireRed and LeafGreen Emerald's front animations: the hop, shake or spin each Pokémon does when it appears or cries, in battle, on hatching, after evolving and in the PC. FR/LG never had them, so Facets reads them from your own imported Emerald (nothing is included), and the option does nothing without one. Emerald's animations flip to a second picture drawn on Emerald's art, and FR/LG redrew most of Kanto (188 Pokémon), so with this on those Pokémon's front pictures are Emerald's, standing on FR/LG's ground line, and they animate in full. Their backs stay FR/LG's, and so does everything that looks the same in both games. It's OFF by default.

**ANIMATION** sets how the animated looks move (BW ANIM and the DS choices here; on the Game Boy games the DS choices and the Crystal and Emerald animations Facets brings): **LOOP** (the default) plays them round and round for as long as the Pokémon's on screen, **INTRO** plays them once through as the Pokémon comes out (the foe's cry, your send-out) and then holds the still, and **OFF** shows only the stills. On Gold, Silver and Crystal, and on the GBA games, **LOOP** also replays the animation the game plays once (Crystal's own, the CRYSTAL and EMERALD looks' Crystal frames on Gold and Silver, Emerald's hops and shakes, FR/LG ANIMS, and the GBC looks' Crystal frames that ride on them): while the battle waits for your command, each Pokémon on the field plays it again every few seconds, without its cry. INTRO and OFF leave the game's single play as it comes out.

**YOUR SIDE** shows your own Pokémon by their front picture instead of their back: in battle, in contests, and anywhere else the game uses a back picture. It's BACK by default. FRONT lifts the front picture until its feet stand just above the text box (with a pixel spare for the bob while you pick a move), so you see the whole Pokémon rather than a back cut off by the box (anything already higher, like a floating Pokémon, stays where its back would be). A Pokémon too tall to clear the box keeps its whole top and lets its feet dip a few pixels behind the box instead. It works with any SET or with the game's own pictures. In battle, your Pokémon then play their front animation (the same one the foe's side plays, frames and all, wherever the game or FR/LG ANIMS has one) in place of the back one, without a second cry. **MIRROR FRONTS** flips those front pictures, and their animations' moves, so your Pokémon face the foe. It's ON by default and does nothing while YOUR SIDE is BACK.

**SPEED** has **PREBUILD**, for small boards, handhelds and anything else where a hitch shows. Facets makes many of its pictures itself, the first time they're needed: GB EMERALD and GBC-ISH Pokémon from your Emerald, Crystal's sprites in their colours, Emerald's art for FR/LG ANIMS, YOUR SIDE's turned-around pictures and the GBC NPCs. On a fast machine that's a few milliseconds each; on a small one, a stutter when a battle starts or a new NPC walks on. With PREBUILD ON:

* Everything your settings need is built in the background from the title screen on, a few milliseconds a frame (Pokémon straight away, NPCs once a map is loaded), so it's ready before it's needed. Shiny pictures are left to when one turns up.
* What's built is kept on your install, in the engine's per-install mod cache (the place it keeps for data made from your own games, never inside your saves), so the next start reads it back instead of building it again. Pictures built as they're needed are kept too, at the end of a battle, on a map change and when you save. Changing a setting builds what the new one needs.
* It's all made again only when something it was made from changes: a new Facets, a new gen1recomp (or ROM cache generation), or a game imported again. The old copies are deleted then.
* It costs memory: every picture for your sets stays loaded (roughly 50 MB for a Game Boy set with YOUR SIDE: FRONT), and a few MB on disk.

It's OFF by default. It doesn't change the GB filter, which is drawn fresh every frame either way.

PREBUILD is also on its own **PERFORMANCE** screen, a second entry in PRISM (the FACETS screen has no room for more rows). It has three rows:

* **PREBUILD**: OFF or ON, the same option.
* **BUILD NOW**: builds everything at once (turning PREBUILD on if it's off), spending much more of each frame on it, with a progress bar; B leaves it carrying on in the background. DONE once everything's built.
* **KEPT**: CLEAR deletes the kept pictures, so they're built and kept fresh next start, in case anything ever looks wrong.

Under the rows, the progress: BUILDING with a count, ALL READY, or ALL READY, KEPT once it's written to your install. PRISM's own list shows PREBUILD (ON, OFF, or how far it's got) beside PERFORMANCE, and its corner shows the bar.

With [Prism Importer](https://github.com/ElvieBlooms/prism_importer) installed, PERFORMANCE also shows which of your DS dumps it has: DPPT (Diamond, Pearl or Platinum), HGSS and B2W2, each IMPORTED, NOT YET (picked but not imported; import it from IMPORTER in PRISM), QUEUED, FAILED, MISSING, or how far along it is while it imports.

### The FACETS screen
The same choices for the game you're playing are on a screen of their own, laid out like Emerald Lens's LENS screen. It's reached through **PRISM**, on the START menu (above MODS, or EXIT) and the OPTION menu: a short list of FACETS (with your NPC set), PERFORMANCE (PREBUILD) and SCREEN (the filter), plus EMERALD LENS (with your character) when Emerald Lens is installed too, since the two share the one item. Picking one opens its screen; B there comes back to the list. Each has its own gem in the list (emerald for Emerald Lens, amethyst for Facets, topaz for PERFORMANCE, sapphire for SCREEN); the header takes the picked one's colour, and a faceted corner in the same colour shows what it's doing right now: your character, or a Pokémon and an NPC from your sets. Each mod still works on its own, and either can be installed without the other. Up and down pick a row, left and right (or A) change it, and B closes it. Changes apply straight away and are saved to the same settings as the mod options.

* **PRESETS** first, which sets the main looks together in one go: **GAME** (everything as the game drew it), **GBC** (Game Boy Color people, trainers and Pokémon, with Crystal's frames and battle boxes on white, from your own imported Crystal) or **DS** (DIEGO's people, DS trainers, the best DS Pokémon you have, a scene behind each battle and HeartGold's battle boxes). It covers the window and battle settings too. Change anything afterwards and PRESETS shows **CUSTOM**.
* Then the topics, each opening a page of its own: **PEOPLE** (NPCS, ITEMS and TRAINERS), **POKéMON** (the Pokémon set, ANIMS, ANIMATION and YOUR SIDE), **BATTLE** (BATTLE BG, BORDERS, BG COLOR, SCENE TIME and BATTLE UI), **MENUS** (WINDOWS, TEXT BOX, FONT, SURROUND and PAPER) and **EFFECTS** (FILTER, WHERE and DOTS), then CREDITS. What was the SCREEN page is spread over these, so FACETS is the one entry in PRISM (with PERFORMANCE).
* **NPCS** (this game's SET), **ITEMS**, **TRAINERS** (the trainer SET; its preview shows trainers from the game taking turns), **POKéMON** (the Pokémon SET), in FireRed and LeafGreen **ANIMS** (FR/LG ANIMS), **ANIMATION**, **YOUR SIDE** (BACK, MIRRORED or FRONT: both options in one row; MIRRORED is FRONT with MIRROR FRONTS on), then **CREDITS**. On YOUR SIDE the preview shows your side's picture.
* A preview of what you've picked: a starter from each region in turn, drawn the way the game draws it and playing its front animation when the game has one (so GBC Pokémon flip through Crystal's frames), and everyday NPCs (a nurse, a Youngster, a Lass and others) walking through all four facings with your set's sprites and fallbacks. The NPCs show once a game is loaded.
* Under the rows: the selected set's credit, or what OFF keeps.
* **CREDITS** (press A) opens a page with every set's credit in full, then Facets' own. Up and down scroll, left and right turn a page, B goes back.
* **SELECT** on any row, on all three screens, opens its **ABOUT** page: what the setting changes, every choice with a line on what it does (the current one has the cursor), and which of your games a choice uses, or needs and you haven't imported yet (in red). Left and right still change it there, up and down scroll, and B goes back. A choice that needs a game you haven't imported (R/S frames without Ruby or Sapphire, say) is skipped as you step through a setting, here and on the page itself; ABOUT still lists it, with what it needs.

The MENUS page also has **SURROUND**, for the space round the GBA screen where the game leaves black (menus, the summary, the Pokédex and the like; the map and battles fill the window themselves): **GLOW**, **SCENE** (the blurred battle scene for the ground of your last battle, from BATTLE BG's set, or SCENERY), **WINDOWS** (your WINDOWS frame's colour, or the GBA windows' blue-grey with the game's own), **DOTS**, **CHECKS** or **STRIPES** or **WORLD** (the map from just before the menu opened, round it, dimmed), as on [Gen 1 and 2](#colours-and-the-screen).

The mod options still have every row for both families.

## The GB filter

Under **SCREEN**, four options give the game a Game Boy look (and three more give its windows and battle boxes Gen 2's, [below](#gbc-windows-and-battle-ui)). They're also on their own **SCREEN** page in PRISM (as FILTER, SHADES, WHERE and DOTS; SHADES shows with the shade palettes), whose corner shows the picked look's shades.

* **FILTER**: **GRAY** turns everything into the Game Boy Pocket's four greys, **GREEN** the original Game Boy's four greens, **YELLOW**, **GOLD** and **CRYSTAL** four shades of each, for the Game Boy games, and **RUBY**, **SAPPHIRE** and **EMERALD** four shades of each gem, for the games themselves (EMERALD is bluer and deeper than GREEN). **GBC** keeps colour but cuts each channel down to four levels, for the flat, bright look of a Game Boy Color game. **OFF** (the default) leaves the game's own colours.
* **SHADES**: how many shades GRAY, GREEN and the game colours use: **4** (the default, like a Game Boy), **8** or **16** for smoother shading and more of the scene's detail. The extra shades are blended between the four palette colours.
* **FILTER ON**: **SCREEN** (the default) filters everything: the map, sprites, menus and battles. **MAP** filters only the map and everyone on it, so menus, text boxes and battles keep their colours.
* **DOTS**: a dot-matrix grid between the game's pixels, like an old handheld's screen. It works with any filter or none, over the whole screen.
* **PAPER**: the white of menus, text boxes and battles in a softer colour, for eyes the bright white tires: **CREAM**, **LEMON**, **PEACH**, **ROSE**, **LILAC**, **SKY**, **MINT** or **GREY**, or to match GAME WOOD, each game's colour, pale (**RED**, **BLUE**, **YELLOW**, **GOLD**, **SILVER**, **CRYSTAL**, **EMERALD**, **LEAFGREEN**) or **DARK** (DARK RED and so on): the DARK ones whose letters read best white are dark papers like DARK, and DARK YELLOW, GOLD and LEAFGREEN are strong light ones, black-lettered (on the GBA games the game's own grey letters are inked black on them), kept to a battle's boxes as the dark papers are so the field and the HUDs stay as drawn, and pictures on them keep their white, as on dark paper. On FireRed to Emerald they colour only the windows, as dark paper does, so the game's own screens keep their white. Only the white changes, and only where the menus are drawn, so the map, the letters and the pictures keep their colours. **WHITE** (the default) leaves it alone. The window art PAPER makes for a colour (the frames and letters drawn in it) is kept on your install, in the same per-install cache as PREBUILD's (whether PREBUILD is on or not), so a small device makes each once rather than every start. Picking another PAPER, or a new Facets or gen1recomp, makes them again. Two rows under it help small devices: **PAPER DETAIL: POTATO** turns dark paper's letters white without their outline or the look round each letter, most of dark paper's work each frame, and **PRECACHE: ON** makes PAPER's windows and letters for your settings ahead, a little each frame, so nothing stalls the first time it comes up.
  * **DARK** turns the paper dark, with its mirrors of the light colours: **COCOA**, **OLIVE**, **RUST**, **WINE**, **PLUM**, **NAVY** and **FOREST**. The letters turn white: on Red to Crystal with a grey outline, on the GBA games with a grey shadow, each a little lighter than the paper. Pictures keep their white (Red to Crystal's see-through pictures are filled, as Emerald Lens fills its trainers). In a battle only the boxes go dark, so the scene and the Pokémon stay as they are; on the GBA games only their windows go dark, so their coloured screens (the Pokédex, the party) stay too.

They go well with the GBC NPCs and the GBC-ISH Pokémon, for a Gen 3 game that looks like it came out in 1998. All three change straight away.

How it works: the whole-screen filter and DOTS are a render pipeline, the engine's own way for a mod to post-process the finished frame, and the engine saves it with the game's options. MAP uses the render.compose hook instead, which sees the map before the menus are drawn over it. Neither needs anything from the games. For GRAY and GREEN, each pixel's brightness picks one of the four shades. Gen 3 is much brighter than a Game Boy game (half a typical scene is brighter than 85%), so the cut-offs between shades sit high. The cut-offs, GBC's levels and saturation, and how dark the dot grid is are all at the top of `filter.lua` if you'd like to tune them.

### GBC windows and battle UI

Three more options under **SCREEN** (and on the MENUS and BATTLE pages) give the game's windows and battle boxes Gen 2's look, drawn from Crystal's own art in your imported Crystal (then Gold, then Silver), so nothing is included. Each keeps Gen 3's layout: only the frames, bars and background change.

* **WINDOWS**: the frames round menus and yes/no boxes, the FACETS screens included. **GBC 1** to **GBC 8** are Crystal's eight window frames (its TYPE option), on white. After those come the window sets' frames (below). **GAME** (the default) keeps the game's own.
* **TEXT BOX**: the text box, signs and the battle text box. **GBC 1** to **GBC 8** put them in Crystal's frames; the battle text box splits into Crystal-framed boxes the way the game splits its own (message, FIGHT/BAG/POKéMON/RUN, moves and PP), and battle text that Gen 3 writes white on its dark box is written dark on the white one. After those come the window sets' text boxes (below). **MATCH** (the default) follows WINDOWS: Crystal's frame with a GBC frame, a set's own text box with its frames, the game's own with GAME. **GAME** keeps the game's own whatever WINDOWS is.
* **BATTLE UI**: **GBC** draws the healthboxes the way Gen 2 does: no box, Crystal's HP bar ("HP:" and six cells, green, yellow or red by Gen 2's own maths) with the bracket under it, and Crystal's EXP bar filling from the right on your side. Names, levels and HP numbers stay where the game puts them. In double battles the boxes go and the bars change, without brackets. After GBC come the battle box sets (below).
* **FONT** (GAME by default), under MENUS: the letters for all text. **BOLD** is the game's own letters, bolder; **GBC** is Crystal's letters, from your own imported Crystal, Gold, Silver or a Game Boy game. **PRESS START**, **M5X7**, **MONOGRAM**, **PIXEL OP**, **KENNEY PIXEL**, **KENNEY MINI**, **KENNEY HIGH** and **KENNEY BLOCKS** are free pixel fonts that come with Facets (credits on the CREDITS page). Each letter keeps FireRed's width, so every line still fits its box.
* **CLEAR HUD** (OFF by default): **HUD** takes away the HP boxes, the name, level, HP bar, HP numbers and EXP bar standing over the battle on their own; **ALL** takes away the text box and the menus' frames too, leaving only the words, with the scene carried on to the bottom of the screen. Each letter and line keeps a thin edge so it reads over the scene. It works with the game's own boxes and with any BATTLE UI set.
* **BATTLE BG**: **WHITE** swaps the scenery and platforms for Crystal's plain white. **COLORS** does the same in a colour: **BG COLOR** under it is **PAPER** (whatever PAPER is, so a battle matches your menus, light or dark; white when PAPER's off) or any of PAPER's colours. **SCENERY** (included) swaps them for the Battle Backgrounds Patch FR's twenty scenes, by **LibertyTwins, princess-phoenix, carchagui, aveontrainer, WesleyFG, kWharever, worldslayer608 and knizz**, used with credit: each of the games' backgrounds is mapped to one (grass to Grass, tall grass to Forest, sand to Beach, ponds to Lake, buildings to Lab, routes' trainers to Route, gyms, leaders and the Elite Four to Gym, the Champion to Space, the woods (Petalburg Woods, Viridian Forest, Berry Forest and Pattern Bush) to Forest whatever grass they're on, and in Emerald Groudon and Team Magma to Volcano, Kyogre and Team Aqua to Sea, Rayquaza to Space, the Frontier to Neutral). **SCENE TIME** (ON by default) gives the outdoor scenes the light of the hour, on the Game Boy games' hours: a soft gold in the morning (4 to 10), as drawn by day, a sunset rose in the evening (17 to 20) and dark and blue at night, on HeartGold and SoulSilver's hours. Ruby, Sapphire and Emerald go by their own clock; FireRed and LeafGreen have none, so they go by yours. With SCENERY, the sky is painted for the hour rather than only tinted: a soft blue going to peach at the horizon in the morning, violet to a sunset orange in the evening, and a navy wash at night, the clouds in the hour's own colour. Each scene's sky is a hand-painted map beside it (`<scene>.sky.png`, white where the sky is); `tools/sky_maps/sky_sheet.py` lays them out on one sheet in magenta to paint over and `sky_slice.py` cuts it back into maps. It's separate from the other two, so it works with either, or with the game's own boxes. When the window is wider or taller than the GBA screen, the borders round it show the scene zoomed in, blurred and a little darker, so the sharp battle sits in front of a soft backdrop of itself, instead of the engine's flat surround. **BORDERS** sets that: **BLUR** (the default) is that soft backdrop, **FILL** makes the battle one big picture: the scene, sharp, zoomed in until it fills the whole window, with the battle on top of it (the game screen's own scene goes, so the field shows the middle of the big one), and **OFF** leaves the engine's own surround. **GLOW**, **WINDOWS**, **DOTS**, **CHECKS** and **STRIPES** are SURROUND's fills, round the battle as round your menus, with any BATTLE BG. **FRLG**, **EMERALD** and **R/S** are those games' own battle backgrounds, platforms and all, read from your own imported FireRed or LeafGreen, Emerald, or Ruby or Sapphire, so any of the five can fight on another's (FireRed on Emerald's, say): each background is matched to the nearest the other game has (FireRed's Elite Four rooms to Emerald's, Emerald's Team Magma to its own nearest in FireRed, and so on). Without that game imported, the choice shows the game's own and the SCREEN page says what it needs. A battle background set is a folder in `assets/battlebg/` with 240x112 scenes and a meta.json mapping the games' background names to them, built with `python3 tools/make_battle_bg_set.py tools/recipes/battlebg_scenery.json . "<the patch's Resources folder>"`.

On the MENUS and BATTLE pages, the WINDOWS, TEXT BOX, BATTLE UI and BATTLE BG rows show a sample square in the window's corner, drawn with what's picked: a menu window for WINDOWS, the text box for TEXT BOX, your healthbox over the message box for BATTLE UI, and the foe's side of the scene for BATTLE BG.

Without a Gen 1/2 game imported, WINDOWS' and TEXT BOX's GBC frames and BATTLE UI' GBC draw the game's own and their ABOUT page says so; the window sets and BATTLE BG need nothing.

#### Battle box sets

A battle box set replaces the battle healthboxes, HP and EXP bars and battle text box with ones from a FireRed patch, in all five games. Ruby and Sapphire keep their own status icons and the tiles under the name (their HP sheet differs from FireRed's there), in the set's colours. Included, all used with credit:

* **XY**: XY-style healthboxes, bars and text box by **Verloren 5** (XY-Styled Battle Boxes).
* **GAIA**: healthboxes and bars by **YoY-X and Spherical Ice** (Gaia HP Boxes).
* **DP, PLATINUM, HGSS, BW, B2W2 BLACK and B2W2 WHITE**: Gen 4 and 5-style healthboxes and bars from DPPtHGSSBWB2W2 Styled Battle Boxes and HP Bars: DP by **Dinisk, Prof. Leon Dias, Neon Skylar and Verloren 5**; PLATINUM by **Omega Zero and Verloren 5**; HGSS by **YoY-X, Neon Skylar, Jaizu and Verloren 5**; BW by **Vytron and Verloren 5**; B2W2 BLACK and WHITE by **Verloren 5**.
* **B2W2**: Black 2 and White 2-style healthboxes, HP and EXP bars by **Verloren 5** (B2W2 HP Bars, from LibertyTwins' BW Patch Collection FR, whose terms are to credit the creators of any patches used).
* **TEX BOX**: a battle text box by **Cesar Alarcon** (Battle Tex Box).
* **PLAIN**: a plain grey battle text box by **Neon Skylar** (Plain Battle Box).
* **ZEKE BLUE, DARK BLUE, DARK GREEN, GREEN, ORANGE, RED and VIOLET**: recoloured healthboxes by **Zeke** (HP Bar Recolours).

A piece a patch redrew is its picture; a piece it only recoloured is the game's own picture in its colours, made while you play. Names, levels and HP numbers on the boxes take the set's colours too. A set that redraws the party bar (the line of Poké Balls when a trainer sends out their team) changes that too. The menus in the text box (FIGHT/BAG, the moves) stay the game's, as they do with the patch, since the game draws those in your window frame.

A battle box set is a folder in `assets/battleui/` with the pictures (laid out the way the engine lays out FireRed's) and a meta.json holding the patch's palettes, built from a patch that `ips_extract.py` has pulled apart: `python3 tools/make_battle_ui_set.py extracted/<patch> . <set> "<LABEL>" "<credit>"`. The text box needs FireRed's text box map, which the tool fetches from pret's pokefirered the first time.

#### Window sets

A window set is a folder in `assets/windows/` with Gen 3-format window art: menu frames (24x24, 3x3 tiles), a dialogue box (18 tiles) and a signpost box (19 tiles), plus a meta.json naming its styles. A style with a frame shows in WINDOWS as the set's label and the style's name, and its frame replaces menus, yes/no boxes and the FACETS screens' windows. Each different dialogue box shows in TEXT BOX (just the set's label when all its styles share one, as LIBERTY's do) and replaces the text box and signs, drawn exactly the way Gen 3 draws its own. Anything a style doesn't have stays the game's. Battle boxes stay the game's own with a set.

* **TITO** (included): ten dialogue boxes by **Tito Seich / Sage** (Checkered, Cool Red, Emerald, Hoenn, Orange, Red, Silver, Sky Blue, Square Red and Woody), used with credit. Menus keep the game's own frames.
* **LIBERTY** (included): ten DS-inspired window frames by **LibertyTwins** (Custom Text Boxes FR), with their dialogue and sign boxes, used with credit. Their [thread](https://www.pokecommunity.com/threads/custom-text-boxes-patch-for-fire-red.528772/) calls them "our own custom frames, inspired by the DS games".
* **PINK** (included): five window frames by **ElvieBlooms**, each with its own text and sign box, drawn to match Pokémon Pink's border: **BORDER**, **PASTEL**, **BLUSH**, **SKY** and **BERRY**.
* **PINK WOOD** (included): TITO's **Woody** text box by **Tito Seich / Sage**, recoloured in PINK's colours (used with credit): **ROSE**, **MAGENTA**, **SKY**, **BERRY** and **PEACH**. Text boxes only, so they go with any WINDOWS; PINK's frames are the ones they're made for. Built with `python3 tools/make_pink_wood.py assets/windows/tito/dialogue_woody.png assets/windows/pinkwood`.
* **PAPER WOOD** (included): the same **Woody** box by **Tito Seich / Sage**, recoloured in each of PAPER's colours (used with credit): **CREAM**, **LEMON**, **PEACH**, **ROSE**, **LILAC**, **SKY**, **MINT**, **GREY**, and the dark ones, **DARK**, **COCOA**, **OLIVE**, **RUST**, **WINE**, **PLUM**, **NAVY** and **FOREST**, whose letters are white with a grey outline whatever PAPER is. Each is a WINDOWS frame too, and in the menus they're listed by colour alone. Built with `python3 tools/make_paper_wood.py assets/windows`.
* **GAME WOOD** (included): the **Woody** box by **Tito Seich / Sage** again, in a game's own colour (used with credit): **RED WOOD**, **BLUE WOOD**, **YELLOW WOOD**, **GOLD WOOD**, **SILVER WOOD**, **CRYSTAL WOOD**, **EMERALD WOOD** and **LEAFGREEN WOOD**, each a WINDOWS frame and a TEXT BOX, pale inside; and a **DARK** one of each (DARK RED WOOD and so on) in the game's rich, true colour, its letters white or black, whichever reads better on it (white on red, blue, silver, crystal and emerald; black on yellow, gold and leafgreen, inked black on the GBA games too). (Ruby, Sapphire and FireRed sit too close to Red and Blue to be told apart.) Built with `python3 tools/make_game_wood.py assets/windows`; `--preview out.png` draws every game's colour side by side.

A window set's art can carry a paper map beside it, `<art>.paper.png`: white where PAPER's colour goes inside the frame's own pixels (a frame's cut-ins, a text box's inside edge). With a map, PAPER (light or dark) fills exactly those pixels and leaves the rest of the art as drawn. The maps are painted by hand on an assembled sheet: `python3 tools/paper_maps/make.py`, `assembled_mask.py` and `slice_masks.py` make the sheet and cut an edited one back into maps. The GBA games' own frames can be painted the same way: `python3 tools/paper_maps/game3_sheet.py <your install> <folder>` assembles them from your own imported games (that sheet holds the games' art, so it stays with you), and `game3_slice.py` cuts the edited one into maps, with no art in them. Those maps live in `assets/windows/game3/<game>/`, one beside each art file's name.

Sets are built from a pack's own images with:

```
python3 tools/make_window_set.py tools/recipes/windows_tito.json . "<The Textbox of Tito Seich folder>"
```

`tools/recipes/windows_libertytwins.json` builds **LIBERTY** from LibertyTwins' Custom Text Boxes FR the same way, with its `Resources` folder as the pack folder.

##### From IPS patches

Most text box patches, and most other FireRed patches, only come as `.ips` files. `tools/ips_extract.py` reads them with your own FireRed 1.0 ROM, without patching anything on disk (each patch is applied to a copy in memory), and pulls out everything they change, sorted by kind:

```
python3 tools/ips_extract.py "<FireRed 1.0 ROM>" . "<a patch, a folder of patches, or a .zip>"
```

* A folder or zip is searched for every `.ips` inside, zips in zips too, so a whole pack can go in at once.
* Every changed piece of the ROM is named with pret's FireRed symbols (`pokefirered.sym`, fetched from GitHub the first time and kept beside the tool, or given with `--sym`), and sorted into **audio**, **tilesets**, **battle_backgrounds**, **battle_anims**, **battle_scripts**, **battle_ui**, **pokemon** (pictures and data), **trainers**, **overworld**, **windows_fonts**, **items**, **menus**, **text**, **maps_scripts** (scripts, map data and wild encounters), **sprite_tables**, **graphics** (any other picture or palette), **code**, **other** and **new_data** (bytes nothing points at, often injected code). A piece the patch moved elsewhere in the ROM is found by following the pointers to it.
* Each lands in `extracted/<patch>/<kind>/` as its bytes (unpacked if LZ77-compressed), with a PNG for graphics (coloured by the palette of the same name when there is one, grey otherwise), a glyph sheet for fonts, a swatch PNG for palettes, and a WAV for sound samples. Two patches with the same name from different packs get separate folders. Songs stay as their raw sequence data. `report.md` in each patch's folder lists every piece, whether it was edited in place or moved, where and how big; `extracted/index.md` sums up every patch. `--out` puts them somewhere else.
* When a patch changes the option-menu frames, the dialogue box or the signpost box, those also become a window set (`assets/windows/x_<patch>/`) with the credits from any `#CREDITS.txt` or README beside the patch, ready for WINDOWS.

It only accepts FireRed 1.0 (BPRE), which the patches are made for. The art and sound are the patch authors', and many DS-style patches carry the DS games' own, so all of it stays on your machine: `.gitignore` keeps `extracted/` and `assets/windows/` out, except the sets that ship.

## Trainer battle pictures

The trainer you battle is drawn from one engine function, `TrainerPic.front`, and Facets wraps it, so a TRAINERS set reaches every screen that shows a trainer's battle picture. Three sets ship:

* **DS**: Gen 4+ style trainers by **KyleDove** (from his XY, ORAS, USUM, SWSH and Ga-Olé trainer class sets), **Mr. Gela** (theo#7722), and more by **KyleDove**, **Jext** and **figyberries**, all used with credit and included. They cover every trainer picture in all five games (all but the player's own, which Emerald Lens keeps; Ruby and Sapphire's own names for Emerald's pictures find them too): the everyday classes, every gym leader, Elite Four and champion in both regions, the FR/LG rival, Teams Aqua, Magma and Rocket, Wally, Steven, Professor Oak and the Frontier Brains. Tate and Liza and the Old Couple are each drawn as two people, stood side by side in one picture. A few are stand-ins: a Roughneck as the Cue Ball, Mr. Gela's second Guitarist as the Rocker, his Double Team as the Cool Couple, and KyleDove's Worker as the Engineer. Most of the art is about 80 pixels tall, the DS games' size, so each is shrunk to fit Gen 3's 64x64 trainer frame.

* **GBC-ISH**: 53 Gen 3 trainers have a Gen 1/2 counterpart, and those are drawn as that trainer: Crystal's battle picture (then Gold's or Silver's) in Crystal's own two colours for it, read from your imported game. Kanto's gym leaders, Bruno and Lance, the Youngster, Lass, Hiker, Rocket Grunts, swimmers and the rest are Crystal's; the Gen 1-only ones (Giovanni, Lorelei, Agatha, the Gamer and Blue as your rival) are Yellow's (then Red's or Blue's), in the Crystal colours of a similar trainer. Hoenn's leaders and villains have Gen 2-style pictures of their own, included and used with credit: the gym leaders (but Juan), the Elite Four, Wallace and Steven by **jphyper**, the Battle Frontier Brains by **sirwhibbles**, and Archie, Maxie and the male Aqua and Magma grunts by **eli76**. Most of Gen 3's new trainer classes are **SkidMarc25**'s Gen 2-style sprites (the Battle Girl, Bug Maniac, Collector, triathletes on foot and on bikes, Experts, Interviewer, Lady, Painter, Breeders, Rangers, Psychic, Rich Boy, Ruin Maniac, School Kid and Tubers), as are the Channeler, Cue Ball, Engineer, Rocker and Tamer in place of Yellow's, all included and used with credit. Every other trainer (Juan, Wally, the admins, the female grunts, the pairs and couples, the swimming triathletes, the Aroma and Parasol Ladies, the Dragon Tamer, Hex Maniac and Ninja Boy) is the game's own picture made Game Boy while you play, in 4 flat shades. The map is `assets/trainers/gbcish/gb.json`.
* **GAME BOY**: every trainer is the game's own picture made Game Boy in 4 shades, so it needs no other game.

Each picture stands where the game's own does: centred, its feet on the row the game's picture ends on. The Game Boy pictures' white background is cut away from the top and sides (not the bottom, where the trainer is cut off and white clothes can reach the edge).

The player's own pictures are never touched, and any picture another mod has already swapped stays as it is, so with Emerald Lens your character and your rival keep Lens's art. Without a Gen 1/2 game imported, GBC-ISH's preview says so and those trainers are made from the game's own pictures instead. With PREBUILD on, every trainer picture is built ahead and kept.

A set can also have its own pictures: `assets/trainers/<set>/<NAME>.png`, up to 64x64 (GBC-ISH's are Gen 2's 56x56), drawn in their own colours, named by the game's picture name without `TRAINER_PIC_` (`YOUNGSTER.png`, `LEADER_BROCK.png`; FR/LG's `RS_` versions use the same name). DS is one of those, built with:

```
python3 tools/make_trainer_set.py tools/recipes/ds_trainers.json . kyle_xy="<XY folder>" kyle_oras="<ORAS folder>" kyle_usum="<USUM folder>" kyle_swsh="<SWSH folder>" kyle_gaole="<Ga-Ole folder>" gela="<Mr. Gela's Characters folder>" more="<DS_Trainers folder>"
```

The recipe lists, for each Gen 3 trainer, which artist's file to use, first one found wins; the tool halves doubled art, shrinks anything bigger than 64x64 to fit, and stands it at the bottom of the frame. Add a trainer to the recipe and run it again to fill a gap.

## Pokémon pictures

Every Pokémon picture in the Gen 3 games goes through two engine functions, `Pokemon.frontPic` and `Pokemon.backPic`, and Facets wraps both, so a set reaches every screen at once. Emerald's two-frame front animations are covered too, so a replaced Pokémon never flickers back to the game's own.

**GBC-ISH** is the Game Boy Color look for all 386. Kanto, Johto, Unown and the egg are Crystal's battle sprites, read from your own install (Crystal, then Gold, then Silver), coloured with Crystal's own palette for each species, so shinies are Crystal's shinies, and they play Crystal's own front animations. Hoenn, which Crystal never had, is made while you play from your own imported Emerald's pictures, so nothing is included: each picture's pixels are sorted into 8 shades by brightness (black, white and six between), and each shade takes the colour it covers most, snapped to the Game Boy Color's colours. Hoenn's fronts are made from both frames of Emerald's front animation, so they keep their animations, and its shinies come from Emerald's shiny pictures on the same shading. Backs are Crystal's for Kanto and Johto and made from Emerald's for Hoenn; Castform's weather forms, which Emerald doesn't animate, come from their still pictures. In FireRed and LeafGreen it turns on Emerald's animations by itself, as FR/LG ANIMS does, and stands each Hoenn picture on FR/LG's ground line. Without Crystal imported, Kanto and Johto are made from Emerald's pictures too; without Emerald, from the running game's own. Spinda's front stays the game's own so it keeps its spots. Party icons (party, PC, summary and everywhere else Gen 3 shows them) change too, at the Game Boy's 16x16, standing at the bottom of Gen 3's icon space: Kanto and Johto from the Minidex 001-251 (by Chamber, Soloo993, Blue Emerald, Lake, Neslug and Pikachu25), a different icon for every Pokémon, and Hoenn from eeveeee1999's GBC-style icons, both included (`assets/mons/gbcish/icons`). They bob between their two frames wherever the game animates its own icons (the party, the PC). The egg uses Crystal's own icon from your install, in Crystal's party-menu colours.

**GB EMERALD** is GBC-ISH's Hoenn treatment for everyone: all 386 are made from your own Emerald's pictures, Kanto and Johto too, in the same 8 Game Boy Color shades, with Emerald's two animation frames and shinies. It reads nothing from Crystal (`"crystal": false` in its meta.json), and its party icons are the game's own.

**GBC ANIM** is GBC-ISH with Nuuk's hand-drawn Hoenn. Kanto, Johto, Unown and the egg are the same as GBC-ISH (Crystal's own, from your install, with Crystal's animations). 92 of Hoenn's Pokémon (Treecko to Crawdaunt, plus Snorunt and Glalie) are Nuuk's Crystal-style sprites, which are included (`assets/mons/gbc_anim`): fronts, backs, shiny colours and each one's own Crystal animation, played the same way as Crystal's. Nuuk's sprites are free to use with credit, not for profit. Everything else (Baltoy to Deoxys, apart from Snorunt and Glalie, plus Castform's and Deoxys's forms and Unown ! and ?) and the party icons come from GBC-ISH, through `"fallback": "gbcish"` in its meta.json, so those are made from your Emerald with Emerald's animation frames. Emerald's movement plays alongside Crystal's frames wherever the game animates. Each picture stands where the game's own would: centred, with its feet on the row the Gen 3 picture ends on. Spinda stays the game's own so it keeps its spots.

**BW ANIM** is Black/White's animated Pokémon. With [BW Animated Sprites](https://github.com/DarkHeros09/BW-Animated-Sprites) by DarkHeros09 installed, it's his: Facets steps aside and his mod draws them at their own size, with his own MY POKEMON and OPPONENT switches (his mod reads the engine's Black/White import, so that needs importing too). Without his mod, Facets plays them itself, fitted to 64x64 the same way as DPPT, HGSS and B2W2, each looping its idle animation for as long as it's on screen: from the engine's own Black/White import if you have one (IMPORTERS in the launcher), else from Black 2/White 2 through Prism Importer. A Pokémon neither has comes from the DS set.

**DPPT**, **HGSS** and **B2W2** come from your own Diamond/Pearl/Platinum, HeartGold/SoulSilver and Black 2/White 2 through [Prism Importer](https://github.com/ElvieBlooms/prism_importer), a separate mod: nothing from those games is included. Each shows up once you've picked that dump in Prism Importer, and until it's imported (in IMPORTER, in PRISM) the DS set below stands in, as it does for anything a dump doesn't have. The DS games draw their Pokémon at 80x80 (Black 2/White 2's bigger still) and Gen 3 at 64x64, so a front that's too big shrinks to fit whole, and a back keeps its top 64 rows (the DS games hide the bottom of a back behind the text box) and shrinks only if it's still too wide. Every picture moves, fronts and backs, for as long as it's on screen: Black 2/White 2's play their whole idle animation, round and round, like BW ANIM; Diamond/Pearl/Platinum's and HeartGold/SoulSilver's have two frames each, so they hold the still one for a second and show the second for a moment, over and over. Each animation is cut from one rectangle round all its frames, so it stays in place. Unown's letters, Castform's weather and each game's Deoxys come from the dump too; Spinda's front stays the game's own, for its spots.

**DS** is the DS-style 64x64 Pokémon Sprite Resource by Chaos Rush and many others: Gen 4-style fronts, backs and shinies for all 386 Pokémon, plus Castform's weather forms and each game's Deoxys (Attack in FireRed, Defense in LeafGreen, Speed in Emerald). It's included, used with credit. The resource has no Unown, so Unown stays the game's own; so does Spinda's front, since the game draws each Spinda's own spots, and Anorith's front, since the resource's is Gen 3's own outline re-shaded.

A set is a folder under `assets/mons/` with a `meta.json` (`label`, `credit`) and 64x64 PNGs named by national number:

```
assets/mons/<set>/front/006.png
assets/mons/<set>/back/006.png
assets/mons/<set>/front_shiny/006.png     (optional; without one, shinies stay the game's own)
assets/mons/<set>/back_shiny/006.png
```

Unown's letters are `201.png` (A), `201_b.png` to `201_z.png`, `201_emark.png` and `201_qmark.png`; the egg is `egg.png`. Forms are `351_sunny`, `351_rainy`, `351_snowy` (Castform) and `386_attack`, `386_defense`, `386_speed` (Deoxys). Facets stands every picture on the game's own ground line for that Pokémon, so where the art sits in its frame doesn't matter.

A set with `"source": "gb"` is a Game Boy set. It reads Crystal's sprites from your install for anything it has no file for, then makes the rest from the game's own pictures in Game Boy shades; with `"builtFrom": "emerald"` (GBC-ISH) it makes them from Emerald's pictures, with Emerald's animation frames. `"builtShades"` sets how many shades those made pictures use: 4 (as flat as a Game Boy sprite), 8 or 16. A set with `"fallback": "<set>"` in its meta.json takes anything it doesn't have from that set.

A set can animate its own fronts the same way Crystal does: `anim/NNN.png` (every picture of the animation stacked, base first, at the sprite's own size), `anim_shiny/NNN.png`, and `anim/NNN.json` with Crystal's script as numbers: `{"tiles": 5, "play": [[frame, ticks], ...], "idle": [...]}`, where `[254, n]` is setrepeat and `[253, i]` dorepeat. GBC ANIM's Hoenn Pokémon were built from Nuuk's pack with:

```
python3 tools/make_gbc_anim.py tools/recipes/gbc_anim.json "<Crystal_GFX_files>.zip" .
```

A set can have its own party icons too: `assets/mons/<set>/icons/NNN.png` (and `egg.png`), two frames stacked, each 16x16 (drawn at that size, at the bottom of the icon space) or 32x32. GBC-ISH's were made from the Minidex GIF and eeveeee1999's Hoenn sheet with:

```
python3 tools/make_gbc_icons.py tools/recipes/gbc_icons_minidex.json "<Minidex 001-251>.gif" .
python3 tools/make_gbc_icons.py tools/recipes/gbc_icons.json "<eeveeee1999's icon sheet>.png" .
```

`tools/mon_convert.py` builds a set from a sprite resource of 256-wide sheets (front, shiny front, back, shiny back, on a solid background). The DS set was made with:

```
python3 tools/mon_convert.py tools/recipes/ds_mons.json "<The DS-style 64x64 Pokémon Sprite Resource folder>" .
```

The Pokémon side is `mons.lua`, `mon_names.lua` and `assets/mons/`, listed once in `main.lua`; an NPC-only build drops those.

### With WoobleView

[WoobleView](https://github.com/poooooby/gen3-hd-sprites) by poooooby fits a FireRed to Emerald battle to your screen (Fill Screen), draws a sprite mod's Pokémon true to size by their real heights, pulling the camera back for a tall one (Battle Fit), and can set a battle in the world around you in 2.5D (Battle Scene). Facets works with it:

* **Facets' Pokémon are true to size.** The battle pictures Facets makes (its SET's, Emerald's for FR/LG ANIMS, YOUR SIDE: FRONT's) are tagged for Battle Fit the way WoobleSpritePack's are: their side, the Pokémon's height from your own game's Pokédex, and where the art is in the picture. They stay Facets' pixel art, sized up. A sprite pack's pictures are left to the pack.
* **Facets steps aside for its battle background.** With Battle Fit on, a BATTLE BG set (SCENERY and the rest) gives way to WoobleView's own: the game's background zoomed to the screen with its pads, or its 3D Battle Scene. WHITE and COLORS still show.
* **The people on the map at the game's sizes.** A SET's NPCs are drawn in Gen 4 style, a head or so taller than the game's own people. With WoobleView's Field HD on, each one stands as tall as the game's own sprite for that NPC, drawn at your screen's resolution so none of the set's detail is lost, their reflections in water shrinking with them. With Field HD off they're drawn as before. The Game Boy sets keep the sizes they pick. Needs a WoobleView that can shrink a reflection with its person; an older one leaves them as before.
* **TEXT BOX** is WoobleView's when its Battle Text Box is on.
* **DOTS** follows where WoobleView puts the battle's text box and menus, a line on each of their pixels, evenly across the screen.

### With OmniUI

[OmniUI](https://github.com/1Jamie/omni_ui) by Lady Gaia (Good Girl Software) redraws the menus, text boxes and battle HP boxes and commands in a modern look on every game, and in Red, Blue, Yellow, Gold, Silver and Crystal battles puts the Pokémon on its own themed arena. While its MODERN HIGH-RES UI is on, Facets steps aside where the two would draw the same thing:

* **BATTLE UI** sets aren't drawn; OmniUI's HP boxes are.
* **BATTLE BG** (with SURROUND and BORDERS) gives way to OmniUI's arena in Red, Blue, Yellow, Gold, Silver and Crystal battles. FireRed to Emerald battles keep Facets' background, as OmniUI leaves those to the game.
* **Facets' Pokémon, trainers and people stay.** OmniUI shows Pokémon through the same picture hooks Facets uses, so a Facets SET shows in its party and summary screens too.

Turn OmniUI's MODERN HIGH-RES UI off and Facets draws everything as before.

### With SPRITE SWAPPER (and other sprite pack mods)

[SPRITE SWAPPER](https://github.com/artyrambles/ST_SPRITESWAPPER) by artyrambles swaps Pokémon pictures for sprite packs through the engine's `pokemon.sprite` and `pokemon.icon` hooks. Facets steps aside for it: when the pack you've picked there (or any mod using those hooks) has a picture for a Pokémon, that picture shows, front, back and icon, whatever Facets' SET or FR/LG ANIMS say. Facets fills in only what the pack doesn't have, so with a pack picked and a SET on, a Pokémon the pack leaves out still gets the set's picture. A pack's Pokémon keep the pack's picture through their whole animation instead of flashing Facets' or Emerald's art mid-move. YOUR SIDE: FRONT still works, using the pack's front. When the FACETS screen's preview has a pack's Pokémon in it, the POKéMON row says so, and names the pack (SPRITE SWAPPER shares which one is picked). Picking another pack there clears the turned-around pictures YOUR SIDE: FRONT made from the old one's, so they follow straight away. With no pack picked, nothing changes.

Facets' own art can go the other way too: `tools/make_sprite_swapper_pack.py` turns a set into a SPRITE SWAPPER sprite pack (Gen 3 only, and it needs SPRITE SWAPPER). Each picture is stood where the game's own would stand, using FireRed and LeafGreen's height offsets from gen1recomp's source, so in FR/LG a pack picture lands exactly where Facets puts it; in Ruby, Sapphire and Emerald a few redrawn Kanto Pokémon stand a pixel or two off. Two recipes are included:

```
python3 tools/make_sprite_swapper_pack.py tools/recipes/sprite_swapper_ds.json . "<gen1recomp folder>" "<out folder>"
python3 tools/make_sprite_swapper_pack.py tools/recipes/sprite_swapper_nuuk.json . "<gen1recomp folder>" "<out folder>"
```

- **FACETS DS**: the DS set (fronts, backs, shinies and Castform's weather backs). Deoxys is left out, since SPRITE SWAPPER has one picture for every game and each game shows its own form.
- **NUUK HOENN**: Nuuk's 92 Hoenn Pokémon from GBC ANIM, with eeveeee1999's icons for those 92. Still pictures only; the animations stay in Facets.

Only a set's own files can go in a pack. GBC-ISH, GB EMERALD and the Crystal parts are made from your own games while you play, so they stay Facets-only.

## Sprite sets

A set is a folder in `assets/npcs/`:

```
assets/npcs/<set>/meta.json           {"label": "HGSS", "credit": ["..."]}
assets/npcs/<set>/gen3/frlg/NURSE.png FireRed and LeafGreen
assets/npcs/<set>/gen3/rse/NURSE.png  Ruby, Sapphire and Emerald
```

Each sheet is named after the game's own name for that sprite (the `OBJ_EVENT_GFX_` name without the prefix): `NURSE.png`, `YOUNGSTER.png`, `BROCK.png`, `ROCKET_F.png`. Case doesn't matter. The lists are in the engine's `src/core/game3/constants/<firered|ruby|emerald>/event_objects.lua`.

In `rse/`, Ruby and Sapphire's names for people Emerald renamed also find the Emerald file, so `RICH_BOY.png` covers Ruby's `BOY_4` too (list in `names.lua`).

**Never replaced:** the player, the rival (Blue in FR/LG), and the link and Union Room stand-ins. Those are Emerald Lens's, or other players'.

### Sheet format

Frames stacked top to bottom in one column, in the games' own order:

| Frame | Pose |
| --- | --- |
| 0, 1, 2 | stand facing down, up, left |
| 3, 4 | walk down |
| 5, 6 | walk up |
| 7, 8 | walk left |
| 9 (optional) | nurse's bow, or an FR/LG trainer's VS Seeker hand raise |

Facing right is the left frames mirrored. Feet go on the second-to-last row of the frame, where the games' own NPCs stand.

| The game's sprite | Frame size | Frames |
| --- | --- | --- |
| 16x32 person | 16x32, or 32x32 for DS-style art | 9, or 10 if the game's has 10 |
| 16x16 child | 16x16, or 32x32 | 9, or 10 if the game's has 10 |
| 32x32 (bikers, cycling triathletes) | 32x32 | 9, or 10 if the game's has 10 |

With 9 frames, the bow or hand raise shows the standing frame instead. Objects (item balls, boulders, signs) and anything bigger than 32x32 aren't replaced yet.

A sheet that doesn't fit is skipped, with one line in the log saying why.

## Converting a sprite pack

`tools/npc_convert.py` turns Pokémon Essentials charsets (4x4: rows down, left, right, up) into Facets sheets. Upscaled packs are shrunk back only when that loses nothing, and the feet are lined up for you. A 2x sheet drawn a pixel off the even grid is found and shrunk too. If a walking frame reaches lower than the standing one, the feet go as close to that row as fits, so no frame loses pixels. A sheet with an empty frame stops with a message instead of converting.

Three options cover sprites in special poses, on the command line or in a recipe entry:

- `--lie-down` / `"lie_down": true`: the standing frame turned on its side, for a sprite lying on the ground.
- `--sit-down [ROWS]` / `"sit_down": ROWS`: the standing frames with ROWS of legs taken off, for a sprite sitting on the floor (default 2).
- `--down-only` / `"down_only": true`: for a sheet with only its facing-down row drawn; every facing uses it. One with a few touched-up pixels stops with a message saying how many; `--lossy` (or `"lossy": true` in a recipe) shrinks it anyway, each 2x2 block taking its most common colour. Run it on your own copy of a pack; the art doesn't go in this repo.

```
python3 tools/npc_convert.py one 123.png . --set hgss --family frlg --name NURSE
python3 tools/npc_convert.py one 123.png . --set hgss --family frlg --name NURSE --extra bow.png
python3 tools/npc_convert.py recipe tools/recipes/example.json <pack folder> .
```

A recipe lists which pack file is which NPC per family, plus the set's label and credits. See `tools/recipes/example.json`. Needs Python 3 and Pillow.

### HGSS (Neo-Spriteman's Resource Pack)

`tools/recipes/hgss.json` maps NPCs to the pack's `HGSS OVERWORLDS/Humans` sheets:

- **FireRed/LeafGreen (54):** the gym leaders, Elite Four, Rocket grunts, Oak, Bill, Daisy, Mom, nurses, clerks and most trainer classes.
- **Ruby/Sapphire/Emerald (43 in Emerald, 41 in Ruby and Sapphire):** the trainer classes HGSS shares with Hoenn, nurses, clerks, the TV crew, cycling triathletes and Steven. Hoenn's own characters (leaders, Elite Four, Aqua and Magma, Birch, Wally) have no HGSS version; the shipped sets cover them. The pack's file numbers are HGSS's own overworld model numbers (`MMODEL_*` in pret's pokeheartgold), which is how each one is identified.

```
python3 tools/npc_convert.py recipe tools/recipes/hgss.json "<pack>/HGSS OVERWORLDS/Humans" .
```

This writes `assets/npcs/hgss/`, which shows up as **HGSS** under SET. The art stays on your machine: `.gitignore` keeps everything in `assets/npcs/` out of the repo except the sets that ship (DIEGO, TAIGA, ZAFFRE, COMMUNITY and the test set).

### Taiga Collection

`tools/recipes/taiga.json` uses Taiga's ORAS-style trainers (plus a few Sword/Shield ones), which are free to use with credit. It's a second set, **TAIGA**, that fills gaps HGSS can't:

- **FR/LG (14):** tubers, the Crush Girl, a chef stand-in and the Mystery Gift courier.
- **R/S/E (20):** Ninja Boys, Rich Boys, Poké Fans, tubers, Battle Girls, Aroma Ladies, Guitarists, Cooltrainers.

It also gives Hoenn's trainer classes a Hoenn look. Several Emerald trainer classes share one townsperson sprite (`GIRL_3` is every Battle Girl, `MAN_5` every Guitarist, Bird Keeper and Kindler), which is why some rows name a townsperson. That list comes from pret's pokeemerald and pokefirered maps.

```
python3 tools/npc_convert.py recipe tools/recipes/taiga.json "<Taiga pack>/Collection" .
```

**TAIGA ships with Facets.** The recipe rebuilds it from the pack if needed.

### DiegoWT's OW PACK v2

`tools/recipes/diego.json` uses DiegoWT's Black/White-style trainers and townsfolk, which are free to use with credit. It's a third set, **DIEGO**:

- **FR/LG (22):** the main trainer classes, plus policeman, biker, captain, clerk, chef and Juggler, and a couple of townsfolk.
- **R/S/E (34):** fills Twins, Psychics, School Kids, the male cycling triathlete, the Artist, Breeders, the rooftop sale woman and several townsfolk that no other set has.

```
python3 tools/npc_convert.py recipe tools/recipes/diego.json "<pack>/OW PACK" .
```

The pack's player-character folders aren't used (players are Emerald Lens's job). **DIEGO ships with Facets.** The recipe rebuilds it from the pack if needed.

### COMMUNITY (KyleDove, Jext, Hyo, DiegoWT, Aqua)

`tools/recipes/community.json` covers every person the other free sets didn't, from two folders kept side by side: `Facets Missing` (trainers) and `Townsfolk` (townsfolk, staff, story characters, Frontier Brains).

- **FR/LG (44):** Kanto's gym leaders, Bruno, Lance, Team Rocket, trainer classes, swimmers, tubers, Oak, Bill, Daisy, Mom, Celio, the Teachy TV host, the Gym and Trainer Tower guides, Pokémon Center staff and townsfolk.
- **R/S/E (52):** the Elite Four, Aqua and Magma, Birch, Wally, Steven, Mom, Scott, the Frontier Brains, trainer classes, staff and townsfolk.
- **Three special cases**, made from ordinary sheets:
  - FR/LG's old man lying in Viridian's road is his standing frame turned on its side (`lie_down`).
  - The sitting boy is his standing frames with the legs taken off, set on the ground (`sit_down`).
  - Six Frontier Brains (Anabel, Brandon, Greta, Noland, Spenser, Tucker) only have a facing-down row, so they face the camera whichever way they turn (`down_only`) until full sheets turn up.

The art was gathered for Facets from KyleDove, Jext and Hyo, with some by DiegoWT and Aqua, all free to use with credit. **COMMUNITY ships with Facets.**

```
python3 tools/npc_convert.py recipe tools/recipes/community.json "<folder holding Facets Missing and Townsfolk>" .
```

### GBC (from your own install)

**GBC** gives Kanto and Hoenn a pseudo-demake look: the Gen 1/2 overworld sprites at their original 1x size, coloured with Crystal's daytime NPC palettes. It ships no art. `assets/npcs/gbc/gb.json` only says which Game Boy sprite and palette stands in for each NPC, and Facets reads the sprites from your gen1recomp install when the game starts. It looks in your imported Crystal first, then Gold, Silver, Yellow, Red and Blue, so Gen 1-only characters like Agatha, Lorelei and Mr. Fuji come from Yellow or Red.

- **FR/LG (60):** all eight gym leaders, the Elite Four, Giovanni, Team Rocket, Oak, Bill, Daisy, Mom, Mr. Fuji, Pokémon Center and Mart staff, and most trainer classes and townsfolk.
- **R/S/E (35):** the trainer classes, staff and townsfolk Gen 2 shares with Hoenn.
- **Both:** the Poké Ball lying on the map (an item, or a Pokémon), as `"still": true` in `gb.json`, while ITEMS is GAME.

Everyone no Game Boy game has (14 in FR/LG, 69 in R/S/E: the Hoenn gym leaders, Elite Four, Frontier Brains, Aqua and Magma, Birch, Steven, Wally, tubers, triathletes and the rest) comes from Catwithnojob's Gen 2 Additional NPCs Pack, made in the Gen 2 style from TCG, Monster Race and Robopon characters. These are shipped as strips in `assets/npcs/gbc/strips/`, in the same layout as a Game Boy sprite and in their own colours; GBC 2X borrows them with the map. They're lookalikes, not the characters themselves, so swap any you'd pick differently. The seven Frontier Brains are the exception: they're **sirwhibbles**' own Gen 2-style overworld sprites of them (the same artist as their GBC-ISH battle pictures), included and used with credit.

The Pokémon standing around on the overworld (Snorlax, Lapras, the legendaries, Kecleon, Sudowoodo, Zigzagoon, the Pokémon in people's houses: 42 in FR/LG, 26 in R/S/E) are drawn the way Crystal draws its own: Crystal's overworld Pokémon where it has one (Entei, Raikou, Suicune, Sudowoodo, Slowpoke, the big Snorlax doll, and the generic bird, monster and fairy), Yellow's walking Pikachu, Seel, Chansey and Jigglypuff, and otherwise the party icon Crystal shows that Pokémon with on its maps (`{"icon": "fox", ...}` in `gb.json`). Rayquaza and the Regis stay the game's own. The Game Boy sets only fill gaps for each other, so picking another set never brings in Game Boy Pokémon.

If you haven't imported a game a sprite needs, that NPC comes from the next set instead, like any missing sheet. The sprites stay 16x16, so everyone is Game Boy-sized; standing-only Game Boy NPCs (like Crystal's nurse) walk on their standing frames.

**GBC 2X** is the same set drawn at double size, each Game Boy pixel a 2x2 block in a 32x32 frame. Chunky, a bit bigger than everyone else, and still no art: its meta.json borrows GBC's `gb.json` with `"map": "gbc"` and sets `"scale": 2`.

To change a pick, edit `gb.json`: each entry is a sprite name from `<game>/assets/generated/sprites/` in your install (or `"icon"`, a party icon from Crystal's `assets/generated/icons/gen2/`; `"big": true` draws a big doll like Snorlax's, its left half mirrored) and a palette (`PAL_OW_RED`, `PAL_OW_BLUE`, `PAL_OW_GREEN`, `PAL_OW_BROWN` or `PAL_OW_PINK`). A set with `"source": "gb"` in its meta.json is read this way; `"scale": 2` doubles it and `"map": "<set>"` uses another set's `gb.json` and `strips/`. An entry of `{"strip": "NAME"}` uses `strips/NAME.png` instead: 16 wide, 16x16 frames stacked (stand down, up, left, then walk down, up, left, or just the first three), alpha for see-through.

The strips are built from the pack by `tools/make_gbc_strips.py`, from `tools/recipes/gbc_strips.json`. Each strip names a pack sheet and its colour variant (`A` red, `B` blue, `C` green, `D` brown, the same as Crystal's palettes, or `-` for the sheet without a letter), and can be repainted in a Crystal palette (`"recolor": "PAL_OW_RED"`, used for Team Magma) or sat down (`"sit": 2`). It writes the strips and points `gb.json` at them; a sprite from your games always wins over a strip.

```
python3 tools/make_gbc_strips.py tools/recipes/gbc_strips.json "<pack>/Gen 2 Additional NPCs Pack" .
```

### PurpleZaffre's overworlds

`tools/recipes/zaffre.json` uses PurpleZaffre's own sheets (the `NPC_Z` files in the Ultimate Gen 4 Overworlds Pack). It's a fourth set, **ZAFFRE**, for the named characters no other pack has:

- **Hoenn (14):** all eight gym leaders (Tate and Liza separately), Wallace, Archie, Maxie, and Bird Keepers and male Breeders.
- **Kanto (4):** Agatha, Lorelei, Mr. Fuji and Giovanni.

```
python3 tools/npc_convert.py recipe tools/recipes/zaffre.json "<pack>/Zaffre's Overworlds" .
```

**ZAFFRE ships with Facets, ready to use, no converting needed.** PurpleZaffre's sprites are free to use with credit, though the pack itself isn't to be redistributed. So only the converted sheets Facets uses are included, and the recipe can rebuild them.

Pick a set under SET: the one picked wins where several have a sheet, and the others fill in the rest, in menu order. The shipped sets already cover every person in all five games, so HGSS only changes the look of the NPCs it has, when picked.

The recipe's `confidence` notes which matches are exact (named characters, trainer classes) and which are best guesses (generic townsfolk with no exact HGSS twin). In FR/LG the pack has no art for Agatha, Lorelei, Mr. Fuji, Celio, the Teachy TV host or the Trainer Tower and Gym guides; the shipped sets cover them. HGSS sheets have 9 frames, so the VS Seeker hand raise shows the standing frame. The nurse's sheet has her bow drawn in, and the recipe's `cells` list moves it to frame 9 so she still bows.

## Gen 1 and 2

Red, Blue, Yellow, Gold, Silver and Crystal have their own set of Facets' options, kept apart from the Gen 3 ones so each can have its own look. They're under the mod's options in the Mods manager, and on a **FACETS** page in the game.

### The FACETS page

**FACETS** is on the START menu (above MODS, or QUIT) and at the bottom of the game's OPTION menu, showing your NPC set. With Emerald Lens or Crystal Lens installed too, they share one **PRISM** item there, as in the Gen 3 games: a list drawn the Game Boy way, with each mod's gem, its current setting and a line on what it changes. Picking one opens its page, and B comes back to the list.

The page opens on a short list, so it's never a wall of settings:

* **PRESETS** sets the main looks together in one go: **GAME** (everything as the game drew it), **FIRERED** or **EMERALD** (that game's people, trainers, Pokémon, battle backgrounds and window frames, from your own imported game), or **DS** (DIEGO's people, DS trainers, the best DS Pokémon you have, a scene behind each battle and HeartGold's battle boxes). Change anything afterwards and PRESETS shows **CUSTOM**. The topics after it are **PEOPLE** (NPCS, TRAINERS and their size), **POKEMON** (everything Pokémon, the map's PIKACHU and CLEFAIRY included), **BATTLE**, **MENUS** (WINDOWS, TEXT BOX, FONT, SURROUND and PAPER) and **EFFECTS** (COLORS, FILTER, FILTER ON, DOTS and SHADES).
* **PEOPLE**, **POKEMON**, **TRAINERS**, **BATTLE**, **WINDOWS** and **SCREEN**, each showing its main setting. A opens the topic's own page of settings, and B comes back.
* **CREDITS**, which opens a page naming who made everything Facets can show on these games, from each set's meta.json, in the game's own font: up and down scroll a line, left and right a page, and A or B goes back.

On every page, up and down pick a row, left and right (or A) change it, and B or START closes it. Changes apply straight away and are saved with the game's options, so they're still there after you quit.

**SELECT** on any row opens its **ABOUT** page: what the setting changes, every choice with a line on what it does (the current one has the cursor), and which of your games a choice uses, or needs and you haven't imported yet. Left and right still change it there, up and down scroll, and B goes back. A choice that needs a game you haven't imported (R/S frames without Ruby or Sapphire, say) is skipped as you step through a setting, here and on the page itself; ABOUT still lists it, with what it needs.

### People

**NPCS** picks a set: **COMMUNITY**, **DIEGO**, **TAIGA** or **ZAFFRE**, the same sets as the Gen 3 games, cut from Gen 3's nine frames to the Game Boy's six and drawn in full colour. They walk on both of Gen 3's steps, so feet alternate and tails, caps and ponytails stay on their side. Gen 3 people are taller than the Game Boy's and stand into the tile above, as they do on the GBA.

Everyone a set doesn't have comes from the others, then from the fill-in sets, which are never a choice of their own:

- **JOHTO DS** (Jext, KyleDove and figyberries): Johto's gym leaders, Elite Four and story people (Elm, Kurt, the Elder, the Kimono Girls, Sages, Officers, the Pharmacist, the Teacher, the Fishing Guru and Mom in Crystal), and Kanto's Bike Shop Clerk, Silph President, Gambler, Guard, Safari Zone and Silph workers, Waiter and Warden.
- **DIONYUS1** (Yellow): Jessie, James and Officer Jenny.
- **KALARIE** (Yellow) and **HEART & SOUL** (Gold, Silver and Crystal): Gen 3-style versions of the same people, for the GBA look below.

A person's own name is looked for in every set before any stand-in, so a fill-in's real Sage beats a set's Expert. Between them, the sets cover every person in all six games. Pokémon on the map, objects, the player and the rival stay the game's own; Crystal Lens and Emerald Lens draw the player and the rival. Changing the set redraws everyone on the map straight away.

**ITEMS**, for the items lying on the map, which the games draw as Poké Balls: **GAME** (the default), **FIRERED** (FireRed's bag icons, from your own imported FireRed or LeafGreen) or **HGSS** (HeartGold's, from your own dump through Prism Importer 0.4.0 or newer, when you've picked one; it has Kurt's Apricorn balls and the Park Ball too). Each item ball shows the item it holds: a Potion, an Ultra Ball, a TM disc in the colour of its move's type. A Poké Ball with a Pokémon in it, like the starters on the table, shows as that look's own Poké Ball lying on the map, FireRed's or HeartGold's, as big as the Game Boy's. An item one look hasn't got comes from the other, and stays the game's ball when neither has it. **SIZE** under it sets how big they are: **MEDIUM** (the default) shrinks each icon to fit its 16x16 tile, standing on it like the ball it replaces, **BIG** draws it as big as the bag shows it, and **SMALL** fits it in three quarters of the tile. A ball with a Pokémon in it stays the game's ball's size. The ball you throw in battle follows ITEMS too: FireRed's thrown balls with FIRERED, HeartGold's with HGSS (a Lure, Level or Moon Ball is its own), flying, bouncing, wobbling and opening where the game's own does.

**PIKACHU** (Yellow only), for your partner on the map: **GAME** (Yellow's own, the default), **HGSS** (HeartGold and SoulSilver's walking Pikachu, from your own dump through Prism Importer, when you've picked one, stepping with both feet as HeartGold's does) or one of seven looks, which work whatever the NPC set: **HAT** (Ash's cap), **BELLE**, **ROCK STAR**, **PHD**, **POP STAR**, **LIBRE** and **COSPLAY**.

**PICTURES** (Yellow only), the pictures of your Pikachu when you talk to it: **GAME** (Yellow's own, the default), **COLOR** (Yellow's own pictures, from your own import, coloured while you play in oestranhomundodek's palette, after their colouring of these pictures: every frame, so every blink and mouth still moves, and no picture comes with Facets) or **LOULILLIE** (LouLillie's pictures from Pokémon Recharged Yellow, 48 pixels square, in a box a little bigger than the game's). Both keep their white on dark PAPER. With Pokémon Pink's mods it's a **PICTURES** row under CLEFAIRY instead: **GAME** or **COLOR** (Pink's own pictures, coloured by Facets in Clefairy pink).

**CLEFAIRY** (Yellow with Pokémon Pink's mods): with Pink's partner mod on, your partner is Clefairy, so the PIKACHU row becomes a CLEFAIRY row: **GAME** (Pink's own walking Clefairy, the default), **HGSS** and **B2W2** (their walking Clefairy, from your own dumps through Prism Importer, when you've picked them), and **BADASSBILL** (GBA-style, by Badassbill). Under POKEMON its battle row is **CLEFAIRY** too: **MATCH** (the POKEMON set, like any Pokémon), **GAME** (Yellow's own) or any POKEMON set.

Your partner (the Pikachu with your trainer ID and name) has its own **PIKACHU** row under POKEMON too, for battle, its summary and the Hall of Fame: **MATCH** (the default: the map look's battle sprites, and otherwise the POKEMON set, as before), **GAME** (Yellow's own whatever the set), any POKEMON set (CRYSTAL, FIRERED, EMERALD, DPPT, HGSS, B2W2 and the rest, animated as they are for every Pokémon) or one of the seven looks.

### Trainers

**TRAINERS: DS** gives every trainer class a picture: the DS set's own, DS-style Johto leaders, Elite Four and Gen 2-only classes (Jext, KyleDove and figyberries), Young-Dante's Teacher and, in Yellow, L-mon's Jessie and James. Where a class changed in Gen 3, its Gen 3 version stands in: Jr. Trainers are Campers and Picnickers, Gamblers are Gamers. The rival stays the game's own (Crystal Lens's).

### Pokémon

- **POKEMON: DS**, with **ANIMATION** (LOOP, INTRO or OFF) and **YOUR SIDE** (BACK, MIRRORED or FRONT) as on Gen 3. ANIMATION covers the DS choices' idles and the Crystal and Emerald animations Facets plays (Crystal's own, in Crystal, are the game's); OFF also keeps your side still. With a set off, YOUR SIDE shows the game's own front, or another mod's. In Crystal your Pokémon then plays its front animation when it comes out, as the foe's does (mirrored with MIRRORED); Gold and Silver have none of their own, so there it stays still (CRYSTAL, the EMERALD looks and the DS choices bring theirs). On Red, Blue, Yellow, Gold and Silver there's also **CRYSTAL**: Crystal's battle sprites, read from your own imported Crystal (or Gold, or Silver).
- **DPPT, HGSS and B2W2** on the Game Boy games too, from your own DS dumps through Prism Importer, as on Gen 3: each fitted to the game's own box, and in battle every one moves, on both sides, for as long as it's on screen (Black 2/White 2's full idles; Gen 4's two frames on a beat). Anything a dump doesn't have, or before it's imported, comes from the DS set. On Red, Blue and Yellow they get the game's colours like any other set unless COLORS shows full colour.
- **Animations on games that never had them.** With your Crystal imported, **CRYSTAL** and the **FIRERED** and **EMERALD** looks play Crystal's animation when the foe's Pokémon comes out in Red, Blue, Yellow, Gold and Silver, as Crystal does: CRYSTAL with Crystal's own frames, and FIRERED and EMERALD with their two frames timed to Crystal's script. On Red, Blue and Yellow it's on the foe's side only. The games' own pictures stay still, since Crystal's frames were drawn for Crystal's art and most of Gold's, Silver's and Red's differ.
- **With [Kanto Reforged](https://github.com/1Jamie/Kanto-Reforged):** its own Pokémon keep its art on both sides, as it draws them. With YOUR SIDE on FRONT or MIRRORED, your Pokémon shows Kanto Reforged's front (mirrored with MIRRORED) instead of its back, and plays Kanto Reforged's idle strip when it comes out, the way it plays the foe's. **ANIMATION** covers Kanto Reforged's animations on both sides: LOOP plays them round and round, INTRO as Kanto Reforged does (twice through, then still), OFF only the still.
- **ICONS**: **GAME**, **MINIDEX** (a different icon for every Pokémon, at the Game Boy's own size) or, on Red, Blue and Yellow, **CRYSTAL** (Crystal's icons, from your install).
- **SIZE**, under POKEMON and under TRAINERS (POKEMON SIZE and TRAINER SIZE on the FACETS page): **FIT** (the default) cuts each picture to its edges and shrinks it only if it still doesn't fit the game's own box. **FULL** shows the art at its own size in battle, **SMALL** at three quarters and **TINY** at half, standing on the same ground line.

Red, Blue and Yellow show pictures on some screens (summary, Hall of Fame, Pokédex, evolution, trades, party icons) by loading a file, so Facets writes those once to the engine's per-install cache and keeps them until Facets, the engine or an imported game changes.

### The GBA look

**FIRERED** and **EMERALD** under NPCS, TRAINERS and POKEMON read people, trainer pictures and Pokémon from your own imported FireRed (or LeafGreen) and Emerald while you play; nothing from either game is included. FIRERED looks in FireRed first, then LeafGreen, then Emerald; EMERALD in Emerald first. Johto's leaders and the Gen 2-only classes, which neither game has, come from HEART & SOUL's GBA-style art, and Yellow's Jessie, James and Jenny from KALARIE's. Some Game Boy people are stood in for by a FireRed or Emerald person of a different name: the Bike Shop Clerk is the Clerk, the Fishing Guru is the Fisher (Emerald's Fisherman in Johto), the Pharmacist is Emerald's Mart employee, the Silph President is the Gentleman, the Waiter is Emerald's Cook, and Mediums are Channelers. On Gold, Silver and Crystal a Pokémon from Emerald moves when it appears: Crystal's animation for it, played with Emerald's two frames.

### Battle scenes and boxes

- **BATTLE BG: SCENERY** paints a scene behind the battle, picked from where you are: gyms, caves, the Ice Path and Seafoam, forests, Mt. Silver, labs (Oak's and Elm's included), towns, routes, the Elite Four's and champion's rooms, and surfing. It works with any of the engine's own BATTLE BG modes, in both BATTLE LAYOUTs. With Gold, Silver and Crystal's wide battle on BATTLE HUD: EXTENDED, where the boxes sit at the top and bottom of a column as tall as the window, the space between the field and the boxes follows BORDERS instead of staying white: BLUR fills it with the scene blurred, FILL makes the whole column one zoomed picture, OFF leaves the white. **BATTLE BG: FRLG**, **EMERALD** and **R/S** do the same with the GBA games' own battle backgrounds and platforms, read from your own imported FireRed or LeafGreen, Emerald, or Ruby or Sapphire (nothing from them is included): each place gets the nearest background that game has (forests its tall grass, the sea its water, labs and houses its building, the Champion its champion's room). On Red, Blue and Yellow's normal screen the battle is still coloured through the Super Game Boy's zones, with the scene showing wherever the field would be white, so the boxes and text stay the game's own (the HUDs' letters and lines keep a one-pixel white rim, so they read over a busy scene); it's off in the Game Boy greys (CLASSIC, OG). The scene carries on behind the text box, and out into the borders round the game screen when the window is wider or taller than it: the same scene zoomed in to cover the window, blurred and a little darker, so the sharp battle sits in front of a soft backdrop of itself instead of a flat colour. **BORDERS** chooses: **BLUR** (the default), **FILL** (one big scene behind the whole battle: sharp, zoomed in until it fills the window, with the game screen showing its middle) or **OFF** (the engine's own), or one of SURROUND's fills (**GLOW**, **WINDOWS**, **DOTS**, **CHECKS** or **STRIPES**), round the battle as round your menus, with any BATTLE BG. **FONT** (MENUS, GAME by default) changes the letters everywhere: **BOLD** is the game's own a pixel bolder, **GBA** is FireRed's letters from your own imported FireRed, LeafGreen or Emerald, brought to the Game Boy's line height. **PRESS START**, **M5X7**, **MONOGRAM**, **PIXEL OP**, **KENNEY PIXEL**, **KENNEY HIGH** and **KENNEY BLOCKS** are free pixel fonts that come with Facets, with credit (KENNEY MINI is on FireRed to Emerald only: its letters are too wide for the Game Boy's). **CLEAR HUD** (OFF by default): **HUD** takes the white out from behind Gold, Silver and Crystal's HP boxes over a scene (Red, Blue and Yellow's are clear already); **ALL** takes away the text box and the menus' boxes too, on every Game Boy game, leaving only the words over the scene. A one-pixel white edge stays round the letters and lines so they read. **SCENE COLORS** under it is **ORIGINAL** (the art's own colours, the default) or **GBC**: each colour's saturation raised and rounded to the Game Boy Color's 32 levels a channel, so the GBA-painted scenes sit closer to Crystal's sprites. **BATTLE BG: COLORS** is a plain colour instead of a scene, **BG COLOR**'s: **PAPER** (the default) follows PAPER, light or dark, so the battle matches your menus; or pick any of PAPER's colours. It carries out into the borders like a scene. **SCENE TIME** (ON by default) gives outdoor scenes the light of the hour: Gold, Silver and Crystal's own clock, and yours on Red, Blue and Yellow, which have none (**SYSTEM** uses yours on Gold, Silver and Crystal too), as its maps have: a soft gold in the morning (4 to 10), as drawn by day, a sunset rose in the evening (17 to 20) and dark and blue at night, on HeartGold and SoulSilver's hours. Indoors, caves, gyms and the rest stay as drawn. On Red, Blue and Yellow, **MAP TIME** (EFFECTS, OFF by default) does the same for the outdoor maps, by your clock: a soft gold in the morning, as drawn by day, a rose in the evening and a deep blue at night, menus and battles left as they are.
- **BATTLE UI**: a battle box set's boxes, in wide battles, where there's room for them; the normal screen keeps the game's own. Their text is FireRed's small font, so a GBA game has to be imported.

### Windows

**WINDOWS** puts every menu and box in a Gen 3 frame: **FIRERED 1-10** (FireRed's OPTION frames, read from your imported FireRed, LeafGreen or Emerald) **LIBERTY 1-10** (LibertyTwins' frames, nothing needed) or **PINK BORDER, PASTEL, BLUSH, SKY and BERRY** (nothing needed). **TEXT BOX** does the same for the text box at the bottom: **FIRERED** (FireRed's own), a **TITO** style, **LIBERTY**, a **PINK** style, or a **PINK WOOD** one. **MATCH** (the default) follows WINDOWS: FireRed's text box with a FIRERED frame, LIBERTY's with LIBERTY's. Boxes keep the game's sizes and the Game Boy's font, and ones under three tiles stay the game's. On the FACETS page, WINDOWS shows on the page's own frame and the TEXT BOX row is drawn in the text box it gives, so you can see both while you pick.

### Colours and the screen

**COLORS**: **ADVANCED** on Red, Blue and Yellow, **GEN 2** on Gold, Silver and Crystal (the default), or **GAME**. Facets' art is drawn for the games' full-colour mode, and the DMG greys only half shade it, so while anything in Facets is on (the FILTER included), the game stays in full colour whatever its own COLORS says. The game's COLORS row then reads FACETS, and A on it opens the FACETS page. Your own COLORS is kept, and comes back when everything in Facets is off, or with COLORS on GAME. For a Game Boy look with Facets, use the FILTER.

**SURROUND** (on the MENUS page) fills the space round the game screen outside battle, where the game leaves white or black. The game's own **OPTION > UI LETTERBOX** already has plain colours (AUTO, BLACK, WHITE, PALETTE), and **GAME** (the default) leaves it to that. The others:

* **WORLD**: the map you're on, round the menu, as BATTLE BG: WORLD shows it round a battle. On Red, Blue and Yellow the game keeps drawing the map under the menu; on Gold, Silver and Crystal it's the map as it was when the menu opened, dimmed as their WORLD battles dim it.
* **GLOW**: soft, out-of-focus lights drifting slowly across a deep shade of your menus' colour, in that colour (your WINDOWS frame's, or the screen's paper with the game's own frame).
* **SCENE**: the blurred battle scene for where you are (forest, cave, town and so on), from BATTLE BG's set, or SCENERY when that's GAME.
* **WINDOWS**: your WINDOWS frame's colour, so the surround matches your menus.
* **DOTS**, **CHECKS** and **STRIPES**: a soft pattern in your colours (the screen's paper and your WINDOWS frame's colour), drawn in Game Boy pixels and lined up with the screen.

Battles keep **BORDERS**, so SURROUND leaves them alone.

**FILTER**, **FILTER ON**, **DOTS**, **SHADES** and **PAPER** work just as on Gen 3, and share their settings with it.

### Adding art

Art for anyone can be dropped into a set's folder under the Game Boy name: `assets/trainers/ds/gb/<CLASS>.png` for a trainer picture (the `gb/` folder is only read on the Game Boy games, so a name Gen 3 also uses, like RED, is safe), or `assets/npcs/<set>/gen3/johto/<SPRITE>.png` for an overworld sheet (nine 32x32 frames in Gen 3's order). `tools/import_rpgmaker.py` turns an RPG Maker sheet or a Gen 3 strip into one.

### Known limits

- On Red, Blue and Yellow, BATTLE UI is for wide battles only, and BATTLE BG doesn't show in the Game Boy greys (CLASSIC, OG).
- Gen 1 battles have no animations, so CRYSTAL sprites stand still there; DS and FIRERED art plays one frame on Gold, Silver and Crystal.
- Facets' people keep their daytime colours at night in Gold, Silver and Crystal.
- The DS Pokémon resource has no Unown, so Unown stays the game's own, and so does Spinda's front, to keep each Spinda's spots.

## Achievements

With [Recomp Achievements](https://github.com/ElvieBlooms/recomp_achievements) installed, Facets adds its own tab, **FACETS**, to the TROPHIES menu. Each one is earned by winning a battle in a look, judged by your settings when the battle started. They count on Recomp Achievements' Extra Credit board, not the main one. Without it, Facets carries on as before.

| | | |
|---|---|---|
| **We have to go Back...** | 25 | Win a trainer battle in full Game Boy Color: GBC or GBC 2X NPCs, GBC-ISH trainers, GBC-ISH or GBC ANIM Pokémon, a GBC window frame, GBC battle boxes and a WHITE battle background (with a Gen 2 game imported to draw them). |
| **To the Future!** | 25 | Win a trainer battle in a Gen 4+ look: DIEGO, TAIGA, ZAFFRE or COMMUNITY NPCs, DS trainers and Pokémon, and DP, PLATINUM, HGSS, BW, B2W2 or XY battle boxes. |
| **Time Traveler** (hidden) | 10 | Earn both of those. |
| **Original Recipe** | 10 | Win a battle with the whole screen in GREEN, 4 shades, with DOTS on. |
| **Pocket Monsters** | 5 | Win a battle with the whole screen in GRAY, 4 shades. |
| **Gem Collector** | 15 | Win a battle under each of the RUBY, SAPPHIRE and EMERALD filters. |
| **Face to Face** | 10 | Win 10 battles with YOUR SIDE on FRONT or MIRRORED. |
| **Scenic Route** | 15 | Win battles in 8 different SCENERY backgrounds. |
| **Built to Last** | 5 | Let PREBUILD build and keep everything your settings need. |
| **Advanced Class** | 10 | Win a trainer battle in Red, Blue, Yellow, Gold, Silver or Crystal with FIRERED or EMERALD people, trainers and Pokémon. |
| **Crystal Clear** | 10 | Win a trainer battle in Red, Blue or Yellow with POKEMON and ICONS on CRYSTAL. |
| **Pika Pika!** | 15 | Win 10 battles in Yellow with your Pikachu in one of its PIKACHU looks. |
| **Window Shopping** | 15 | Win battles in 5 different WINDOWS styles. |
| **The Big Picture** | 10 | Win a battle with POKEMON SIZE on FULL and SCENERY behind it. |
| **Roll the Credits** | 5 | Read the FACETS page's CREDITS all the way to the end. |

We have to go Back..., Time Traveler and Built to Last are the Gen 3 games' own. Advanced Class, Window Shopping, The Big Picture and Roll the Credits are Red, Blue, Yellow, Gold, Silver and Crystal's, Crystal Clear is Red, Blue and Yellow's, and Pika Pika! is Yellow's. Each only shows in the games it can be earned in.

On the Game Boy games, To the Future! needs DS-era people, DS trainers and DS Pokémon (there are no battle boxes to change outside wide battles), and the filters, YOUR SIDE and SCENERY count there too. Catching a wild Pokémon counts as a win. The scenes, filters and window styles you've won in are kept with your save, so Gem Collector, Scenic Route and Window Shopping carry on where they left off.

## Tools

Everything Facets ships was built with the scripts in `tools/` (Python 3 with Pillow), most from a recipe in `tools/recipes/`. Each script's own help says how to run it.

| Script | What it does |
| --- | --- |
| `npc_convert.py` | Pokémon Essentials and other 4x4 charsets into a Gen 3 NPC set (COMMUNITY, DIEGO, TAIGA, ZAFFRE, HGSS) |
| `mon_convert.py` | A 64x64 Pokémon sprite resource into a Pokémon set (DS) |
| `make_trainer_set.py` | DS-style trainer sprites into a trainer set |
| `make_gbc_strips.py`, `make_gbc_icons.py`, `make_gbc_anim.py` | The Game Boy-style sets: GBC strips, GBC-ISH icons, GBC ANIM |
| `make_window_set.py`, `make_battle_ui_set.py`, `make_battle_bg_set.py` | Window, battle box and battle background sets |
| `ips_extract.py` | Pulls everything a FireRed IPS patch changes out of your own ROM, sorted by kind |
| `make_sprite_swapper_pack.py` | A Facets Pokémon set as a SPRITE SWAPPER pack |
| `import_rpgmaker.py` | An RPG Maker sheet or a Gen 3 strip as a Game Boy overworld sheet (JOHTO DS, DIONYUS1, KALARIE) |
| `import_hns.py` | Pokémon Heart & Soul's Johto people, from a pokehns-expansion checkout |
| `make_pikachu.py` | Yellow's Pikachu looks, from the artists' sheets |
| `make_gba_ids.py` | `gba_ids.lua`, FireRed's and Emerald's sprite ids for the GBA look |
| `make_test_set.py` | The numbered TEST FRAMES set |

## Testing

`tools/make_test_set.py .` rebuilds the TEST FRAMES set. Each frame shows its number, and an arrow on the head shows which way it faces. Its meta.json has `"test": true`, so it's listed last under SET, is never the default, and only shows when picked.

| File | What it checks |
| --- | --- |
| NURSE | 32x32 with the bow (frame 9 shows a B) |
| YOUNGSTER | 32x32 with 9 frames: the VS Seeker hand raise falls back to standing |
| LITTLE_BOY | 32x32 over the game's 16x16 |
| BROCK, ROXANNE | the game's own 16x32 size |
| BUG_CATCHER | 16x32 with the hand raise (FR/LG) |
| RICH_BOY | R/S/E: Ruby's BOY_4 finds it through the alias |

Headless tests run against an unzipped gen1recomp `.love` and an install folder with the ROM caches:

```
GEN1RECOMP_SRC=<unzipped .love> GEN1RECOMP_DATA=<install folder> texlua tests/run.lua
```

(`texlua` comes with TeX Live and has `lfs` built in; plain Lua 5.1–5.4 or LuaJIT with luafilesystem works too.)

## Credits

Code by Elvie, MIT licensed. Built on the approach of Emerald Lens and Crystal Lens (dburton95).

### Art included with Facets

All of it is used with credit, under each artist's own terms.

Fonts (FONT), each in assets/fonts with its licence:

- **PRESS START:** Press Start 2P by Cody "CodeMan38" Boisclair, under the SIL Open Font License 1.1.
- **M5X7:** m5x7 by Daniel Linssen, CC0.
- **MONOGRAM:** monogram by Vinícius Menézio, CC0, with the extended characters of Dmitriy Shmilo's Monogram UA (CC0).
- **PIXEL OP:** Pixel Operator by Jayvee Enaguas (HarvettFox96), CC0.
- **KENNEY PIXEL**, **KENNEY MINI**, **KENNEY HIGH** and **KENNEY BLOCKS:** from Kenney Fonts by Kenney (kenney.nl), CC0.

People on the map:

- **COMMUNITY:** overworld sprites by KyleDove, Jext and Hyo, with some by DiegoWT and Aqua, all free to use with credit.
- **DIEGO:** overworld sprites by DiegoWT (OW PACK v2), free to use with credit.
- **TAIGA:** overworld sprites by Taiga (Taiga Collection), free to use with credit. Taiga's sprites use assets, colours or inspiration from DiegoWT, Neo-Spriteman, Vanilla Sunshine, AtomicReactor, PurpleZaffre, izzyvivious and Tebited.
- **ZAFFRE:** overworld sprites by PurpleZaffre (Zaffre's Overworlds, from the Ultimate Gen 4 Overworlds Pack), used with credit. Get the full pack from PurpleZaffre's own release, not from this repo.
- **JOHTO DS (Game Boy games):** DS-style overworlds and trainer pictures for Johto's leaders, Elite Four, Lance, Red, Blue, Eusine, the Rocket Executives (Proton and Ariana), Kimono Girls, Mediums, Sages, Officers, Skiers, Boarders, Firebreathers, Elm, Kurt, the Elder, Mom, the Pharmacist, the Teacher and the Fishing Guru, and Kanto's Bike Shop Clerk, Silph President, Gambler, Guard, Safari Zone and Silph workers, Waiter and Warden, by **Jext**, **KyleDove** and **figyberries**. The pictures are in the DS set's gb/ folder.
- **DIONYUS1 (Yellow):** DS-style Jessie, James and Officer Jenny on the map by **Dionyus1** (DeviantArt).
- **KALARIE (Yellow):** Gen 3-style Jessie, James and Officer Jenny on the map by **kalarie**, for FIRERED and EMERALD.
- **HEART & SOUL (Gold, Silver and Crystal):** GBA-style Johto people for FIRERED and EMERALD (and for the sets, after JOHTO DS): Johto's gym leaders, Elite Four, Elm, Kurt, the Kimono Girls, the Elder, Sages and Officers on the map, and Johto trainer pictures (the leaders, Will, Karen, Janine, Red, Blue, Eusine, the Rocket executives, Kimono Girls, Sages, Officers, Skiers, Boarders and Firebreathers, in the DS set's gb_hns/ folder), from **Pokémon Heart & Soul** (pokemonHnS-expansion 2.0, by Lil Dill and team, built on RHH's pokeemerald-expansion, Resetes12's Modern Emerald and pret's pokeemerald). Sprites by AveonTrainer, PurpleZaffre, Cesare CBass, BatimaTheBat, ShinyDragonHunter, Tamamushi Erika, Beliot419, shiningstar5022 and Nettorizo.
- **CLEFAIRY (Yellow with Pokémon Pink):** BADASSBILL (GBA-style) by **Badassbill**, free to use with credit.
- **PIKACHU PICTURES (Yellow):** COLOR in oestranhomundodek's palette, after their colouring (tumblr); LOULILLIE by LouLillie, from Pokémon Recharged Yellow; both free to use with credit.
- **PIKACHU (Yellow):** HAT by vitorluiscolnago; BELLE, ROCK STAR, PHD, POP STAR, LIBRE and COSPLAY by piphybuilder88; all from DeviantArt, free to use with credit. The matching battle front and back sprites are by leParagon (Smogon).
- **GBC strips:** the Gen 2-style sprites for everyone the Game Boy games never had, by Catwithnojob (Gen 2 Additional NPCs Pack), free to use with credit; the Frontier Brains by sirwhibbles.

Trainer pictures:

- **TRAINERS: DS:** trainer sprites by KyleDove (XY, ORAS, USUM, SWSH and Ga-Olé trainer classes), by Mr. Gela/theo#7722, and by KyleDove, Jext and figyberries (leaders, Elite Four, Aqua and Magma, the Frontier and more). Johto's are JOHTO DS's, above.
- **Teacher (Gold, Silver and Crystal):** by **Young-Dante** (DeviantArt).
- **Jessie and James (Yellow):** by **L-mon**, set back to back for Facets.
- **TRAINERS: GBC-ISH:** Gen 2-style Hoenn gym leaders, Elite Four, Wallace and Steven by jphyper; Battle Frontier Brains by sirwhibbles; Archie, Maxie and the Aqua and Magma grunts by eli76; trainer classes by SkidMarc25.

Pokémon:

- **DS:** the DS-style 64x64 Pokémon Sprite Resource by Chaos Rush, with sprites by Wizznats, jhajjar, Vapper3, atif, redriders180, cmbeke, Tailes, SneakerTheOtter, karatekid522, dreamengine, Rizon, Spark, MrDollSteak, PJBottomz, Archeops, dragonflye and Anvils Alive; free to use with credit.
- **Party icons (GBC-ISH, and MINIDEX on the Game Boy games):** Kanto and Johto from the Minidex 001-251, by Chamber, Soloo993, Blue Emerald, Lake, Neslug and Pikachu25; Hoenn by eeveeee1999.
- **GBC ANIM:** Hoenn sprites and animations by Nuuk (Crystal-style sprites), free to use with credit, not for profit.

Battle and windows:

- **BATTLE BG: SCENERY:** battle backgrounds by LibertyTwins, princess-phoenix, carchagui, aveontrainer, WesleyFG, kWharever, worldslayer608 and knizz (Battle Backgrounds Patch FR).
- **BATTLE UI:** XY and B2W2 by Verloren 5; DP by Dinisk, Prof. Leon Dias, Neon Skylar and Verloren 5; PLATINUM by Omega Zero and Verloren 5; HGSS by YoY-X, Neon Skylar, Jaizu and Verloren 5; BW by Vytron and Verloren 5; B2W2 BLACK and WHITE by Verloren 5; GAIA by YoY-X and Spherical Ice; TEX BOX by Cesar Alarcon; PLAIN by Neon Skylar; the ZEKE recolours by Zeke.
- **WINDOWS: TITO:** text boxes by Tito Seich / Sage, on the Game Boy games too.
- **WINDOWS: LIBERTY:** window frames, text boxes and sign boxes by LibertyTwins (Custom Text Boxes FR).
- **WINDOWS: PINK:** window frames, text boxes and sign boxes by ElvieBlooms.
- **TEXT BOX: PINK WOOD:** Tito Seich / Sage's Woody text box, recoloured by ElvieBlooms.

### Read from your own games

None of this is included: Facets reads it while you play from the games you imported yourself (Nintendo / Game Freak).

- **HGSS:** overworld sprites from Neo-Spriteman's Resource Pack; Nintendo's art, so it's for you to convert yourself and isn't in this repo.
- **GBC and GBC 2X:** Gen 1/2 overworld sprites, from your imported Crystal, Gold, Silver, Yellow, Red or Blue.
- **GBC-ISH:** Gen 2 battle sprites, palettes and animations from your imported Crystal, Gold or Silver; Hoenn made from your imported Emerald's pictures.
- **GB EMERALD:** made from your imported Emerald's pictures.
- **GBC ANIM:** Kanto and Johto's Gen 2 battle sprites and palettes from your imported Crystal, Gold or Silver; the rest from GBC-ISH.
- **CRYSTAL (Red, Blue, Yellow, Gold and Silver):** Crystal's battle sprites, palettes, party icons and animations from your imported Crystal, Gold or Silver.
- **TRAINERS: GBC-ISH and GAME BOY:** Gen 1/2 trainer pictures and Crystal's colours from your imported games, and the game's own trainer pictures made Game Boy while you play.
- **FIRERED and EMERALD (Game Boy games):** people, trainer pictures and Pokémon from your imported FireRed, LeafGreen and Emerald; **FR/LG ANIMS** reads Emerald's animations the same way.
- **WINDOWS: FIRERED (Game Boy games):** FireRed's window frames and text box from your imported game.
- **ITEMS: FIRERED, GBA and HGSS:** FireRed's, LeafGreen's or Emerald's bag icons, overworld Poké Ball and thrown balls from your imported game, HeartGold's from your own dump through Prism Importer.
- **ITEMS: GBC (FireRed to Emerald):** Crystal's overworld Poké Ball, battle ball and ball colours from your imported Crystal, Gold or Silver.
- **WINDOWS and BATTLE UI: GBC:** Crystal's window frames, HP and EXP bars, HUD brackets and bar colours from your imported Crystal, Gold or Silver.

### Code and data

- **Sprite data:** which sprite each trainer class uses, and the HGSS overworld model names, come from pret's pokeemerald, pokefirered and pokeheartgold decompilations.
- **SPRITE SWAPPER** is artyrambles' mod; Facets works alongside it and can make packs for it, but includes none of its code.
