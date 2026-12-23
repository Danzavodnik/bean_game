class_name PlantAttack
extends Node3D
## Plantans attack: trycker ihop sig, laddar, kastar sig mot spelaren och far tillbaka till sin plats.
## Noden flyttas och vrids, medan barnet Visual trycks ihop, så att plantan alltid hittar hem.

enum State { INACTIVE, WAITING, CHARGING, LAUNCHING, RETURNING }

## Träffytans mitt, längs plantan från roten.
const HIT_HEIGHT: float = 0.8

@export var damage: int = 1
@export var cooldown: float = 3.0
@export var attack_range: float = 4.5
@export var launch_speed: float = 10.0
@export var hit_radius: float = 0.3

var state: State = State.INACTIVE

var _wait_left: float = 0.0
var _direction: Vector3
var _distance_left: float = 0.0
var _tween: Tween

@onready var _visual: Node3D = $Visual
@onready var _glow: MeshInstance3D = $Glow
@onready var _trail: CPUParticles3D = $Trail


func _ready() -> void:
	stop()


func start() -> void:
	stop()
	state = State.WAITING
	_wait_left = cooldown * 0.5


## Avbryter allt och ställer plantan på sin plats.
func stop() -> void:
	if _tween:
		_tween.kill()
	state = State.INACTIVE
	transform = Transform3D.IDENTITY
	_visual.scale = Vector3.ONE
	_glow.visible = false
	_trail.emitting = false


func _physics_process(delta: float) -> void:
	match state:
		State.WAITING:
			_wait_left -= delta
			if _wait_left <= 0.0 and _player_in_range():
				_charge()
		State.LAUNCHING:
			_fly(delta)


func _player_in_range() -> bool:
	var health := PlayerHealth.find(self)
	return health != null and health.body().global_position.distance_to(global_position) <= attack_range


func _charge() -> void:
	state = State.CHARGING
	_glow.visible = true
	_glow.scale = Vector3.ONE * 0.1
	_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_visual, "scale", Vector3(1.35, 0.5, 1.35), 0.22)
	# En kort darrning medan energin byggs upp.
	_tween.tween_property(_glow, "scale", Vector3.ONE, 0.3)
	_tween.parallel().tween_property(_visual, "scale", Vector3(1.45, 0.42, 1.45), 0.3) \
			.set_trans(Tween.TRANS_ELASTIC)
	_tween.tween_callback(_launch)


func _launch() -> void:
	_glow.visible = false
	var health := PlayerHealth.find(self)
	if health == null:
		_return_home()
		return
	var chest: Vector3 = health.body().global_position + Vector3.UP * 0.9
	var offset: Vector3 = chest - global_position
	_direction = offset.normalized()
	_distance_left = clampf(offset.length() - HIT_HEIGHT + 0.5, 0.4, attack_range)
	# Plantans topp pekar dit den flyger.
	global_basis = Basis(Quaternion(Vector3.UP, _direction))
	_visual.scale = Vector3(0.8, 1.2, 0.8)
	_trail.emitting = true
	state = State.LAUNCHING


func _fly(delta: float) -> void:
	var step: float = minf(launch_speed * delta, _distance_left)
	global_position += _direction * step
	_distance_left -= step
	var health := _touched_player()
	if health:
		health.take_damage(damage)
	# En träff avslutar alltid kastet, så samma kast kan inte skada två gånger.
	# Spelaren kan ha dött av träffen, och då har stop() eller start() redan kört.
	if state == State.LAUNCHING and (health or _distance_left <= 0.0):
		_return_home()


func _touched_player() -> PlayerHealth:
	var sphere := SphereShape3D.new()
	sphere.radius = hit_radius
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = sphere
	query.transform = Transform3D(Basis.IDENTITY, global_position + _direction * HIT_HEIGHT)
	var health := PlayerHealth.find(self)
	if health:
		for hit: Dictionary in get_world_3d().direct_space_state.intersect_shape(query):
			if hit.collider == health.body():
				return health
	return null


## Tillbaka i en låg båge, och sedan en liten studs på plats.
func _return_home() -> void:
	state = State.RETURNING
	_trail.emitting = false
	var from: Vector3 = position
	var turned: Quaternion = basis.get_rotation_quaternion()
	_tween = create_tween()
	_tween.tween_method(_move_home.bind(from, turned), 0.0, 1.0, 0.5) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_property(_visual, "scale", Vector3(1.2, 0.75, 1.2), 0.08)
	_tween.tween_property(_visual, "scale", Vector3.ONE, 0.3) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.tween_callback(_wait_again)


func _move_home(t: float, from: Vector3, turned: Quaternion) -> void:
	var arc: Vector3 = Vector3.UP * 0.5 * 4.0 * t * (1.0 - t)
	transform = Transform3D(Basis(turned.slerp(Quaternion.IDENTITY, t)), from.lerp(Vector3.ZERO, t) + arc)


func _wait_again() -> void:
	transform = Transform3D.IDENTITY
	state = State.WAITING
	_wait_left = cooldown
