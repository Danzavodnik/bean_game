class_name BuyerNpc
extends Interactable
## Gubben vid grinden. Köper alla skördade bönor.

signal sold(count: int, value: int)


func get_prompt(player: Node3D) -> String:
	var inventory := _inventory(player)
	if inventory == null or inventory.total() == 0:
		return "Gubben: inga bönor att sälja"
	var noun: String = "böna" if inventory.total() == 1 else "bönor"
	return "Sälj %d %s (%d BK)" % [inventory.total(), noun, inventory.value()]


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
		var remark: String = "Hm. Liten." if count == 1 else "Hm. %d stycken." % count
		hud.show_message("Gubben: \"%s %d BK.\"" % [remark, value])
	sold.emit(count, value)
	super(player)


func _inventory(player: Node3D) -> Inventory:
	return player.get_node_or_null("Inventory") as Inventory
