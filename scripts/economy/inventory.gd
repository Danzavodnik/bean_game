class_name Inventory
extends Node
## Ägda verktyg.

var tools: Array[StringName] = []


func has_tool(id: StringName) -> bool:
	return tools.has(id)


func add_tool(id: StringName) -> void:
	if not has_tool(id):
		tools.append(id)
