class_name WaterBubble
extends Node3D
## Stor vattenbubbla som flyger rakt fram. Spricker mot spelaren, mot väggar eller när den flugit för långt.

const PLAYER_RADIUS: float = 0.3

## Lite snabbare än spelarens gång (4), men den svänger inte.
@export var speed: float = 5.0
@export var max_distance: float = 11.0
@export var radius: float = 0.35

var damage: int = 3
var shooter: CollisionObject3D

var _direction: Vector3 = Vector3.ZERO
var _distance_left: float = 0.0
var _popped: bool = false
var _wobble: float = 0.0

@onready var _ball: Node3D = $Ball
@onready var _splash: CPUParticles3D = $Splash


func launch(from: Vector3, direction: Vector3) -> void:
	global_position = from
	_direction = direction
	_distance_left = max_distance


func _physics_process(delta: float) -> void:
	if _popped:
		return
	_wobble += delta * 9.0
	_ball.scale = Vector3(1.0 + sin(_wobble) * 0.08, 1.0 - sin(_wobble) * 0.08, 1.0 + cos(_wobble) * 0.08)
	var step: float = speed * delta
	if _hits_wall(step):
		pop()
		return
	global_position += _direction * step
	_distance_left -= step
	var health := PlayerHealth.find(self)
	if health and _touches(health.body()):
		pop()
		health.take_damage(damage)
	elif _distance_left <= 0.0:
		pop()


func pop() -> void:
	if _popped:
		return
	_popped = true
	_ball.visible = false
	_splash.restart()
	create_tween().tween_callback(queue_free).set_delay(_splash.lifetime + 0.1)


func _touches(body: CharacterBody3D) -> bool:
	var offset: Vector3 = body.global_position - global_position
	var beside: float = Vector2(offset.x, offset.z).length()
	return beside <= radius + PLAYER_RADIUS and offset.y < radius and offset.y > -1.8 - radius


func _hits_wall(step: float) -> bool:
	var skip: Array[RID] = []
	if is_instance_valid(shooter):
		skip.append(shooter.get_rid())
	var health := PlayerHealth.find(self)
	if health:
		skip.append(health.body().get_rid())
	var query := PhysicsRayQueryParameters3D.create(
			global_position, global_position + _direction * (step + radius), 1, skip)
	return not get_world_3d().direct_space_state.intersect_ray(query).is_empty()
