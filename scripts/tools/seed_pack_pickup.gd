class_name SeedPackPickup
extends Interactable
## En fröpåse på hyllan i skjulet. Gratis. En ny ligger här när den förra är tom.

@export var species: BeanSpecies

@onready var _shape: CollisionShape3D = $Shape
@onready var _model: SeedPack = $Model


func _ready() -> void:
	_model.show_species(species)


func get_prompt(player: Node3D) -> String:
	return "Take %s Seeds" % species.display_name if can_press(player) else "Inventory full"


func can_press(player: Node3D) -> bool:
	return (player.get_node("Inventory") as Inventory).has_free_slot()


func interact(player: Node3D) -> void:
	var seeds := HeldSeeds.of(player)
	if seeds == null or not seeds.pick_up(species):
		return
	_set_on_shelf(false)
	if not seeds.emptied.is_connected(_on_pack_emptied):
		seeds.emptied.connect(_on_pack_emptied)
	super(player)


func _on_pack_emptied(emptied_species: BeanSpecies) -> void:
	if emptied_species == species:
		_set_on_shelf(true)


func _set_on_shelf(on_shelf: bool) -> void:
	visible = on_shelf
	_shape.set_deferred("disabled", not on_shelf)
