class_name ShedDoor
extends Interactable
## Skjuldörren. Noden sitter i gångjärnet och svänger runt Y.

@export var closed_angle: float = 0.0
@export var open_angle: float = 90.0
@export var degrees_per_second: float = 180.0
@export var starts_open: bool = false

var is_open: bool = false


func _ready() -> void:
	is_open = starts_open
	rotation_degrees.y = _target_angle()


func get_prompt(_player: Node3D) -> String:
	return "Stäng dörren" if is_open else "Öppna dörren"


func interact(player: Node3D) -> void:
	is_open = not is_open
	super(player)


func _physics_process(delta: float) -> void:
	rotation_degrees.y = move_toward(rotation_degrees.y, _target_angle(), degrees_per_second * delta)


func _target_angle() -> float:
	return open_angle if is_open else closed_angle
