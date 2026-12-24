class_name LightningStrike
extends Node3D
## En gul cirkel på marken som fylls inifrån. När den är full slår blixten ner och skadar den som står i den.

## Så lång tid har spelaren på sig att gå därifrån.
@export var delay: float = 0.8
@export var radius: float = 0.9
@export var bolt_time: float = 0.18

var damage: int = 3

@onready var _circle: Node3D = $Circle
@onready var _fill: Node3D = $Fill
@onready var _bolt: Node3D = $Bolt
@onready var _sparks: CPUParticles3D = $Sparks


func _ready() -> void:
	_bolt.visible = false
	_circle.scale = Vector3(radius, 1.0, radius)
	_fill.scale = Vector3(0.05, 1.0, 0.05)
	var tween := create_tween()
	tween.tween_property(_fill, "scale", Vector3(radius, 1.0, radius), delay)
	tween.tween_callback(_hit)
	tween.tween_interval(bolt_time)
	tween.tween_callback(func() -> void:
		_bolt.visible = false
		_circle.visible = false
		_fill.visible = false)
	tween.tween_interval(_sparks.lifetime)
	tween.tween_callback(queue_free)


## Bönan dog eller striden började om innan blixten slog ner.
func cancel() -> void:
	queue_free()


func _hit() -> void:
	_bolt.visible = true
	_bolt.rotation.y = randf() * TAU
	_sparks.restart()
	var health := PlayerHealth.find(self)
	if health == null:
		return
	var offset: Vector3 = health.body().global_position - global_position
	if Vector2(offset.x, offset.z).length() <= radius and absf(offset.y) < 2.5:
		health.take_damage(damage)
