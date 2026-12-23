class_name BuyerNpc
extends Interactable
## Gubben vid grinden. Köper alla skördade bönor.

signal sold(count: int, value: int)


func get_prompt(player: Node3D) -> String:
	var inventory := _inventory(player)
	if inventory == null or inventory.total() == 0:
		return "Old Man: no beans to sell"
	var noun: String = "bean" if inventory.total() == 1 else "beans"
	return "Sell %d %s (%d BC)" % [inventory.total(), noun, inventory.value()]


func can_press(player: Node3D) -> bool:
	var inventory := _inventory(player)
	return inventory != null and inventory.total() > 0


func interact(player: Node3D) -> void:
	var inventory := _inventory(player)
	var wallet := player.get_node_or_null("Wallet") as Wallet
	if inventory == null or wallet == null or inventory.total() == 0:
		return
	var count: int = inventory.total()
	var value: int = inventory.take_all()
	wallet.add(value)
	var hud := player.get_node_or_null("HUD")
	if hud:
		var remark: String = ("Hm. A small one." if value <= 5 else "Hm. Not bad.") if count == 1 else "Hm. %d of them." % count
		hud.show_message("Old Man: \"%s %d BC.\"" % [remark, value])
	sold.emit(count, value)
	super(player)


func _inventory(player: Node3D) -> Inventory:
	return player.get_node_or_null("Inventory") as Inventory
