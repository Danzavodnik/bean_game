class_name MudBall
extends MeshInstance3D
## En lerklump som flyger i en båge och säger till när den landar.

const MUD: Material = preload("res://materials/pal_soil.tres")
const ARC_HEIGHT: float = 2.2

var _from: Vector3
var _to: Vector3


func _init() -> void:
	var ball := SphereMesh.new()
	ball.radius = 0.2
	ball.height = 0.36
	ball.radial_segments = 8
	ball.rings = 4
	ball.material = MUD
	mesh = ball


func fly(from: Vector3, to: Vector3, seconds: float, on_landed: Callable) -> void:
	_from = from
	_to = to
	global_position = from
	var tween := create_tween()
	tween.tween_method(_move, 0.0, 1.0, seconds)
	tween.tween_callback(on_landed)
	tween.tween_callback(queue_free)


func _move(t: float) -> void:
	global_position = _from.lerp(_to, t) + Vector3.UP * ARC_HEIGHT * 4.0 * t * (1.0 - t)
	rotation = Vector3(t * 9.0, t * 5.0, 0.0)
