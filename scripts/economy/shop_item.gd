class_name ShopItem
extends Resource
## Ett verktyg på butiksväggen.

@export var id: StringName
@export var display_name: String
@export var tool_price: int = 0
## Verktygsvärden, används av striden i M7.
@export var damage: int = 0
@export var reach: float = 0.0


func price() -> int:
	return tool_price
