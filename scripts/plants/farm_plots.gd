class_name FarmPlots
extends Node3D
## Rutnätet på gården: vilka odlingsrutor och maskiner som står var, och var det går att bygga.
## En ruta är 1 x 1 m. Rutorna är barn till den här noden; de som finns i scenen är med från start.

signal changed

const GROUP: StringName = &"farm_plots"
const PLANTBOX: PackedScene = preload("res://scenes/plantbox.tscn")
const YARD_CENTER: Vector3 = Vector3(0, 0, -10)
## Bönor landar inte närmare staketet än så här.
const FENCE_MARGIN: float = 1.0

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
var _machines: Dictionary[Vector2i, Machine] = {}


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


## Odlingsrutan på platsen, eller null.
func plot_at(cell: Vector2i) -> Plantbox:
	return _plots.get(cell)


## Alla maskiner av en sort.
func machines(id: StringName) -> Array[Machine]:
	return _machines.values().filter(func(machine: Machine) -> bool: return machine.type.id == id)


func count(state: Plantbox.State) -> int:
	return all().filter(func(plot: Plantbox) -> bool: return plot.state == state).size()


func can_build(cell: Vector2i) -> bool:
	return not _plots.has(cell) and not _machines.has(cell) \
			and yard.encloses(Rect2(cell, Vector2.ONE)) and not _is_kept_clear(center_of(cell))


## Öppen mark där en böna kan landa. Det får stå en odlingsruta där, men ingen stor maskin.
func is_open_ground(point: Vector3) -> bool:
	var machine: Machine = _machines.get(cell_at(point))
	if machine and machine.type.solid:
		return false
	return inside_fence(point).is_equal_approx(point) and not _is_kept_clear(point)


## Närmaste punkt som inte är för nära staketet.
func inside_fence(point: Vector3) -> Vector3:
	var area: Rect2 = yard.grow(-FENCE_MARGIN)
	return Vector3(clampf(point.x, area.position.x, area.end.x), point.y, clampf(point.z, area.position.y, area.end.y))


## Ställer ut en odlingsruta eller en maskin. turn är maskinens vridning i radianer.
func place(cell: Vector2i, id: StringName = BuildItems.PLOT, turn: float = 0.0) -> bool:
	if not can_build(cell):
		return false
	if id == BuildItems.PLOT:
		var plot := PLANTBOX.instantiate() as Plantbox
		add_child(plot)
		_register(plot, cell)
		return true
	var type: MachineType = BuildItems.machine(id)
	var machine := (load(type.scene_path) as PackedScene).instantiate() as Machine
	machine.type = type
	_machines[cell] = machine
	add_child(machine)
	machine.global_position = center_of(cell)
	machine.rotation.y = turn
	changed.emit()
	return true


## Id i snabbfältet för något som går att lyfta just nu, annars tomt.
static func movable_id(piece: Node) -> StringName:
	if piece is Machine and piece.is_movable():
		return piece.type.id
	return BuildItems.PLOT if piece is Plantbox and piece.is_movable() else Inventory.EMPTY


## Tar bort en tom ruta eller maskin från marken.
func remove(piece: Interactable) -> bool:
	if movable_id(piece) == Inventory.EMPTY:
		return false
	var cell: Vector2i = cell_at(piece.global_position)
	if not _plots.erase(cell) and not _machines.erase(cell):
		return false
	piece.queue_free()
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
