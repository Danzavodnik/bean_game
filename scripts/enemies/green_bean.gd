class_name GreenBean
extends StaticBody3D
## Green Bean-fienden. Står still. Spelarens örfil är slaget Punch.

signal died

@export var max_health: int = 10
@export var punch_damage: int = 2
@export var punch_reach: float = 2.2

var health: int = 0

var _was_slapping: bool = false

@onready var _model: Node3D = $Model


func _ready() -> void:
	health = max_health


func _process(_delta: float) -> void:
	if _punched():
		take_damage(punch_damage)


func take_damage(amount: int) -> void:
	if health <= 0:
		return
	health = maxi(health - amount, 0)
	if health == 0:
		died.emit()
		queue_free()
		return
	var tween := create_tween()
	for offset: float in [0.08, -0.06, 0.03, 0.0]:
		tween.tween_property(_model, "position:x", offset, 0.05)


## True den bildruta då ett slag börjar och fienden är i siktet och inom räckhåll.
func _punched() -> bool:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return false
	var hands := camera.get_node_or_null("Hands")
	var interactor := camera.get_node_or_null("Interactor") as RayCast3D
	if hands == null or interactor == null:
		return false
	var slapping: bool = hands.is_slapping()
	var started: bool = slapping and not _was_slapping
	_was_slapping = slapping
	return started and interactor.get_collider() == self \
			and camera.global_position.distance_to(interactor.get_collision_point()) <= punch_reach
