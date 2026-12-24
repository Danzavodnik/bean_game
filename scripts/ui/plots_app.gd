class_name PlotsApp
extends VBoxContainer
## Odlingen: en sammanfattning av alla rutor, och köp av nya. Drönaren lämnar dem vid skjulet.

const UPDATE_SECONDS: float = 0.25
## Så många rutor går det att köpa per klick.
const AMOUNTS: Array[int] = [1, 5, 10]

var player: Node3D

var _farm: FarmPlots
var _delivery: DeliveryPoint
var _wallet: Wallet
var _summary: Label
var _status: Label
var _buttons: Array[Button] = []
var _update_in: float = 0.0


func _ready() -> void:
	add_theme_constant_override("separation", 14)
	_farm = FarmPlots.find(self)
	_delivery = DeliveryPoint.find(self)
	_wallet = player.get_node("Wallet") as Wallet
	add_child(ComputerScreen.make_label("Your farm", 26))
	_summary = ComputerScreen.make_label("", 20)
	add_child(_summary)
	add_child(HSeparator.new())
	add_child(ComputerScreen.make_label("Buy plots", 26))
	add_child(ComputerScreen.make_label("One plot holds one plant. Put plots side by side to make a bigger bed.\n" \
			+ "Left click places a plot. Q picks up an empty one, so you can move it for free.", 18))
	add_child(_make_buy_row())
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_child(spacer)
	_status = ComputerScreen.make_label("", 18, ComputerScreen.ACCENT)
	add_child(_status)
	_wallet.changed.connect(_update.unbind(1))
	_update()


func _process(delta: float) -> void:
	_update_in -= delta
	if _update_in <= 0.0:
		_update_in = UPDATE_SECONDS
		_update()


func _make_buy_row() -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	for amount: int in AMOUNTS:
		var buy := ComputerScreen.make_button("%d %s  %d BC" % [amount, "plot" if amount == 1 else "plots", amount * _farm.plot_price])
		buy.name = "Buy%d" % amount
		buy.pressed.connect(_delivery.order_plots.bind(player, amount))
		_buttons.append(buy)
		row.add_child(buy)
	return row


func _update() -> void:
	for index: int in AMOUNTS.size():
		_buttons[index].disabled = AMOUNTS[index] * _farm.plot_price > _wallet.money
	_summary.text = _summary_text()
	var on_the_way: int = _delivery.plots_on_the_way()
	_status.text = _delivery.status()
	if on_the_way > 0:
		_status.text += "\nOn the way: %d %s" % [on_the_way, "plot" if on_the_way == 1 else "plots"]


func _summary_text() -> String:
	var plots: Array[Plantbox] = _farm.all()
	var ready_plots: Array[Plantbox] = plots.filter(func(plot: Plantbox) -> bool: return plot.state == Plantbox.State.RIPE)
	var growing: Array[Plantbox] = plots.filter(func(plot: Plantbox) -> bool: return plot.state == Plantbox.State.GROWING)
	var dry: int = growing.filter(func(plot: Plantbox) -> bool: return plot.is_dry()).size()
	var lines: PackedStringArray = ["Plots in the yard: %d" % plots.size()]
	if not ready_plots.is_empty():
		var first: float = ready_plots.map(func(plot: Plantbox) -> float: return plot.harvest_left).min()
		lines.append("Ready to harvest: %d  (first one withers in %s)" % [ready_plots.size(), Plantbox.time_text(first)])
	if not growing.is_empty():
		lines.append("Growing: %d" % growing.size() + ("  (%d too dry!)" % dry if dry > 0 else ""))
	for entry: Array in [["Fighting", Plantbox.State.MONSTER], ["Withered", Plantbox.State.WITHERED], ["Empty", Plantbox.State.EMPTY]]:
		var amount: int = _farm.count(entry[1])
		if amount > 0:
			lines.append("%s: %d" % [entry[0], amount])
	return "\n".join(lines)
