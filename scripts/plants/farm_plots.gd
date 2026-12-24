class_name FarmPlots
extends Node3D
## Rutnätet på gården: vilka odlingsrutor som står var, och var det går att bygga.
## En ruta är 1 x 1 m. Rutorna är barn till den här noden; de som finns i scenen är med från start.

signal changed

const GROUP: StringName = &"farm_plots"
## Rutans id i snabbfältet.
const ITEM_ID: StringName = &"plot"
const PLANTBOX: PackedScene = preload("res://scenes/plantbox.tscn")
const YARD_CENTER: Vector3 = Vector3(0, 0, -10)
## Bönor landar inte närmare staketet än så här.
const FENCE_MARGIN: float = 1.0

@export var plot_price: int = 50
## Gården innanför staketet (x och z).
@export var yard: Rect2 = Rect2(-15, -20, 30, 20)
## Här går det inte att bygga: skjulet, skjuldörren, leveransplatsen och grinden (x och z).
@export var keep_clear: Array[Rect2] = [
	Rect2(-15, -20, 8, 10),
	Rect2(-7, -14, 3, 4),
	Rect2(-7, -20, 3, 6),
	Rect2(13, -8, 2, 4),
]

var _plots: Dictionary[Vector2i, Plantbox] = {}


func _ready() -> void:
	add_to_group(GROUP)
	for child: Node in get_children():
		if child is Plantbox:
			_register(child, cell_at(child.global_position))


static func find(from: Node) -> FarmPlots:
	return from.get_tree().get_first_node_in_group(GROUP) as FarmPlots


static func cell_at(point: Vector3) -> Vector2i:
	return Vector2i(floori(point.x), floori(point.z))


static func center_of(cell: Vector2i) -> Vector3:
	return Vector3(cell.x + 0.5, 0.0, cell.y + 0.5)


func all() -> Array[Plantbox]:
	return _plots.values()


func count(state: Plantbox.State) -> int:
	return all().filter(func(plot: Plantbox) -> bool: return plot.state == state).size()


func can_build(cell: Vector2i) -> bool:
	return not _plots.has(cell) and yard.encloses(Rect2(cell, Vector2.ONE)) and not _is_kept_clear(center_of(cell))


## Öppen mark där en böna kan landa. Det får stå en ruta där.
func is_open_ground(point: Vector3) -> bool:
	return inside_fence(point).is_equal_approx(point) and not _is_kept_clear(point)


## Närmaste punkt som inte är för nära staketet.
func inside_fence(point: Vector3) -> Vector3:
	var area: Rect2 = yard.grow(-FENCE_MARGIN)
	return Vector3(clampf(point.x, area.position.x, area.end.x), point.y, clampf(point.z, area.position.y, area.end.y))


func place(cell: Vector2i) -> bool:
	if not can_build(cell):
		return false
	var plot := PLANTBOX.instantiate() as Plantbox
	add_child(plot)
	_register(plot, cell)
	return true


## Tar bort en tom ruta från marken.
func remove(plot: Plantbox) -> bool:
	var cell: Vector2i = cell_at(plot.global_position)
	if not plot.is_movable() or _plots.get(cell) != plot:
		return false
	_plots.erase(cell)
	plot.queue_free()
	_update_edges_around(cell)
	changed.emit()
	return true


func _register(plot: Plantbox, cell: Vector2i) -> void:
	_plots[cell] = plot
	plot.global_position = center_of(cell)
	_update_edges_around(cell)
	changed.emit()


func _update_edges_around(cell: Vector2i) -> void:
	for near: Vector2i in [cell, cell + Vector2i.UP, cell + Vector2i.DOWN, cell + Vector2i.LEFT, cell + Vector2i.RIGHT]:
		if _plots.has(near):
			# Norr är -z, alltså UP i rutnätet.
			_plots[near].show_edges(not _plots.has(near + Vector2i.UP), not _plots.has(near + Vector2i.DOWN),
					not _plots.has(near + Vector2i.RIGHT), not _plots.has(near + Vector2i.LEFT))


func _is_kept_clear(point: Vector3) -> bool:
	return keep_clear.any(func(area: Rect2) -> bool: return area.has_point(Vector2(point.x, point.z)))
