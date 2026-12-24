class_name JumpingBean
extends BeanEnemy
## Jumping Bean (jord): hukar sig, laddar och kastar sig i en båge mot spelaren.

enum Phase { CHARGING, LEAPING, LANDING }

## Tid i luften; bestämmer också hur hög bågen blir.
@export var leap_time: float = 0.65

var phase: Phase = Phase.CHARGING

## Ett hopp kan bara träffa en gång.
var _leap_has_hit: bool = false


## Hukar sig och laddar, och hoppar sedan. Vänder sig mot spelaren hela tiden.
func _start_attack() -> void:
	state = State.ATTACKING
	phase = Phase.CHARGING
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


func _attack(delta: float) -> void:
	if phase == Phase.LEAPING:
		return
	velocity.x = 0.0
	velocity.z = 0.0
	if phase == Phase.CHARGING:
		_face_player(delta)


func _takes_knockback() -> bool:
	return state != State.ATTACKING or phase != Phase.LEAPING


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
	phase = Phase.LEAPING
	_dust.restart()
	_pose_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_pose_tween.tween_property(_model, "scale", Vector3(0.88, 1.2, 0.88), 0.1)
	_pose_tween.parallel().tween_property(_model, "rotation:x", 0.45, 0.2)
	for leg: Node3D in _legs:
		_pose_tween.parallel().tween_property(leg, "rotation:x", 0.8, 0.2)


func _after_attack_move() -> void:
	if phase != Phase.LEAPING:
		return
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
	phase = Phase.LANDING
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
