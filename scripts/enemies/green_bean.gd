class_name GreenBean
extends CharacterBody3D
## Green Bean-fienden: hoppar ur plantan, får ben, hukar sig, laddar och kastar sig i en båge mot spelaren.
## Spelarens örfil är slaget Punch.

signal died
## Benen är färdiga och striden kan börja.
signal activated

enum State { JUMPING, GROWING, FIGHTING, CHARGING, LEAPING, LANDING, DYING }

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
## Hukar sig och hoppar när spelaren är så här nära.
@export var leap_range: float = 3.5
## Går inte närmare än så här medan den väntar på nästa hopp.
@export var stop_range: float = 2.5
## Tid i luften; bestämmer också hur hög bågen blir.
@export var leap_time: float = 0.65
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
## Ett hopp kan bara träffa en gång.
var _leap_has_hit: bool = false
var _walk_phase: float = 0.0
var _pose_tween: Tween
var _hurt_tween: Tween
var _knockback: Vector3 = Vector3.ZERO

@onready var _shape: CollisionShape3D = $Shape
@onready var _size: Node3D = $Size
@onready var _body: MeshInstance3D = $Size/Model/Torso/Body
@onready var _model: Node3D = $Size/Model
@onready var _glow: MeshInstance3D = $Size/Glow
@onready var _torso: Node3D = $Size/Model/Torso
@onready var _legs: Array[Node3D] = [$Size/Model/Torso/LegLeft, $Size/Model/Torso/LegRight]
@onready var _dust: CPUParticles3D = $Dust


func _ready() -> void:
	health = max_health
	for leg: Node3D in _legs:
		leg.visible = false


## Hoppar från plantan i en båge till landningsplatsen.
func jump_to(from: Vector3, landing: Vector3) -> void:
	_jump_from = from
	home = landing
	global_position = from
	_face(landing - from, 1.0)
	_model.scale = Vector3.ONE * 0.2
	_shape.disabled = true
	state = State.JUMPING


func _process(_delta: float) -> void:
	if state != State.JUMPING and _punched():
		take_damage(punch_damage)


func _physics_process(delta: float) -> void:
	if state == State.JUMPING:
		_fly(delta)
		return
	_cooldown_left = maxf(_cooldown_left - delta, 0.0)
	velocity.y -= gravity * delta
	if state == State.LEAPING:
		_leap()
		return
	velocity.x = 0.0
	velocity.z = 0.0
	if state == State.FIGHTING:
		_chase(delta)
	elif state == State.CHARGING:
		_face_player(delta)
	_knockback = _knockback.move_toward(Vector3.ZERO, 12.0 * delta)
	velocity.x += _knockback.x
	velocity.z += _knockback.z
	move_and_slide()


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
	if _hurt_tween:
		_hurt_tween.kill()
	_dust.restart()
	_hurt_tween = create_tween()
	_hurt_tween.tween_property(_size, "scale", Vector3(0.4, 0.75, 0.4), 0.1)
	_hurt_tween.tween_property(_size, "scale", Vector3.ONE * 0.02, 0.2).set_ease(Tween.EASE_IN)
	_hurt_tween.tween_callback(func() -> void:
		died.emit()
		queue_free())


## Tillbaka till landningsplatsen med full hälsa, t.ex. när spelaren har förlorat.
func reset_fight() -> void:
	if state == State.DYING:
		return
	health = max_health
	_cooldown_left = attack_cooldown
	if state == State.JUMPING or state == State.GROWING:
		return
	_kill_pose_tween()
	_rest_pose()
	global_position = home
	velocity = Vector3.ZERO
	state = State.FIGHTING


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
	_pose_tween.tween_callback(_grow_legs)


func _grow_legs() -> void:
	for leg: Node3D in _legs:
		leg.scale = Vector3.ONE * 0.05
		leg.visible = true
	_kill_pose_tween()
	_pose_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_pose_tween.tween_property(_torso, "position:y", LEG_HEIGHT, 0.55)
	for leg: Node3D in _legs:
		_pose_tween.parallel().tween_property(leg, "scale", Vector3.ONE, 0.55)
	_pose_tween.tween_callback(_activate)


func _activate() -> void:
	state = State.FIGHTING
	_cooldown_left = 0.4
	activated.emit()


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
		# Ett litet skutt över växtlådans kant.
		if is_on_wall() and is_on_floor() and to_target.length() > 1.0:
			velocity.y = 4.0
	_animate_walk(delta, walking)
	if chasing and _cooldown_left <= 0.0 and to_target.length() <= leap_range and is_on_floor():
		_charge()


## Hukar sig och laddar, och hoppar sedan. Vänder sig mot spelaren hela tiden.
func _charge() -> void:
	state = State.CHARGING
	_kill_pose_tween()
	_rest_pose()
	_glow.visible = true
	_glow.scale = Vector3.ONE * 0.1
	_pose_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_pose_tween.tween_property(_model, "scale", Vector3(1.25, 0.6, 1.25), 0.25)
	_pose_tween.tween_property(_glow, "scale", Vector3.ONE, 0.35)
	_pose_tween.parallel().tween_property(_model, "scale", Vector3(1.35, 0.48, 1.35), 0.35) \
			.set_trans(Tween.TRANS_ELASTIC)
	_pose_tween.tween_callback(_start_leap)


## Kastbana mot platsen där spelaren står nu, så att hoppet går att ducka undan.
func _start_leap() -> void:
	_glow.visible = false
	var player_health := PlayerHealth.find(self)
	if player_health == null:
		_land_leap()
		return
	var to_player: Vector3 = _flat(player_health.body().global_position - global_position)
	_face(to_player, 1.0)
	velocity = to_player / leap_time
	velocity.y = gravity * leap_time / 2.0
	_leap_has_hit = false
	state = State.LEAPING
	_dust.restart()
	_pose_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_pose_tween.tween_property(_model, "scale", Vector3(0.88, 1.2, 0.88), 0.1)
	_pose_tween.parallel().tween_property(_model, "rotation:x", 0.45, 0.2)
	for leg: Node3D in _legs:
		_pose_tween.parallel().tween_property(leg, "rotation:x", 0.8, 0.2)


func _leap() -> void:
	move_and_slide()
	if not _leap_has_hit:
		_hit_player_in_leap()
	if is_on_floor() and velocity.y <= 0.0:
		_land_leap()


## Krocken ger skada en gång per hopp, och bönan studsar tillbaka.
func _hit_player_in_leap() -> void:
	var player_health := PlayerHealth.find(self)
	if player_health == null:
		return
	for i: int in get_slide_collision_count():
		if get_slide_collision(i).get_collider() == player_health.body():
			_leap_has_hit = true
			velocity = global_basis.z * -2.5 + Vector3.UP * 3.0
			player_health.take_damage(attack_damage)
			return


func _land_leap() -> void:
	state = State.LANDING
	velocity = Vector3.ZERO
	_dust.restart()
	_kill_pose_tween()
	_pose_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_pose_tween.tween_property(_model, "scale", Vector3(1.25, 0.65, 1.25), 0.08)
	_pose_tween.parallel().tween_property(_model, "rotation:x", 0.0, 0.08)
	for leg: Node3D in _legs:
		_pose_tween.parallel().tween_property(leg, "rotation:x", 0.0, 0.08)
	_pose_tween.tween_property(_model, "scale", Vector3.ONE, 0.3).set_trans(Tween.TRANS_BACK)
	_pose_tween.tween_callback(_finish_attack)


func _finish_attack() -> void:
	_cooldown_left = attack_cooldown
	state = State.FIGHTING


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


## True en gång per slag, om bönan är nära siktet och inom räckhåll någon gång under slaget.
## Marginalen behövs för att bönan är liten och rör sig snabbt.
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
	var offset: Vector3 = _shape.global_position - camera.global_position
	var forward: Vector3 = -camera.global_basis.z
	var ahead: float = offset.dot(forward)
	if ahead > 0.0 and offset.length() <= punch_reach \
			and (offset - forward * ahead).length() <= punch_width:
		_slap_has_hit = true
		return true
	return false
