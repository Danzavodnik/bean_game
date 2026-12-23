extends CanvasLayer
## Sikte och interaktionsprompten "[E] Öppna dörren".

@export var interactor_path: NodePath
@export var key_hint: String = "E"

@onready var _prompt_label: Label = $PromptLabel


func _ready() -> void:
	var interactor := get_node_or_null(interactor_path) as PlayerInteractor
	if interactor == null:
		push_warning("HUD hittar ingen PlayerInteractor.")
		return
	interactor.prompt_changed.connect(_on_prompt_changed)
	_on_prompt_changed(interactor.current_prompt)


func _on_prompt_changed(prompt: String) -> void:
	_prompt_label.visible = not prompt.is_empty()
	_prompt_label.text = "[%s] %s" % [key_hint, prompt]
