class_name PlotsApp
extends VBoxContainer
## Odlingsplatserna: visar hur det går för varje växtlåda och säljer nästa.

const UPDATE_SECONDS: float = 0.25

var player: Node3D

var _plots: FarmPlots
var _wallet: Wallet
## Statustexten för varje låda som står på plats.
var _status_labels: Array[Label] = []
var _drone_label: Label
var _update_in: float = 0.0


func _ready() -> void:
	add_theme_constant_override("separation", 14)
	_plots = FarmPlots.find(self)
	_wallet = player.get_node("Wallet") as Wallet
	_plots.changed.connect(_rebuild)
	_wallet.changed.connect(_rebuild.unbind(1))
	_rebuild()


## Bara texterna uppdateras löpande, så att knapparna inte byts ut mitt i ett klick.
func _process(delta: float) -> void:
	_update_in -= delta
	if _update_in <= 0.0:
		_update_in = UPDATE_SECONDS
		_update_status()


func _rebuild() -> void:
	if not is_inside_tree():
		return
	for old: Node in get_children():
		remove_child(old)
		old.queue_free()
	_status_labels.clear()
	add_child(ComputerScreen.make_label("Your farm", 26))
	for index: int in _plots.plot_count():
		add_child(_make_row(index))
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(spacer)
	_drone_label = ComputerScreen.make_label("", 18, ComputerScreen.ACCENT)
	add_child(_drone_label)
	_update_status()


func _make_row(index: int) -> Control:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", ComputerScreen.make_box(Color(1, 1, 1, 0.7), 8, 12))
	var row := HBoxContainer.new()
	row.custom_minimum_size.y = 42
	panel.add_child(row)
	var title := ComputerScreen.make_label("Plot %d" % (index + 1), 20)
	title.custom_minimum_size.x = 110
	row.add_child(title)
	var status := ComputerScreen.make_label("", 18)
	status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(status)
	if index < _plots.boxes.size():
		_status_labels.append(status)
	elif index <= _plots.bought:
		status.text = "On its way with the drone"
	elif index == _plots.bought + 1:
		status.text = "Empty land"
		var price: int = _plots.prices[_plots.bought]
		var buy := ComputerScreen.make_button("Buy  %d BC" % price)
		buy.name = "BuyPlot"
		buy.disabled = price > _wallet.money
		buy.pressed.connect(_plots.buy_next.bind(player))
		row.add_child(buy)
	else:
		status.text = "Buy plot %d first (%d BC)" % [index, _plots.prices[index - 1]]
		panel.modulate.a = 0.6
	return panel


func _update_status() -> void:
	for index: int in _status_labels.size():
		_status_labels[index].text = _plots.boxes[index].status_text()
	_drone_label.text = DeliveryPoint.find(self).status()
