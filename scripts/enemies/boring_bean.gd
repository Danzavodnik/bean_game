class_name BoringBean
extends BeanEnemy
## Boring Bean (inget element): en tjock, ledsen böna som bara sitter där. Den anfaller aldrig,
## utan tittar på spelaren, suckar och fäller en tår ibland. När den dör tippar den sakta omkull.

## Lutar sig bakåt och tittar upp på spelaren.
const LEAN: float = -0.3

## Så långsamt orkar den vända sig, i radianer per sekund.
@export var turn_speed: float = 1.4
@export var sigh_interval: float = 4.5
@export var tear_interval: float = 3.0
## Så lång tid tar det att tippa omkull.
@export var fall_time: float = 0.9

var _sigh_in: float = 1.5
var _tear_in: float = 2.0
var _tear_side: float = 1.0
var _sigh_tween: Tween
var _tear_tween: Tween

@onready var _arms: Array[Node3D] = [$Size/Model/Torso/ArmLeft, $Size/Model/Torso/ArmRight]
@onready var _tear: Node3D = $Size/Model/Torso/Tear
@onready var _breath: CPUParticles3D = $Size/Model/Torso/Breath
@onready var _tear_start: Vector3 = _tear.position


func _ready() -> void:
	super()
	_tear.visible = false
	_limbs.append_array(_arms)
	for arm: Node3D in _arms:
		arm.visible = false


## Sitter kvar på rumpan: benen växer ut framåt i stället för att lyfta kroppen.
func _grow_limbs() -> void:
	_kill_pose_tween()
	_pose_tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_pose_tween.tween_property(_torso, "rotation:x", LEAN, 0.8)
	for limb: Node3D in _limbs:
		limb.scale = Vector3.ONE * 0.05
		limb.visible = true
		_pose_tween.tween_property(limb, "scale", Vector3.ONE, 0.8)
	_pose_tween.chain().tween_callback(_activate)


func _rest_pose() -> void:
	super()
	_torso.rotation.x = LEAN
	_torso.position.y = 0.0


## Går ingenstans och anfaller aldrig. Följer bara spelaren med blicken.
func _chase(delta: float) -> void:
	var player_health := PlayerHealth.find(self)
	if player_health:
		var to_player: Vector3 = _flat(player_health.body().global_position - global_position)
		if to_player.length() > 0.1:
			rotation.y = rotate_toward(rotation.y, atan2(to_player.x, to_player.z), turn_speed * delta)
	_sigh_in -= delta
	if _sigh_in <= 0.0:
		_sigh()
	_tear_in -= delta
	if _tear_in <= 0.0:
		_cry()


## För tung för att flyga iväg av ett slag.
func _takes_knockback() -> bool:
	return false


func take_damage(amount: int) -> void:
	super(amount)
	if health > 0:
		_cry()


## Drar in luft och sjunker ihop.
func _sigh() -> void:
	_sigh_in = sigh_interval
	if _sigh_tween:
		_sigh_tween.kill()
	_sigh_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_sigh_tween.tween_property(_torso, "scale", Vector3(0.97, 1.07, 0.97), 0.7)
	_sigh_tween.tween_callback(_breath.restart)
	_sigh_tween.tween_property(_torso, "scale", Vector3(1.06, 0.9, 1.06), 0.9)
	_sigh_tween.tween_property(_torso, "scale", Vector3.ONE, 0.8)


## En tår rinner ner från det ena ögat, sedan det andra.
func _cry() -> void:
	_tear_in = tear_interval
	_tear_side = -_tear_side
	if _tear_tween:
		_tear_tween.kill()
	_tear.position = Vector3(_tear_start.x * _tear_side, _tear_start.y, _tear_start.z)
	_tear.scale = Vector3.ONE * 0.2
	_tear.visible = true
	_tear_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_tear_tween.tween_property(_tear, "scale", Vector3.ONE, 0.4)
	_tear_tween.tween_property(_tear, "position", _tear.position + Vector3(0.05 * _tear_side, -0.34, 0.1), 0.9)
	_tear_tween.tween_callback(func() -> void: _tear.visible = false)


## En sista suck, och så tippar den sakta omkull.
func _die() -> void:
	state = State.DYING
	velocity = Vector3.ZERO
	_kill_pose_tween()
	for tween: Tween in [_hurt_tween, _sigh_tween, _tear_tween]:
		if tween:
			tween.kill()
	_tear.visible = false
	_size.scale = Vector3.ONE * SIZE
	_torso.scale = Vector3.ONE
	_breath.restart()
	_pose_tween = create_tween()
	_pose_tween.tween_property(_model, "rotation:z", PI * 0.5, fall_time).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	_pose_tween.parallel().tween_property(_model, "position:y", 0.44, fall_time)
	_pose_tween.tween_callback(_dust.restart)
	_pose_tween.tween_interval(0.5)
	_pose_tween.tween_property(_size, "scale", Vector3.ONE * 0.02, 0.25).set_ease(Tween.EASE_IN)
	_pose_tween.tween_callback(func() -> void:
		died.emit()
		queue_free())
