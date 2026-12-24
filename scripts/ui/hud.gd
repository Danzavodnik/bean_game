extends CanvasLayer
## Sikte och interaktionsprompten "[E] Open door".

@export var interactor_path: NodePath
@export var wallet_path: NodePath
@export var message_seconds: float = 3.0
@export var key_hint: String = "E"

@onready var _prompt_label: Label = $PromptLabel
@onready var _money_label: Label = $MoneyLabel
@onready var _message_label: Label = $MessageLabel
@onready var _health: PlayerHealth = $Health
@onready var _health_fill: ColorRect = $HealthBar/Fill
@onready var _health_label: Label = $HealthBar/Label
@onready var _burning: PlayerBurning = $Burning
@onready var _burning_label: Label = $BurningLabel
@onready var _fire_tint: ColorRect = $FireTint
@onready var _health_width: float = _health_fill.size.x

var _message_time_left: float = 0.0


func _ready() -> void:
	_health.changed.connect(_on_health_changed)
	_on_health_changed(_health.health, _health.max_health)
	_burning.changed.connect(_on_burning_changed)
	var wallet := get_node_or_null(wallet_path) as Wallet
	if wallet:
		wallet.changed.connect(_on_money_changed)
		_on_money_changed(wallet.money)
	var interactor := get_node_or_null(interactor_path) as PlayerInteractor
	if interactor == null:
		push_warning("HUD found no PlayerInteractor.")
		return
	interactor.prompt_changed.connect(_on_prompt_changed)
	_on_prompt_changed(interactor.current_prompt, interactor.current_pressable)


func _on_prompt_changed(prompt: String, pressable: bool) -> void:
	_prompt_label.visible = not prompt.is_empty()
	_prompt_label.text = "[%s] %s" % [key_hint, prompt] if pressable else prompt


## Visar en kort replik mitt på skärmen.
func show_message(text: String) -> void:
	_message_label.text = text
	_message_label.visible = true
	_message_time_left = message_seconds


func _process(delta: float) -> void:
	if _message_time_left > 0.0:
		_message_time_left -= delta
		if _message_time_left <= 0.0:
			_message_label.visible = false


func _on_money_changed(money: int) -> void:
	_money_label.text = "%d BC" % money


func _on_health_changed(health: int, max_health: int) -> void:
	_health_label.text = "HP %d / %d" % [health, max_health]
	_health_fill.size.x = _health_width * health / max_health


func _on_burning_changed(stacks: int, seconds_left: int) -> void:
	_burning_label.visible = stacks > 0
	_fire_tint.visible = stacks > 0
	_burning_label.text = "ON FIRE x%d  %ds" % [stacks, seconds_left]
