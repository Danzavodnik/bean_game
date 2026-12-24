class_name BeanEnemy
extends CharacterBody3D
## Det som alla bönfiender delar: hoppar ur plantan, får ben, jagar spelaren, tar stryk och dör.
## Varje sort ärver och fyller i _start_attack, _attack och _stop_attack.
## Spelarens örfil är slaget Punch.

signal died
## Benen är färdiga och striden kan börja.
signal activated

enum State { JUMPING, GROWING, FIGHTING, ATTACKING, DYING }

## Hur högt kroppen lyfts när benen är utvuxna.
const LEG_HEIGHT: float = 0.3
const SIZE: float = 0.5
const HIT_FLASH: Material = preload("res://scenes/enemies/hit_flash.tres")

@export var max_health: int = 10
@export var punch_damage: int = 2
@export var punch_reach: float = 3.0
## Hur långt från siktets mitt bönan får vara.
@export var punch_width: float = 0.45
@export var knockback_speed: float = 3.0

@export_group("Hopp")
@export var jump_time: float = 1.1
@export var jump_height: float = 3.5

@export_group("Strid")
@export var attack_damage: int = 1
@export var attack_cooldown: float = 1.2
## Anfaller när spelaren är så här nära.
@export var attack_range: float = 3.5
## Går inte närmare än så här medan den väntar på nästa anfall.
@export var stop_range: float = 2.5
@export var walk_speed: float = 2.4
## Jagar bara spelaren så här nära landningsplatsen; annars går den hem.
@export var chase_range: float = 9.0
@export var gravity: float = 20.0

var state: State = State.JUMPING
var health: int = 0
var home: Vector3

var _slap_has_hit: bool = false
var _jump_from: Vector3
var _jump_progress: float = 0.0
var _cooldown_left: float = 0.0
var _walk_phase: float = 0.0
var _pose_tween: Tween
var _hurt_tween: Tween
var _knockback: Vector3 = Vector3.ZERO
## Ben, och armar om sorten har några. Växer ut efter landningen.
var _limbs: Array[Node3D] = []

@onready var _shape: CollisionShape3D = $Shape
@onready var _size: Node3D = $Size
@onready var _model: Node3D = $Size/Model
@onready var _glow: MeshInstance3D = $Size/Glow
@onready var _torso: Node3D = $Size/Model/Torso
@onready var _body: MeshInstance3D = $Size/Model/Torso/Body
@onready var _legs: Array[Node3D] = [$Size/Model/Torso/LegLeft, $Size/Model/Torso/LegRight]
@onready var _dust: CPUParticles3D = $Dust


func _ready() -> void:
	health = max_health
	_limbs.append_array(_legs)
	for limb: Node3D in _limbs:
		limb.visible = false


# --- Fylls i av varje sort ---

## Börjar ett anfall. Ska sätta state till ATTACKING.
func _start_attack() -> void:
	pass


## Varje fysiksteg under anfallet. Bestämmer velocity.x och velocity.z.
func _attack(_delta: float) -> void:
	velocity.x = 0.0
	velocity.z = 0.0


## Efter att bönan har flyttats under anfallet.
func _after_attack_move() -> void:
	pass


## Stänger av anfallets effekter när det avbryts.
func _stop_attack() -> void:
	pass


func _can_be_hurt() -> bool:
	return true


func _takes_knockback() -> bool:
	return true


## Spelaren slog när bönan inte kan skadas.
func _on_blocked_punch() -> void:
	pass


# --- Hoppet ur plantan ---

## Hoppar från plantan i en båge till landningsplatsen.
func jump_to(from: Vector3, landing: Vector3) -> void:
	_jump_from = from
	home = landing
	global_position = from
	_face(landing - from, 1.0)
	_model.scale = Vector3.ONE * 0.2
	_shape.disabled = true
	state = State.JUMPING


func _fly(delta: float) -> void:
	_jump_progress = minf(_jump_progress + delta / jump_time, 1.0)
	var t: float = _jump_progress
	global_position = _jump_from.lerp(home, t) + Vector3.UP * jump_height * 4.0 * t * (1.0 - t)
	# Växer till full storlek på vägen upp och är utsträckt när farten är som högst.
	var size: float = lerpf(0.2, 1.0, smoothstep(0.0, 0.35, t))
	var stretch: float = 0.18 * absf(1.0 - 2.0 * t)
	_model.scale = Vector3(1.0 - stretch * 0.5, 1.0 + stretch, 1.0 - stretch * 0.5) * size
	if t >= 1.0:
		_land()


func _land() -> void:
	state = State.GROWING
	velocity = Vector3.ZERO
	_shape.disabled = false
	_dust.restart()
	_pose_tween = create_tween()
	_pose_tween.tween_property(_model, "scale", Vector3(1.3, 0.6, 1.3), 0.08).set_ease(Tween.EASE_OUT)
	_pose_tween.tween_property(_model, "scale", Vector3.ONE, 0.35) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_pose_tween.tween_interval(0.15)
	_pose_tween.tween_callback(_grow_limbs)


func _grow_limbs() -> void:
	for limb: Node3D in _limbs:
		limb.scale = Vector3.ONE * 0.05
		limb.visible = true
	_kill_pose_tween()
	_pose_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_pose_tween.tween_property(_torso, "position:y", LEG_HEIGHT, 0.55)
	for limb: Node3D in _limbs:
		_pose_tween.parallel().tween_property(limb, "scale", Vector3.ONE, 0.55)
	_pose_tween.tween_callback(_activate)


func _activate() -> void:
	state = State.FIGHTING
	_cooldown_left = 0.4
	activated.emit()


# --- Striden ---

func _process(_delta: float) -> void:
	if state == State.JUMPING or not _punched():
		return
	if _can_be_hurt():
		take_damage(punch_damage)
	else:
		_on_blocked_punch()


func _physics_process(delta: float) -> void:
	if state == State.JUMPING:
		_fly(delta)
		return
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)
	velocity.y -= gravity * delta
	if state == State.ATTACKING:
		_attack(delta)
	else:
		velocity.x = 0.0
		velocity.z = 0.0
		if state == State.FIGHTING:
			_chase(delta)
	_knockback = _knockback.move_toward(Vector3.ZERO, 12.0 * delta)
	if _takes_knockback():
		velocity.x += _knockback.x
		velocity.z += _knockback.z
	move_and_slide()
	if state == State.ATTACKING:
		_after_attack_move()


func _chase(delta: float) -> void:
	var player_health := PlayerHealth.find(self)
	if player_health == null:
		_animate_walk(delta, false)
		return
	var player_position: Vector3 = player_health.body().global_position
	var chasing: bool = _flat(player_position - home).length() <= chase_range
	var to_target: Vector3 = _flat((player_position if chasing else home) - global_position)
	var stop_distance: float = stop_range if chasing else 0.2
	var walking: bool = to_target.length() > stop_distance
	if walking or chasing:
		_face(to_target, 10.0 * delta)
	if walking:
		var direction: Vector3 = to_target.normalized()
		velocity.x = direction.x * walk_speed
		velocity.z = direction.z * walk_speed
		if to_target.length() > 1.0:
			_hop_over_edge()
	_animate_walk(delta, walking)
	if chasing and _cooldown_left <= 0.0 and to_target.length() <= attack_range and is_on_floor():
		_start_attack()


## Ett litet skutt över växtlådans kant.
func _hop_over_edge() -> void:
	if is_on_wall() and is_on_floor():
		velocity.y = 4.0


func _finish_attack() -> void:
	_cooldown_left = attack_cooldown
	state = State.FIGHTING


## Tillbaka till landningsplatsen med full hälsa, t.ex. när spelaren har förlorat.
func reset_fight() -> void:
	if state == State.DYING:
		return
	health = max_health
	_cooldown_left = attack_cooldown
	if state == State.JUMPING or state == State.GROWING:
		return
	_kill_pose_tween()
	_stop_attack()
	_rest_pose()
	global_position = home
	velocity = Vector3.ZERO
	state = State.FIGHTING


func take_damage(amount: int) -> void:
	if health <= 0:
		return
	health = maxi(health - amount, 0)
	_flash()
	if health == 0:
		_die()
		return
	var away: Vector3 = _flat(global_position - get_viewport().get_camera_3d().global_position) \
			if get_viewport().get_camera_3d() else Vector3.ZERO
	_knockback = away.normalized() * knockback_speed
	if _hurt_tween:
		_hurt_tween.kill()
	_hurt_tween = create_tween()
	_hurt_tween.tween_property(_size, "scale", Vector3(0.68, 0.36, 0.68), 0.06)
	_hurt_tween.tween_property(_size, "scale", Vector3.ONE * SIZE, 0.25) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Blinkar vitt så att det syns att slaget tog.
func _flash() -> void:
	_body.material_overlay = HIT_FLASH
	create_tween().tween_callback(func() -> void: _body.material_overlay = null).set_delay(0.12)


## Sträcker på sig, krymper bort och tappar sedan bönan.
func _die() -> void:
	state = State.DYING
	velocity = Vector3.ZERO
	_glow.visible = false
	_kill_pose_tween()
	_stop_attack()
	if _hurt_tween:
		_hurt_tween.kill()
	_dust.restart()
	_hurt_tween = create_tween()
	_hurt_tween.tween_property(_size, "scale", Vector3(0.4, 0.75, 0.4), 0.1)
	_hurt_tween.tween_property(_size, "scale", Vector3.ONE * 0.02, 0.2).set_ease(Tween.EASE_IN)
	_hurt_tween.tween_callback(func() -> void:
		died.emit()
		queue_free())


## True en gång per slag, om bönan är nära siktet och inom räckhåll någon gång under slaget.
## Hela kroppens höjd räknas. Marginalen behövs för att bönan är liten och rör sig snabbt.
func _punched() -> bool:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return false
	var hands := camera.get_node_or_null("Hands")
	if hands == null or not hands.is_slapping():
		_slap_has_hit = false
		return false
	if _slap_has_hit:
		return false
	var capsule := _shape.shape as CapsuleShape3D
	var half: Vector3 = Vector3.UP * (capsule.height * 0.5 - capsule.radius)
	var from: Vector3 = camera.global_position
	var points: PackedVector3Array = Geometry3D.get_closest_points_between_segments(
			from, from - camera.global_basis.z * punch_reach,
			_shape.global_position - half, _shape.global_position + half)
	if points[0].distance_to(points[1]) <= punch_width and points[1].distance_to(from) <= punch_reach:
		_slap_has_hit = true
		return true
	return false


# --- Hjälpfunktioner ---

func _face_player(delta: float) -> void:
	var player_health := PlayerHealth.find(self)
	if player_health:
		_face(player_health.body().global_position - global_position, 10.0 * delta)


func _animate_walk(delta: float, walking: bool) -> void:
	var swing: float = 0.0
	if walking:
		_walk_phase += delta * 11.0
		swing = sin(_walk_phase) * 0.7
	var blend: float = minf(12.0 * delta, 1.0)
	_legs[0].rotation.x = lerpf(_legs[0].rotation.x, swing, blend)
	_legs[1].rotation.x = lerpf(_legs[1].rotation.x, -swing, blend)
	_torso.position.y = lerpf(_torso.position.y, LEG_HEIGHT + absf(swing) * 0.05, blend)


func _rest_pose() -> void:
	_model.scale = Vector3.ONE
	_model.rotation = Vector3.ZERO
	_glow.visible = false
	_torso.rotation = Vector3.ZERO
	_torso.position.y = LEG_HEIGHT
	for leg: Node3D in _legs:
		leg.rotation = Vector3.ZERO


func _kill_pose_tween() -> void:
	if _pose_tween:
		_pose_tween.kill()


func _face(direction: Vector3, weight: float) -> void:
	if _flat(direction).length() > 0.01:
		rotation.y = lerp_angle(rotation.y, atan2(direction.x, direction.z), minf(weight, 1.0))


func _flat(vector: Vector3) -> Vector3:
	return Vector3(vector.x, 0.0, vector.z)
