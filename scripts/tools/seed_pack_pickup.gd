class_name SeedPackPickup
extends Interactable
## Fröpåsen på hyllan i skjulet. Gratis. En ny ligger här när den förra är tom.

@onready var _shape: CollisionShape3D = $Shape


func get_prompt(player: Node3D) -> String:
	return "Take Green Bean Seeds" if can_press(player) else "Inventory full"


func can_press(player: Node3D) -> bool:
	return (player.get_node("Inventory") as Inventory).has_free_slot()


func interact(player: Node3D) -> void:
	var seeds := HeldSeeds.of(player)
	if seeds == null or not can_press(player) or not seeds.pick_up():
		return
	_set_on_shelf(false)
	seeds.emptied.connect(_set_on_shelf.bind(true), CONNECT_ONE_SHOT)
	super(player)


func _set_on_shelf(on_shelf: bool) -> void:
	visible = on_shelf
	_shape.set_deferred("disabled", not on_shelf)
