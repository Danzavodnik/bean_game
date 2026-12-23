class_name ShopSlot
extends Interactable
## En plats på butiksväggen. Titta på varan och tryck E för att köpa den.

@export var item: ShopItem


func get_prompt(player: Node3D) -> String:
	var inventory := player.get_node("Inventory") as Inventory
	if not item.is_seed() and inventory.has_tool(item.id):
		return "%s (owned)" % item.display_name
	var text: String = "%s (%d BC)" % [item.display_name, item.price()]
	if item.is_seed() and inventory.seed_count(item.species) > 0:
		text += " - you have %d" % inventory.seed_count(item.species)
	if (player.get_node("Wallet") as Wallet).money < item.price():
		return text + " - not enough money"
	return "Buy " + text


func can_interact(_player: Node3D) -> bool:
	return item != null


func can_press(player: Node3D) -> bool:
	var inventory := player.get_node("Inventory") as Inventory
	if not item.is_seed() and inventory.has_tool(item.id):
		return false
	return (player.get_node("Wallet") as Wallet).money >= item.price()


func interact(player: Node3D) -> void:
	if not can_press(player):
		return
	var inventory := player.get_node("Inventory") as Inventory
	if not (player.get_node("Wallet") as Wallet).spend(item.price()):
		return
	if item.is_seed():
		inventory.add_seed(item.species)
	else:
		inventory.add_tool(item.id)
	super(player)
