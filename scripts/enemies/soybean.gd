class_name Soybean
extends ComboBean
## Soybean (storm): svävar på ett moln. Regnar pölar där spelaren går och skickar sedan blixten genom alla på en gång.
## Pölarna är ofarliga tills de blir gula. Efteråt är molnet tomt.

enum Phase { RAINING, CHARGING, TIRED }

@export var rain_count: int = 4
@export var rain_interval: float = 0.6
@export var puddle_radius: float = 0.95
@export var charge_time: float = 0.85

var phase: Phase = Phase.TIRED

var _drops_left: int = 0
var _puddles: Array[GroundHazard] = []


func _start_attack() -> void:
	state = State.ATTACKING
	phase = Phase.RAINING
	_drops_left = rain_count
	_phase_left = 0.2
	_puddles.clear()
	_effect.emitting = true
	_kill_pose_tween()
	_rest_pose()


func _attack(delta: float) -> void:
	super(delta)
	match phase:
		Phase.RAINING:
			_follow(delta)
			if _phase_left <= 0.0:
				if _drops_left > 0:
					_rain()
				else:
					_charge()
		Phase.CHARGING:
			_model.position = Vector3(randf_range(-0.03, 0.03), 0.0, randf_range(-0.03, 0.03))
			if _phase_left <= 0.0:
				_zap()
		Phase.TIRED:
			if _phase_left <= 0.0:
				_recover()


func _stop_attack() -> void:
	super()
	_puddles.clear()
	_model.position = Vector3.ZERO


## Driver sakta efter spelaren medan det regnar.
func _follow(delta: float) -> void:
	_face_player(delta)
	if _player_distance() > 2.0 and _flat(global_position - home).length() < chase_range:
		var forward: Vector3 = global_basis.z
		velocity.x = forward.x * walk_speed
		velocity.z = forward.z * walk_speed


func _rain() -> void:
	_drops_left -= 1
	_phase_left = rain_interval
	var health := PlayerHealth.find(self)
	if health:
		# Pölarna ligger kvar tills blixten kommer.
		_puddles.append(GroundHazard.spawn(self, GroundHazard.Kind.WATER, health.body().global_position, puddle_radius,
				rain_count * rain_interval + charge_time + 1.0))


func _charge() -> void:
	phase = Phase.CHARGING
	_phase_left = charge_time
	_glow.visible = true
	_glow.scale = Vector3.ONE * 0.3
	_pose_tween = create_tween()
	_pose_tween.tween_property(_glow, "scale", Vector3.ONE, charge_time)
	for puddle: GroundHazard in _puddles:
		if is_instance_valid(puddle):
			puddle.charge(charge_time)


## En träff högst, hur många pölar man än står i.
func _zap() -> void:
	phase = Phase.TIRED
	_phase_left = tired_time
	_model.position = Vector3.ZERO
	var health := PlayerHealth.find(self)
	var hit: bool = false
	for puddle: GroundHazard in _puddles:
		if is_instance_valid(puddle):
			hit = hit or (health != null and puddle.touches(health.body()))
			puddle.seconds_left = GroundHazard.FADE_SECONDS
	_puddles.clear()
	if hit:
		health.take_damage(attack_damage)
	if state == State.ATTACKING:
		_slump()
