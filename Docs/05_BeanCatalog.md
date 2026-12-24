# 05 – Bönkatalog, egenskaper och kemi

Målet är **många varianter utan att handbygga hundratals assets**. Lösning: kombinatorik.

```
Variant = Art (BeanSpecies) + 0–3 Egenskaper (BeanTrait) [+ ev. Mutation-flagga]
```
Namn genereras: `<Traitprefix> <Artnamn>` t.ex. "Rasande Glödande Kidneyböna".
Visuellt: artens mesh/scen + traits som ändrar färg, skala, partiklar, beteende.

## Bönor i spelet och kombinationer (2026-12-24)
Fyra grundbönor, en per element: Jumping (jord), Chili (eld), Navy (vatten) och Coffee (blixt).
Två av samma sort ger bara samma böna. Kombinationerna är bestämda men **inte byggda än**:

| Blandning | Element | Böna | Strid |
|---|---|---|---|
| Chili + Navy | Ånga | Cannellini Bean | Vitt spöke: blir ånga och kan inte träffas, glider bakom spelaren och anfaller |
| Jumping + Chili | Lava | Dragon Tongue Bean | Hoppar; eldspår längs hoppet i 1 s och en brinnande pöl där den landar |
| Jumping + Navy | Lera | Pinto Bean | Långsam och tålig; kastar lera, lerspår i 5 s som gör spelaren ca 40 % långsammare |
| Coffee + Chili | Plasma | Scarlet Runner Bean | Springer i cirklar runt spelaren och exploderar i gnistor |
| Coffee + Navy | Storm | Soybean | Svävar som ett moln, regnar pölar och elektrifierar dem |
| Coffee + Jumping | Magnet | Black Bean | Tung järnböna som drar spelaren till sig och slår i marken |

## Arter (BeanSpecies) – startlista
| Id | Namn | Pris frö | Bas-säljpris | Tillväxt | Maxhöjd | Aggression | Fas |
|---|---|---|---|---|---|---|---|
| common | Vanlig böna | 0 | 5 | 60 s | 1.5 m | 0 | 1 |
| runner | Klätterböna | 20 | 25 | 120 s | 6 m | 1 | 2 |
| kidney | Kidneyböna | 60 | 70 | 150 s | 8 m | 1 | 2 |
| fava | Bondböna | 150 | 180 | 200 s | 15 m | 2 | 3 |
| soy | Sojaböna | 300 | 350 | 240 s | 20 m | 2 | 3 |
| jelly | Gelébönan | 600 | 800 | 300 s | 30 m | 3 | 4 |
| magic | Jack's Magiska Böna | 2000 | 3000 | 420 s | 60 m | 4 | 4 |

## Egenskaper (BeanTrait) – exempel
| Trait | Effekt | Säljfaktor |
|---|---|---|
| Jättelik | maxHeight ×1.5, HP ×1.5 | ×1.4 |
| Dvärg | maxHeight ×0.5, växer snabbare | ×0.9 |
| Rasande | aggression +1, snabbare attacker | ×1.3 |
| Glödande | lyser i mörker, partiklar | ×1.2 |
| Taggig | skadar spelaren vid närkontakt | ×1.2 |
| Explosiv | exploderar när den besegras | ×1.5 |
| Frusen | slår med frostattack, långsam | ×1.3 |
| Gyllene | sällsynt, mycket värdefull | ×3.0 |
| Spottande | skjuter bönprojektiler (räckvidd) | ×1.4 |

## Kemikalier (ChemicalDefinition)
| Kemikalie | Pris | Vanligt resultat | Spontan reaktion (chans) | Risk (frö förstört) |
|---|---|---|---|---|
| Gödsel-X | 30 | +Jättelik | Rasande (10 %) | 5 % |
| Krympsalt | 30 | +Dvärg | Gyllene (2 %) | 5 % |
| Fosforlösning | 80 | +Glödande | Explosiv (10 %) | 10 % |
| Kvävedimma | 80 | +Frusen | Taggig (15 %) | 10 % |
| Ilskeserum | 120 | +Rasande | Spottande (15 %) | 15 % |
| Okänd grön sörja | 250 | slumpad trait | **Ny art-mutation** (5 %) | 25 % |

**Reaktionsregel (första version):**
1. Rulla risk → frö förstört.
2. Annars rulla spontan → lägg till spontan-trait (eller artmutation).
3. Annars → lägg till vanligt resultat.
4. Max 3 traits; om fullt ersätts en slumpad.
5. Vissa kombinationer har specialrecept (`ReactionRecipe`), t.ex. Frusen + Fosforlösning → "Ångande" trait.

## Böndex
Loggar varje unik kombination (art + sorterad trait-lista). Visar silhuett för ej upptäckta arter.
Antal möjliga varianter med 7 arter och 9 traits (0–3 traits): 7 × (1 + 9 + 36 + 84) = **910**.

## Datamodell (egna Resource-klasser, `.tres`)
- `BeanSpecies`: id, displayName, seedPrice, baseSellPrice, growTime, maxHeight, maxHP, aggression, scene, icon, phase.
- `BeanTrait`: id, displayName, namePrefix, sellMultiplier, heightMultiplier, hpMultiplier, aggressionDelta, visualEffect, behaviourModules.
- `ChemicalDefinition`: id, displayName, price, commonResultTrait, spontaneousTrait, spontaneousChance, destroyChance, canMutateSpecies.
- `ReactionRecipe`: required traits/species + chemical → resulting trait/species.
- Runtime: `SeedInstance` (vanlig klass som kan sparas): speciesId, List<traitId>, generation.
