class_name ChiliBean
extends BeanEnemy
## Chili Bean (eld): växlar mellan två anfall.
## Eldsnurran: sträcker ut armarna och snurrar mot spelaren, studsar vid träff och är sedan yr en stund.
## Eldkastaren: står still och sprutar eld, men vänder sig så långsamt att man kan springa runt den.

enum Phase { SPIN_WINDUP, SPINNING, DIZZY, FLAME_WINDUP, FLAMING }

const ARM_REST: float = 0.12

@export_group("Eldsnurra")
@export var spin_windup: float = 0.8
@export var spin_time: float = 3.0
## Snabbare än spelarens gång (4) men långsammare än springet (6,5).
@export var spin_speed: float = 5.2
## Hur snabbt den kan byta riktning; lågt värde gör den lättare att sidsteppa.
@export var spin_turning: float = 12.0
@export var spin_hit_distance: float = 1.05
## Minsta tid mellan två träffar i samma snurra.
@export var spin_hit_interval: float = 0.8
@export var dizzy_time: float = 2.0

@export_group("Eldkastare")
@export var flame_windup: float = 0.8
## Slutar sikta så här långt innan elden kommer, så att man hinner undan.
@export var flame_aim_lock: float = 0.3
## Så lång tid tar det för elden att nå fram.
@export var flame_delay: float = 0.3
@export var flame_time: float = 3.0
@export var flame_range: float = 4.5
## Halva konens vinkel.
@export var flame_angle_degrees: float = 17.0
@export var flame_turn_degrees: float = 45.0
## Så ofta läggs en ny "on fire" på medan spelaren står i elden.
@export var flame_stack_interval: float = 1.0

var phase: Phase = Phase.DIZZY

var _next_is_spin: bool = true
var _phase_left: float = 0.0
var _spin_velocity: Vector3 = Vector3.ZERO
var _next_spin_hit_in: float = 0.0
var _attack_has_hit: bool = false
var _next_stack_in: float = 0.0

@onready var _arms: Array[Node3D] = [$Size/Model/Torso/ArmLeft, $Size/Model/Torso/ArmRight]
@onready var _stars: Node3D = $Size/Model/Torso/Stars
@onready var _spin_fire: CPUParticles3D = $SpinFire
@onready var _flames: CPUParticles3D = $Flames


func _ready() -> void:
	super()
	_limbs.append_array(_arms)
	for arm: Node3D in _arms:
		arm.visible = false
	_rest_arms()


func _start_attack() -> void:
	state = State.ATTACKING
	_kill_pose_tween()
	_rest_pose()
	_glow.visible = true
	_glow.scale = Vector3.ONE * 0.1
	if _next_is_spin:
		_wind_up_spin()
	else:
		_wind_up_flames()
	_next_is_spin = not _next_is_spin


func _attack(delta: float) -> void:
	_phase_left -= delta
	velocity.x = 0.0
	velocity.z = 0.0
	match phase:
		Phase.SPIN_WINDUP:
			_face_player(delta)
			if _phase_left <= 0.0:
				_start_spin()
		Phase.SPINNING:
			_spin(delta)
		Phase.DIZZY:
			_stars.rotation.y += 5.0 * delta
			if _phase_left <= 0.0:
				_recover()
		Phase.FLAME_WINDUP:
			if _phase_left > flame_aim_lock:
				_face_player(delta)
			if _phase_left <= 0.0:
				_start_flames()
		Phase.FLAMING:
			_breathe_fire(delta)


## Går inte att slå medan den snurrar.
func _can_be_hurt() -> bool:
	return state != State.ATTACKING or phase != Phase.SPINNING


func _takes_knockback() -> bool:
	return _can_be_hurt()


func _on_blocked_punch() -> void:
	var player_health := PlayerHealth.find(self)
	if player_health:
		player_health.owner.show_message("Too hot to punch! Wait until it's dizzy.")


func _stop_attack() -> void:
	_spin_fire.emitting = false
	_flames.emitting = false
	_stars.visible = false


func _rest_pose() -> void:
	super()
	_rest_arms()


func _rest_arms() -> void:
	_arms[0].rotation = Vector3(0.0, 0.0, -ARM_REST)
	_arms[1].rotation = Vector3(0.0, 0.0, ARM_REST)
	if state != State.JUMPING:
		for arm: Node3D in _arms:
			arm.scale = Vector3.ONE


# --- Eldsnurran ---

func _wind_up_spin() -> void:
	phase = Phase.SPIN_WINDUP
	_phase_left = spin_windup
	_pose_tween = create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_pose_tween.tween_property(_glow, "scale", Vector3.ONE, spin_windup)
	_pose_tween.tween_property(_model, "rotation:y", -1.2, spin_windup)
	for index: int in 2:
		var side: float = -1.0 if index == 0 else 1.0
		_pose_tween.tween_property(_arms[index], "rotation:z", side * PI * 0.5, spin_windup * 0.7)
		_pose_tween.tween_property(_arms[index], "scale", Vector3(1.0, 1.5, 1.0), spin_windup * 0.7)


func _start_spin() -> void:
	phase = Phase.SPINNING
	_phase_left = spin_time
	_spin_velocity = Vector3.ZERO
	_next_spin_hit_in = 0.0
	_attack_has_hit = false
	_glow.visible = false
	_spin_fire.emitting = true


func _spin(delta: float) -> void:
	_model.rotation.y += 24.0 * delta
	var player_health := PlayerHealth.find(self)
	if player_health == null or _phase_left <= 0.0:
		_get_dizzy()
		return
	var player_position: Vector3 = player_health.body().global_position
	var to_player: Vector3 = _flat(player_position - global_position)
	_next_spin_hit_in = maxf(_next_spin_hit_in - delta, 0.0)
	if _next_spin_hit_in <= 0.0 and to_player.length() <= spin_hit_distance and absf(player_position.y - global_position.y) < 1.0:
		# Studsar bort som en snurra och kommer tillbaka tills tiden är slut.
		_next_spin_hit_in = spin_hit_interval
		_spin_velocity = -to_player.normalized() * spin_speed
		# Första träffen slår; de följande lägger bara på mer eld.
		_burn(player_health, not _attack_has_hit)
		_attack_has_hit = true
		if state != State.ATTACKING:
			return
	# Följer inte med ut ur sitt område, men fortsätter snurra vid kanten.
	var target: Vector3 = home + _flat(player_position - home).limit_length(chase_range)
	var to_target: Vector3 = _flat(target - global_position)
	_spin_velocity = _spin_velocity.move_toward(to_target.normalized() * spin_speed, spin_turning * delta)
	velocity.x = _spin_velocity.x
	velocity.z = _spin_velocity.z
	_hop_over_edge()


func _get_dizzy() -> void:
	phase = Phase.DIZZY
	_phase_left = dizzy_time
	_spin_fire.emitting = false
	_stars.visible = true
	_model.rotation.y = wrapf(_model.rotation.y, -PI, PI)
	_kill_pose_tween()
	var step: float = dizzy_time / 6.0
	_pose_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_pose_tween.tween_property(_model, "rotation", Vector3(0.0, 0.0, 0.3), step)
	for index: int in 2:
		var side: float = -1.0 if index == 0 else 1.0
		_pose_tween.parallel().tween_property(_arms[index], "rotation:z", side * ARM_REST, step)
		_pose_tween.parallel().tween_property(_arms[index], "scale", Vector3.ONE, step)
	for lean: float in [-0.28, 0.25, -0.2, 0.12]:
		_pose_tween.tween_property(_model, "rotation:z", lean, step)


func _recover() -> void:
	_kill_pose_tween()
	_stop_attack()
	_rest_pose()
	_finish_attack()


# --- Eldkastaren ---

func _wind_up_flames() -> void:
	phase = Phase.FLAME_WINDUP
	_phase_left = flame_windup
	# Lutar sig bakåt och drar in luft.
	_pose_tween = create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_pose_tween.tween_property(_glow, "scale", Vector3.ONE, flame_windup)
	_pose_tween.tween_property(_torso, "rotation:x", -0.35, flame_windup)
	_pose_tween.tween_property(_model, "scale", Vector3(1.2, 0.95, 1.2), flame_windup)


func _start_flames() -> void:
	phase = Phase.FLAMING
	_phase_left = flame_time
	_attack_has_hit = false
	_next_stack_in = flame_delay
	_glow.visible = false
	_flames.emitting = true
	_kill_pose_tween()
	_pose_tween = create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_pose_tween.tween_property(_torso, "rotation:x", 0.12, 0.15)
	_pose_tween.tween_property(_model, "scale", Vector3.ONE, 0.15)


func _breathe_fire(delta: float) -> void:
	var player_health := PlayerHealth.find(self)
	if player_health == null or _phase_left <= 0.0:
		_recover()
		return
	var to_player: Vector3 = _flat(player_health.body().global_position - global_position)
	rotation.y = rotate_toward(rotation.y, atan2(to_player.x, to_player.z), deg_to_rad(flame_turn_degrees) * delta)
	_next_stack_in = maxf(_next_stack_in - delta, 0.0)
	if _next_stack_in <= 0.0 and _in_flames(player_health.body()):
		_next_stack_in = flame_stack_interval
		# Själva slaget tar en gång per eldstråle; att stå kvar ger fler "on fire".
		_burn(player_health, not _attack_has_hit)
		_attack_has_hit = true


## I konen, inom räckhåll och utan något i vägen.
func _in_flames(body: CharacterBody3D) -> bool:
	var chest: Vector3 = body.global_position + Vector3.UP * 0.9
	var offset: Vector3 = _flat(chest - _flames.global_position)
	if offset.length() > flame_range or absf(chest.y - _flames.global_position.y) > 1.0:
		return false
	# Tätt intill är spelarens kropp bredare än konen.
	var allowed: float = deg_to_rad(flame_angle_degrees) + atan2(0.25, maxf(offset.length(), 0.3))
	if offset.angle_to(_flat(global_basis.z)) > allowed:
		return false
	var query := PhysicsRayQueryParameters3D.create(_flames.global_position, chest, 1, [get_rid(), body.get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _burn(player_health: PlayerHealth, with_hit: bool) -> void:
	# Elden först, så att den släcks om själva slaget slår ut spelaren.
	var burning := player_health.owner.get_node_or_null("Burning") as PlayerBurning
	if burning:
		burning.add_stack()
	if with_hit:
		player_health.take_damage(attack_damage)
