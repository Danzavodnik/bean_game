class_name MixingTable
extends Node3D
## Det som syns på blandningsbordet: skålarna på hyllorna, stora skålen, skeden, pulvret och fröna.
## MixingGame flyttar sakerna; det här skriptet visar bara hur de ser ut.

const BOWL_CENTER: Vector3 = Vector3(0.0, 0.86, 0.2)
## Så långt från mitten når skeden.
const STIR_RADIUS: float = 0.19
## Hur reaktionen ser ut för varje element: färg, lyft och fart.
const REACTIONS: Dictionary[BeanSpecies.Element, Array] = {
	BeanSpecies.Element.EARTH: [Color(0.6, 0.45, 0.25), -2.0, 1.1],
	BeanSpecies.Element.FIRE: [Color(1.0, 0.5, 0.1), 1.5, 0.7],
	BeanSpecies.Element.WATER: [Color(0.5, 0.8, 1.0), 0.6, 0.5],
	BeanSpecies.Element.LIGHTNING: [Color(1.0, 0.95, 0.4), 0.0, 2.2],
	BeanSpecies.Element.NONE: [Color(0.8, 0.78, 0.7), 0.3, 0.3],
}

var homes: Array[Vector3] = []
var spoon_home: Transform3D

var _heap_material: ShaderMaterial
## Fröna i den stora skålen.
var _sunk: Array[Node3D] = []

## Pulver 1, pulver 2 och frön.
@onready var bowls: Array[Node3D] = [$BowlA, $BowlB, $SeedBowl]
@onready var spoon: Node3D = $Spoon
@onready var stream: CPUParticles3D = $Stream
@onready var _loose: Node3D = $SeedBowl/Seeds
@onready var _heap: MeshInstance3D = $Heap
@onready var _mixed_seeds: Node3D = $MixedSeeds
@onready var _burst: CPUParticles3D = $Burst
@onready var _reactions: Array[CPUParticles3D] = [$ReactionA, $ReactionB]


func _ready() -> void:
	for bowl: Node3D in bowls:
		homes.append(bowl.position)
	spoon_home = spoon.transform
	_heap_material = _heap.material_override.duplicate() as ShaderMaterial
	_heap.material_override = _heap_material
	clear()


func clear() -> void:
	show_choice([null, null], null, 0)
	_heap.visible = false
	_clear(_mixed_seeds)
	_sunk.clear()
	rest()


## Allt tillbaka på hyllorna och alla effekter av.
func rest() -> void:
	for index: int in bowls.size():
		bowls[index].position = homes[index]
		bowls[index].rotation = Vector3.ZERO
	spoon.transform = spoon_home
	stream.emitting = false
	for reaction: CPUParticles3D in _reactions:
		reaction.emitting = false


## Fyller skålarna på hyllorna med det spelaren har valt.
func show_choice(powders: Array, seeds: BeanSpecies, count: int) -> void:
	for index: int in 2:
		_show_powder(index, powders[index], 1.0 if powders[index] else 0.0)
	_clear(_loose)
	if seeds:
		for i: int in count:
			_loose.add_child(_make_seed(seeds, i))


## Visar en blandning precis så långt som den har kommit.
func show_batch(batch: MixBatch) -> void:
	for index: int in 2:
		_show_powder(index, batch.powders[index], batch.powder_left[index])
	var colors: Array[Color] = [_color(batch.powders[0]), _color(batch.powders[1])]
	_heap.visible = batch.powder_left[0] < 1.0 or batch.powder_left[1] < 1.0
	_heap_material.set_shader_parameter("color_a", colors[0])
	_heap_material.set_shader_parameter("color_b", colors[1])
	_heap_material.set_shader_parameter("color_mix", _color(batch.result))
	_heap_material.set_shader_parameter("fill_a", sqrt(1.0 - batch.powder_left[0]))
	_heap_material.set_shader_parameter("fill_b", sqrt(1.0 - batch.powder_left[1]))
	_heap_material.set_shader_parameter("twist", minf(batch.turned, 5.0) * 2.4)
	_heap_material.set_shader_parameter("angle", batch.turned * TAU * 0.35)
	_heap_material.set_shader_parameter("blend", smoothstep(0.35, 1.0, batch.stirred))
	_heap_material.set_shader_parameter("glow", batch.seeds_stirred * 0.5)
	_mixed_seeds.rotation.y = -batch.turned * TAU * 0.6
	for index: int in 2:
		var look: Array = REACTIONS.get(batch.powders[index].element, REACTIONS[BeanSpecies.Element.NONE])
		_reactions[index].color = look[0]
		_reactions[index].gravity = Vector3(0.0, look[1], 0.0)
		_reactions[index].initial_velocity_max = look[2]


func set_reacting(on: bool) -> void:
	for reaction: CPUParticles3D in _reactions:
		reaction.emitting = on


## Flyttar ett frö från fröskålen till den stora skålen med ett litet plums.
func drop_seed(seeds: BeanSpecies, from: Vector3) -> void:
	if _loose.get_child_count() > 0:
		_loose.get_child(_loose.get_child_count() - 1).free()
	var bean := _make_seed(seeds, _sunk.size())
	var spot: Vector3 = bean.position * 1.35
	_mixed_seeds.add_child(bean)
	_sunk.append(bean)
	bean.global_position = to_global(from)
	var tween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(bean, "position", spot, 0.22)
	tween.tween_property(bean, "scale", Vector3(1.4, 0.6, 1.4), 0.05)
	tween.tween_property(bean, "scale", Vector3.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Slutet: fröna byter sort, hoppar upp ur skålen och glittrar.
func celebrate(result: BeanSpecies, amount: int) -> void:
	set_reacting(false)
	_heap.visible = false
	_clear(_mixed_seeds)
	_sunk.clear()
	_burst.color = _color(result).lightened(0.35)
	_burst.restart()
	for i: int in amount:
		var bean := _make_seed(result, i)
		_mixed_seeds.add_child(bean)
		var spot: Vector3 = bean.position * 1.9 + Vector3.UP * 0.3
		bean.position = Vector3.ZERO
		var tween := bean.create_tween()
		tween.tween_property(bean, "position", spot, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(bean, "scale", Vector3.ONE * 1.8, 0.45)
		tween.tween_property(bean, "rotation:y", bean.rotation.y + TAU, 1.6)


func _show_powder(index: int, species: BeanSpecies, left: float) -> void:
	var fill := bowls[index].get_node("Fill") as MeshInstance3D
	fill.visible = species != null and left > 0.0
	if species:
		fill.material_override = species.material
	fill.position.y = lerpf(0.02, 0.085, left)
	var width: float = lerpf(0.55, 0.95, left)
	fill.scale = Vector3(width, 1.0, width)


## Små bönor i en spiral, så att de inte ligger i varandra.
func _make_seed(species: BeanSpecies, index: int) -> Node3D:
	var holder := Node3D.new()
	var model := species.make_model(0.075)
	model.rotate_x(PI * 0.5)
	holder.add_child(model)
	holder.position = Vector3.RIGHT.rotated(Vector3.UP, index * 2.4) * (0.03 + 0.022 * index)
	holder.rotation.y = index * 1.7
	return holder


static func _color(species: BeanSpecies) -> Color:
	return (species.material as StandardMaterial3D).albedo_color


func _clear(parent: Node) -> void:
	for old: Node in parent.get_children():
		old.free()
