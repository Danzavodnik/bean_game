class_name Drone
extends Node3D
## Flyger in från himlen, sänker sig över en plats, gör sitt ärende och flyger bort igen.

signal arrived
signal gone

enum Cargo { NONE, CRATE, PLANTBOX }

const SKY_OFFSET: Vector3 = Vector3(26, 16, 12)
const HOVER_HEIGHT: float = 5.0

@export var fly_time: float = 3.0
@export var lower_time: float = 1.4
@export var wait_time: float = 0.6

@onready var _rotors: Array[Node3D] = [$RotorA, $RotorB, $RotorC, $RotorD]
@onready var _crate: Node3D = $Crate
@onready var _plantbox: Node3D = $Plantbox


func _ready() -> void:
	visible = false


func _process(delta: float) -> void:
	if visible:
		for rotor: Node3D in _rotors:
			rotor.rotation.y += 40.0 * delta


## Byter last när den är framme, t.ex. låda in och inget ut vid en leverans.
func fly_job(target: Vector3, cargo_in: Cargo, cargo_out: Cargo) -> void:
	visible = true
	_show_cargo(cargo_in)
	global_position = target + SKY_OFFSET
	var above: Vector3 = target + Vector3.UP * HOVER_HEIGHT
	_face(above - global_position)
	var tween := create_tween().set_trans(Tween.TRANS_SINE)
	tween.tween_property(self, "global_position", above, fly_time).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "global_position", target, lower_time).set_ease(Tween.EASE_IN_OUT)
	tween.tween_callback(func() -> void:
		_show_cargo(cargo_out)
		arrived.emit())
	tween.tween_interval(wait_time)
	tween.tween_property(self, "global_position", above, lower_time).set_ease(Tween.EASE_IN_OUT)
	tween.tween_callback(func() -> void: _face(SKY_OFFSET))
	tween.tween_property(self, "global_position", target + SKY_OFFSET, fly_time).set_ease(Tween.EASE_IN)
	tween.tween_callback(func() -> void:
		visible = false
		gone.emit())


func _show_cargo(cargo: Cargo) -> void:
	_crate.visible = cargo == Cargo.CRATE
	_plantbox.visible = cargo == Cargo.PLANTBOX


func _face(direction: Vector3) -> void:
	rotation.y = atan2(direction.x, direction.z)
