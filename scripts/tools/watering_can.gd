class_name WateringCan
extends Node3D
## Vattenkannan i spelarens hand. Häller bara visuellt; den påverkar inte jord eller frön än.
## Q slänger den; den ligger då kvar i världen och kan tas upp igen med E.

## load() i stället för preload(): scenen innehåller själv en vattenkanna (cirkelberoende).
const DROPPED_SCENE_PATH: String = "res://scenes/models/tools/dropped_watering_can.tscn"

const TOOL_ID: StringName = &"watering_can"

## Kastets fart framåt och uppåt (m/s).
@export var throw_speed: float = 4.0
@export var throw_lift: float = 1.5

@onready var _animation: AnimationPlayer = $AnimationPlayer
@onready var _water: CPUParticles3D = $Pivot/Water


func _ready() -> void:
	_water.emitting = false
	_animation.play(&"idle")


## _input, så att slänget går före allt annat som lyssnar på Q.
func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("drop_item"):
		drop()
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("use_tool") and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		pour()


## Lägger kannan i snabbfältet och tar fram den.
func pick_up() -> void:
	var inventory := _inventory()
	inventory.add_tool(TOOL_ID)
	inventory.select_tool(TOOL_ID)


func drop() -> void:
	if not visible:
		return
	var player := owner as CharacterBody3D
	var camera := get_parent() as Camera3D
	var forward: Vector3 = -camera.global_basis.z

	# Släpp kannan en bit framför kameran, men aldrig på andra sidan en vägg.
	var from: Vector3 = camera.global_position
	var to: Vector3 = from + forward * 0.8
	var query := PhysicsRayQueryParameters3D.create(from, to, 1, [player.get_rid()])
	var hit: Dictionary = player.get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		to = from.lerp(hit.position, 0.6)

	var body := (load(DROPPED_SCENE_PATH) as PackedScene).instantiate() as RigidBody3D
	player.get_parent().add_child(body)
	body.global_position = to
	body.global_rotation = Vector3(0.0, player.global_rotation.y, 0.0)
	body.linear_velocity = forward * throw_speed + Vector3.UP * throw_lift + player.velocity
	body.angular_velocity = camera.global_basis.x * -3.0

	_inventory().remove_tool(TOOL_ID)


func _inventory() -> Inventory:
	return owner.get_node("Inventory") as Inventory


func set_equipped(equipped: bool) -> void:
	visible = equipped
	_water.emitting = false
	_animation.play(&"idle")


func is_pouring() -> bool:
	return _animation.current_animation == &"pour"


func pour() -> void:
	if not visible or is_pouring():
		return
	_animation.play(&"pour")
	_animation.queue(&"idle")
