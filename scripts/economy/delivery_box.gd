class_name DeliveryBox
extends Interactable
## Lådan som drönaren lämnar bredvid vagnen. E tar fröpåsarna och odlingsrutorna i den.

signal changed

var packs: Array[BeanSpecies] = []
## Antal odlingsrutor.
var plots: int = 0

@onready var _shape: CollisionShape3D = $Shape


func _ready() -> void:
	_refresh()


func add(new_packs: Array[BeanSpecies], new_plots: int = 0) -> void:
	packs.append_array(new_packs)
	plots += new_plots
	_refresh()


func get_prompt(player: Node3D) -> String:
	if not can_press(player):
		return "Inventory full"
	var parts: PackedStringArray = []
	if not packs.is_empty():
		parts.append("%d seed %s" % [packs.size(), "pack" if packs.size() == 1 else "packs"])
	if plots > 0:
		parts.append("%d %s" % [plots, "plot" if plots == 1 else "plots"])
	return "Open delivery (%s)" % ", ".join(parts)


func is_empty() -> bool:
	return packs.is_empty() and plots == 0


func can_press(player: Node3D) -> bool:
	var seeds := HeldSeeds.of(player)
	if plots > 0 and (player.get_node("Inventory") as Inventory).stack_slot(FarmPlots.ITEM_ID) >= 0:
		return true
	return packs.any(func(species: BeanSpecies) -> bool: return seeds.can_pick_up(species))


## Tar allt som får plats; resten blir kvar i lådan.
func interact(player: Node3D) -> void:
	var seeds := HeldSeeds.of(player)
	var left: Array[BeanSpecies] = []
	for species: BeanSpecies in packs:
		if not seeds.pick_up(species):
			left.append(species)
	packs = left
	var inventory := player.get_node("Inventory") as Inventory
	while plots > 0:
		var slot: int = inventory.add_stacked(FarmPlots.ITEM_ID)
		if slot < 0:
			break
		plots -= 1
		inventory.select(slot)
	_refresh()
	super(player)


func _refresh() -> void:
	visible = not is_empty()
	_shape.set_deferred("disabled", is_empty())
	changed.emit()
