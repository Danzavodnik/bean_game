class_name Shears
extends Node3D
## Häcksaxen i höger hand. 2 tar fram och lägger undan den, vänsterklick klipper.
## Köpet sköts av butiken; här kontrolleras bara om spelaren äger saxen. Klippet gör ingen skada än.

## Verktygets id i data/shop/hedge_shears.tres.
const TOOL_ID: StringName = &"hedge_shears"

## Kryssa i för att prova saxen utan att ha köpt den.
@export var test_without_buying: bool = false

@onready var _animation: AnimationPlayer = $AnimationPlayer
@onready var _other_item: Node3D = get_node_or_null("../WateringCan") as Node3D


func _ready() -> void:
	visible = false
	if _other_item:
		_other_item.visibility_changed.connect(_on_other_item_changed)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("equip_shears") and is_owned():
		set_equipped(not visible)
	elif event.is_action_pressed("use_tool") and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		snip()


func is_owned() -> bool:
	if test_without_buying:
		return true
	var inventory := owner.get_node_or_null("Inventory") as Inventory
	return inventory != null and inventory.has_tool(TOOL_ID)


func set_equipped(equipped: bool) -> void:
	# Bara en sak i händerna åt gången.
	if equipped and _other_item and _other_item.visible:
		(_other_item as WateringCan).set_equipped(false)
	_animation.play(&"idle")
	visible = equipped


func is_snipping() -> bool:
	return _animation.current_animation == &"snip"


func snip() -> void:
	if not visible or is_snipping():
		return
	_animation.play(&"snip")
	_animation.queue(&"idle")


func _on_other_item_changed() -> void:
	if _other_item.visible and visible:
		set_equipped(false)
