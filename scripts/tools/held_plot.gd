class_name HeldPlot
extends Node3D
## Odlingsrutan eller vattenspridaren i handen. En genomskinlig ruta visar var den hamnar: grön = går bra,
## röd = går inte. Blått visar vad en spridare når. Vänsterklick bygger.
## Q lyfter en tom ruta eller en spridare som spelaren tittar på, vad man än håller utom kannan och bönor.

## Så långt bort går det att bygga.
@export var build_reach: float = 5.0

const GOOD_COLOR: Color = Color(0.35, 1.0, 0.45, 0.5)
const BAD_COLOR: Color = Color(1.0, 0.3, 0.25, 0.5)

var _id: StringName
## En blå ruta för varje plats som spridaren i handen når.
var _reach_tiles: Array[MeshInstance3D] = []

@onready var _frame: Node3D = $Frame
@onready var _sprinkler: Node3D = $Sprinkler
@onready var _preview: MeshInstance3D = $Preview
@onready var _preview_material: StandardMaterial3D = _preview.mesh.surface_get_material(0) as StandardMaterial3D


func _ready() -> void:
	_preview.top_level = true
	_preview.visible = false
	$ReachTile.visible = false


func set_equipped(id: StringName) -> void:
	visible = BuildItems.exists(id)
	_id = id
	var sprinkler: SprinklerType = BuildItems.sprinkler(id)
	_frame.visible = sprinkler == null
	_sprinkler.visible = sprinkler != null
	_preview.visible = false
	for tile: MeshInstance3D in _reach_tiles:
		tile.queue_free()
	_reach_tiles.clear()
	if sprinkler:
		for offset: Vector2i in sprinkler.reach:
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
		_preview.global_transform = Transform3D(Basis.IDENTITY, FarmPlots.center_of(cell) + Vector3.UP * 0.07)
		_preview_material.albedo_color = GOOD_COLOR if FarmPlots.find(self).can_build(cell) else BAD_COLOR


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
	if FarmPlots.find(self).place(FarmPlots.cell_at(point), _id):
		_inventory().remove_one(_inventory().selected)
	else:
		_say("You can't build here")


## Lyfter den tomma rutan eller spridaren som spelaren tittar på och tar fram den.
func lift() -> void:
	var piece := _interactor().get_collider() as Interactable
	if piece == null or not can_lift(owner as Node3D, piece):
		return
	var id: StringName = FarmPlots.movable_id(piece)
	if _inventory().stack_slot(id) < 0:
		_say("Inventory full")
	elif FarmPlots.find(self).remove(piece):
		_inventory().select(_inventory().add_stacked(id))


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
	return target is Plantbox or target is Sprinkler


func _interactor() -> RayCast3D:
	return get_node("../Interactor") as RayCast3D


func _inventory() -> Inventory:
	return owner.get_node("Inventory") as Inventory


func _say(text: String) -> void:
	owner.get_node("HUD").show_message(text)
