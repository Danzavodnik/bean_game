extends Node3D
## Spelarens händer. Tomhänt: två nävar, och vänsterklick ger en örfil (ingen skada än).
## Med vattenkannan framme greppar båda händerna kannan och följer med när den rör sig.
## Med häcksaxen, en böna, fröpåsen, en odlingsruta eller material framme syns bara vänster näve; högerhanden ingår i föremålet.

@export var held_item: Node3D
## Verktyg som bara upptar högerhanden.
@export var one_hand_item: Node3D

## Grepp i kannans egna koordinater: höger om bakre handtaget, vänster under framsidan.
@export var right_grip: Vector3 = Vector3(0.0, -0.005, 0.195)
@export var left_grip: Vector3 = Vector3(-0.115, -0.065, -0.03)
## Armbågarna i kamerans koordinater. Underarmarna pekar mot dem.
@export var right_elbow: Vector3 = Vector3(0.55, -0.6, -0.25)
@export var left_elbow: Vector3 = Vector3(-0.2, -0.65, -0.3)

var _item_pivot: Node3D

@onready var _held_bean: Node3D = get_node_or_null("../HeldBean") as Node3D
@onready var _held_seeds: Node3D = get_node_or_null("../HeldSeeds") as Node3D
@onready var _held_plot: Node3D = get_node_or_null("../HeldPlot") as Node3D
@onready var _held_powder: Node3D = get_node_or_null("../HeldPowder") as Node3D

@onready var _bare: Node3D = $Bare
@onready var _hold: Node3D = $Hold
@onready var _hold_right: Node3D = $Hold/RightFist
@onready var _hold_left: Node3D = $Hold/LeftFist
@onready var _animation: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	if held_item == null:
		held_item = get_node_or_null("../WateringCan") as Node3D
	if held_item:
		_item_pivot = held_item.get_node_or_null("Pivot") as Node3D
		if _item_pivot == null:
			_item_pivot = held_item
		held_item.visibility_changed.connect(_refresh)
	if one_hand_item == null:
		one_hand_item = get_node_or_null("../Shears") as Node3D
	if one_hand_item:
		one_hand_item.visibility_changed.connect(_refresh)
	if _held_bean:
		_held_bean.visibility_changed.connect(_refresh)
	if _held_seeds:
		_held_seeds.visibility_changed.connect(_refresh)
	if _held_plot:
		_held_plot.visibility_changed.connect(_refresh)
	if _held_powder:
		_held_powder.visibility_changed.connect(_refresh)
	_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("use_tool") and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		slap()


func _process(_delta: float) -> void:
	if is_holding():
		_place(_hold_right, right_grip, right_elbow)
		_place(_hold_left, left_grip, left_elbow)


func is_holding() -> bool:
	return held_item != null and held_item.visible


func is_slapping() -> bool:
	return _animation.current_animation == &"slap"


func is_right_hand_busy() -> bool:
	for item: Node3D in [one_hand_item, _held_bean, _held_seeds, _held_plot, _held_powder]:
		if item != null and item.visible:
			return true
	return false


func slap() -> void:
	if is_holding() or is_right_hand_busy() or is_slapping():
		return
	_animation.play(&"slap")


func _refresh() -> void:
	_animation.play(&"RESET")
	_animation.advance(0.0)
	_bare.visible = not is_holding()
	_hold.visible = is_holding()
	$Bare/RightFist.visible = not is_right_hand_busy()


## Sätter näven vid greppet med underarmen vänd mot armbågen.
func _place(fist: Node3D, grip: Vector3, elbow: Vector3) -> void:
	var point: Vector3 = to_local(_item_pivot.to_global(grip))
	var back: Vector3 = (elbow - point).normalized()
	fist.transform = Transform3D(Basis.looking_at(-back, Vector3.UP), point + back * 0.035)
