class_name WateringCanPickup
extends Interactable
## Vattenkannan på hyllan eller på marken. Gratis: titta på den och tryck E för att ta den.


func get_prompt(_player: Node3D) -> String:
	return "Take Watering Can"


func interact(player: Node3D) -> void:
	var can := player.get_node("Head/Camera/WateringCan") as WateringCan
	can.pick_up()
	super(player)
	# En slängd kanna har en fysikkropp som förälder; ta bort hela den.
	if get_parent() is RigidBody3D:
		get_parent().queue_free()
	else:
		queue_free()
