class_name PlayerInteractor
extends RayCast3D
## Hittar det Interactable spelaren tittar på och kör interact() när spelaren trycker E.

## Tom sträng betyder att prompten ska gömmas. pressable = visa tangenten.
signal prompt_changed(prompt: String, pressable: bool)

@export var player: CharacterBody3D

var current_prompt: String = ""
var current_pressable: bool = true
var _target: Interactable


func _ready() -> void:
	if player == null:
		player = owner as CharacterBody3D
	if player:
		add_exception(player)


func _physics_process(_delta: float) -> void:
	_target = get_collider() as Interactable
	if _target and not _target.can_interact(player):
		_target = null
	var prompt: String = _target.get_prompt(player) if _target else ""
	var pressable: bool = _target.can_press(player) if _target else false
	if prompt != current_prompt or pressable != current_pressable:
		current_prompt = prompt
		current_pressable = pressable
		prompt_changed.emit(prompt, pressable)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and _target:
		_target.interact(player)
