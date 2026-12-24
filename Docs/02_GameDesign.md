# 02 – Game Design

## Kärnloop
```
Köp frö ─► Plantera i odlingsruta ─► Vattna/vänta, växten växer (höjd!)
   ▲                                          │
   │                                          ▼
Uppgradera ◄── Sälj bönan till gubben ◄── Skörda / besegra växten
   │
   └─► (senare) Behandla frön med kemikalier ─► mutationer ─► nya varianter
```

## System

### 1. Odling
- **Odlingsruta (Plot):** 1 x 1 m, plats för ett frö. Startar med 1 ruta, fler köps på datorn (50 BC styck) och byggs fritt på gräset; rutor intill varandra blir en bädd. En mogen planta måste skördas inom 2–4 minuter (olika per sort), annars vissnar den utan belöning.
- **Vattenspridare:** står på en egen ruta och vattnar av sig själv. Basic Sprinkler (100 BC) når de 4 rutorna intill och håller dem på 40–50 % vatten, alltså Normal kvalitet. Perfect kräver kannan. Bättre spridare med längre räckvidd kommer senare.
- **Återvinnare (Recycler):** 150 BC, står på en egen ruta. En böna blir ett material av samma sort (Jumping, Navy, Chili eller Coffee Powder), 3 s per böna och oavsett kvalitet. Materialet används i blandningsstationen.
- **Blandningsstation (Mixing Station):** 300 BC, 2 x 1 rutor. Spelaren häller två pulver i en skål, rör om, häller i frön och rör igen, allt med musen. 1 av varje pulver och 1 frö ger 1 nytt frö, högst 5 åt gången, och 1 extra om man rör lagom fort. Det går inte att misslyckas, och avbryter man ligger allt kvar. Nya recept visas som "???" tills de har gjorts en gång.
- **Tillväxtstadier:** `Seed → Sprout → Growing → Mature → (Aggressive) → Defeated → Harvested`.
- Tillväxt sker i realtid (sekunder–minuter). Vattning snabbar på. Varje art har `growTime` och `maxHeight`.
- Höjden är visuell och spelmässig: höga växter kräver bättre verktyg/stegar/torn för att nå "huvudet".

### 2. Skörd och strid
- **Tidig fas:** växten är ofarlig – mogen växt skördas direkt med interagera-knappen.
- **Senare fas:** arter med `aggression > 0` blir aggressiva när de är mogna. De har HP och attacker
  (slå med ranka, skjuta bönor, rota fast spelaren …).
- Spelaren skadar växten med verktyg. När HP = 0 → `Defeated` → bönan droppar och kan plockas upp.
- Spelaren har HP. Vid 0 HP: svimmar, vaknar i skjulet, tappar en del pengar (mild straff).

### 3. Verktyg (tiers)
| Tier | Verktyg | Skada | Räckvidd | Pris |
|---|---|---|---|---|
| 0 | Pinne | 1 | 2 m | gratis |
| 1 | Trädgårdsspade | 3 | 2.5 m | 50 |
| 2 | Häcksax | 6 | 3 m | 200 |
| 3 | Motorsåg | 15 | 3 m | 800 |
| 4 | Ogräsflamkastare | 30 (DoT) | 8 m | 3000 |
Siffror är startvärden för balansering, ligger i Resource-filer (`.tres`).

Övriga uppgraderingar: vattenkanna → sprinkler, stege → ställning → jetpack (för höjd), fler rutor, större förråd.

### 4. Ekonomi
- **Datorn** i skjulet har appar. I Bean Store säljs bönorna som ligger i vagnen utanför och beställs frön; en drönare hämtar och lämnar. `pris = sell_price × kvalitetsfaktor (0,5 / 1 / 1,5)`.
- Butiken är en vägg med föremål i skjulet (frön, verktyg, kemikalier och uppgraderingar av dem).
- Skjulet uppgraderas via en katalog i skjulet.
- Valuta: "Bönkronor" (BK).

### 5. Frön och kemikalier (spelets kärna)
Se `05_BeanCatalog.md`. Kort:
- Varje frö = **art** (basdata) + **egenskaper** (traits). Kombinationerna ger väldigt många varianter.
- **Kemikalier** appliceras på ett frö på arbetsbänken i skjulet. En reaktion rullas: oftast väntat resultat,
  ibland **spontan reaktion** (ovanlig mutation), ibland misslyckande (frö förstört).
- Nya varianter loggas i en **Böndex** (samlarbok) – motiverar experiment.

### 6. Skjulet och basen
- En riktig byggnad i samma scen som gården (se `03_World_Map.md`).
- Innehåll: arbetsbänk (kemisk mutering av frön), vägg med föremål att köpa och uppgradera, katalog för
  skjuluppgraderingar, fönster. Dator med butik. **Ingen säng eller kök.**
- **Fönster** visar växterna (spionera på tillväxt och beteende).
- **Senare:** skjulet uppgraderas i nivåer → förstärkt skjul → bas med **kanontorn**. Aggressiva växter
  kan anfalla och skada torn/skjulet. Torn hjälper till att besegra jättelika växter.

### 7. Progression (ungefärlig)
| Fas | Spelaren har | Växter |
|---|---|---|
| 1. Hobbyodlare | Pinne, 1 ruta, Vanlig böna | 1–3 m, ofarliga |
| 2. Entusiast | Spade/sax, 3 rutor, första kemikalien | 5–10 m, några slår tillbaka |
| 3. Galen forskare | Motorsåg, stege/ställning, arbetsbänk | 10–25 m, aggressiva, mutationer |
| 4. Bönkrigare | Flamkastare, jetpack, kanontorn | 25–60 m, bossliknande, anfaller basen |

## Kontroller (förslag)
WASD rörelse, mus titta, Space hopp, E interagera, vänsterklick använd verktyg, Shift springa, 1–5 byt verktyg, Tab inventarie, Esc meny.
