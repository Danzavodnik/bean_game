class_name WateringCanPickup
extends Interactable
## Vattenkannan på hyllan. Gratis: titta på den och tryck E för att ta den.


func get_prompt(_player: Node3D) -> String:
	return "Take Watering Can"


func interact(player: Node3D) -> void:
	var can := player.get_node("Head/Camera/WateringCan") as WateringCan
	can.pick_up()
	super(player)
	queue_free()
