class_name DragonTongueBean
extends JumpingBean
## Dragon Tongue Bean (lava): hoppar som Jumping Bean, men lämnar eld under hela hoppet
## och en brinnande pöl där den landar.

@export var trail_spacing: float = 0.35
@export var trail_radius: float = 0.35
@export var trail_seconds: float = 1.0
@export var pool_radius: float = 0.95
@export var pool_seconds: float = 3.0

var _last_fire: Vector3

@onready var _effect: CPUParticles3D = $Effect


func _activate() -> void:
	super()
	_effect.emitting = true


func _start_leap() -> void:
	_last_fire = global_position
	super()


func _after_attack_move() -> void:
	super()
	if phase == Phase.LEAPING and _flat(global_position - _last_fire).length() >= trail_spacing:
		_last_fire = global_position
		GroundHazard.spawn(self, GroundHazard.Kind.FIRE, global_position, trail_radius, trail_seconds)


func _land_leap() -> void:
	super()
	GroundHazard.spawn(self, GroundHazard.Kind.FIRE, global_position, pool_radius, pool_seconds)


func _stop_attack() -> void:
	super()
	_effect.emitting = state != State.DYING
	GroundHazard.clear_from(self)
