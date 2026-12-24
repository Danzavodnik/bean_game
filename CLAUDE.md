# CLAUDE.md – TotalBeanCultivation (Godot)

Läs den här filen i början av varje session. Den gäller för alla agenter som jobbar i projektet.

## Vad projektet är
First person-odlingsspel (inspirerat av *How to Fish* på Steam): spelaren odlar bönor på sin bakgård,
bönväxterna blir till slut aggressiva, spelaren besegrar dem, skördar bönan, säljer den till en gubbe och
uppgraderar verktyg, frön och skjul. Unikt: många frövarianter och kemikalier som orsakar spontana
reaktioner (mutationer) i frön. Två utvecklare bygger spelet.

Design ligger i `Docs/`:
`01_Vision` · `02_GameDesign` · `03_World_Map` · `04_Storyboard` · `05_BeanCatalog` · `06_Architecture` ·
`07_Roadmap` (jobba ALLTID mot den aktuella milstolpen) · `08_TeamWorkflow`.
`Docs/Reference/` har bilder från den tidigare Unity-prototypen. De visar målet för greyboxen.

## Tekniska fakta
- **Godot 4.8** (standardbygget), **GDScript**, Forward+, Jolt Physics.
- 1 enhet = 1 meter. Y upp. Norr = **-Z**, öst = +X.
- MCP: `godot-mcp-server` 0.6.1 (se `.mcp.json`) + pluginen `addons/godot_mcp`. Godot-editorn måste vara
  öppen med projektet. Använd MCP för scener och noder, och kontrollera fel efter varje steg.

## Samarbete: `WORKDISTRIBUTION.md` (obligatoriskt)
Två utvecklare med varsin Claude. **Läs `WORKDISTRIBUTION.md` innan du gör något** (efter `git pull`/`fetch`),
paxa filerna innan du bygger, och uppdatera din sektion och loggen i **varje commit**. Rör aldrig filer som
den andre äger eller har paxat. Vet du inte om din utvecklare är A eller B, fråga.

## Arbetsregler (viktigast)
1. **En milstolpe i taget.** Gör bara nästa ej avklarade milstolpe i `Docs/07_Roadmap.md`.
2. **Planera först.** Kort plan (max ~10 punkter), vänta på OK innan du bygger.
3. **Små steg.** Max 3–5 nya skript per steg. Kontrollera fel efter varje steg.
4. **Stanna efter varje milstolpe.** Rapportera vad som gjorts och hur man testar, bocka av i roadmapen.
5. **Fråga hellre än gissa.** Skriv in designbeslut i beslutsloggen.
6. **Rör inte** `.godot/` eller `addons/godot_mcp/`. Installera inga plugins eller assets utan att fråga.
7. Commit och push bara när användaren ber om det.

## Prestandaskydd (så datorn inte kraschar)
- Bygg med primitiver (greybox). Inga terräng-plugins.
- Max ~50 noder per operation. Inga loopar som skapar hundratals noder.
- **Ingen ljusbakning** och ingen LightmapGI, VoxelGI eller SDFGI. 1 DirectionalLight3D + få OmniLight3D.
- Inga `@tool`-skript med tungt arbete. Inga `while`-loopar utan säkert avbrott.
- Kör spelet kort för att verifiera och stäng det sedan.
- Höga växter: enkla meshar i segment, kamerans `far` ≈ 300 m, lätt dimma.

## Kodkonventioner
- **All text som spelaren ser är på engelska** (prompter, HUD, repliker, namn på bönor, traits, kemikalier
  och verktyg). Valutan heter Bean Coins (BC). Docs och kommentarer får vara på svenska.
- Engelska namn i kod, svenska går bra i kommentarer och docs.
- Typad GDScript (`var speed: float = 4.0`). `class_name` för återanvända typer.
- Filer och mappar `snake_case`, noder och klasser `PascalCase`.
- Data (frön, kemikalier, verktyg, uppgraderingar) = egna `Resource`-klasser sparade som `.tres`.
- Kommunicera med signaler. Högst en autoload: `GameServices`.
- Ett skript gör en sak. `@export` för det som ska kunna justeras.
- Indata via InputMap (`Input.get_vector`, `is_action_pressed`), aldrig hårdkodade tangenter.

## Bönans stats
- Statsen på bönan **bestäms av utvecklare B (kollegan)**: Type, Health, Damage och Quality.
- Type, Health och Damage fylls i `data/beans/<sort>_bean.tres` (`BeanInfo`: `stat_names` och `stat_values`).
  Håll dem lika med fiendens värden i `scenes/enemies/<sort>_bean.tscn`. Tom sträng visas som streck på
  inspektionskortet (`scripts/ui/bean_card.gd`).
- Quality hör till varje enskild böna (`PlantCare.Quality`) och läggs till av `held_bean.gd`.
