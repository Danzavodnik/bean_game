extends CanvasLayer
## Sikte och interaktionsprompten "[E] Öppna dörren".

@export var interactor_path: NodePath
@export var inventory_path: NodePath
@export var key_hint: String = "E"

@onready var _prompt_label: Label = $PromptLabel
@onready var _bean_label: Label = $BeanLabel


func _ready() -> void:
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
