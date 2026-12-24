extends CanvasLayer
## Snabbfältet längst ner: 9 platser, den valda har ljus ram.

const NAMES: Dictionary = {
	&"watering_can": "Watering\nCan",
	&"hedge_shears": "Hedge\nShears",
	&"spade": "Spade",
}
const SLOT_SIZE: Vector2 = Vector2(68, 68)

var _panels: Array[Panel] = []
var _labels: Array[Label] = []
var _normal: StyleBoxFlat = _style(Color(1, 1, 1, 0.25), 2)
var _chosen: StyleBoxFlat = _style(Color(1.0, 0.85, 0.3, 1.0), 4)

@onready var _inventory: Inventory = get_node("../Inventory") as Inventory


func _ready() -> void:
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	row.grow_horizontal = Control.GROW_DIRECTION_BOTH
	row.grow_vertical = Control.GROW_DIRECTION_BEGIN
	row.offset_bottom = -12.0
	add_child(row)
	for index: int in Inventory.SLOT_COUNT:
		row.add_child(_make_slot(index))
	_inventory.slots_changed.connect(_refresh)
	_inventory.selected_changed.connect(_refresh)
	_refresh()


func _make_slot(index: int) -> Panel:
	var panel := Panel.new()
	panel.custom_minimum_size = SLOT_SIZE
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var number := Label.new()
	number.text = str(index + 1)
	number.position = Vector2(6, 2)
	number.add_theme_font_size_override("font_size", 12)
	panel.add_child(number)

	var item := Label.new()
	item.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	item.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	item.add_theme_font_size_override("font_size", 13)
	panel.add_child(item)

	_panels.append(panel)
	_labels.append(item)
	return panel


func _refresh() -> void:
	for index: int in _panels.size():
		var id: StringName = _inventory.slots[index]
		_labels[index].text = _item_text(id, _inventory.counts[index])
		_panels[index].add_theme_stylebox_override("panel", _chosen if index == _inventory.selected else _normal)


func _item_text(id: StringName, amount: int) -> String:
	var bean: BeanSpecies = BeanCatalog.of_bean(id)
	if bean:
		return "%s\n%s\nx%d" % [bean.display_name.get_slice(" ", 0), PlantCare.NAMES[BeanCollector.quality_of(id)], amount]
	var seeds: BeanSpecies = BeanCatalog.of_seeds(id)
	if seeds:
		return "%s\nSeeds\nx%d" % [seeds.display_name.get_slice(" ", 0), HeldSeeds.of(get_parent()).count(seeds)]
	var powder: BeanSpecies = BeanCatalog.of_powder(id)
	if powder:
		return "%s\nx%d" % [powder.powder_name().replace(" ", "\n"), amount]
	var machine: MachineType = BuildItems.machine(id)
	if machine:
		return "%s\nx%d" % [machine.short_name, amount]
	if id == BuildItems.PLOT:
		return "Plot\nx%d" % amount
	return NAMES.get(id, String(id))


static func _style(border: Color, width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 0.45)
	style.border_color = border
	style.set_border_width_all(width)
	style.set_corner_radius_all(6)
	return style
