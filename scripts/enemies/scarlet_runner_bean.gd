class_name ScarletRunnerBean
extends ComboBean
## Scarlet Runner Bean (plasma): springer allt tätare cirklar runt spelaren, stannar och exploderar i gnistor.
## Sedan är den andfådd.

enum Phase { CIRCLING, CHARGING, TIRED }

@export var circle_time: float = 2.4
@export var circle_speed: float = 9.0
@export var circle_start: float = 3.6
@export var circle_end: float = 1.3
@export var charge_time: float = 0.65
@export var blast_radius: float = 2.3

var phase: Phase = Phase.TIRED

var _side: float = 1.0


func _start_attack() -> void:
	state = State.ATTACKING
	phase = Phase.CIRCLING
	_phase_left = circle_time
	_side = 1.0 if randf() < 0.5 else -1.0
	_effect.emitting = true
	_kill_pose_tween()
	_rest_pose()
	_pose_tween = create_tween()
	_pose_tween.tween_property(_model, "rotation:x", 0.35, 0.2)


func _attack(delta: float) -> void:
	super(delta)
	match phase:
		Phase.CIRCLING:
			_circle(delta)
			if _phase_left <= 0.0:
				_charge()
		Phase.CHARGING:
			_model.position = Vector3(randf_range(-0.05, 0.05), 0.0, randf_range(-0.05, 0.05))
			if _phase_left <= 0.0:
				_explode()
		Phase.TIRED:
			if _phase_left <= 0.0:
				_recover()


func _takes_knockback() -> bool:
	return state != State.ATTACKING or phase == Phase.TIRED


func _stop_attack() -> void:
	super()
	_model.position = Vector3.ZERO


## Håller avståndet som krymper med tiden, och springer längs cirkeln.
func _circle(delta: float) -> void:
	var health := PlayerHealth.find(self)
	if health == null:
		return
	var center: Vector3 = home + _flat(health.body().global_position - home).limit_length(chase_range)
	var out: Vector3 = _flat(global_position - center)
	if out.length() < 0.1:
		out = Vector3.BACK
	var wanted: float = lerpf(circle_end, circle_start, clampf(_phase_left / circle_time, 0.0, 1.0))
	var along: Vector3 = out.normalized().cross(Vector3.UP) * _side
	var inwards: Vector3 = out.normalized() * clampf((wanted - out.length()) * 3.0, -1.5, 1.5)
	var direction: Vector3 = (along + inwards).normalized()
	velocity.x = direction.x * circle_speed
	velocity.z = direction.z * circle_speed
	_face(direction, 14.0 * delta)
	_animate_walk(delta * 2.0, true)
	# Vänder vid staket och maskiner.
	if is_on_wall():
		_side = -_side


func _charge() -> void:
	phase = Phase.CHARGING
	_phase_left = charge_time
	_glow.visible = true
	_glow.scale = Vector3.ONE * 0.2
	_warn(global_position, blast_radius, charge_time, Color(1.0, 0.35, 0.75))
	_kill_pose_tween()
	_pose_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_pose_tween.tween_property(_model, "rotation:x", 0.0, 0.1)
	_pose_tween.parallel().tween_property(_model, "scale", Vector3(0.8, 0.8, 0.8), charge_time)
	_pose_tween.parallel().tween_property(_glow, "scale", Vector3.ONE, charge_time)


func _explode() -> void:
	phase = Phase.TIRED
	_phase_left = tired_time
	_model.position = Vector3.ZERO
	_dust.restart()
	_hit_around(global_position, blast_radius, attack_damage)
	if state == State.ATTACKING:
		_slump()
