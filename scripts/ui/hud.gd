extends CanvasLayer
## Sikte och interaktionsprompten "[E] Öppna dörren".

@export var interactor_path: NodePath
@export var inventory_path: NodePath
@export var wallet_path: NodePath
@export var message_seconds: float = 3.0
@export var key_hint: String = "E"

@onready var _prompt_label: Label = $PromptLabel
@onready var _bean_label: Label = $BeanLabel
@onready var _money_label: Label = $MoneyLabel
@onready var _message_label: Label = $MessageLabel

var _message_time_left: float = 0.0


func _ready() -> void:
	var wallet := get_node_or_null(wallet_path) as Wallet
	if wallet:
		wallet.changed.connect(_on_money_changed)
		_on_money_changed(wallet.money)
	var inventory := get_node_or_null(inventory_path) as Inventory
	if inventory:
		inventory.changed.connect(_on_beans_changed)
		_on_beans_changed(inventory.total())
	var interactor := get_node_or_null(interactor_path) as PlayerInteractor
	if interactor == null:
		push_warning("HUD hittar ingen PlayerInteractor.")
		return
	interactor.prompt_changed.connect(_on_prompt_changed)
	_on_prompt_changed(interactor.current_prompt, interactor.current_pressable)


func _on_prompt_changed(prompt: String, pressable: bool) -> void:
	_prompt_label.visible = not prompt.is_empty()
	_prompt_label.text = "[%s] %s" % [key_hint, prompt] if pressable else prompt


func _on_beans_changed(total: int) -> void:
	_bean_label.text = "Bönor: %d" % total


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
	_money_label.text = "%d BK" % money
