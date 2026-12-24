class_name DeliveryBox
extends Interactable
## Lådan som drönaren lämnar bredvid vagnen. E tar det som ligger i den.

signal changed

var packs: Array[BeanSpecies] = []
## Odlingsrutor och vattenspridare: id -> antal.
var items: Dictionary[StringName, int] = {}

@onready var _shape: CollisionShape3D = $Shape


func _ready() -> void:
	_refresh()


func add(new_packs: Array[BeanSpecies], new_items: Dictionary[StringName, int] = {}) -> void:
	packs.append_array(new_packs)
	BuildItems.add_all(items, new_items)
	_refresh()


func get_prompt(player: Node3D) -> String:
	if not can_press(player):
		return "Inventory full"
	var parts: PackedStringArray = []
	if not packs.is_empty():
		parts.append("%d seed %s" % [packs.size(), "pack" if packs.size() == 1 else "packs"])
	parts.append_array(BuildItems.list_texts(items))
	return "Open delivery (%s)" % ", ".join(parts)


func is_empty() -> bool:
	return packs.is_empty() and items.is_empty()


func can_press(player: Node3D) -> bool:
	var seeds := HeldSeeds.of(player)
	var inventory := player.get_node("Inventory") as Inventory
	if items.keys().any(func(id: StringName) -> bool: return inventory.stack_slot(id) >= 0):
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
	for id: StringName in items.keys():
		while items[id] > 0 and inventory.stack_slot(id) >= 0:
			inventory.select(inventory.add_stacked(id))
			items[id] -= 1
		if items[id] == 0:
			items.erase(id)
	_refresh()
	super(player)


func _refresh() -> void:
	visible = not is_empty()
	_shape.set_deferred("disabled", is_empty())
	changed.emit()
