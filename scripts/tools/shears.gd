class_name Shears
extends Node3D
## Häcksaxen i höger hand. Väljs i snabbfältet (Equipment), vänsterklick klipper.
## Köpet sköts av butiken; här kontrolleras bara om spelaren äger saxen. Klippet gör ingen skada än.

## Verktygets id i data/shop/hedge_shears.tres.
const TOOL_ID: StringName = &"hedge_shears"

## Kryssa i för att prova saxen utan att ha köpt den.
@export var test_without_buying: bool = false

@onready var _animation: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	visible = false
	if test_without_buying:
		_add_for_test.call_deferred()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("use_tool") and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		snip()


func set_equipped(equipped: bool) -> void:
	_animation.play(&"idle")
	visible = equipped


func is_snipping() -> bool:
	return _animation.current_animation == &"snip"


func snip() -> void:
	if not visible or is_snipping():
		return
	_animation.play(&"snip")
	_animation.queue(&"idle")


func _add_for_test() -> void:
	(owner.get_node("Inventory") as Inventory).add_tool(TOOL_ID)
