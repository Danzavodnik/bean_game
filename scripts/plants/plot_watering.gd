class_name PlotWatering
extends Node
## Håller reda på vilken odlingsruta spelaren tittar på och vattnar den medan vänster musknapp hålls nere.
## En enda nod för alla rutor, så att många rutor inte styr kannan samtidigt.

## Tider i kannans "pour"-animation (sekunder): vattnet börjar, lutningen hålls, vattnet slutar.
const WATER_START_TIME: float = 0.38
const POUR_HOLD_TIME: float = 1.0
const WATER_END_TIME: float = 1.55

var _looked_at: Plantbox


func _process(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var interactor := camera.get_node_or_null("Interactor") as RayCast3D
	_focus(interactor.get_collider() as Plantbox if interactor else null)
	if _hold_pour(camera) and _looked_at:
		_looked_at.add_water(delta * _looked_at.water_per_second)


func _focus(plot: Plantbox) -> void:
	if is_instance_valid(_looked_at):
		_looked_at.focused = false
	_looked_at = plot
	if plot:
		plot.focused = true


## Håller kannan lutad så länge knappen är nere. True medan vattnet rinner.
func _hold_pour(camera: Camera3D) -> bool:
	var can := camera.get_node_or_null("WateringCan") as WateringCan
	if can == null:
		return false
	var animation := can.get_node("AnimationPlayer") as AnimationPlayer
	var held: bool = can.visible and Input.is_action_pressed("use_tool") \
			and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	if held and not can.is_pouring():
		can.pour()
	# Pausa mitt i hällningen medan knappen hålls; annars spelas animationen klart.
	var paused: bool = held and can.is_pouring() and animation.current_animation_position >= POUR_HOLD_TIME
	animation.speed_scale = 0.0 if paused else 1.0
	if not held or not can.is_pouring():
		return false
	var position_in_pour: float = animation.current_animation_position
	return position_in_pour >= WATER_START_TIME and position_in_pour <= WATER_END_TIME
