class_name WateringCan
extends Node3D
## Vattenkannan i spelarens hand. Häller bara visuellt; den påverkar inte jord eller frön än.

## True när spelaren har tagit kannan från hyllan.
var owned: bool = false

@onready var _animation: AnimationPlayer = $AnimationPlayer
@onready var _water: CPUParticles3D = $Pivot/Water


func _ready() -> void:
	_water.emitting = false
	_animation.play(&"idle")


func _unhandled_input(event: InputEvent) -> void:
	if not owned:
		return
	if event.is_action_pressed("equip_watering_can"):
		set_equipped(not visible)
	elif event.is_action_pressed("use_tool") and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		pour()


func pick_up() -> void:
	owned = true
	set_equipped(true)


func set_equipped(equipped: bool) -> void:
	visible = equipped
	_water.emitting = false
	_animation.play(&"idle")


func is_pouring() -> bool:
	return _animation.current_animation == &"pour"


func pour() -> void:
	if not visible or is_pouring():
		return
	_animation.play(&"pour")
	_animation.queue(&"idle")
