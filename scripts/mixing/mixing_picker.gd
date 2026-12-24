class_name MixingPicker
extends PanelContainer
## Rutan där spelaren väljer frön och två pulver innan blandningen. Valen syns direkt i skålarna på bordet.

signal start_pressed(seeds: BeanSpecies, a: BeanSpecies, b: BeanSpecies)

var player: Node3D
var station: MixingStation

var _seeds: BeanSpecies
var _powders: Array[BeanSpecies] = []
var _column: VBoxContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BEGIN
	offset_bottom = -20.0
	add_theme_stylebox_override("panel", ComputerScreen.make_box(ComputerScreen.PAPER, 12, 16))
	_column = VBoxContainer.new()
	_column.add_theme_constant_override("separation", 10)
	add_child(_column)


## Väljer bort det som har tagit slut och ritar om allt.
func refresh() -> void:
	if _seeds and _seed_count(_seeds) == 0:
		_seeds = null
	_powders = _powders.filter(func(powder: BeanSpecies) -> bool: return _powder_count(powder) > 0)
	for old: Node in _column.get_children():
		_column.remove_child(old)
		old.queue_free()
	var bases: Array = BeanCatalog.ALL.filter(func(species: BeanSpecies) -> bool:
		return MixRecipes.is_base(species) and _seed_count(species) > 0)
	var owned: Array = BeanCatalog.ALL.filter(func(species: BeanSpecies) -> bool: return _powder_count(species) > 0)
	_column.add_child(_make_row("Seeds", bases, "You need Boring Bean seeds from the store", func(species: BeanSpecies) -> Button:
		var button := _make_choice("Seed_" + species.id, species.display_name, _seed_count(species), _seeds == species)
		button.pressed.connect(_choose_seeds.bind(species))
		return button))
	_column.add_child(_make_row("Powder", owned, "Grind beans in the recycler to get powder", func(species: BeanSpecies) -> Button:
		var picked: int = _powders.count(species)
		var button := _make_choice("Powder_" + species.id, species.powder_name(), _powder_count(species), picked > 0)
		if picked == 2:
			button.text += "  (both)"
		button.pressed.connect(_choose_powder.bind(species))
		return button))
	_column.add_child(_make_bottom())
	_show_on_table()


func _choose_seeds(species: BeanSpecies) -> void:
	_seeds = null if _seeds == species else species
	refresh()


## Första klicken fyller skålarna. När båda är fulla töms sorten som man klickar på, eller byts den första ut.
func _choose_powder(species: BeanSpecies) -> void:
	if _powders.size() < 2:
		_powders.append(species)
	elif _powders.has(species):
		_powders = _powders.filter(func(powder: BeanSpecies) -> bool: return powder != species)
	else:
		_powders.pop_front()
		_powders.append(species)
	refresh()


func _show_on_table() -> void:
	var shown: Array = [null, null]
	for index: int in _powders.size():
		shown[index] = _powders[index]
	station.table.show_choice(shown, _seeds, maxi(_amount(), 1) if _seeds else 0)


func _amount() -> int:
	if _seeds == null or _powders.size() < 2:
		return 0
	return station.possible_count(player, _seeds, _powders[0], _powders[1])


## Vad det blir, och knappen som börjar.
func _make_bottom() -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 20)
	var text: String = "Pick seeds and two powders"
	var amount: int = _amount()
	var result: BeanSpecies = null
	if _seeds and _powders.size() == 2:
		result = MixRecipes.result(_seeds, _powders[0], _powders[1])
		if result == null:
			text = "Nothing happens with this mix... yet"
		elif amount == 0:
			text = "You need more powder"
		else:
			var known: bool = MixRecipes.discovered.has(result)
			text = "Makes %d %s" % [amount, result.display_name + " Seeds" if known else "??? Seeds"]
	var label := ComputerScreen.make_label(text, 20)
	label.name = "Result"
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	var start := ComputerScreen.make_button("Start mixing")
	start.name = "Start"
	start.disabled = result == null or amount == 0
	if not start.disabled:
		start.pressed.connect(start_pressed.emit.bind(_seeds, _powders[0], _powders[1]))
	row.add_child(start)
	return row


func _make_row(title: String, species_list: Array, empty_text: String, make: Callable) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var label := ComputerScreen.make_label(title, 20)
	label.custom_minimum_size.x = 80
	row.add_child(label)
	if species_list.is_empty():
		row.add_child(ComputerScreen.make_label(empty_text, 18))
	for species: BeanSpecies in species_list:
		row.add_child(make.call(species))
	return row


func _make_choice(id: String, text: String, amount: int, chosen: bool) -> Button:
	var button := ComputerScreen.make_button("%s x%d" % [text, amount])
	button.name = id
	button.add_theme_font_size_override("font_size", 16)
	if not chosen:
		for state: String in ["normal", "hover"]:
			button.add_theme_stylebox_override(state, ComputerScreen.make_box(Color(0.5, 0.56, 0.52), 6, 10))
	return button


func _seed_count(species: BeanSpecies) -> int:
	return HeldSeeds.of(player).count(species)


func _powder_count(species: BeanSpecies) -> int:
	return (player.get_node("Inventory") as Inventory).count_of(species.powder_id())
