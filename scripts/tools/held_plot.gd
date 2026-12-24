class_name HeldPlot
extends Node3D
## Odlingsrutan eller maskinen i handen. En genomskinlig ruta visar var den hamnar: grön = går bra,
## röd = går inte. Blått visar vad en maskin når. Vänsterklick bygger.
## Q lyfter en tom ruta eller maskin som spelaren tittar på, vad man än håller utom kannan och bönor.

## Så långt bort går det att bygga.
@export var build_reach: float = 5.0

const GOOD_COLOR: Color = Color(0.35, 1.0, 0.45, 0.5)
const BAD_COLOR: Color = Color(1.0, 0.3, 0.25, 0.5)

var _id: StringName
## Null för en odlingsruta.
var _machine: MachineType
## Maskinens modell i handen.
var _machine_model: Node3D
## En blå ruta för varje plats som maskinen i handen når.
var _reach_tiles: Array[MeshInstance3D] = []

@onready var _frame: Node3D = $Frame
@onready var _preview: MeshInstance3D = $Preview
@onready var _preview_material: StandardMaterial3D = _preview.mesh.surface_get_material(0) as StandardMaterial3D


func _ready() -> void:
	_preview.top_level = true
	_preview.visible = false
	$ReachTile.visible = false


func set_equipped(id: StringName) -> void:
	visible = BuildItems.exists(id)
	_id = id
	_machine = BuildItems.machine(id)
	_frame.visible = _machine == null
	if _machine_model:
		_machine_model.queue_free()
		_machine_model = null
	_preview.visible = false
	for tile: MeshInstance3D in _reach_tiles:
		tile.queue_free()
	_reach_tiles.clear()
	if _machine:
		_machine_model = (load(_machine.model_path) as PackedScene).instantiate() as Node3D
		_machine_model.position = Vector3(-0.02, -0.08, 0.0)
		_machine_model.scale = Vector3.ONE * _machine.held_scale
		add_child(_machine_model)
		for offset: Vector2i in _machine.reach:
			var tile := $ReachTile.duplicate() as MeshInstance3D
			tile.visible = true
			tile.position = Vector3(offset.x, 0.0, offset.y)
			_preview.add_child(tile)
			_reach_tiles.append(tile)


## Q är ledig: kannan och bönor slängs med samma tangent.
static func can_lift(player: Node3D, piece: Interactable) -> bool:
	var camera := player.get_node("Head/Camera")
	return FarmPlots.movable_id(piece) != Inventory.EMPTY and not (camera.get_node("WateringCan") as Node3D).visible \
			and not (camera.get_node("HeldBean") as Node3D).visible


func _process(_delta: float) -> void:
	if not visible:
		return
	var point: Variant = _aimed_ground()
	_preview.visible = point != null and not _looks_at_piece()
	if _preview.visible:
		var cell: Vector2i = FarmPlots.cell_at(point)
		_preview.global_transform = _preview_place(cell)
		_preview_material.albedo_color = GOOD_COLOR if _can_place(cell) else BAD_COLOR


func _unhandled_input(event: InputEvent) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	if event.is_action_pressed("use_tool") and visible:
		build()
	elif event.is_action_pressed("drop_item"):
		lift()


## Ställer ner det som hålls där spelaren siktar.
func build() -> void:
	var point: Variant = _aimed_ground()
	if point == null or _looks_at_piece():
		return
	var cell: Vector2i = FarmPlots.cell_at(point)
	if _can_place(cell) and FarmPlots.find(self).place(cell, _id, _turn_towards_player()):
		_inventory().remove_one(_inventory().selected)
	else:
		_say("You can't build here")


## Lyfter den tomma rutan eller maskinen som spelaren tittar på och tar fram den.
func lift() -> void:
	var piece := _interactor().get_collider() as Interactable
	if piece == null or not can_lift(owner as Node3D, piece):
		return
	var id: StringName = FarmPlots.movable_id(piece)
	if _inventory().stack_slot(id) < 0:
		_say("Inventory full")
	elif FarmPlots.find(self).remove(piece):
		_inventory().select(_inventory().add_stacked(id))


## Förhandsvisningen täcker alla rutor som en stor maskin tar.
func _preview_place(cell: Vector2i) -> Transform3D:
	var up: Vector3 = Vector3.UP * 0.07
	if _machine == null or _machine.size == Vector2i.ONE:
		return Transform3D(Basis.IDENTITY, FarmPlots.center_of(cell) + up)
	var turn: float = _turn_towards_player()
	var size: Vector3 = Vector3(_machine.size.x, 1.0, _machine.size.y)
	return Transform3D(Basis(Vector3.UP, turn) * Basis.from_scale(size), FarmPlots.middle_of(FarmPlots.cells_of(_machine, cell, turn)) + up)


## Alla rutor måste vara lediga, och en stor maskin får inte hamna på spelaren.
func _can_place(cell: Vector2i) -> bool:
	var farm := FarmPlots.find(self)
	if _machine == null:
		return farm.can_build(cell)
	for covered: Vector2i in FarmPlots.cells_of(_machine, cell, _turn_towards_player()):
		var offset: Vector3 = (owner as Node3D).global_position - FarmPlots.center_of(covered)
		if not farm.can_build(covered) or (_machine.solid and maxf(absf(offset.x), absf(offset.z)) < 0.85):
			return false
	return true


## Framsidan (+z) mot spelaren, i hela kvarts varv.
func _turn_towards_player() -> float:
	return snappedf((owner as Node3D).global_rotation.y, PI * 0.5)


## Punkten på marken mitt i siktet, eller null om den är för långt bort eller bakom något.
func _aimed_ground() -> Variant:
	var camera := get_parent() as Camera3D
	var from: Vector3 = camera.global_position
	var point: Variant = Plane.PLANE_XZ.intersects_ray(from, -camera.global_basis.z)
	if point == null or from.distance_to(point) > build_reach:
		return null
	var query := PhysicsRayQueryParameters3D.create(from, point + Vector3.UP * 0.1, 1, [(owner as CharacterBody3D).get_rid()])
	return point if get_world_3d().direct_space_state.intersect_ray(query).is_empty() else null


func _looks_at_piece() -> bool:
	var target: Object = _interactor().get_collider()
	return target is Plantbox or target is Machine


func _interactor() -> RayCast3D:
	return get_node("../Interactor") as RayCast3D


func _inventory() -> Inventory:
	return owner.get_node("Inventory") as Inventory


func _say(text: String) -> void:
	owner.get_node("HUD").show_message(text)
