class_name PlayerBurning
extends Node
## "On fire": 1 skada i sekunden. Varje ny träff lägger på 2 sekunder, högst 3 träffar samtidigt.

signal changed(stacks: int, seconds_left: int)

@export var damage_per_second: int = 1
@export var seconds_per_stack: int = 2
@export var max_stacks: int = 3

## Så många gånger till elden skadar, en gång i sekunden.
var seconds_left: int = 0

var _next_tick: float = 0.0

@onready var _health: PlayerHealth = $"../Health"


func _ready() -> void:
	_health.respawned.connect(put_out)


func add_stack() -> void:
	if seconds_left == 0:
		_next_tick = 1.0
	seconds_left = mini(seconds_left + seconds_per_stack, seconds_per_stack * max_stacks)
	changed.emit(stacks(), seconds_left)


func stacks() -> int:
	return ceili(float(seconds_left) / seconds_per_stack)


func put_out() -> void:
	seconds_left = 0
	changed.emit(0, 0)


func _physics_process(delta: float) -> void:
	if seconds_left == 0:
		return
	_next_tick -= delta
	if _next_tick > 0.0:
		return
	_next_tick += 1.0
	seconds_left -= 1
	changed.emit(stacks(), seconds_left)
	_health.take_damage(damage_per_second)
