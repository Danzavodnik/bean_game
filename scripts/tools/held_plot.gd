class_name HeldPlot
extends Node3D
## Odlingsrutan i handen. En genomskinlig ruta visar var den hamnar: grön = går bra, röd = går inte.
## Vänsterklick bygger. Q lyfter en tom ruta som spelaren tittar på, vad man än håller utom kannan och bönor.

## Så långt bort går det att bygga.
@export var build_reach: float = 5.0

const GOOD_COLOR: Color = Color(0.35, 1.0, 0.45, 0.5)
const BAD_COLOR: Color = Color(1.0, 0.3, 0.25, 0.5)

@onready var _preview: MeshInstance3D = $Preview
@onready var _preview_material: StandardMaterial3D = _preview.mesh.surface_get_material(0) as StandardMaterial3D


func _ready() -> void:
	_preview.top_level = true
	_preview.visible = false


func set_equipped(equipped: bool) -> void:
	visible = equipped
	if not equipped:
		_preview.visible = false


## Q är ledig: kannan och bönor slängs med samma tangent.
static func can_lift(player: Node3D, plot: Plantbox) -> bool:
	var camera := player.get_node("Head/Camera")
	return plot.is_movable() and not (camera.get_node("WateringCan") as Node3D).visible \
			and not (camera.get_node("HeldBean") as Node3D).visible


func _process(_delta: float) -> void:
	if not visible:
		return
	var point: Variant = _aimed_ground()
	_preview.visible = point != null and not _looks_at_plot()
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


## Ställer ner en ruta där spelaren siktar.
func build() -> void:
	var point: Variant = _aimed_ground()
	if point == null or _looks_at_plot():
		return
	if FarmPlots.find(self).place(FarmPlots.cell_at(point)):
		_inventory().remove_one(_inventory().selected)
	else:
		_say("You can't build here")


## Lyfter den tomma rutan som spelaren tittar på och tar fram den.
func lift() -> void:
	var plot := _interactor().get_collider() as Plantbox
	if plot == null or not can_lift(owner as Node3D, plot):
		return
	if _inventory().stack_slot(FarmPlots.ITEM_ID) < 0:
		_say("Inventory full")
	elif FarmPlots.find(self).remove(plot):
		_inventory().select(_inventory().add_stacked(FarmPlots.ITEM_ID))


## Punkten på marken mitt i siktet, eller null om den är för långt bort eller bakom något.
func _aimed_ground() -> Variant:
	var camera := get_parent() as Camera3D
	var from: Vector3 = camera.global_position
	var point: Variant = Plane.PLANE_XZ.intersects_ray(from, -camera.global_basis.z)
	if point == null or from.distance_to(point) > build_reach:
		return null
	var query := PhysicsRayQueryParameters3D.create(from, point + Vector3.UP * 0.1, 1, [(owner as CharacterBody3D).get_rid()])
	return point if get_world_3d().direct_space_state.intersect_ray(query).is_empty() else null


func _looks_at_plot() -> bool:
	return _interactor().get_collider() is Plantbox


func _interactor() -> RayCast3D:
	return get_node("../Interactor") as RayCast3D


func _inventory() -> Inventory:
	return owner.get_node("Inventory") as Inventory


func _say(text: String) -> void:
	owner.get_node("HUD").show_message(text)
