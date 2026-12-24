class_name HeldBean
extends Node3D
## Bönan i höger hand. I inspekterar: bönan lyfts fram, solen blänker i den i en sekund
## och statskortet visas. Tryck I igen för att sänka den. Q lägger den på marken.

const SKIN: Material = preload("res://materials/pal_skin.tres")
const SLEEVE: Material = preload("res://materials/pal_sleeve.tres")

const HAND_PLACE: Vector3 = Vector3(0.22, -0.2, -0.55)
const INSPECT_PLACE: Vector3 = Vector3(0.0, -0.06, -0.45)
const LIFT_TIME: float = 0.3
const GLINT_TIME: float = 1.0

var inspecting: bool = false

var _id: StringName
var _species: BeanSpecies = BeanCatalog.JUMPING
var _hand: Node3D
var _bean: Node3D
var _glint: MeshInstance3D
var _sun: OmniLight3D
var _tween: Tween

@onready var _card: BeanCard = owner.get_node("BeanCard") as BeanCard


func _ready() -> void:
	_build_hand()
	_build_bean()
	_build_glint()
	visible = false


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("drop_item"):
		(owner.get_node("BeanCollector") as BeanCollector).drop(_id)
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("inspect"):
		if inspecting:
			lower()
		else:
			inspect()


func set_equipped(equipped: bool, id: StringName = &"") -> void:
	_id = id
	if equipped:
		_species = BeanCatalog.of_bean(id)
		_show_species()
	_reset()
	visible = equipped


func inspect() -> void:
	if not visible or inspecting:
		return
	inspecting = true
	_hand.visible = false
	_glint.position.x = -0.08
	_tween = create_tween()
	_tween.tween_property(_bean, "position", INSPECT_PLACE, LIFT_TIME).set_trans(Tween.TRANS_SINE)
	_tween.parallel().tween_property(_bean, "rotation", Vector3(0.2, 0.0, 1.2), LIFT_TIME)
	# Solreflexen: en stjärna och ett ljus sveper över bönan i en sekund.
	_tween.tween_callback(_set_glint.bind(true))
	_tween.tween_method(_move_glint, 0.0, 1.0, GLINT_TIME)
	_tween.parallel().tween_property(_bean, "rotation:y", 0.9, GLINT_TIME)
	_tween.tween_callback(_set_glint.bind(false))
	_tween.tween_callback(_card.show_bean.bind(_card_info()))


## Sortens stats plus den här bönans egen kvalitet på sista raden.
func _card_info() -> BeanInfo:
	var quality: PlantCare.Quality = (owner.get_node("BeanCollector") as BeanCollector).quality_of(_id)
	var info := _species.info.duplicate() as BeanInfo
	info.stat_names = _species.info.stat_names + PackedStringArray(["Quality"])
	info.stat_values = _species.info.stat_values + PackedStringArray([PlantCare.NAMES[quality]])
	return info


func lower() -> void:
	_reset()


func _reset() -> void:
	if _tween:
		_tween.kill()
	inspecting = false
	_set_glint(false)
	_card.visible = false
	_hand.visible = true
	_bean.position = HAND_PLACE + Vector3(-0.01, 0.045, -0.03)
	_bean.rotation = Vector3(0.0, 0.3, 1.45)


func _set_glint(on: bool) -> void:
	_glint.visible = on
	_sun.visible = on


## progress 0-1: från vänster till höger över bönan, störst i mitten.
func _move_glint(progress: float) -> void:
	var sweep: float = lerpf(-0.07, 0.07, progress)
	var strength: float = sin(progress * PI)
	_glint.position = INSPECT_PLACE + Vector3(sweep, sweep * 0.3, 0.05)
	_glint.scale = Vector3.ONE * maxf(strength, 0.01)
	_glint.rotation.z = progress * PI * 0.5
	_sun.position = INSPECT_PLACE + Vector3(sweep, 0.05, 0.12)
	_sun.light_energy = strength * 1.5


func _build_hand() -> void:
	# Öppen handflata uppåt med underarm ner åt höger.
	_hand = Node3D.new()
	_hand.position = HAND_PLACE
	_hand.rotation_degrees = Vector3(22, 18, -8)
	add_child(_hand)
	var palm := BoxMesh.new()
	palm.size = Vector3(0.095, 0.03, 0.09)
	_part(_hand, palm, SKIN, Vector3.ZERO)
	for index: int in 4:
		_part(_hand, _capsule(0.012, 0.085), SKIN, Vector3(-0.035 + 0.0233 * index, 0.008, -0.07), Vector3(105, 0, 0))
	_part(_hand, _capsule(0.015, 0.08), SKIN, Vector3(-0.06, 0.012, -0.015), Vector3(90, 30, 0))
	_part(_hand, _cylinder(0.034, 0.042, 0.13), SKIN, Vector3(0, -0.002, 0.1), Vector3(90, 0, 0))
	_part(_hand, _cylinder(0.052, 0.064, 0.3), SLEEVE, Vector3(0, -0.002, 0.31), Vector3(90, 0, 0))


func _build_bean() -> void:
	_bean = Node3D.new()
	add_child(_bean)
	_show_species()


func _show_species() -> void:
	for old: Node in _bean.get_children():
		old.free()
	var model: MeshInstance3D = _species.make_model(0.14)
	model.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_bean.add_child(model)


func _build_glint() -> void:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1, 1, 0.9, 1))
	gradient.set_color(1, Color(1, 0.85, 0.4, 0))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.no_depth_test = true
	material.albedo_texture = texture
	# Två smala strålar i kors blir en stjärna.
	_glint = MeshInstance3D.new()
	add_child(_glint)
	for size: Vector2 in [Vector2(0.16, 0.012), Vector2(0.012, 0.16), Vector2(0.035, 0.035)]:
		var quad := QuadMesh.new()
		quad.size = size
		_part(_glint, quad, material, Vector3.ZERO)
	_sun = OmniLight3D.new()
	_sun.light_color = Color(1.0, 0.95, 0.75)
	_sun.omni_range = 0.4
	add_child(_sun)


func _part(parent: Node3D, mesh: Mesh, material: Material, at: Vector3, angle: Vector3 = Vector3.ZERO) -> void:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	part.position = at
	part.rotation_degrees = angle
	parent.add_child(part)


func _capsule(radius: float, height: float) -> CapsuleMesh:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	return mesh


func _cylinder(top: float, bottom: float, height: float) -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	return mesh
