class_name ComputerScreen
extends CanvasLayer
## Datorns skärm: ett skrivbord med appar. Spelet fortsätter medan den är öppen.
## Esc eller E stänger, och den stängs av sig själv om spelaren tar skada.

const PAPER: Color = Color(0.93, 0.95, 0.92)
const INK: Color = Color(0.13, 0.17, 0.15)
const ACCENT: Color = Color(0.2, 0.5, 0.3)
const DESKTOP: Color = Color(0.3, 0.55, 0.5)

var player: FirstPersonController

var _content: MarginContainer
var _title: Label
var _money: Label
var _back: Button
var _last_health: int = 0


func _ready() -> void:
	layer = 10
	player.control_enabled = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_build_frame()
	var wallet := player.get_node("Wallet") as Wallet
	wallet.changed.connect(_show_money)
	_show_money(wallet.money)
	var health := player.get_node("HUD/Health") as PlayerHealth
	_last_health = health.health
	health.changed.connect(_on_health_changed)
	show_home()


func _input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("interact"):
		close()
	# Inga tangenter når spelaren medan skärmen är öppen.
	get_viewport().set_input_as_handled()


func close() -> void:
	player.control_enabled = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	queue_free()


func show_home() -> void:
	var apps := HBoxContainer.new()
	apps.alignment = BoxContainer.ALIGNMENT_CENTER
	apps.add_theme_constant_override("separation", 40)
	apps.add_child(_app_button("Bean Store", "Sell beans\nBuy seeds", true, open_store))
	apps.add_child(_app_button("Farm Plots", "See your plants\nBuy more plots", true, open_plots))
	_show_app("Bean OS", apps, DESKTOP)
	_back.visible = false


func open_store() -> void:
	var store := StoreApp.new()
	store.player = player
	_show_app("Bean Store", store, PAPER)


func open_plots() -> void:
	var plots := PlotsApp.new()
	plots.player = player
	_show_app("Farm Plots", plots, PAPER)


static func make_label(text: String, size: int, color: Color = INK) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	return label


static func make_button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 18)
	button.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.75))
	button.add_theme_stylebox_override("normal", make_box(ACCENT, 6, 10))
	button.add_theme_stylebox_override("hover", make_box(ACCENT.lightened(0.15), 6, 10))
	button.add_theme_stylebox_override("pressed", make_box(ACCENT.darkened(0.2), 6, 10))
	button.add_theme_stylebox_override("disabled", make_box(Color(0.55, 0.6, 0.57), 6, 10))
	return button


static func make_box(color: Color, corner: int, margin: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(corner)
	box.set_content_margin_all(margin)
	return box


func _build_frame() -> void:
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.55)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Stoppar klick och mushjul från att nå spelaren.
	shade.mouse_filter = Control.MOUSE_FILTER_STOP
	shade.mouse_force_pass_scroll_events = false
	add_child(shade)

	var monitor := PanelContainer.new()
	monitor.anchor_left = 0.08
	monitor.anchor_top = 0.06
	monitor.anchor_right = 0.92
	monitor.anchor_bottom = 0.94
	monitor.add_theme_stylebox_override("panel", make_box(Color(0.16, 0.17, 0.19), 14, 16))
	shade.add_child(monitor)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 0)
	monitor.add_child(column)

	var bar_panel := PanelContainer.new()
	bar_panel.add_theme_stylebox_override("panel", make_box(INK, 0, 8))
	column.add_child(bar_panel)
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 16)
	bar_panel.add_child(bar)
	_back = make_button("< Back")
	_back.pressed.connect(show_home)
	bar.add_child(_back)
	_title = make_label("", 22, Color.WHITE)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(_title)
	_money = make_label("", 22, Color(0.95, 0.76, 0.31))
	bar.add_child(_money)
	var quit := make_button("Close [E]")
	quit.pressed.connect(close)
	bar.add_child(quit)

	var background := PanelContainer.new()
	background.name = "Background"
	background.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(background)
	_content = MarginContainer.new()
	for side: String in ["left", "top", "right", "bottom"]:
		_content.add_theme_constant_override("margin_" + side, 20)
	background.add_child(_content)


func _show_app(title: String, app: Control, color: Color) -> void:
	for old: Node in _content.get_children():
		_content.remove_child(old)
		old.queue_free()
	_title.text = title
	_back.visible = true
	(_content.get_parent() as PanelContainer).add_theme_stylebox_override("panel", make_box(color, 0, 0))
	_content.add_child(app)


func _app_button(title: String, text: String, enabled: bool, action: Callable) -> Button:
	var button := make_button("%s\n\n%s" % [title, text])
	button.custom_minimum_size = Vector2(230, 170)
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.add_theme_font_size_override("font_size", 22)
	button.disabled = not enabled
	if enabled:
		button.pressed.connect(action)
	return button


func _show_money(money: int) -> void:
	_money.text = "%d BC" % money


func _on_health_changed(health: int, _max_health: int) -> void:
	if health < _last_health:
		close()
	_last_health = health
