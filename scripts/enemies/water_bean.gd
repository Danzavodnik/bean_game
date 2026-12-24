class_name WaterBean
extends BeanEnemy
## Water Bean (vatten): kort och bred. Håller avstånd och skjuter en stor vattenbubbla ungefär var tredje sekund.

enum Phase { SWELLING, RECOVERING }

const BUBBLE_SCENE: PackedScene = preload("res://scenes/enemies/water_bubble.tscn")

## Tiden mellan skotten är windup + recover + attack_cooldown.
@export_group("Bubbla")
@export var windup: float = 0.7
## Slutar sikta så här långt innan skottet, så att man hinner undan.
@export var aim_lock: float = 0.2
@export var recover: float = 0.3

var phase: Phase = Phase.SWELLING

var _phase_left: float = 0.0
var _bubbles: Array[WaterBubble] = []

## Bubblan som växer vid munnen innan den skjuts.
@onready var _mouth_bubble: Node3D = $MouthBubble


func _start_attack() -> void:
	state = State.ATTACKING
	phase = Phase.SWELLING
	_phase_left = windup
	_kill_pose_tween()
	_rest_pose()
	_mouth_bubble.visible = true
	_mouth_bubble.scale = Vector3.ONE * 0.05
	_pose_tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_pose_tween.tween_property(_model, "scale", Vector3(1.12, 1.15, 1.12), windup)
	_pose_tween.tween_property(_model, "rotation:x", -0.18, windup)
	_pose_tween.tween_property(_mouth_bubble, "scale", Vector3.ONE, windup)


func _attack(delta: float) -> void:
	velocity.x = 0.0
	velocity.z = 0.0
	_phase_left -= delta
	if phase == Phase.SWELLING:
		if _phase_left > aim_lock:
			_face_player(delta)
		elif _phase_left <= 0.0:
			_shoot()
	elif _phase_left <= 0.0:
		_finish_attack()


func _shoot() -> void:
	phase = Phase.RECOVERING
	_phase_left = recover
	_mouth_bubble.visible = false
	var bubble := BUBBLE_SCENE.instantiate() as WaterBubble
	bubble.damage = attack_damage
	bubble.shooter = self
	get_parent().add_child(bubble)
	bubble.launch(_mouth_bubble.global_position, _flat(global_basis.z).normalized())
	_bubbles.append(bubble)
	bubble.tree_exiting.connect(_bubbles.erase.bind(bubble))
	# Rekyl.
	_kill_pose_tween()
	_pose_tween = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_pose_tween.tween_property(_model, "scale", Vector3(1.1, 0.75, 1.1), 0.08)
	_pose_tween.parallel().tween_property(_model, "rotation:x", 0.15, 0.08)
	_pose_tween.tween_property(_model, "scale", Vector3.ONE, 0.2).set_trans(Tween.TRANS_BACK)
	_pose_tween.parallel().tween_property(_model, "rotation:x", 0.0, 0.2)


## Bönan dog eller striden börjar om: inga bubblor får vara kvar i luften.
func _stop_attack() -> void:
	_mouth_bubble.visible = false
	for bubble: WaterBubble in _bubbles.duplicate():
		bubble.pop()
