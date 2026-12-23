class_name BeanCard
extends CanvasLayer
## Kortet med bönans stats, ovanför bönan när den inspekteras.

const EMPTY_TEXT: String = "—"

var _panel: PanelContainer
var _title: Label
var _grid: GridContainer


func _ready() -> void:
	_panel = PanelContainer.new()
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_panel.offset_top = 40.0
	_panel.custom_minimum_size = Vector2(260, 0)
	_panel.add_theme_stylebox_override("panel", _style())
	add_child(_panel)

	var column := VBoxContainer.new()
	_panel.add_child(column)
	_title = Label.new()
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 22)
	column.add_child(_title)
	column.add_child(HSeparator.new())
	_grid = GridContainer.new()
	_grid.columns = 2
	_grid.add_theme_constant_override("h_separation", 24)
	column.add_child(_grid)
	visible = false


func show_bean(info: BeanInfo) -> void:
	_title.text = info.display_name
	for child: Node in _grid.get_children():
		child.free()
	for index: int in info.stat_names.size():
		var value: String = info.stat_values[index] if index < info.stat_values.size() else ""
		_add_cell(info.stat_names[index], HORIZONTAL_ALIGNMENT_LEFT)
		_add_cell(value, HORIZONTAL_ALIGNMENT_RIGHT)
	visible = true
	_panel.modulate.a = 0.0
	create_tween().tween_property(_panel, "modulate:a", 1.0, 0.25)


func _add_cell(text: String, alignment: HorizontalAlignment) -> void:
	var label := Label.new()
	label.text = text if not text.is_empty() else EMPTY_TEXT
	label.horizontal_alignment = alignment
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_child(label)


static func _style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 0.6)
	style.border_color = Color(1.0, 0.85, 0.3, 1.0)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(12)
	return style
