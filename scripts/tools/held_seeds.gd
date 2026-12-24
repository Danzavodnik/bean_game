class_name HeldSeeds
extends Node3D
## Fröpåsen i höger hand. Håll den och tryck E på växtlådan för att plantera.
## När fröna tar slut lämnar påsen snabbfältet.

signal emptied

## Får inte börja med "green_bean_"; det gör tappade bönor (BeanCollector).
const TOOL_ID: StringName = &"seed_pack_green_bean"

@export var seeds_per_pack: int = 5

var seeds_left: int = 0


## Spelarens fröpåse, eller null.
static func of(player: Node3D) -> HeldSeeds:
	return player.get_node_or_null("Head/Camera/HeldSeeds") as HeldSeeds


func set_equipped(equipped: bool) -> void:
	visible = equipped


## Lägger en full påse i snabbfältet och tar fram den. False om det inte finns plats.
func pick_up() -> bool:
	seeds_left = seeds_per_pack
	if not _inventory().add_tool(TOOL_ID):
		return false
	_inventory().select_tool(TOOL_ID)
	return true


func can_plant() -> bool:
	return visible and seeds_left > 0


func use_seed() -> void:
	seeds_left -= 1
	if seeds_left > 0:
		# Snabbfältet visar antalet.
		_inventory().slots_changed.emit()
		return
	_inventory().remove_tool(TOOL_ID)
	emptied.emit()


func _inventory() -> Inventory:
	return owner.get_node("Inventory") as Inventory
