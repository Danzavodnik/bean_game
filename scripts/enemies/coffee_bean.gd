class_name CoffeeBean
extends BeanEnemy
## Coffee Bean (blixt): supersnabb och skakig. Växlar mellan två anfall.
## Zap Dash: skakar till och rusar tre gånger i sicksack. Sedan kraschar den av koffeinet och ligger ner en stund.
## Blixtnedslag: markerar platsen där spelaren står, och strax därefter slår blixten ner där.

enum Phase { DASH_WINDUP, DASHING, DASH_PAUSE, CRASHED, STRIKE_WINDUP, STRIKING }

const STRIKE_SCENE: PackedScene = preload("res://scenes/enemies/lightning_strike.tscn")

@export_group("Zap Dash")
@export var dash_windup: float = 0.5
@export var dash_count: int = 3
@export var dash_speed: float = 15.0
## Rusar så här långt förbi spelaren.
@export var dash_overshoot: float = 1.0
@export var dash_max_distance: float = 6.0
@export var dash_pause: float = 0.35
## Slutar sikta så här långt innan nästa rusning, så att man hinner undan.
@export var dash_aim_lock: float = 0.15
## De första rusningarna går snett, åt varsitt håll. Den sista går rakt på.
@export var zigzag_degrees: float = 24.0
@export var dash_hit_distance: float = 0.65
@export var crash_time: float = 2.5

@export_group("Blixtnedslag")
@export var strike_damage: int = 3
@export var strike_windup: float = 0.4
@export var strike_recover: float = 0.9

var phase: Phase = Phase.CRASHED

var _next_is_dash: bool = true
var _phase_left: float = 0.0
var _dashes_left: int = 0
var _zigzag_side: float = 1.0
var _dash_direction: Vector3 = Vector3.ZERO
var _dash_has_hit: bool = false
var _strikes: Array[LightningStrike] = []

@onready var _sparks: CPUParticles3D = $Sparks


## Skakar jämt, och mest när den laddar. Ligger still när den har kraschat.
func _process(delta: float) -> void:
	super(delta)
	var strength: float = 0.012
	if state == State.DYING or (state == State.ATTACKING and phase == Phase.CRASHED):
		strength = 0.0
	elif state == State.ATTACKING and phase in [Phase.DASH_WINDUP, Phase.DASH_PAUSE, Phase.STRIKE_WINDUP]:
		strength = 0.045
	_model.position = Vector3(randf_range(-strength, strength), 0.0, randf_range(-strength, strength))


func _start_attack() -> void:
	state = State.ATTACKING
	_kill_pose_tween()
	_rest_pose()
	_glow.visible = true
	_glow.scale = Vector3.ONE * 0.1
	_pose_tween = create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if _next_is_dash:
		phase = Phase.DASH_WINDUP
		_phase_left = dash_windup
		_dashes_left = dash_count
		_zigzag_side = 1.0 if randf() < 0.5 else -1.0
		_pose_tween.tween_property(_model, "scale", Vector3(1.15, 0.8, 1.15), dash_windup)
	else:
		phase = Phase.STRIKE_WINDUP
		_phase_left = strike_windup
		_pose_tween.tween_property(_model, "scale", Vector3(0.9, 1.2, 0.9), strike_windup)
	_pose_tween.tween_property(_glow, "scale", Vector3.ONE, _phase_left)
	_next_is_dash = not _next_is_dash


func _attack(delta: float) -> void:
	_phase_left -= delta
	velocity.x = 0.0
	velocity.z = 0.0
	match phase:
		Phase.DASH_WINDUP, Phase.DASH_PAUSE:
			if _phase_left > dash_aim_lock:
				_aim_dash()
			if _phase_left <= 0.0:
				_start_dash()
		Phase.DASHING:
			velocity.x = _dash_direction.x * dash_speed
			velocity.z = _dash_direction.z * dash_speed
			if _phase_left <= 0.0:
				_end_dash()
		Phase.STRIKE_WINDUP:
			_face_player(delta)
			if _phase_left <= 0.0:
				_strike()
		Phase.CRASHED, Phase.STRIKING:
			if _phase_left <= 0.0:
				_recover()


func _after_attack_move() -> void:
	if phase != Phase.DASHING:
		return
	if not _dash_has_hit:
		_hit_player_in_dash()
	# Slår den i en vägg eller spelaren är rusningen över.
	if state == State.ATTACKING and phase == Phase.DASHING and is_on_wall():
		_end_dash()


func _takes_knockback() -> bool:
	return state != State.ATTACKING or phase != Phase.DASHING


func _stop_attack() -> void:
	_sparks.emitting = state != State.DYING
	for strike: LightningStrike in _strikes.duplicate():
		strike.cancel()


# --- Zap Dash ---

func _aim_dash() -> void:
	var player_health := PlayerHealth.find(self)
	if player_health == null:
		return
	# Följer inte med ut ur sitt område.
	var target: Vector3 = home + _flat(player_health.body().global_position - home).limit_length(chase_range)
	var to_target: Vector3 = _flat(target - global_position)
	var angle: float = 0.0
	if _dashes_left > 1:
		angle = deg_to_rad(zigzag_degrees) * (_zigzag_side if _dashes_left % 2 == 0 else -_zigzag_side)
	_dash_direction = to_target.normalized().rotated(Vector3.UP, angle)
	_face(_dash_direction, 1.0)


func _start_dash() -> void:
	phase = Phase.DASHING
	var player_health := PlayerHealth.find(self)
	var distance: float = _flat(player_health.body().global_position - global_position).length() if player_health else 0.0
	_phase_left = minf(distance + dash_overshoot, dash_max_distance) / dash_speed
	_dashes_left -= 1
	_dash_has_hit = false
	_glow.visible = false
	_dust.restart()
	_kill_pose_tween()
	_pose_tween = create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_pose_tween.tween_property(_model, "scale", Vector3(0.8, 0.95, 1.4), 0.06)
	_pose_tween.tween_property(_model, "rotation:x", 0.5, 0.06)


func _end_dash() -> void:
	velocity = Vector3.ZERO
	if _dashes_left <= 0:
		_crash()
		return
	phase = Phase.DASH_PAUSE
	_phase_left = dash_pause
	_aim_dash()
	_kill_pose_tween()
	_pose_tween = create_tween().set_parallel().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_pose_tween.tween_property(_model, "scale", Vector3(1.1, 0.85, 1.1), 0.1)
	_pose_tween.tween_property(_model, "rotation:x", 0.0, 0.1)


## Varje rusning kan träffa en gång.
func _hit_player_in_dash() -> void:
	var player_health := PlayerHealth.find(self)
	if player_health == null:
		return
	var offset: Vector3 = player_health.body().global_position - global_position
	if _flat(offset).length() <= dash_hit_distance and absf(offset.y) < 0.9:
		_dash_has_hit = true
		player_health.take_damage(attack_damage)


## Koffeinet tar slut: den tippar bakåt och ligger på rygg.
func _crash() -> void:
	phase = Phase.CRASHED
	_phase_left = crash_time
	_glow.visible = false
	_sparks.emitting = false
	_kill_pose_tween()
	_pose_tween = create_tween().set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	_pose_tween.tween_property(_model, "scale", Vector3.ONE, 0.1)
	_pose_tween.parallel().tween_property(_model, "rotation:x", -PI * 0.5, 0.45)
	_pose_tween.parallel().tween_property(_torso, "position", Vector3(0.0, 0.0, 0.29), 0.45)


# --- Blixtnedslaget ---

func _strike() -> void:
	phase = Phase.STRIKING
	_phase_left = strike_recover
	_glow.visible = false
	_kill_pose_tween()
	_pose_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_pose_tween.tween_property(_model, "scale", Vector3.ONE, 0.25)
	var player_health := PlayerHealth.find(self)
	if player_health == null:
		return
	var strike := STRIKE_SCENE.instantiate() as LightningStrike
	strike.damage = strike_damage
	get_parent().add_child(strike)
	var spot: Vector3 = player_health.body().global_position
	# Bönan står på marken, även om spelaren hoppar just nu.
	strike.global_position = Vector3(spot.x, minf(spot.y, home.y), spot.z)
	_strikes.append(strike)
	strike.tree_exiting.connect(_strikes.erase.bind(strike))


func _recover() -> void:
	_kill_pose_tween()
	_sparks.emitting = true
	_rest_pose()
	_finish_attack()


func _rest_pose() -> void:
	super()
	_torso.position.z = 0.0
