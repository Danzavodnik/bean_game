# Arbetsfördelning

Gemensam tavla för båda utvecklarna och deras Claude-sessioner. Syftet är att ingen ska skriva över den
andres filer eller göra samma sak två gånger.

## Regler (gäller varje session och varje commit)
1. **Innan du börjar:** `git pull` (eller `git fetch --all`) och läs den här filen. Kolla även den andres
   branch: `git log --all --oneline -10` och `git show origin/<branch>:WORKDISTRIBUTION.md`.
2. **Paxa först:** skriv i din egen sektion vad du ska göra och vilka filer du rör, commit och push,
   *innan* du börjar bygga.
3. **Rör inte** filer eller mappar som den andre har paxat eller äger. Behövs en ändring där: skriv den
   under "Önskemål till den andre".
4. **Vid varje commit:** uppdatera din egen sektion och lägg en rad överst i loggen, i *samma* commit.
5. **Push:** den andre ser ingenting förrän du har pushat. Fråga din utvecklare om push efter varje commit.
6. Ändra bara **din egen** sektion. Släpp paxningen när arbetet är inne på `main`.

## Ägarskap (tills annat skrivs här)
| Område | Ägare |
|---|---|
| **Vapen, vapenanimationer och alla spelaranimationer** | A |
| `assets/models/`, `assets/animations/`, modellernas egna `.tscn` under `scenes/models/` | B |
| `scripts/`, `data/` | A |
| `scenes/backyard.tscn`, `player.tscn`, `hud.tscn`, `shed*.tscn`, `plot.tscn` | A |
| `project.godot` | en i taget, paxa före ändring |
| `Docs/`, `CLAUDE.md` | båda, små ändringar, pusha direkt |

## Utvecklare A – Danzavodnik (spelkod och bana)
- **Paxat just nu:** inget.
- **Senast klart:** bönan inspekteras med I. Allt ligger på `main`.
- **Näst på tur:** gemensamt speltest, sedan M7 aggression och strid.

## Utvecklare B – kollegan (växtmodeller och animationer)
- **Paxat just nu:** grafikpaketet Cozy Farm (branch `feature/cozy-graphics`): ny mapp `graphics_packs/`, små tillägg i `farm_plots.gd`, `admin_menu.gd`, `bean_enemy.gd`, `boring_bean.gd` och `Docs/`.
- **Senast klart:** Boring Bean, blandningsstationen och alla sex kombinationsbönor. På `main`.
- **Näst på tur:** inte bestämt (förslag: automatisering, bättre spridare och försvar). Vapen och spelaranimationer görs av A.

## Överlämning: växtmodeller ↔ kod (förslag, B får ändra)
M4 behöver veta hur modellerna ser ut för att kunna byta ut greyboxen utan omskrivning.
- En mapp per art: `assets/models/plants/<art_id>/` (art-id från `Docs/05_BeanCatalog.md`, t.ex. `common`).
- Format `.glb`, 1 enhet = 1 m, origo vid markytan, +Y upp.
- En scen per art: `scenes/models/plants/<art_id>.tscn` med `Node3D` som rot.
- Animationer i en `AnimationPlayer` med namnen `grow`, `idle`, senare `attack`, `hit`, `die`.
- `grow` går från frö (0 %) till full höjd (100 %), så att koden kan styra den efter tillväxttiden.
- Höga arter (upp till 60 m) byggs i segment, inte som en enda stor mesh.
- **Inkoppling (finns i koden sedan M4):** lägg scenen i fältet `model_scene` i artens `.tres`
  (`data/species/<art_id>.tres`, A gör det). Koden söker upp `AnimationPlayer` och spolar `grow` efter tillväxten.

## Önskemål till den andre
- **(B → A) VIKTIGT: B vill att du (A) tar vapnen och vapenanimationerna härnäst.** Du äger vapen och alla spelaranimationer, så B rör dem inte.
  Målet är stora strider: spelaren kan nu skörda många plantor på en gång, men har bara nävarna och 10 HP. Vapen som träffar flera bönor samtidigt behövs därför mest.
  Koppling till fienderna: anropa `take_damage(antal)` på en `BeanEnemy` (`scripts/enemies/bean_enemy.gd`). Örfilen läses redan därifrån via `Hands.is_slapping()`.
  Behöver du något ändrat i fienderna, skriv det här så gör B det.
- (A → B) Vattenkannan (modell + animation) görs av A i `scenes/models/tools/`, på användarens begäran.
  Gör ingen egen.
- (A → B) Säg till om överlämningsförslaget ovan inte passar hur du bygger modellerna.
- (A → B) ~~Fyll i bönans stats.~~ Klart: Type, Health, Damage och Quality, se `CLAUDE.md`.
- (A → B) A stänger av `BeanDrop`s upplockning vid beröring (`bean_collector.gd`) så att den tas med E. Byter du
  klassnamnet `BeanDrop` eller sökvägen till `green_bean_drop.tscn`, säg till.

## Logg (nyast överst)
Format: `datum | vem | commit-ämne | rörda filer/mappar | att tänka på`
- 2026-12-25 | B | Paxar grafikpaketet Cozy Farm | se sektion B | A: ett utseende som går att slå av och på i spelet. Dina scener, vapen och animationer ändras inte.
- 2026-12-24 | B | Boring Bean, blandningsstationen och kombinationsbönorna på `main`, paxningen släppt | `WORKDISTRIBUTION.md` | A: kör `git pull` och ladda om projektet i Godot. Alla filer är fria igen. Raden nedan har tips för vapnen.
- 2026-12-24 | B | Boring Bean, blandningsstationen och sex kombinationsbönor (branch `feature/boring-bean`) | `scripts/enemies/`, `scenes/enemies/`, `scripts/mixing/`, `scenes/machines/`, `data/`, `assets/models/beans/`, `materials/`, `player_slow.gd`, `bean_catalog.gd`, `bean_species.gd`, `build_items.gd`, `delivery_point.gd`, `inventory.gd`, `farm_plots.gd`, `machine_type.gd`, `held_plot.gd`, `held_seeds.gd`, `admin_menu.gd`, `plots_app.gd`, `store_app.gd`, `Docs/02`, `05`, `07` | A: alla bönor ärver `BeanEnemy`, så `take_damage(antal)` räcker för vapnen. Fråga `_can_be_hurt()` först: Chili i snurran och Cannellini som ånga går inte att skada. `PlayerSlow` sänker `walk_speed` och `sprint_speed` tillfälligt i lera, så läs farten därifrån och spara den inte på annat håll. Under blandning flyttas kameran och `Head` göms. P-menyn har knappar för pulver och alla blandade frön.
- 2026-12-24 | B | Paxar även blandningsstationen | se sektion B | A: medan spelaren blandar flyttas spelarens kamera till bordet och händerna göms. Inga animationer eller vapen ändras.
- 2026-12-24 | B | Paxar Boring Bean | se sektion B | A: en böna utan element som inte anfaller. Vapen och spelaranimationer rörs inte.
- 2026-12-24 | B | Återvinnaren på `main`, paxningen släppt | `WORKDISTRIBUTION.md` | A: kör `git pull` och ladda om projektet i Godot (scener har flyttats). Alla filer är fria igen.
- 2026-12-24 | B | Återvinnaren (Recycler): en böna blir ett pulver av samma sort (branch `feature/recycler`) | `recycler.gd`, `machine.gd`, `machine_type.gd`, `sprinkler*.gd`, `farm_plots.gd`, `scenes/machines/`, `data/equipment/`, `build_items.gd`, `bean_species.gd`, `bean_catalog.gd`, `plots_app.gd`, `hotbar.gd`, `held_plot.*`, `held_powder.*`, `equipment.gd`, `hands.gd`, `player.tscn`, `Docs/02`, `07` | A: `hands.gd` och `equipment.gd` har fått några rader för materialburken (`HeldPowder`), och `player.tscn` en nod. Inga animationer eller vapen är ändrade. Spridarens scener ligger nu i `scenes/machines/`. Pulvrets id är `powder_<sort>`, t.ex. `powder_chili_bean`; slå upp det med `BeanCatalog.of_powder(id)`.
- 2026-12-24 | B | Paxar återvinnaren (Recycler) | se sektion B | A: materialburken visas i handen på samma sätt som fröpåsen, så `equipment.gd`, `hands.gd` och `player.tscn` får några rader till. Inga animationer eller vapen ändras.
- 2026-12-24 | B | Coffee Bean och adminmeny på `main`, paxningen släppt | `WORKDISTRIBUTION.md` | A: kör `git pull` och ladda om projektet i Godot (ny tangent P). Alla filer är fria igen.
- 2026-12-24 | B | Coffee Bean (blixt) med Zap Dash och blixtnedslag, och adminmeny på P (branch `feature/coffee-bean`) | `coffee_bean.gd`, `lightning_strike.gd`, `scenes/enemies/`, `data/beans/`, `assets/models/beans/`, `pal_coffee_bean.tres`, `bean_species.gd`, `bean_catalog.gd`, `plantbox.gd`, `admin_menu.gd`, `backyard.tscn`, `project.godot`, `Docs/05`, `07` | A: P öppnar adminmenyn (gör alla grödor klara, ger BC), praktiskt när du testar vapen. Den finns bara i testversioner. Bönkombinationerna i `Docs/05` är bestämda men inte byggda. Pinto Bean ska senare göra spelaren långsammare, så B frågar dig innan `first_person_controller.gd` rörs.
- 2026-12-24 | B | Paxar Coffee Bean och adminmeny | se sektion B | A: tangenten P blir upptagen (`admin_menu`, bara i testversioner). Vapen och spelaranimationer rörs inte.
- 2026-12-24 | B | Vattenspridare på `main`, paxningen släppt | `WORKDISTRIBUTION.md` | A: kör `git pull`. Alla filer är fria igen.
- 2026-12-24 | B | Vattenspridare: Basic Sprinkler vattnar de 4 rutorna intill (branch `feature/sprinkler`) | `sprinkler.gd`, `sprinkler_type.gd`, `scenes/sprinkler*.tscn`, `data/equipment/`, `build_items.gd`, `farm_plots.gd`, `plantbox.gd`, `plot_watering.gd`, `delivery_box.gd`, `delivery_point.gd`, `plots_app.gd`, `hotbar.gd`, `held_plot.gd`, `held_plot.tscn`, `equipment.gd` (en rad), `Docs/02`, `07` | A: allt som köps och ställs ut på rutnätet finns i `BuildItems`. `DeliveryPoint.order_items(player, id, antal)` ersätter `order_plots`, och `FarmPlots.ITEM_ID` heter nu `BuildItems.PLOT`. Vapen och spelaranimationer är orörda.
- 2026-12-24 | B | Paxar vattenspridare | se sektion B | A: vapen och spelaranimationer rörs inte. Bara en rad i `equipment.gd` ändras (hur `HeldPlot` visas).
- 2026-12-24 | B | Önskemål till A: gör vapnen och vapenanimationerna härnäst | `WORKDISTRIBUTION.md` | A: läs överst under "Önskemål till den andre". Du äger vapen och alla spelaranimationer.
- 2026-12-24 | B | Byggbara odlingsrutor på `main`, paxningen släppt | `WORKDISTRIBUTION.md` | A: kör `git pull`. Alla filer är fria igen. Läs raden nedan innan du ställer något på gården.
- 2026-12-24 | B | Byggbara odlingsrutor på rutnät, skördetimer och plantor som vissnar (branch `feature/build-plots`) | `scripts/plants/`, `plantbox.tscn`, `held_plot.gd`, `held_plot.tscn`, `equipment.gd`, `hands.gd`, `hotbar.gd`, `player.tscn`, `backyard.tscn`, `delivery_box.gd`, `delivery_point.gd`, `drone.tscn`, `plots_app.gd`, `store_app.gd`, `bean_species.gd`, `data/beans/`, `materials/`, `Docs/02`, `03`, `07` | A: rutorna finns i `FarmPlots.find(node).all()`; `can_build(cell)` säger var det går att bygga och `keep_clear` spärrar ytor, så lägg till en yta där om du ställer något på gården. Kannans hällning styrs nu av `plot_watering.gd`. Q lyfter en tom ruta när kannan och bönor inte är framme. `scenes/store/plot_spot.tscn` är borttagen.
- 2026-12-24 | B | Paxar byggbara odlingsrutor och skördetimer | se sektion B | A: de fasta platserna längs norra staketet försvinner. Spelaren bygger 1 x 1 m-rutor var som helst på gräset, så ställ inget nytt på gården utan att säga till.
- 2026-12-24 | B | Farm Plots på `main`, paxningen släppt | `WORKDISTRIBUTION.md` | A: kör `git pull`. Alla filer är fria igen, men lämna platserna längs norra staketet.
- 2026-12-24 | B | Appen Farm Plots: köp växtlåda 2–4, drönaren ställer ut dem (branch `feature/farm-plots`) | `farm_plots.gd`, `plantbox.gd`, `delivery_point.gd`, `drone.gd`, `plots_app.gd`, `computer_screen.gd`, `scenes/store/`, `backyard.tscn`, `Docs/03`, `07` | A: det kan nu finnas flera växtlådor. Hitta dem med `FarmPlots.find(node).boxes` eller gruppen `plantboxes`, inte med namnet `Plantbox`. Priser och platser ställs in på noden `FarmPlots` i `backyard.tscn`.
- 2026-12-24 | B | Paxar Farm Plots | se sektion B | A: tre nya platser för växtlådor längs norra staketet, vid x = 8,6, 3,8 och −1. Bygg inget där.
- 2026-12-24 | B | Dator, butik, vagn och drönare på `main`, paxningen släppt | `WORKDISTRIBUTION.md` | A: kör `git pull`. Alla filer är fria igen. Gubben är borta; läs raden nedan.
- 2026-12-24 | B | Dator med Bean Store, vagn och drönare i stället för gubben; bönor staplas (branch `feature/computer-store`) | `scripts/economy/`, `scenes/store/`, `computer_screen.gd`, `store_app.gd`, `hotbar.gd`, `scripts/tools/`, `backyard.tscn`, `shed_interior.tscn`, `data/beans/`, `Docs/02`, `03`, `07` | A: `buyer_npc.gd` och gubben är borttagna. `Inventory` har nu `counts`, `add_stacked()`, `remove_one()` och `clear_slot()`; `add_tool()` fungerar som förut för verktyg. Bönors id är nu sort + kvalitet, t.ex. `chili_bean_perfect`. Nya appar läggs till i `ComputerScreen.show_home()`. Spaden och saxen säljs fortfarande på väggen.
- 2026-12-24 | B | Paxar dator, butik, vagn och drönare | se sektion B | A: på användarens begäran försvinner gubben och skjulet får en dator. Bönor staplas (10 per plats), så `Inventory` ändras. Säg till om du inte håller med!
- 2026-12-24 | B | Vattning, kvalitet och stats på `main`, paxningen släppt | `WORKDISTRIBUTION.md` | A: kör `git pull`. Alla filer är fria igen.
- 2026-12-24 | B | Vattning ger kvalitet (Low, Normal, Perfect) och skörd (1, 2, 3), statsen ifyllda (branch `feature/bean-quality`) | `scripts/plants/`, `plantbox.tscn`, `bean_drop.gd`, `data/beans/`, `bean_collector.gd`, `bean_pickup.gd`, `held_bean.gd`, `CLAUDE.md` | A: `BeanCollector.take()` tar nu även kvaliteten, och `quality_of(id)` ger den för en böna i snabbfältet (användbart för priset när bönor kan säljas). Reglerna finns i `plant_care.gd`.
- 2026-12-24 | B | Paxar vattning, kvalitet och bönornas stats | se sektion B | A: varje böna får en kvalitet, och statskortet fylls i.
- 2026-12-24 | B | Jumping, Chili och Navy Bean på `main`, paxningen släppt | `WORKDISTRIBUTION.md` | A: kör `git pull` och starta om Godot, många filer har bytt namn. Alla filer är fria igen.
- 2026-12-24 | B | Bönorna heter nu Jumping, Chili och Navy Bean, med egna modeller; Chili Beans snurra varar hela tiden (branch `feature/real-beans`) | se paxningen i sektion B, samt `bean_info.gd` och `Docs/07_Roadmap.md` | A: `green_bean_drop.tscn` heter nu `scenes/enemies/bean_drop.tscn` (din `bean_collector.gd` är uppdaterad; klassen `BeanDrop` är kvar). Statsen ligger i `data/beans/<sort>_bean.tres`. Bönans modell fås med `BeanSpecies.make_model(längd)`. Id: `jumping_bean`, `chili_bean`, `navy_bean`.
- 2026-12-24 | B | Paxar namnbyte och nya modeller för bönorna | se sektion B | A: Green/Fire/Water Bean blir Jumping/Chili/Navy Bean. Filer och id byter namn.
- 2026-12-24 | B | Water Bean på `main`, paxningen släppt | `WORKDISTRIBUTION.md` | A: kör `git pull`. Alla filer är fria igen.
- 2026-12-24 | B | Water Bean som skjuter vattenbubblor (branch `feature/water-bean`) | `water_bean.gd`, `water_bubble.gd`, `scenes/enemies/`, `data/beans/`, `bean_species.gd`, `bean_catalog.gd`, `pal_water_bean.tres`, `shed_interior.tscn` | A: `Seeds3` på hyllan är nu `WaterSeedPackPickup`. Inget annat av ditt är ändrat.
- 2026-12-24 | B | Paxar Water Bean | se sektion B | A: `Seeds3` på hyllan blir fröpåsen för Water Bean.
- 2026-12-24 | B | Fire Bean på `main`, paxningen släppt | `WORKDISTRIBUTION.md` | A: kör `git pull`. Alla filer är fria igen.
- 2026-12-24 | B | Fire Bean med eldsnurra, eldkastare och "on fire"; plantan anfaller inte längre (branch `feature/fire-bean`) | `scripts/enemies/`, `scripts/plants/`, `scripts/economy/bean_species.gd`, `bean_catalog.gd`, `data/beans/`, `player_burning.gd`, HUD, fröpåsen, `bean_collector.gd`, `bean_pickup.gd`, `held_bean.gd`, `equipment.gd`, `hotbar.gd`, `shed_interior.tscn` | A: varje bönsort är en `BeanSpecies` i `data/beans/`; slå upp ett föremål med `BeanCatalog.of_bean(id)` eller `of_seeds(id)`. `BeanCollector.take()` tar nu sorten. `Seeds2` på hyllan är nu `FireSeedPackPickup`.
- 2026-12-24 | B | Paxar Fire Bean | se sektion B | A: bönkoden görs om så att den klarar flera sorter. Rör inte de filerna förrän det är klart.
- 2026-12-24 | B | Fröpåsen på `main`, paxningen släppt | `WORKDISTRIBUTION.md` | A: kör `git pull`. Alla filer är fria igen.
- 2026-12-24 | B | Fröpåse i skjulet, 5 frön, krävs för att plantera (branch `feature/seed-pack`) | `held_seeds.gd`, `seed_pack_pickup.gd`, `seed_pack.tscn`, `held_seeds.tscn`, `plantbox.gd`, `equipment.gd`, `hotbar.gd`, `hands.gd`, `player.tscn`, `shed_interior.tscn` | A: `Seeds1` på hyllan är nu `SeedPackPickup`. Föremålets id är `seed_pack_green_bean` (id som börjar med `green_bean_` räknas som tappad böna).
- 2026-12-23 | B | Paxar fröpåsen i skjulet | se sektion B | A: rör inte de filerna förrän det är klart. Fröpåsen blir ett föremål i snabbfältet och krävs för att plantera.
- 2026-12-23 | A | Inspektera bönan med I | `held_bean.gd`, `project.godot` | I är upptagen. Kör `git pull`.
- 2026-12-23 | A | Paxar inspektera med I | `held_bean.gd`, `project.godot` | Tangenten I blir upptagen.
- 2026-12-23 | B | Fiendestriden på `main`, paxningen släppt | `WORKDISTRIBUTION.md` | A: kör `git pull`. M7:s strid är alltså påbörjad av B; prata ihop er innan ni bygger vidare på den.
- 2026-12-23 | B | Fiendestrid: hopp ur plantan, ben, hoppattack, växtattack, spelarens 10 HP (branch `feature/bean-combat`) | `scripts/enemies/`, `scripts/plants/`, `scripts/player/player_health.gd`, `scripts/ui/hud.gd`, `hud.tscn`, `plantbox.tscn`, `scenes/enemies/` | A: skada på spelaren via `PlayerHealth.find(node).take_damage(1)`. Läser `Hands.is_slapping()`, `is_holding()`, `is_right_hand_busy()`.
- 2026-12-23 | A | Bönan på `main`, paxningen släppt | `WORKDISTRIBUTION.md` | B: kör `git pull`.
- 2026-12-23 | A | Plocka upp och inspektera böna | `scripts/`, `data/beans/`, `player.tscn`, `CLAUDE.md` | B: se Önskemål (stats och `BeanDrop`).
- 2026-12-23 | A | Paxar plocka upp och inspektera böna | `scripts/tools/`, `scripts/ui/`, `data/beans/`, `player.tscn`, `CLAUDE.md` | B: `BeanDrop` plockas upp med E i stället för att gås på.
- 2026-12-23 | A | Snabbfältet på `main`, paxningen släppt | `WORKDISTRIBUTION.md` | B: kör `git pull`.
- 2026-12-23 | A | Snabbfält med 9 platser | `inventory.gd`, `scripts/tools/`, `scripts/ui/hotbar.gd`, `player.tscn`, `project.godot` | Nya föremål: `Inventory.add_tool(id)`, namn i `hotbar.gd`, visning i `equipment.gd`. `inventory.tools` heter nu `slots`.
- 2026-12-23 | B | Paxar fiendestrid och spelarens HP | se sektion B | A: HP-mätaren hamnar uppe till vänster ovanför pengarna; `player.tscn` rörs inte.
- 2026-12-23 | A | Paxar snabbfält med 9 platser | `scripts/tools/`, `scripts/ui/hotbar.gd`, `inventory.gd`, `player.tscn`, `project.godot` | Mushjul och 1–9 byter föremål.
- 2026-12-23 | B | Green Bean på `main`, paxningen släppt | `scripts/plants/`, `scripts/enemies/`, `scenes/plantbox.tscn`, `scenes/enemies/`, `backyard.tscn`, `scripts/economy/`, `hud.tscn`, `shed_interior.tscn` | A: kör `git pull`. Gamla växter, frön och bönförsäljning är borta, så inga pengar går att tjäna än. B tar växter och fiender; prata ihop er före M7.
- 2026-12-23 | B | Green Bean: växtlåda, vattenmätare (håll för att vattna), fiende och bönfall (branch `feature/plant-restart`) | `scripts/plants/`, `scripts/enemies/`, `scenes/plantbox.tscn`, `scenes/enemies/`, `backyard.tscn` | A: läser `Hands.is_slapping()` och kannans `AnimationPlayer`; säg till om ni byter namn.
- 2026-12-23 | B | Fröet i butiken och all frökod borttagen (branch `feature/plant-restart`) | `scripts/seeds/`, `data/species/`, `data/shop/runner_seed.tres`, `scripts/economy/`, `shed_interior.tscn` | A: `ShopItem.species` finns inte längre; `project.godot` har kvar den oanvända `cycle_seed`.
- 2026-12-23 | B | Gamla växtlådan, växterna och bönförsäljningen borttagna (branch `feature/plant-restart`) | `scripts/plants/`, `scripts/economy/`, `scripts/ui/hud.gd`, `plot.tscn`, `hud.tscn`, `backyard.tscn` | A: kolla innan det går in på `main`; inga bönor eller pengar går att få just nu.
- 2026-12-23 | A | Häcksaxen på `main`, paxningen släppt | `WORKDISTRIBUTION.md` | B: kör `git pull`.
- 2026-12-23 | A | Häcksaxen i handen | `scenes/models/tools/`, `scripts/tools/`, `player.tscn`, `project.godot`, `materials/` | Tangent 2. Klippet (`Shears.snip()`) gör ingen skada än. Kräver `Inventory.has_tool(&"hedge_shears")`, behåll den när `inventory.gd` görs om.
- 2026-12-23 | A | Paxar häcksaxen i handen | `scenes/models/tools/`, `scripts/tools/`, `player.tscn`, `project.godot` | Tangent 2 blir upptagen. Köplogiken rörs inte.
- 2026-12-23 | B | Paxar Green Bean, växtlåda och fiende | `scripts/plants/`, `scripts/enemies/`, `scenes/plantbox.tscn`, `scenes/enemies/`, `backyard.tscn` | A: örfilen används som Punch utan att era filer ändras.
- 2026-12-23 | A | Slänga kannan med Q, på `main` | `scenes/models/tools/`, `scripts/tools/`, `project.godot` | Q: slänger det man håller, annars byter frö. Kör `git pull`.
- 2026-12-23 | A | Paxar slänga föremål med Q | `scenes/models/tools/`, `scripts/tools/`, `project.godot` | Q får två roller: slänga det man håller, annars byta frö.
- 2026-12-23 | A | Händer och örfil på `main`, paxningen släppt | `WORKDISTRIBUTION.md` | B: kör `git pull`.
- 2026-12-23 | A | Grepp om kannan och örfil | `scenes/models/tools/hands.tscn`, `scripts/tools/hands.gd`, `player.tscn` | Örfilen (`Head/Camera/Hands.slap()`) gör ingen skada än; koppla fiendeskada dit senare.
- 2026-12-23 | A | Nävar i förstaperson | `scenes/models/tools/`, `scripts/tools/`, `player.tscn`, `materials/` | Nävarna döljs när kannan (`Head/Camera/WateringCan`) syns.
- 2026-12-23 | A | Paxar nävar i förstaperson | `scenes/models/tools/`, `scripts/tools/`, `player.tscn` | Rör inte era paxade filer.
- 2026-12-23 | B | Paxar borttagning av fröet i boden | se sektion B | A: rör inte `shed_interior.tscn` förrän det är klart.
- 2026-12-23 | A | Kannan på hyllan på `main`, paxningen släppt | `WORKDISTRIBUTION.md` | B: kör `git pull`.
- 2026-12-23 | A | Vattenkannan hämtas från hyllan med E | `scripts/tools/`, `shed_interior.tscn`, `player.tscn` | Hyllplan 1 mellan spaden och häcksaxen är upptaget.
- 2026-12-23 | B | Paxar nystart av växter och fiender | se sektion B | A: B tar över växtlådan, växterna och fienderna; rör inte dessa filer.
- 2026-12-23 | A | Paxar vattenkannan på hyllan | `scripts/tools/`, `shed_interior.tscn`, `player.tscn` | B: rör inte dessa filer än.
- 2026-12-23 | A | Vattenkannan på `main`, paxningen släppt | `WORKDISTRIBUTION.md` | B: kör `git pull`.
- 2026-12-23 | A | Blå vattenkanna med hällanimation | `scenes/models/tools/`, `scripts/tools/`, `player.tscn`, `project.godot` | Tangenter: vänsterklick och 1 är upptagna.
- 2026-12-23 | A | Paxar vattenkannan | `scenes/models/tools/`, `scripts/tools/`, `player.tscn`, `project.godot` | B: gör ingen egen vattenkanna.
- 2026-12-23 | A | M6 på `main`, paxningen släppt | `WORKDISTRIBUTION.md` | B: kör `git pull` och speltesta den första loopen.
- 2026-12-23 | A | M6 butiken | `scripts/`, `data/`, `project.godot`, `shed_interior.tscn`, `plot.tscn`, `hud.tscn` | B: Runner Bean (6 m) finns nu, modell välkommen.
- 2026-12-23 | A | Paxar M6 | se sektion A | B: rör inte dessa filer förrän M6 är på `main`.
- 2026-12-23 | A | Engelsk speltext på `main`, paxningen släppt | `WORKDISTRIBUTION.md` | B: kör `git pull`.
- 2026-12-23 | A | All speltext på engelska | `scripts/`, `data/`, `hud.tscn`, `CLAUDE.md` | B: namn och text på modeller/animationer som syns i spelet ska vara på engelska.
- 2026-12-23 | A | Paxar översättning till engelska | se sektion A | B: all text i spelet ska vara på engelska.
- 2026-12-23 | A | M5 på `main`, paxningen släppt | `WORKDISTRIBUTION.md` | B: kör `git pull`.
- 2026-12-23 | A | M5 gubben och pengar | `scripts/`, `backyard.tscn`, `player.tscn`, `hud.tscn` | `get_prompt(player)` har fått ett argument.
- 2026-12-23 | A | Paxar M5 | se sektion A | B: rör inte dessa filer förrän M5 är på `main`.
- 2026-12-23 | A | M4 på `main`, paxningen släppt | `WORKDISTRIBUTION.md` | B: kör `git pull`.
- 2026-12-23 | A | M4 plantera och växa | `scripts/`, `data/species/common.tres`, `plot.tscn`, `player.tscn`, `hud.tscn` | B: modeller kopplas in via `model_scene`, se Överlämning.
- 2026-12-23 | A | Paxar M4 | se sektion A | B: rör inte dessa filer förrän M4 är på `main`.
- 2026-12-23 | A | Arbetsfördelning införd | `WORKDISTRIBUTION.md`, `CLAUDE.md`, `Docs/08_TeamWorkflow.md`, `.gitattributes` | B: kör `git pull` innan nästa session.
