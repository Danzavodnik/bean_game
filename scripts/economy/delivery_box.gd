class_name DeliveryBox
extends Interactable
## Lådan som drönaren lämnar bredvid vagnen. E tar fröpåsarna i den.

signal changed

var packs: Array[BeanSpecies] = []

@onready var _shape: CollisionShape3D = $Shape


func _ready() -> void:
	_refresh()


func add(new_packs: Array[BeanSpecies]) -> void:
	packs.append_array(new_packs)
	_refresh()


func get_prompt(player: Node3D) -> String:
	if not can_press(player):
		return "Inventory full"
	return "Open delivery (%d seed %s)" % [packs.size(), "pack" if packs.size() == 1 else "packs"]


func can_press(player: Node3D) -> bool:
	var seeds := HeldSeeds.of(player)
	return packs.any(func(species: BeanSpecies) -> bool: return seeds.can_pick_up(species))


## Tar allt som får plats; resten blir kvar i lådan.
func interact(player: Node3D) -> void:
	var seeds := HeldSeeds.of(player)
	var left: Array[BeanSpecies] = []
	for species: BeanSpecies in packs:
		if not seeds.pick_up(species):
			left.append(species)
	packs = left
	_refresh()
	super(player)


func _refresh() -> void:
	visible = not packs.is_empty()
	_shape.set_deferred("disabled", packs.is_empty())
	changed.emit()
