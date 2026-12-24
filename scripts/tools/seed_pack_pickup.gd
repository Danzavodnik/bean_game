class_name SeedPackPickup
extends Interactable
## Den första fröpåsen, på hyllan i skjulet. Gratis, men det kommer ingen ny: resten köps på datorn.

const GROUP: StringName = &"free_seeds"

@export var species: BeanSpecies

@onready var _model: SeedPack = $Model


func _ready() -> void:
	add_to_group(GROUP)
	_model.show_species(species)


func get_prompt(player: Node3D) -> String:
	return "Take %s Seeds" % species.display_name if can_press(player) else "Inventory full"


func can_press(player: Node3D) -> bool:
	return HeldSeeds.of(player).can_pick_up(species)


func interact(player: Node3D) -> void:
	if HeldSeeds.of(player).pick_up(species):
		super(player)
		queue_free()
