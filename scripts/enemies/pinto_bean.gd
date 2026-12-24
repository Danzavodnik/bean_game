class_name PintoBean
extends ComboBean
## Pinto Bean (lera): långsam och tålig. Lämnar ett lerspår där den går och kastar lerklumpar i en båge.
## Lera gör ingen skada, men spelaren går långsammare i den.

enum Phase { SCOOPING, THROWING }

@export var trail_spacing: float = 0.45
@export var trail_radius: float = 0.5
@export var mud_seconds: float = 5.0
@export var scoop_time: float = 0.6
@export var throw_time: float = 0.85
@export var splash_radius: float = 1.1

var phase: Phase = Phase.THROWING

var _last_mud: Vector3 = Vector3.INF
var _ball: MudBall


func _physics_process(delta: float) -> void:
	super(delta)
	if state in [State.FIGHTING, State.ATTACKING] and global_position.distance_to(_last_mud) >= trail_spacing:
		_last_mud = global_position
		GroundHazard.spawn(self, GroundHazard.Kind.MUD, global_position, trail_radius, mud_seconds)


func _start_attack() -> void:
	state = State.ATTACKING
	phase = Phase.SCOOPING
	_phase_left = scoop_time
	_effect.emitting = true
	_kill_pose_tween()
	_rest_pose()
	_pose_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_pose_tween.tween_property(_model, "rotation:x", 0.5, scoop_time * 0.5)
	_pose_tween.tween_property(_model, "rotation:x", -0.45, scoop_time * 0.5)


func _attack(delta: float) -> void:
	super(delta)
	_face_player(delta)
	if _phase_left > 0.0:
		return
	if phase == Phase.SCOOPING:
		_throw()
	else:
		_effect.emitting = false
		_recover()


func _throw() -> void:
	phase = Phase.THROWING
	_phase_left = 0.45
	_kill_pose_tween()
	_pose_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_pose_tween.tween_property(_model, "rotation:x", 0.35, 0.12)
	_pose_tween.tween_property(_model, "rotation:x", 0.0, 0.3)
	var health := PlayerHealth.find(self)
	if health == null:
		return
	var target: Vector3 = _flat(health.body().global_position) + Vector3.UP * home.y
	_warn(target, splash_radius, throw_time, Color(0.6, 0.4, 0.2))
	_ball = MudBall.new()
	get_parent().add_child(_ball)
	_ball.fly(global_position + Vector3.UP * 0.8, target, throw_time, _splash.bind(target))


func _splash(at: Vector3) -> void:
	if state == State.DYING:
		return
	GroundHazard.spawn(self, GroundHazard.Kind.MUD, at, splash_radius, mud_seconds)
	_hit_around(at, splash_radius * 0.8, attack_damage)


func _stop_attack() -> void:
	super()
	_last_mud = Vector3.INF
	if is_instance_valid(_ball):
		_ball.queue_free()
