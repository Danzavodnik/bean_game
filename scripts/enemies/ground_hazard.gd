class_name GroundHazard
extends Node3D
## Eld, lera eller vatten på marken efter en böna. Går att hoppa över. Försvinner efter en stund,
## och direkt när bönan dör eller striden börjar om (clear_from).

enum Kind { FIRE, MUD, WATER }

const GROUP: StringName = &"ground_hazards"
const COLORS: Dictionary[Kind, Color] = {
	Kind.FIRE: Color(1.0, 0.42, 0.08, 0.8),
	Kind.MUD: Color(0.33, 0.21, 0.11, 0.95),
	Kind.WATER: Color(0.3, 0.55, 0.95, 0.65),
}
const CHARGED: Color = Color(1.0, 0.95, 0.35, 0.9)
const PLAYER_RADIUS: float = 0.15
## Hur högt över marken man måste vara för att inte röra den.
const REACH_UP: float = 0.3
const FADE_SECONDS: float = 0.3
## Så ofta kan elden på marken tända spelaren, oavsett hur många fläckar man står i.
const BURN_FRAMES: int = 60
const MUD_SPEED: float = 0.6

static var _next_burn_frame: int = 0

var kind: Kind
var radius: float = 0.5
var seconds_left: float = 1.0
var source: BeanEnemy

var _material: StandardMaterial3D


static func spawn(from: BeanEnemy, new_kind: Kind, at: Vector3, new_radius: float, seconds: float) -> GroundHazard:
	var hazard := GroundHazard.new()
	hazard.kind = new_kind
	hazard.radius = new_radius
	hazard.seconds_left = seconds
	hazard.source = from
	from.get_parent().add_child(hazard)
	# Strax ovanför odlingsrutornas kant, och aldrig exakt lika högt som en annan fläck.
	hazard.global_position = Vector3(at.x, from.home.y + randf_range(0.125, 0.145), at.z)
	return hazard


static func clear_from(bean: BeanEnemy) -> void:
	for hazard: GroundHazard in bean.get_tree().get_nodes_in_group(GROUP):
		if hazard.source == bean:
			hazard.queue_free()


func _ready() -> void:
	add_to_group(GROUP)
	_material = StandardMaterial3D.new()
	_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_material.albedo_color = COLORS[kind]
	if kind != Kind.MUD:
		_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var disc := CylinderMesh.new()
	disc.top_radius = radius
	disc.bottom_radius = radius
	disc.height = 0.01
	disc.radial_segments = 18
	disc.rings = 0
	disc.material = _material
	var model := MeshInstance3D.new()
	model.mesh = disc
	model.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(model)
	model.scale = Vector3(0.3, 1.0, 0.3)
	create_tween().tween_property(model, "scale", Vector3.ONE, 0.15)
	if kind == Kind.FIRE:
		add_child(_make_flames())


func _physics_process(delta: float) -> void:
	seconds_left -= delta
	if seconds_left <= 0.0 or not is_instance_valid(source):
		queue_free()
		return
	_material.albedo_color.a = COLORS[kind].a * minf(seconds_left / FADE_SECONDS, 1.0)
	var health := PlayerHealth.find(self)
	if health == null or not touches(health.body()):
		return
	if kind == Kind.MUD:
		PlayerSlow.of(health).slow(MUD_SPEED)
	elif kind == Kind.FIRE and Engine.get_physics_frames() >= _next_burn_frame:
		_next_burn_frame = Engine.get_physics_frames() + BURN_FRAMES
		var burning := health.owner.get_node_or_null("Burning") as PlayerBurning
		if burning:
			burning.add_stack()


func touches(body: Node3D) -> bool:
	var offset: Vector3 = body.global_position - global_position
	return Vector2(offset.x, offset.z).length() <= radius + PLAYER_RADIUS and offset.y < REACH_UP


## Vattnet blir gult och blinkar innan det slår till.
func charge(seconds: float) -> void:
	var tween := create_tween()
	for i: int in 4:
		tween.tween_property(_material, "albedo_color", CHARGED if i % 2 == 0 else COLORS[kind], seconds / 4.0)


func _make_flames() -> CPUParticles3D:
	var flame := SphereMesh.new()
	flame.radius = 0.06
	flame.height = 0.16
	flame.radial_segments = 5
	flame.rings = 2
	var glow := StandardMaterial3D.new()
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.albedo_color = Color(1.0, 0.7, 0.15)
	flame.material = glow
	var flames := CPUParticles3D.new()
	flames.mesh = flame
	flames.amount = clampi(roundi(radius * 14.0), 4, 14)
	flames.lifetime = 0.45
	flames.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	flames.emission_sphere_radius = radius * 0.7
	flames.direction = Vector3.UP
	flames.spread = 15.0
	flames.gravity = Vector3(0.0, 1.5, 0.0)
	flames.initial_velocity_min = 0.4
	flames.initial_velocity_max = 0.9
	flames.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return flames
