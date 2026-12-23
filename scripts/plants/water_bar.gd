class_name WaterBar
extends Node3D
## Vågrät vattenmätare ovanför växtlådan. Det gula fältet är sweet spot.

const WIDTH: float = 1.2

@onready var _fill: MeshInstance3D = $Fill


## level: 0-100 procent. Stapeln växer från vänster.
func show_level(level: float) -> void:
	var part: float = clampf(level / 100.0, 0.0, 1.0)
	_fill.visible = part > 0.0
	_fill.scale.x = maxf(part, 0.001)
	_fill.position.x = -WIDTH / 2.0 + WIDTH * part / 2.0


## Vänd mätaren mot spelaren, men håll den vågrät.
func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera:
		rotation.y = camera.global_rotation.y
