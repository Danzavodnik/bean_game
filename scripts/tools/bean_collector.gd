class_name BeanCollector
extends Node
## Bönor i världen och i snabbfältet. Fångar upp varje BeanDrop så att den tas med E i stället för
## att försvinna när man går på den, och lägger tillbaka den när man slänger den.

const DROP_SCENE_PATH: String = "res://scenes/enemies/bean_drop.tscn"
## Hur långt framför spelaren en slängd böna hamnar.
const THROW_DISTANCE: float = 1.2

var _next_number: int = 1
## Föremålets id -> kvalitet, för bönorna i snabbfältet.
var _qualities: Dictionary[StringName, PlantCare.Quality] = {}

@onready var _player: CharacterBody3D = get_parent() as CharacterBody3D
@onready var _inventory: Inventory = get_node("../Inventory") as Inventory


static func is_bean(id: StringName) -> bool:
	return BeanCatalog.of_bean(id) != null


func _ready() -> void:
	get_tree().node_added.connect(_on_node_added)


func quality_of(id: StringName) -> PlantCare.Quality:
	return _qualities.get(id, PlantCare.Quality.NORMAL)


## Varje böna får en egen plats, eftersom de kan ha olika kvalitet.
func take(species: BeanSpecies, quality: PlantCare.Quality) -> void:
	var id := StringName("%s_%d" % [species.id, _next_number])
	if _inventory.add_tool(id):
		_qualities[id] = quality
		_next_number += 1
		_inventory.select_tool(id)


## Lägger bönan på marken framför spelaren.
func drop(id: StringName) -> void:
	var camera := get_viewport().get_camera_3d()
	var space := _player.get_world_3d().direct_space_state
	var from: Vector3 = camera.global_position
	var to: Vector3 = from - camera.global_basis.z * THROW_DISTANCE
	var wall: Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, 1, [_player.get_rid()]))
	if not wall.is_empty():
		to = from.lerp(wall.position, 0.6)
	var floor_hit: Dictionary = space.intersect_ray(
		PhysicsRayQueryParameters3D.create(to, to + Vector3.DOWN * 10.0, 1, [_player.get_rid()]))
	var bean := (load(DROP_SCENE_PATH) as PackedScene).instantiate() as BeanDrop
	bean.species = BeanCatalog.of_bean(id)
	bean.quality = quality_of(id)
	_player.get_parent().add_child(bean)
	bean.global_position = (floor_hit.position if not floor_hit.is_empty() else to) + Vector3.UP * 0.12
	_inventory.remove_tool(id)
	_qualities.erase(id)


func _on_node_added(node: Node) -> void:
	if node is BeanDrop:
		_make_pickable.call_deferred(node)


func _make_pickable(bean: BeanDrop) -> void:
	# Stäng av att den försvinner när man går på den, och att dess yta skymmer siktet.
	bean.monitoring = false
	bean.collision_layer = 0
	var pickup := BeanPickup.new()
	if bean.species:
		pickup.species = bean.species
	pickup.quality = bean.quality
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 0.3
	shape.shape = sphere
	pickup.add_child(shape)
	bean.add_child(pickup)
