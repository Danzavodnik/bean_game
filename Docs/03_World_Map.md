# 03 – Värld och karta

## Mått (1 enhet = 1 meter, norr = -Z, öst = +X)
Origo ligger mitt på södra staketet. Gården går från x −15 till 15 och z −20 till 0.

```
            NORR (-Z)          höjdmarkörer utanför staketet (z -21.5)
  z -20  +--------------------------------------+
         |  +-------+                     [LÅDA] |
         |  | SKJUL |D                           |
         |  | 7 x 9 |D  S>                       |
         |  +-------+                            |
         |                                    G ||  grind
         |                                       |
  z   0  +---------------------------------------+
        x -15                                  x 15
```

| Sak | Position (x, z) | Mått / not |
|---|---|---|
| Staket | runt gården | 1,8 m högt |
| Skjul (mitt) | (−10.5, −15) | 7 × 9 × 3,5 m, dörr på östsidan (1,2 × 2,3 m, mitt vid z −12.5) |
| Spawn | (−5.5, −12.5) | vänd mot öster |
| Första odlingsrutan | (8.5, −12.5) | 1 × 1 m, finns från start, kan flyttas |
| Byggbar yta | hela gräset | rutnät på 1 m. Spärrat (`keep_clear` på `FarmPlots`): skjulet, skjuldörren, leveransplatsen, grinden |
| Grind | (15, −6) | stängd |
| Vagn och leveransplats | (−5.2, −17.2) och (−5.2, −15) | utanför skjulets östvägg; drönaren hämtar och lämnar här |

- Utanför staketet: enkla kulisser (grannhus, träd), inte spelbart.
- Spelbar höjd upp till **~60 m**. Höga växter ska synas från hela gården och genom skjulets fönster.

## Höjdzoner
| Zon | Höjd | Vad finns där |
|---|---|---|
| Mark | 0–3 m | Tidiga växter, spelaren |
| Taknivå | 3–10 m | Fas 2-växter, nås med stege |
| Trädtopp | 10–25 m | Fas 3, ställning/torn |
| Himmel | 25–60 m | Fas 4, jetpack, bossar |

I greyboxen: tunna stolpar vid 3, 10, 25 och 60 m för skalkänsla (tas bort senare).

## Skjulet – en riktig byggnad
Skjulet är **inte** större inuti och inte en egen nivå. Det ska kunna användas som bas i strider mot höga
växter, så det är ett ihåligt hus i samma scen som gården.
- Golv, väggar, tak, öppningsbar dörr och riktiga glasfönster (2 mot öster, 1 mot söder).
- Inredning: arbetsbänk för kemisk mutering (västra väggen), butiksvägg med föremål (norra väggen),
  katalog för skjuluppgraderingar på ett ställ (sydväst), taklampa. Datorn står på ett skrivbord vid dörren (söder). **Ingen säng eller kök.**

| Nivå | Utsida | Funktion |
|---|---|---|
| 1 Skjul | Trä | Arbetsbänk, butiksvägg, uppgraderingskatalog, 3 fönster |
| 2 Förstärkt skjul | Plåt | Fler fönster, HP, bättre bänk |
| 3 Bunker | Betong + sandsäckar | Takplattform, 1 kanontorn |
| 4 Bönbas | Betong + torn | 2–4 kanontorn, utkikstorn |

## Stil och palett
Stiliserad lågpoly, platta färger, mjukt solljus, lätt dimma.
- Gräs `#6DA34D`, Jord `#6B4A2B`, Staket/trä `#A0784F`, Skjul `#8C5A3C`, Hus `#D9C7A6`
- Himmel `#9FD3F2`, Dimma `#CFE8F5`
- Bönväxt `#3E8E41`, Aggressiv `#D64545`, Kemi-glöd `#B86BFF`
- UI: mörk `#1E1E24`, text `#F4F1E8`, pengar `#F2C14E`
