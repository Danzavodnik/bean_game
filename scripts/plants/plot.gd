class_name Plot
extends Interactable
## En växtlåda: E planterar, växten växer, E skördar.

signal harvested(species: BeanSpecies)

@onready var plant: PlantGrowth = $Plant


func get_prompt(player: Node3D) -> String:
	match plant.stage:
		PlantGrowth.Stage.EMPTY:
			return "Plant %s" % _inventory(player).selected_seed.display_name
		PlantGrowth.Stage.MATURE:
			return "Harvest %s" % plant.species.display_name
	return "%s growing (%d%%)" % [plant.species.display_name, floori(plant.progress() * 100.0)]


func can_press(_player: Node3D) -> bool:
	return plant.stage == PlantGrowth.Stage.EMPTY or plant.stage == PlantGrowth.Stage.MATURE


func interact(player: Node3D) -> void:
	if plant.stage == PlantGrowth.Stage.EMPTY:
		var inventory := _inventory(player)
		var chosen: BeanSpecies = inventory.selected_seed
		inventory.use_seed(chosen)
		plant.plant(chosen)
	elif plant.stage == PlantGrowth.Stage.MATURE:
		var species: BeanSpecies = plant.species
		plant.clear()
		_inventory(player).add_bean(species)
		harvested.emit(species)
	else:
		return
	super(player)


func _inventory(player: Node3D) -> Inventory:
	return player.get_node("Inventory") as Inventory
