class_name Plot
extends Interactable
## En växtlåda: E planterar, växten växer, E skördar.

signal harvested(species: BeanSpecies)

## Fröet som planteras. Val av frö kommer med butiken (M6).
@export var seed_species: BeanSpecies

@onready var plant: PlantGrowth = $Plant


func get_prompt(_player: Node3D) -> String:
	match plant.stage:
		PlantGrowth.Stage.EMPTY:
			return "Plantera %s" % seed_species.display_name
		PlantGrowth.Stage.MATURE:
			return "Skörda %s" % plant.species.display_name
	return "%s växer (%d %%)" % [plant.species.display_name, floori(plant.progress() * 100.0)]


func can_interact(_player: Node3D) -> bool:
	return seed_species != null


func can_press(_player: Node3D) -> bool:
	return plant.stage == PlantGrowth.Stage.EMPTY or plant.stage == PlantGrowth.Stage.MATURE


func interact(player: Node3D) -> void:
	if plant.stage == PlantGrowth.Stage.EMPTY:
		plant.plant(seed_species)
	elif plant.stage == PlantGrowth.Stage.MATURE:
		var species: BeanSpecies = plant.species
		plant.clear()
		var inventory := player.get_node_or_null("Inventory") as Inventory
		if inventory:
			inventory.add_bean(species)
		harvested.emit(species)
	else:
		return
	super(player)
