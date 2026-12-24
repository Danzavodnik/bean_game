class_name PlotsApp
extends HBoxContainer
## Odlingen: en sammanfattning av alla rutor till vänster, och köp av rutor och maskiner till höger.
## Drönaren lämnar dem vid skjulet.

const UPDATE_SECONDS: float = 0.25
## Så många rutor går det att köpa per klick.
const PLOT_AMOUNTS: Array[int] = [1, 5, 10]

var player: Node3D

var _farm: FarmPlots
var _delivery: DeliveryPoint
var _wallet: Wallet
var _summary: Label
var _status: Label
## Knapp -> pris.
var _buttons: Dictionary[Button, int] = {}
var _update_in: float = 0.0


func _ready() -> void:
	add_theme_constant_override("separation", 40)
	_farm = FarmPlots.find(self)
	_delivery = DeliveryPoint.find(self)
	_wallet = player.get_node("Wallet") as Wallet
	_build_farm_side()
	add_child(VSeparator.new())
	_build_buy_side()
	_wallet.changed.connect(_update.unbind(1))
	_update()


func _build_farm_side() -> void:
	var side := _make_side("Your farm", 0.8)
	_summary = ComputerScreen.make_label("", 18)
	side.add_child(_summary)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.add_child(spacer)
	side.add_child(_make_text("Left click places what you hold. Q picks up empty plots and machines, so you can move them for free."))
	_status = ComputerScreen.make_label("", 18, ComputerScreen.ACCENT)
	side.add_child(_status)


func _build_buy_side() -> void:
	# Listan växer med varje ny maskin, så den går att rulla.
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_stretch_ratio = 1.1
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var side := VBoxContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.add_theme_constant_override("separation", 12)
	side.add_child(ComputerScreen.make_label("Plots", 26))
	scroll.add_child(side)
	side.add_child(_make_text("One plot holds one plant. Put them side by side to make a bigger bed."))
	side.add_child(_make_buy_row(BuildItems.PLOT, PLOT_AMOUNTS))
	side.add_child(HSeparator.new())
	side.add_child(ComputerScreen.make_label("Equipment", 26))
	for type: MachineType in BuildItems.MACHINES:
		var row := _make_buy_row(type.id, type.buy_amounts)
		var title := ComputerScreen.make_label(type.display_name, 18)
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(title)
		row.move_child(title, 0)
		side.add_child(row)
		side.add_child(_make_text(type.description))


func _process(delta: float) -> void:
	_update_in -= delta
	if _update_in <= 0.0:
		_update_in = UPDATE_SECONDS
		_update()


func _make_side(title: String, width: float) -> VBoxContainer:
	var side := VBoxContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.size_flags_stretch_ratio = width
	side.add_theme_constant_override("separation", 12)
	side.add_child(ComputerScreen.make_label(title, 26))
	add_child(side)
	return side


func _make_text(text: String) -> Label:
	var label := ComputerScreen.make_label(text, 16)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


func _make_buy_row(id: StringName, amounts: Array[int]) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	for amount: int in amounts:
		var price: int = amount * BuildItems.price(id)
		var buy := ComputerScreen.make_button("Buy %d  (%d BC)" % [amount, price])
		buy.add_theme_font_size_override("font_size", 16)
		buy.name = "Buy_%s_%d" % [id, amount]
		buy.pressed.connect(_delivery.order_items.bind(player, id, amount))
		_buttons[buy] = price
		row.add_child(buy)
	return row


func _update() -> void:
	for button: Button in _buttons:
		button.disabled = _buttons[button] > _wallet.money
	_summary.text = _summary_text()
	_status.text = _delivery.status()
	var on_the_way: PackedStringArray = BuildItems.list_texts(_delivery.items_on_the_way())
	if not on_the_way.is_empty():
		_status.text += "\nOn the way: " + ", ".join(on_the_way)


func _summary_text() -> String:
	var plots: Array[Plantbox] = _farm.all()
	var ready_plots: Array[Plantbox] = plots.filter(func(plot: Plantbox) -> bool: return plot.state == Plantbox.State.RIPE)
	var growing: Array[Plantbox] = plots.filter(func(plot: Plantbox) -> bool: return plot.state == Plantbox.State.GROWING)
	var dry: int = growing.filter(func(plot: Plantbox) -> bool: return plot.is_dry()).size()
	var lines: PackedStringArray = ["Plots in the yard: %d" % plots.size()]
	if not ready_plots.is_empty():
		var first: float = ready_plots.map(func(plot: Plantbox) -> float: return plot.harvest_left).min()
		lines.append("Ready to harvest: %d\n   first one withers in %s" % [ready_plots.size(), Plantbox.time_text(first)])
	if not growing.is_empty():
		lines.append("Growing: %d" % growing.size() + ("  (%d too dry!)" % dry if dry > 0 else ""))
	for entry: Array in [["Fighting", Plantbox.State.MONSTER], ["Withered", Plantbox.State.WITHERED], ["Empty", Plantbox.State.EMPTY]]:
		var amount: int = _farm.count(entry[1])
		if amount > 0:
			lines.append("%s: %d" % [entry[0], amount])
	for type: MachineType in BuildItems.MACHINES:
		var amount: int = _farm.machines(type.id).size()
		if amount > 0:
			lines.append("%ss: %d" % [type.noun.capitalize(), amount])
	return "\n".join(lines)
