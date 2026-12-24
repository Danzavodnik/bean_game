class_name BlackBean
extends ComboBean
## Black Bean (magnet): tung som järn. Drar spelaren till sig, hoppar upp och slår i marken.
## Man kan springa emot dragningen, eller hoppa precis när den landar.

enum Phase { PULLING, SLAMMING, TIRED }

@export var pull_time: float = 2.0
## Långsammare än spelarens gång (4), så att det går att ta sig därifrån.
@export var pull_speed: float = 3.2
@export var pull_range: float = 9.0
@export var slam_time: float = 0.75
@export var slam_height: float = 1.4
@export var slam_radius: float = 2.4

var phase: Phase = Phase.TIRED


func _start_attack() -> void:
	state = State.ATTACKING
	phase = Phase.PULLING
	_phase_left = pull_time
	_effect.emitting = true
	_glow.visible = true
	_glow.scale = Vector3.ONE * 1.6
	_kill_pose_tween()
	_rest_pose()
	_glow.visible = true
	# Ringar som dras inåt.
	_pose_tween = create_tween().set_loops(roundi(pull_time / 0.5))
	_pose_tween.tween_property(_glow, "scale", Vector3.ONE * 0.4, 0.45).from(Vector3.ONE * 2.2)
	_pose_tween.tween_interval(0.05)


func _attack(delta: float) -> void:
	super(delta)
	match phase:
		Phase.PULLING:
			_face_player(delta)
			_pull(delta)
			if _phase_left <= 0.0:
				_slam()
		Phase.SLAMMING:
			if _phase_left <= 0.0:
				_land_slam()
		Phase.TIRED:
			if _phase_left <= 0.0:
				_recover()


## För tung för att flyttas av slag.
func _takes_knockback() -> bool:
	return false


func _pull(delta: float) -> void:
	var health := PlayerHealth.find(self)
	if health == null:
		return
	var body: CharacterBody3D = health.body()
	var to_bean: Vector3 = _flat(global_position - body.global_position)
	if to_bean.length() > 0.9 and to_bean.length() <= pull_range:
		# Egen flytt utöver spelarens vanliga rörelse, och den stannar mot väggar.
		body.move_and_collide(to_bean.normalized() * pull_speed * delta)


func _slam() -> void:
	phase = Phase.SLAMMING
	_phase_left = slam_time
	_glow.visible = false
	_effect.emitting = false
	_warn(global_position, slam_radius, slam_time, Color(0.9, 0.2, 0.25))
	_kill_pose_tween()
	_pose_tween = create_tween()
	_pose_tween.tween_property(_model, "scale", Vector3(1.2, 0.7, 1.2), slam_time * 0.25)
	_pose_tween.tween_property(_model, "position:y", slam_height / SIZE, slam_time * 0.4) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_pose_tween.parallel().tween_property(_model, "scale", Vector3(0.9, 1.15, 0.9), slam_time * 0.3)
	_pose_tween.tween_property(_model, "position:y", 0.0, slam_time * 0.33) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


func _land_slam() -> void:
	phase = Phase.TIRED
	_phase_left = tired_time
	_model.position = Vector3.ZERO
	_dust.restart()
	_hit_around(global_position, slam_radius, attack_damage, true)
	if state == State.ATTACKING:
		_slump()


func _stop_attack() -> void:
	super()
	_model.position = Vector3.ZERO
