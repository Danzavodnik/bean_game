class_name ComboBean
extends BeanEnemy
## Det som kombinationsbönorna delar: ett anfall i faser, en cirkel som varnar, och en stund då de är slut.

@export var tired_time: float = 2.0

var _phase_left: float = 0.0
var _marker: GroundMarker

@onready var _effect: CPUParticles3D = $Effect


func _attack(delta: float) -> void:
	super(delta)
	_phase_left -= delta


## Avståndet till spelaren längs marken, eller oändligt om ingen finns.
func _player_distance() -> float:
	var health := PlayerHealth.find(self)
	return _flat(health.body().global_position - global_position).length() if health else INF


## Skadar spelaren om den är inom radien. Med can_jump_over räcker det att vara i luften.
func _hit_around(at: Vector3, radius: float, damage: int, can_jump_over: bool = false) -> void:
	var health := PlayerHealth.find(self)
	if health == null:
		return
	var offset: Vector3 = health.body().global_position - at
	if _flat(offset).length() <= radius and offset.y < (0.3 if can_jump_over else 2.0):
		health.take_damage(damage)


func _warn(at: Vector3, radius: float, seconds: float, color: Color) -> void:
	_marker = GroundMarker.spawn(self, at, radius, seconds, color)


## Sjunker ihop. Nu är det spelarens tur.
func _slump() -> void:
	_glow.visible = false
	_effect.emitting = false
	_kill_pose_tween()
	_pose_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_pose_tween.tween_property(_model, "scale", Vector3(1.18, 0.72, 1.18), 0.25)
	_pose_tween.parallel().tween_property(_model, "rotation", Vector3(0.25, 0.0, 0.0), 0.25)
	for i: int in 2:
		_pose_tween.tween_property(_model, "scale", Vector3(1.1, 0.8, 1.1), tired_time * 0.2)
		_pose_tween.tween_property(_model, "scale", Vector3(1.18, 0.72, 1.18), tired_time * 0.2)


func _recover() -> void:
	_kill_pose_tween()
	_rest_pose()
	_finish_attack()


## Bönan dog eller striden börjar om.
func _stop_attack() -> void:
	_effect.emitting = false
	if is_instance_valid(_marker):
		_marker.cancel()
	GroundHazard.clear_from(self)
