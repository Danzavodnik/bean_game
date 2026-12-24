class_name MixingGame
extends CanvasLayer
## Själva blandandet: kameran glider in över bordet och spelaren drar skålarna och skeden med musen.
## Esc eller E avbryter, och det gör också ett slag från en böna. Allt ligger då kvar på bordet.

const CAMERA_TIME: float = 0.45
const CAMERA_FOV: float = 48.0
## Höjd som skålarna bärs på.
const CARRY_HEIGHT: float = 1.2
const POUR_DISTANCE: float = 0.3
const POUR_ANGLE: float = 1.95
const POUR_SECONDS: float = 1.3
## Det sista pulvret sitter fast tills man skakar skålen.
const STICKY_PART: float = 0.15
const SEED_SECONDS: float = 0.18
const GRAB_DISTANCE: float = 0.24
const CELEBRATE_SECONDS: float = 2.4
const HINTS: Dictionary[MixBatch.Step, String] = {
	MixBatch.Step.POUR: "Drag a powder bowl over the big bowl",
	MixBatch.Step.STIR: "Drag the spoon in circles",
	MixBatch.Step.SEEDS: "Now drag the seeds over the bowl",
	MixBatch.Step.STIR_SEEDS: "Stir the seeds in",
}

enum Held { NOTHING, BOWL, SPOON }

var player: FirstPersonController
var station: MixingStation

var _table: MixingTable
var _camera: Camera3D
var _camera_home: Transform3D
var _camera_fov: float
var _last_health: int = 0

var _mouse: Vector2 = Vector2.ZERO
var _held: Held = Held.NOTHING
var _bowl: int = -1
var _velocities: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]
var _next_seed_in: float = 0.0
var _stir_angle: float = 0.0
var _stir_speed: float = 0.0
var _celebrate_left: float = 0.0
var _time: float = 0.0

var _picker: MixingPicker
var _hint: Label
var _speed_hint: Label
var _bar: ProgressBar


func _ready() -> void:
	layer = 10
	_table = station.table
	player.control_enabled = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_build_screen()
	_move_camera_in()
	var health := player.get_node("HUD/Health") as PlayerHealth
	_last_health = health.health
	health.changed.connect(_on_health_changed)
	if station.batch:
		_begin()
	else:
		_pick()


func _input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("interact"):
		close()
	# Inga tangenter når spelaren under tiden.
	get_viewport().set_input_as_handled()


func close() -> void:
	_camera.top_level = false
	_camera.transform = _camera_home
	_camera.fov = _camera_fov
	_show_player(true)
	player.control_enabled = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if station.batch:
		_table.rest()
	else:
		_table.clear()
	queue_free()


func _process(delta: float) -> void:
	_time += delta
	if _celebrate_left > 0.0:
		_celebrate_left -= delta
		if _celebrate_left <= 0.0:
			_table.clear()
			_pick()
		return
	var batch: MixBatch = station.batch
	if batch == null:
		return
	_move_bowls(delta)
	match batch.step():
		MixBatch.Step.POUR:
			_pour(batch, delta)
		MixBatch.Step.SEEDS:
			_pour_seeds(batch, delta)
		MixBatch.Step.STIR, MixBatch.Step.STIR_SEEDS:
			_stir(batch, delta)
	_table.show_batch(batch)
	_bar.value = batch.progress()
	_hint.text = HINTS.get(batch.step(), "")
	if not batch.step() in [MixBatch.Step.STIR, MixBatch.Step.STIR_SEEDS, MixBatch.Step.DONE]:
		_speed_hint.text = ""
	_table.set_reacting(batch.stirred > 0.5 and batch.seeds_stirred < 1.0)
	if batch.step() == MixBatch.Step.DONE:
		_finish()


# --- Ta tag och släppa ---

func _on_table_input(event: InputEvent) -> void:
	if event is InputEventMouse:
		_mouse = event.position
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_grab()
		else:
			_held = Held.NOTHING


func _grab() -> void:
	if station.batch == null or _held != Held.NOTHING:
		return
	for index: int in _table.bowls.size():
		if _can_grab_bowl(index):
			var at: Vector3 = _table.bowls[index].position
			if _pointer(at.y + 0.05).distance_to(at + Vector3.UP * 0.05) <= GRAB_DISTANCE:
				_held = Held.BOWL
				_bowl = index
				return
	if _is_stirring():
		var center: Vector3 = MixingTable.BOWL_CENTER
		var by_bowl: bool = _pointer(center.y).distance_to(center) <= 0.36
		if by_bowl or _pointer(_table.spoon.position.y).distance_to(_table.spoon.position) <= GRAB_DISTANCE:
			_held = Held.SPOON
			_stir_angle = _angle_of(_pointer(center.y))


func _can_grab_bowl(index: int) -> bool:
	var batch: MixBatch = station.batch
	if index == 2:
		return batch.step() == MixBatch.Step.SEEDS
	return batch.step() == MixBatch.Step.POUR and batch.powder_left[index] > 0.0


func _is_stirring() -> bool:
	return station.batch.step() in [MixBatch.Step.STIR, MixBatch.Step.STIR_SEEDS]


## Punkten under musen på en viss höjd, i bordets koordinater.
func _pointer(height: float) -> Vector3:
	var from: Vector3 = _table.to_local(_camera.project_ray_origin(_mouse))
	var direction: Vector3 = _table.global_basis.inverse() * _camera.project_ray_normal(_mouse)
	var point: Variant = Plane(Vector3.UP, height).intersects_ray(from, direction)
	return point if point != null else Vector3(0.0, height, 0.0)


# --- Skålarna ---

## Skålarna följer musen som i en fjäder, så att de känns tunga och gungar lite.
func _move_bowls(delta: float) -> void:
	# Små steg, så att fjädern är stabil även när spelet hackar.
	var step: float = minf(delta, 0.05)
	for index: int in _table.bowls.size():
		var bowl: Node3D = _table.bowls[index]
		var target: Vector3 = _table.homes[index]
		var carried: bool = _held == Held.BOWL and _bowl == index
		if carried:
			target = _pointer(CARRY_HEIGHT)
			target.x = clampf(target.x, -0.95, 0.95)
			target.z = clampf(target.z, -0.5, 0.55)
		elif _can_grab_bowl(index):
			target.y += 0.025 + 0.025 * sin(_time * 4.0 + index)
		_velocities[index] += ((target - bowl.position) * 190.0 - _velocities[index] * 19.0) * step
		bowl.position += _velocities[index] * step
		var tilt: float = 0.0
		if carried and _is_over_bowl(bowl):
			tilt = -POUR_ANGLE if bowl.position.x <= MixingTable.BOWL_CENTER.x + 0.05 and index != 2 else POUR_ANGLE
		bowl.rotation.z = lerpf(bowl.rotation.z, tilt - _velocities[index].x * 0.1, minf(10.0 * step, 1.0))
		bowl.rotation.x = lerpf(bowl.rotation.x, _velocities[index].z * 0.1, minf(10.0 * step, 1.0))


func _is_over_bowl(bowl: Node3D) -> bool:
	var offset: Vector3 = bowl.position - MixingTable.BOWL_CENTER
	return Vector2(offset.x, offset.z).length() <= POUR_DISTANCE


## True när skålen som hålls är tippad över den stora.
func _is_pouring() -> bool:
	return _held == Held.BOWL and _is_over_bowl(_table.bowls[_bowl]) and absf(_table.bowls[_bowl].rotation.z) > 1.3


func _pour(batch: MixBatch, delta: float) -> void:
	var pouring: bool = _is_pouring() and _can_grab_bowl(_bowl)
	_table.stream.emitting = pouring
	if not pouring:
		return
	var bowl: Node3D = _table.bowls[_bowl]
	_table.stream.position = bowl.position + Vector3(-signf(bowl.rotation.z) * 0.1, -0.05, 0.0)
	_table.stream.color = MixingTable._color(batch.powders[_bowl])
	var rate: float = 1.0
	if batch.powder_left[_bowl] < STICKY_PART:
		rate = 0.2 + minf(_velocities[_bowl].length() * 1.5, 1.3)
	batch.powder_left[_bowl] = maxf(batch.powder_left[_bowl] - rate * delta / POUR_SECONDS, 0.0)
	if batch.powder_left[_bowl] == 0.0:
		_let_go()


func _pour_seeds(batch: MixBatch, delta: float) -> void:
	_next_seed_in -= delta
	if not _is_pouring() or _next_seed_in > 0.0:
		return
	_next_seed_in = SEED_SECONDS
	batch.seeds_in += 1
	var bowl: Node3D = _table.bowls[_bowl]
	_table.drop_seed(batch.seeds, bowl.position + Vector3(-signf(bowl.rotation.z) * 0.1, -0.04, 0.0))
	if batch.seeds_in >= batch.count:
		_let_go()


func _let_go() -> void:
	_held = Held.NOTHING
	_table.stream.emitting = false


# --- Skeden ---

func _stir(batch: MixBatch, delta: float) -> void:
	_table.stream.emitting = false
	var center: Vector3 = MixingTable.BOWL_CENTER
	if _held != Held.SPOON:
		_stir_speed = move_toward(_stir_speed, 0.0, 4.0 * delta)
		_speed_hint.text = ""
		_move_spoon(_table.spoon_home.origin + Vector3.UP * (0.02 + 0.02 * sin(_time * 4.0)), delta)
		return
	var point: Vector3 = _pointer(center.y)
	var offset: Vector3 = Vector3(point.x - center.x, 0.0, point.z - center.z)
	_move_spoon(center + offset.limit_length(MixingTable.STIR_RADIUS), delta)
	var turns: float = 0.0
	# Mitt i skålen går det inte att röra runt.
	if offset.length() > 0.04:
		var angle: float = _angle_of(point)
		turns = absf(angle_difference(_stir_angle, angle)) / TAU
		_stir_angle = angle
	var speed: float = turns / delta if delta > 0.0 else 0.0
	_stir_speed = lerpf(_stir_speed, speed, minf(6.0 * delta, 1.0))
	batch.stir(turns, _stir_speed, delta)
	if _stir_speed < MixBatch.STEADY_MIN:
		_speed_hint.text = "A bit faster..."
	elif _stir_speed > MixBatch.STEADY_MAX:
		_speed_hint.text = "Easy! Too fast"
	else:
		_speed_hint.text = "Nice and steady"
	_speed_hint.modulate = Color(0.55, 1.0, 0.55) if MixBatch.is_steady(_stir_speed) else Color.WHITE


func _move_spoon(target: Vector3, delta: float) -> void:
	var spoon: Node3D = _table.spoon
	spoon.position = spoon.position.lerp(target, minf(22.0 * delta, 1.0))
	var center: Vector3 = MixingTable.BOWL_CENTER
	var lean: Vector3 = Vector3.ZERO
	if _held == Held.SPOON:
		# Skaftet lutar utåt.
		lean = Vector3((spoon.position.z - center.z) * 2.6 - 0.35, 0.0, -(spoon.position.x - center.x) * 2.6)
	else:
		lean = _table.spoon_home.basis.get_euler()
	spoon.rotation = spoon.rotation.lerp(lean, minf(14.0 * delta, 1.0))


func _angle_of(point: Vector3) -> float:
	return atan2(point.z - MixingTable.BOWL_CENTER.z, point.x - MixingTable.BOWL_CENTER.x)


# --- Början och slutet ---

func _pick() -> void:
	_picker.visible = true
	_picker.refresh()
	_bar.visible = false
	_hint.text = ""


func _on_start(seeds: BeanSpecies, a: BeanSpecies, b: BeanSpecies) -> void:
	if station.start(player, seeds, a, b):
		_begin()


func _begin() -> void:
	_picker.visible = false
	_bar.visible = true
	_table.show_batch(station.batch)


func _finish() -> void:
	var batch: MixBatch = station.batch
	var amount: int = station.finish(player)
	_let_go()
	_table.rest()
	_table.celebrate(batch.result, amount)
	_celebrate_left = CELEBRATE_SECONDS
	_bar.visible = false
	_hint.text = "%d %s Seeds!" % [amount, batch.result.display_name]
	_speed_hint.modulate = Color(1.0, 0.85, 0.3)
	_speed_hint.text = "+1 bonus for steady stirring" if batch.has_bonus() else ""
	if station.ready_count > 0:
		_speed_hint.text = "Inventory full! They stay on the table"
	var fade := create_tween()
	fade.tween_interval(CELEBRATE_SECONDS)
	fade.tween_callback(func() -> void: _speed_hint.text = "")


func _move_camera_in() -> void:
	_camera = player.get_node("Head/Camera") as Camera3D
	_camera_home = _camera.transform
	_camera_fov = _camera.fov
	var from: Transform3D = _camera.global_transform
	_show_player(false)
	_camera.top_level = true
	_camera.global_transform = from
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_camera, "global_transform", station.view.global_transform, CAMERA_TIME)
	tween.tween_property(_camera, "fov", CAMERA_FOV, CAMERA_TIME)


## Händer och föremål hör till huvudet; kameran fungerar ändå. Snabbfältet är bara i vägen.
func _show_player(on: bool) -> void:
	(player.get_node("Head") as Node3D).visible = on
	(player.get_node("Hotbar") as CanvasLayer).visible = on


func _on_health_changed(health: int, _max_health: int) -> void:
	if health < _last_health:
		close()
	_last_health = health


func _build_screen() -> void:
	var area := Control.new()
	area.name = "Area"
	area.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Stoppar klick och mushjul från att nå spelaren.
	area.mouse_filter = Control.MOUSE_FILTER_STOP
	area.mouse_force_pass_scroll_events = false
	area.gui_input.connect(_on_table_input)
	add_child(area)
	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	column.offset_top = 24.0
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 8)
	add_child(column)
	_hint = _make_text(34)
	column.add_child(_hint)
	_bar = ProgressBar.new()
	_bar.custom_minimum_size = Vector2(360, 14)
	_bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_bar.max_value = 1.0
	_bar.show_percentage = false
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.add_theme_stylebox_override("background", ComputerScreen.make_box(Color(0, 0, 0, 0.45), 7, 0))
	_bar.add_theme_stylebox_override("fill", ComputerScreen.make_box(Color(0.95, 0.76, 0.31), 7, 0))
	column.add_child(_bar)
	_speed_hint = _make_text(24)
	column.add_child(_speed_hint)
	var leave := ComputerScreen.make_button("Close [E]")
	leave.name = "Close"
	leave.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	leave.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	leave.offset_right = -20.0
	leave.offset_top = 20.0
	leave.pressed.connect(close)
	add_child(leave)
	_picker = MixingPicker.new()
	_picker.player = player
	_picker.station = station
	_picker.start_pressed.connect(_on_start)
	add_child(_picker)


func _make_text(size: int) -> Label:
	var label := ComputerScreen.make_label("", size, Color.WHITE)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_color_override("font_outline_color", Color(0.1, 0.1, 0.1))
	label.add_theme_constant_override("outline_size", 10)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label
