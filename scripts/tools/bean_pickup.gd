class_name BeanPickup
extends Interactable
## Gör en tappad böna möjlig att ta upp med E. Läggs på bönan av BeanCollector.

var species: BeanSpecies = BeanCatalog.JUMPING
var quality: PlantCare.Quality = PlantCare.Quality.NORMAL


func get_prompt(player: Node3D) -> String:
	return "Take %s (%s)" % [species.display_name, PlantCare.NAMES[quality]] if can_press(player) else "Inventory full"


func can_press(player: Node3D) -> bool:
	return (player.get_node("Inventory") as Inventory).stack_slot(BeanCollector.bean_id(species, quality)) >= 0


func interact(player: Node3D) -> void:
	if not can_press(player):
		return
	(player.get_node("BeanCollector") as BeanCollector).take(species, quality)
	super(player)
	get_parent().queue_free()
