# 08 – Teamarbete (två utvecklare)

## Git
- `.godot/` ignoreras. `.uid`- och `.import`-filer ska committas.
- Git LFS för `*.png *.glb *.wav *.ogg` när riktiga assets kommer.
- En branch per milstolpe: `feature/m4-plant-growth`. Små PR:er.

## Undvik scenkonflikter
- En person äger `backyard.tscn` åt gången.
- Bygg saker som egna scener (`player.tscn`, `shed.tscn`, `plot.tscn`) och instansiera dem.
- Testa i egen `sandbox_<namn>.tscn`.

## Ansvar (förslag)
- **Dev A:** spelare, interaktion, verktyg, strid, UI.
- **Dev B:** växter, frön, kemi, ekonomi, data.

## Kom igång (båda)
1. Godot 4.8 och Node.js installerade (MCP-servern körs med `npx`).
2. Klona repot, öppna projektet i Godot och kontrollera att pluginen *Godot MCP* är aktiv.
3. Starta Claude Code i projektroten så att `.mcp.json` läses in.
- Kör inte två Claude-sessioner mot samma öppna editor.
