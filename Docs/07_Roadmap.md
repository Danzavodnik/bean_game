# 07 – Roadmap

Regel: gör **en** milstolpe, verifiera, bocka av, stanna. Varje milstolpe lämnar spelet körbart.

## Fas A – Grund
- [x] **M0 – Projekthygien** (klar 2026-12-23)
  - Mappar enligt `06_Architecture.md`, ta bort testscenen `cube_test.tscn` efter OK.
  - Ignorera `.godot/` i git. Skapa `scenes/backyard.tscn` och sätt den som huvudscen.
  - Palettmaterial. InputMap: move_forward/back/left/right, jump, sprint, interact.
- [x] **M1 – Greybox-karta** (klar 2026-12-23)
  - Mark, staket, grind, skjulets yttermått, en växtlåda, gubbe (platshållare), höjdstolpar, kulisser.
  - Sol, himmel (gradient i palettfärgerna) och dimma. Inga bakade ljus.
- [x] **M2 – First person-spelare** (klar 2026-12-23)
  - Gå, titta, hoppa, springa. Interaktion med prompt "[E] …" och sikte.
- [x] **M3 – Skjulet (inredd byggnad)** (klar 2026-12-23)
  - Ihåligt skjul, öppningsbar dörr, fönster, all inredning enligt `03_World_Map.md`.

## Fas B – Första spelbara loopen
- [x] **M4 – Plantera och växa** (klar 2026-12-23): växtlåda, stadier och höjd, Vanlig böna, skörd med E.
- [x] **M5 – Inventarie, gubben och pengar** (klar 2026-12-23)
- [x] **M6 – Butik och verktyg** (tier 0–2, klar 2026-12-23). → **Speltesta tillsammans.**

## Fas C – Djup
- [ ] **M7 – Aggression och strid:** växt-HP, spelar-HP, en attack, drop.
- [ ] **M8 – Datadriven bönkatalog:** 5 arter, traits, namngenerering.
- [ ] **M9 – Kemi och mutationer:** arbetsbänk, reaktionsregeln, Böndex.
- [ ] **M10 – Spara/ladda.**
- [ ] **M11 – Skjuluppgraderingar och kanontorn.**

## Fas D – Polish (efter M7, kan varvas)
- [ ] Ljud, skärmskak, partiklar, huvudmeny, paus.
- [ ] Stege, ställning, jetpack.
- [ ] Balansering.

## Beslutslogg
- 2026-12-23: Spelet byggs om i Godot 4.8 med GDScript. Designbesluten från Unity-prototypen gäller:
  gården 30 × 20 m utan herrgård, skjulet 7 × 9 m som riktig byggnad (inte större inuti), en växtlåda
  från start, arbetsbänken i skjulet från nivå 1, skjuldörren startar stängd.
- 2026-12-23 (M0): Huvudscen `res://scenes/backyard.tscn`. Palettmaterial `res://materials/pal_<namn>.tres`. InputMap använder fysiska tangenter (funkar oavsett tangentbordslayout).
- 2026-12-23 (M1): Greyboxen byggs med CSG-noder (`use_collision` på det man inte ska gå igenom). Skjulet (`scenes/shed.tscn`) och växtlådan (`scenes/plot.tscn`) är egna scener. Skjulet är massivt tills M3. `HeightMarkersTemp` tas bort när riktiga växter finns.
- 2026-12-23 (M2): Spelaren är `scenes/player.tscn` (CharacterBody3D, kamera 1,65 m, RayCast3D 3 m) med `scenes/hud.tscn`. Interagerbara saker ärver `Interactable` (Area3D). Skjuldörren (`ShedDoor`) öppnas utåt; skjulet är massivt tills M3.
- 2026-12-23 (M3): Skjulet har ingen säng, dator eller kök. Butiken är en vägg med föremål, skjuluppgraderingar köps i en katalog. Pinne, lapp och fröförråd från prototypen utgår också. Öppet: var man sparar/vaknar efter att ha svimmat (tidigare sängen) och var Böndex finns.
- 2026-12-23 (M4): Frön är `BeanSpecies`-resurser i `data/species/`. `Plot` + `PlantGrowth` i `plot.tscn`; växten byggs som greybox i segment tills arten har `model_scene`. Fröet Vanlig böna är gratis och obegränsat. Skörden hamnar i `Inventory` på spelaren och visas som "Bönor: N". Ingen vattning än.
- 2026-12-23 (M5): Gubben (`Buyer/Talk`, `BuyerNpc`) köper alla bönor på en gång till artens `base_sell_price`. Pengar i `Wallet` på spelaren. `Interactable.get_prompt` tar nu spelaren som argument. Kvalitet/sällsynthet kommer i M8.
- 2026-12-23: All spelartext är på engelska. Valutan BK (Bönkronor) heter nu BC (Bean Coins). Svenska namn i `05_BeanCatalog.md` översätts när de läggs in i spelet.
- 2026-12-23 (M6): Butiksvaror är `ShopItem`-resurser i `data/shop/`, placerade som `ShopSlot` på väggen. Runner Bean-frö 20 BC (6 m, 120 s, säljs för 25 BC), Spade 50 BC, Hedge Shears 200 BC. Q byter frö; Common Bean är gratis och obegränsat. Verktygen har ingen effekt förrän M7.
- 2026-12-23: Blå vattenkanna i spelarens hand (`scenes/models/tools/watering_can.tscn`, animationer `idle` och `pour`). Vänsterklick häller, 1 tar fram/lägger undan. Påverkar ännu inte jord eller frön.
- 2026-12-24: De tre första bönorna är riktiga bönor: Jumping Bean (jord), Chili Bean (eld) och Navy Bean (vatten). Elementet är en typ, inte ett namn.
- 2026-12-24: Gubben är borttagen. Skjulet har en dator (ändrar M3-beslutet) med appen Bean Store; Farm Plots kommer senare. Bönor läggs i vagnen utanför skjulet, säljs på datorn och hämtas av en drönare, som också levererar beställda frön. Bönor staplas 10 per plats. Första påsen Jumping Bean är gratis, resten köps (10/30/50 BC). Den som sitter helt fast får en gratis påse.
- 2026-12-24: Appen Farm Plots säljer växtlåda 2–4 för 50, 150 och 400 BC, i ordning. Drönaren ställer ut dem på fasta platser längs norra staketet.
- 2026-12-24: Fasta växtlådor ersätts av byggbara odlingsrutor på 1 x 1 m (50 BC, ändrar beslutet ovan). Mogna plantor skördas med E och bönan slåss först då; annars vissnar de efter 4 min (Jumping), 3 min (Navy) eller 2 min (Chili). Målet är stora horder senare, med vapen, försvar och automatisering.
- 2026-12-24: Vattenspridare köps i Farm Plots (Basic Sprinkler, 100 BC). Alltid på, ingen tank, och bönor kan inte förstöra den än. Sorterna är `SprinklerType` i `data/equipment/`, listade i `BuildItems.SPRINKLERS`. Tänkta uppgraderingar: 8 rutor (Normal) och 24 rutor (Perfect).
- 2026-12-24: Fjärde grundbönan är Coffee Bean (blixt): 8 HP, Zap Dash (2 i skada per träff, sedan ligger den ner i 2,5 s) och blixtnedslag (3). Frön 100 BC, säljs för 20 BC, 1:30 att skörda. De sex kombinationerna står i `05_BeanCatalog.md`. Adminmeny för test på P (bara i testversioner): gör alla grödor klara och ger BC.
- 2026-12-24: Recycler gör 1 böna till 1 pulver, oavsett kvalitet. Bra bönor säljs alltså hellre, och låga mals. Maskiner är `MachineType` i `data/equipment/`, listade i `BuildItems.MACHINES`, och deras skript ärver `Machine`. Nästa steg är blandningsstationen.
- 2026-12-24: Boring Bean (6 HP, anfaller aldrig, säljs för 0 BC, frön 5 BC) är grundfröet för blandning. Dess pulver tar bort ett element ur ett kombinationsfrö; det andra pulvret avgör vilket som blir kvar. Reglerna står i `05_BeanCatalog.md`. Idé till senare: dåliga egenskaper på frön som Boring Powder tar bort.
- 2026-12-24: Blandningsstationen är byggd (`scripts/mixing/`). En ny kombination läggs in genom att fylla `parents` i bönans `BeanSpecies` och lägga den i `BeanCatalog.ALL`; då syns den inte i butiken men går att blanda. Maskiner kan ta flera rutor (`MachineType.size`).
- 2026-12-24: Alla sex kombinationsbönor är byggda (värden i `05_BeanCatalog.md`). Eld, lera och vatten på marken är `GroundHazard`, varningscirklar är `GroundMarker`. Lera sänker spelarens fart genom `PlayerSlow` utan att rörelsekoden ändras. Adminmenyn har ett blandningspaket med pulver och Boring-frön.
