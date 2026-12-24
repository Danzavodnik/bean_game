class_name BeanInfo
extends Resource
## Det som visas när man inspekterar en böna. Fylls i av utvecklare B (se CLAUDE.md).

@export var display_name: String = "Jumping Bean"
## Rubrik för varje rad på kortet. Tom sträng visas som streck.
@export var stat_names: PackedStringArray = ["", "", "", ""]
## Värdet på samma rad. Tom sträng visas som streck.
@export var stat_values: PackedStringArray = ["", "", "", ""]
