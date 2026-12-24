class_name GroundMarker
extends Node3D
## En cirkel på marken som fylls inifrån och visar var och när ett anfall slår till.
## Bönan räknar själv ut träffen; cirkeln visar bara. Försvinner med bönan.

var source: BeanEnemy


static func spawn(from: BeanEnemy, at: Vector3, radius: float, seconds: float, color: Color) -> GroundMarker:
	var marker := GroundMarker.new()
	marker.source = from
	from.get_parent().add_child(marker)
	marker.global_position = Vector3(at.x, from.home.y + 0.15, at.z)
	marker._disc(radius, Color(color, 0.3))
	var fill: MeshInstance3D = marker._disc(radius, Color(color, 0.5))
	fill.position.y = 0.012
	fill.scale = Vector3(0.05, 1.0, 0.05)
	var tween := marker.create_tween()
	tween.tween_property(fill, "scale", Vector3.ONE, seconds)
	tween.tween_property(marker, "scale", Vector3(1.12, 1.0, 1.12), 0.12)
	tween.tween_callback(marker.queue_free)
	return marker


## Cirkeln gäller inte längre.
func cancel() -> void:
	queue_free()


func _physics_process(_delta: float) -> void:
	if not is_instance_valid(source) or source.state == BeanEnemy.State.DYING:
		queue_free()


func _disc(radius: float, color: Color) -> MeshInstance3D:
	var material := StandardMaterial3D.new()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = color
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = 0.008
	mesh.radial_segments = 36
	mesh.rings = 0
	mesh.material = material
	var disc := MeshInstance3D.new()
	disc.mesh = mesh
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(disc)
	return disc
