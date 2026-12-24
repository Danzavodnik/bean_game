extends CanvasLayer
## Adminmeny för test, på tangenten P. Finns bara i testversioner och pausar spelet medan den är öppen.

const MONEY_AMOUNTS: Array[int] = [100, 1000, 10000]
## Så mycket pulver av varje grundsort, och dubbelt så många Boring-frön, i ett blandningspaket.
const KIT_POWDER: int = 5
## Frön av varje kombination per klick.
const COMBO_SEEDS: int = 5

var _status: Label


func _ready() -> void:
	visible = false
	if not OS.is_debug_build():
		queue_free()
		return
	_build()


## _input när menyn är öppen, så att inga tangenter når spelet.
func _input(event: InputEvent) -> void:
	if not visible or not event is InputEventKey:
		return
	if event.is_action_pressed("admin_menu") or event.is_action_pressed("ui_cancel"):
		close()
	get_viewport().set_input_as_handled()


## Datorns skärm tar alla tangenter först, så menyn öppnas aldrig ovanpå den.
func _unhandled_input(event: InputEvent) -> void:
	if not visible and event.is_action_pressed("admin_menu"):
		open()
		get_viewport().set_input_as_handled()


func open() -> void:
	visible = true
	_status.text = ""
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func close() -> void:
	visible = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _finish_crops() -> void:
	var finished: int = 0
	for plot: Plantbox in FarmPlots.find(self).all():
		if plot.finish_growing():
			finished += 1
	_status.text = "Nothing is growing" if finished == 0 else "Finished %d %s" % [finished, "crop" if finished == 1 else "crops"]


func _add_money(amount: int) -> void:
	var wallet := get_viewport().get_camera_3d().owner.get_node("Wallet") as Wallet
	wallet.add(amount)
	_status.text = "You have %d BC" % wallet.money


## Pulver och frön, så att alla kombinationer går att blanda direkt.
func _give_mixing_kit() -> void:
	var player: Node = get_viewport().get_camera_3d().owner
	var inventory := player.get_node("Inventory") as Inventory
	var missing: bool = false
	for species: BeanSpecies in BeanCatalog.ALL:
		if not species.parents.is_empty():
			continue
		for i: int in KIT_POWDER:
			missing = inventory.add_stacked(species.powder_id()) < 0 or missing
	var seeds := HeldSeeds.of(player)
	if seeds.can_pick_up(BeanCatalog.BORING):
		seeds.add_seeds(BeanCatalog.BORING, KIT_POWDER * 2)
	else:
		missing = true
	_status.text = "Not everything fit in your hotbar" if missing else "Got powder and Boring seeds"


## Frön till alla kombinationer, för att prova dem utan att blanda.
func _give_combo_seeds() -> void:
	var seeds := HeldSeeds.of(get_viewport().get_camera_3d().owner)
	var missing: int = 0
	for species: BeanSpecies in BeanCatalog.ALL:
		if species.parents.is_empty():
			continue
		if seeds.can_pick_up(species):
			seeds.add_seeds(species, COMBO_SEEDS)
		else:
			missing += 1
	_status.text = "Got %d of every mixed seed" % COMBO_SEEDS if missing == 0 else "Hotbar full: %d kinds did not fit" % missing


func _build() -> void:
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.45)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.add_child(center)
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", ComputerScreen.make_box(ComputerScreen.PAPER, 12, 24))
	center.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	panel.add_child(column)
	column.add_child(ComputerScreen.make_label("Admin menu", 26))
	column.add_child(_button("FinishCrops", "Finish all crops", _finish_crops))
	column.add_child(_button("MixingKit", "Give mixing kit (powder + seeds)", _give_mixing_kit))
	column.add_child(_button("ComboSeeds", "Give all mixed seeds", _give_combo_seeds))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	column.add_child(row)
	for amount: int in MONEY_AMOUNTS:
		row.add_child(_button("Money%d" % amount, "+%d BC" % amount, _add_money.bind(amount)))
	_status = ComputerScreen.make_label("", 18, ComputerScreen.ACCENT)
	column.add_child(_status)
	column.add_child(_button("Close", "Close [P]", close))


func _button(id: String, text: String, action: Callable) -> Button:
	var button := ComputerScreen.make_button(text)
	button.name = id
	button.pressed.connect(action)
	return button
