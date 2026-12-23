class_name PlantGrowth
extends Node3D
## Låter en planterad böna växa i realtid och visar den (modell om arten har en, annars greybox).

signal stage_changed(stage: Stage)

enum Stage { EMPTY, SEED, SPROUT, GROWING, MATURE }

const SEGMENT_HEIGHT: float = 0.25
## Höga arter får längre segment i stället för fler, så att 60 m inte blir tungt.
const MAX_SEGMENTS: int = 40

const STEM_MATERIAL: Material = preload("res://materials/pal_bean_plant.tres")
const SEED_MATERIAL: Material = preload("res://materials/pal_fence.tres")
const BEAN_MATERIAL: Material = preload("res://materials/pal_money.tres")

var species: BeanSpecies
var stage: Stage = Stage.EMPTY
var elapsed: float = 0.0

var _visual: Node3D
var _animation: AnimationPlayer
var _segments: Array[Node3D] = []
var _seed: MeshInstance3D
var _bean: MeshInstance3D


func _ready() -> void:
	set_process(false)


func plant(new_species: BeanSpecies) -> void:
	clear()
	species = new_species
	_build_visual()
	set_process(true)
	advance(0.0)


func clear() -> void:
	set_process(false)
	species = null
	elapsed = 0.0
	_segments.clear()
	_animation = null
	if _visual:
		_visual.queue_free()
		_visual = null
	_set_stage(Stage.EMPTY)


## 0 = nysådd, 1 = mogen.
func progress() -> float:
	if species == null:
		return 0.0
	return clampf(elapsed / maxf(species.grow_time, 0.01), 0.0, 1.0)


func advance(seconds: float) -> void:
	if species == null:
		return
	elapsed += seconds
	var amount: float = progress()
	_update_visual(amount)
	if amount >= 1.0:
		set_process(false)
		_set_stage(Stage.MATURE)
	elif amount >= 0.3:
		_set_stage(Stage.GROWING)
	elif amount >= 0.1:
		_set_stage(Stage.SPROUT)
	else:
		_set_stage(Stage.SEED)


func _process(delta: float) -> void:
	advance(delta)


func _set_stage(new_stage: Stage) -> void:
	if new_stage == stage:
		return
	stage = new_stage
	stage_changed.emit(stage)


func _build_visual() -> void:
	if species.model_scene:
		_visual = species.model_scene.instantiate() as Node3D
		add_child(_visual)
		var players: Array[Node] = _visual.find_children("*", "AnimationPlayer", true, false)
		if not players.is_empty() and (players[0] as AnimationPlayer).has_animation(&"grow"):
			_animation = players[0]
			_animation.play(&"grow")
			_animation.pause()
		return

	_visual = Node3D.new()
	add_child(_visual)
	_seed = _add_sphere(_visual, 0.06, Vector3(0, 0.03, 0), SEED_MATERIAL)
	var count: int = clampi(ceili(species.max_height / SEGMENT_HEIGHT), 1, MAX_SEGMENTS)
	var height: float = species.max_height / count
	for i in count:
		var segment := Node3D.new()
		segment.position.y = i * height
		_visual.add_child(segment)
		var stem := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.025
		mesh.bottom_radius = 0.03
		mesh.height = height
		mesh.radial_segments = 8
		stem.mesh = mesh
		stem.material_override = STEM_MATERIAL
		stem.position.y = height * 0.5
		segment.add_child(stem)
		var side: float = 1.0 if i % 2 == 0 else -1.0
		var leaf: MeshInstance3D = _add_sphere(segment, 0.1, Vector3(0.11 * side, height * 0.7, 0), STEM_MATERIAL)
		leaf.scale = Vector3(1.0, 0.25, 0.65)
		_segments.append(segment)
	_bean = _add_sphere(_visual, 0.09, Vector3(0, species.max_height + 0.08, 0), BEAN_MATERIAL)
	_bean.scale = Vector3(0.8, 1.5, 0.8)


func _update_visual(amount: float) -> void:
	if _animation:
		_animation.seek(amount * _animation.current_animation_length, true)
		return
	if _segments.is_empty():
		return
	var grown: float = amount * _segments.size()
	for i in _segments.size():
		var part: float = clampf(grown - i, 0.0, 1.0)
		_segments[i].visible = part > 0.0
		_segments[i].scale = Vector3.ONE * maxf(part, 0.01)
	_seed.visible = amount < 0.1
	_bean.visible = amount >= 1.0


func _add_sphere(parent: Node3D, radius: float, at: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 10
	mesh.rings = 6
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	parent.add_child(instance)
	return instance
