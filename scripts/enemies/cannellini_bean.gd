class_name CannelliniBean
extends ComboBean
## Cannellini Bean (ånga): ett vitt spöke. Blir ånga, glider bakom spelaren, visslar som en kittel
## och blåser ut het ånga runt sig. Sedan är den slut på ånga en stund.

enum Phase { VANISHING, STEAM, WHISTLING, TIRED }

@export var vanish_time: float = 0.3
@export var steam_time: float = 2.0
## Så nära spelarens rygg dyker den upp.
@export var behind_distance: float = 1.5
@export var glide_speed: float = 6.0
@export var whistle_time: float = 0.75
@export var burst_radius: float = 2.1

var phase: Phase = Phase.TIRED


func _start_attack() -> void:
	state = State.ATTACKING
	phase = Phase.VANISHING
	_phase_left = vanish_time
	_effect.emitting = true
	_kill_pose_tween()
	_rest_pose()
	_pose_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_pose_tween.tween_property(_model, "scale", Vector3(0.05, 1.5, 0.05), vanish_time)


func _attack(delta: float) -> void:
	super(delta)
	match phase:
		Phase.VANISHING:
			if _phase_left <= 0.0:
				phase = Phase.STEAM
				_phase_left = steam_time
				_set_solid(false)
		Phase.STEAM:
			velocity.y = 0.0
			_glide(delta)
			if _phase_left <= 0.0:
				_whistle()
		Phase.WHISTLING:
			_model.position = Vector3(randf_range(-0.03, 0.03), 0.0, randf_range(-0.03, 0.03))
			if _phase_left <= 0.0:
				_burst()
		Phase.TIRED:
			if _phase_left <= 0.0:
				_recover()


func _can_be_hurt() -> bool:
	return state != State.ATTACKING or not phase in [Phase.VANISHING, Phase.STEAM]


func _takes_knockback() -> bool:
	return state != State.ATTACKING or phase == Phase.TIRED


func _on_blocked_punch() -> void:
	var health := PlayerHealth.find(self)
	if health:
		health.owner.show_message("You can't punch steam!")


func _stop_attack() -> void:
	super()
	_set_solid(true)
	_model.position = Vector3.ZERO


## Som ånga syns bara molnet, och inget stoppar den.
func _set_solid(solid: bool) -> void:
	_size.visible = solid
	_shape.set_deferred("disabled", not solid)


func _glide(delta: float) -> void:
	var health := PlayerHealth.find(self)
	if health == null:
		return
	var back: Vector3 = _flat(health.body().global_basis.z).normalized()
	# Via gruppen och inte klassen FarmPlots: den laddar alla bönor, och då skulle scenen ladda sig själv.
	var farm: Node = get_tree().get_first_node_in_group(&"farm_plots")
	var target: Vector3 = global_position
	# Bakom spelaren om det är fritt där, annars vid sidan.
	for turn: float in [0.0, 0.8, -0.8, 1.6, -1.6, PI]:
		target = health.body().global_position + back.rotated(Vector3.UP, turn) * behind_distance
		target.y = home.y
		if farm == null or farm.is_open_ground(target):
			break
	global_position = global_position.move_toward(target, glide_speed * delta)
	_face_player(delta)


func _whistle() -> void:
	phase = Phase.WHISTLING
	_phase_left = whistle_time
	_set_solid(true)
	_glow.visible = true
	_glow.scale = Vector3.ONE * 0.2
	_warn(global_position, burst_radius, whistle_time, Color.WHITE)
	_kill_pose_tween()
	_pose_tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_pose_tween.tween_property(_model, "scale", Vector3(1.0, 1.0, 1.0), 0.15)
	_pose_tween.tween_property(_model, "scale", Vector3(1.35, 1.1, 1.35), whistle_time - 0.15)
	_pose_tween.parallel().tween_property(_glow, "scale", Vector3.ONE, whistle_time - 0.15)


func _burst() -> void:
	phase = Phase.TIRED
	_phase_left = tired_time
	_model.position = Vector3.ZERO
	_dust.restart()
	_hit_around(global_position, burst_radius, attack_damage)
	if state == State.ATTACKING:
		_slump()
