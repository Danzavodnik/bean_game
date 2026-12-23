class_name PlayerHealth
extends Node
## Spelarens hälsa. Ligger i HUD:en, så att spelarens egen scen inte behöver ändras.
## Vid 0 HP flyttas spelaren till startplatsen med full hälsa.

signal changed(health: int, max_health: int)
signal respawned

@export var max_health: int = 10

var health: int = 0

var _player: CharacterBody3D
var _start: Transform3D


func _ready() -> void:
	health = max_health
	_player = owner.get_parent() as CharacterBody3D
	if _player:
		_start = _player.global_transform


## Hälsan för spelaren som äger den aktiva kameran, eller null.
static func find(from: Node) -> PlayerHealth:
	var camera := from.get_viewport().get_camera_3d()
	if camera == null or camera.owner == null:
		return null
	return camera.owner.get_node_or_null("HUD/Health") as PlayerHealth


func body() -> CharacterBody3D:
	return _player


func take_damage(amount: int) -> void:
	if health <= 0:
		return
	health = maxi(health - amount, 0)
	changed.emit(health, max_health)
	if health == 0:
		_respawn.call_deferred()


func _respawn() -> void:
	if _player:
		_player.global_transform = _start
		_player.velocity = Vector3.ZERO
	health = max_health
	changed.emit(health, max_health)
	respawned.emit()
	owner.show_message("You were knocked out! Back to the start.")
