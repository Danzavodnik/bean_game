class_name StoreApp
extends HBoxContainer
## Butiken: sälj bönorna i vagnen till vänster, beställ frön till höger.

var player: Node3D

var _delivery: DeliveryPoint
var _wallet: Wallet


func _ready() -> void:
	add_theme_constant_override("separation", 40)
	_delivery = DeliveryPoint.find(self)
	_wallet = player.get_node("Wallet") as Wallet
	_delivery.changed.connect(_refresh)
	_wallet.changed.connect(_refresh.unbind(1))
	_refresh()


func _refresh() -> void:
	if not is_inside_tree():
		return
	for old: Node in get_children():
		remove_child(old)
		old.queue_free()
	add_child(_build_sell_side())
	add_child(VSeparator.new())
	add_child(_build_buy_side())


func _build_sell_side() -> Control:
	var side := _make_side("Sell your beans")
	var cart: SellCart = _delivery.cart
	if cart.count() == 0:
		side.add_child(ComputerScreen.make_label("The cart is empty.\nPut beans in the cart outside the shed.", 18))
	for id: StringName in cart.contents:
		var species: BeanSpecies = BeanCatalog.of_bean(id)
		var row := _make_row(species, "%d x %s (%s)" % [cart.contents[id], species.display_name, \
				PlantCare.NAMES[BeanCollector.quality_of(id)]])
		row.add_child(ComputerScreen.make_label("%d BC" % (SellCart.price_of(id) * cart.contents[id]), 18))
		side.add_child(row)
	_add_spacer(side)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	var sell := ComputerScreen.make_button("Sell Cart  +%d BC" % cart.value())
	if cart.locked:
		sell.text = "Sold! Waiting for the drone"
	sell.name = "Sell"
	sell.disabled = cart.locked or cart.count() == 0
	sell.pressed.connect(_delivery.sell_cart.bind(player))
	buttons.add_child(sell)
	var empty := ComputerScreen.make_button("Empty Cart")
	empty.name = "Empty"
	empty.tooltip_text = "Puts the beans back in your hotbar"
	empty.disabled = sell.disabled
	empty.pressed.connect(cart.give_back.bind(player))
	buttons.add_child(empty)
	side.add_child(buttons)
	return side


func _build_buy_side() -> Control:
	var side := _make_side("Buy seeds")
	for species: BeanSpecies in BeanCatalog.ALL:
		# Kombinationer går bara att blanda fram.
		if not species.parents.is_empty():
			continue
		var price: int = price_for(species)
		var row := _make_row(species, "%s Seeds x%d" % [species.display_name, HeldSeeds.of(player).seeds_per_pack])
		var buy := ComputerScreen.make_button("Free" if price == 0 else "Buy  %d BC" % price)
		buy.name = "Buy_" + species.id
		buy.custom_minimum_size.x = 120
		buy.disabled = price > _wallet.money
		buy.pressed.connect(func() -> void: _delivery.order(player, species, price))
		row.add_child(buy)
		side.add_child(row)
	_add_spacer(side)
	var on_the_way: int = _delivery.packs_on_the_way()
	if on_the_way > 0:
		side.add_child(ComputerScreen.make_label("On the way: %d seed %s" % [on_the_way, "pack" if on_the_way == 1 else "packs"], 18))
	side.add_child(ComputerScreen.make_label(_delivery.status(), 18, ComputerScreen.ACCENT))
	return side


## Den billigaste påsen är gratis för den som annars inte kan fortsätta.
func price_for(species: BeanSpecies) -> int:
	return 0 if species == BeanCatalog.JUMPING and _is_stuck(species.seed_price) else species.seed_price


## Inga pengar, inget som växer, och inga frön eller bönor som går att tjäna något på.
func _is_stuck(cheapest: int) -> bool:
	if _wallet.money >= cheapest or _delivery.cart.value() > 0:
		return false
	var owned: Array[BeanSpecies] = _delivery.seeds_on_the_way()
	owned.append_array(_delivery.box.packs)
	for id: StringName in (player.get_node("Inventory") as Inventory).slots:
		var species: BeanSpecies = BeanCatalog.of_seeds(id) if BeanCatalog.of_seeds(id) else BeanCatalog.of_bean(id)
		if species:
			owned.append(species)
	for drop: BeanDrop in get_tree().get_nodes_in_group(BeanDrop.GROUP):
		owned.append(drop.species)
	for pack: SeedPackPickup in get_tree().get_nodes_in_group(SeedPackPickup.GROUP):
		owned.append(pack.species)
	if owned.any(func(species: BeanSpecies) -> bool: return species.is_worth_money()):
		return false
	return get_tree().get_nodes_in_group(Plantbox.GROUP).all(
			func(box: Plantbox) -> bool: return box.state in [Plantbox.State.EMPTY, Plantbox.State.WITHERED])


func _make_side(title: String) -> VBoxContainer:
	var side := VBoxContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.size_flags_stretch_ratio = 1.0
	side.add_theme_constant_override("separation", 12)
	side.add_child(ComputerScreen.make_label(title, 26))
	return side


## En rad med bönans färg och text. Pris eller knapp läggs till efteråt.
func _make_row(species: BeanSpecies, text: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var swatch := Panel.new()
	swatch.custom_minimum_size = Vector2(26, 26)
	swatch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	swatch.add_theme_stylebox_override("panel", ComputerScreen.make_box((species.material as StandardMaterial3D).albedo_color, 13, 0))
	row.add_child(swatch)
	var label := ComputerScreen.make_label(text, 18)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	return row


func _add_spacer(side: VBoxContainer) -> void:
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.add_child(spacer)
