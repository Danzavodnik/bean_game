class_name MixingStation
extends Machine
## Blandningsstationen. E flyttar kameran till bordet, där spelaren häller, rör och lägger i frön själv (MixingGame).
## Ingredienserna tas när blandningen börjar. Avbryter man ligger allt kvar på bordet.

## Null när inget är på gång.
var batch: MixBatch
## Färdiga frön som inte fick plats hos spelaren.
var ready_seeds: BeanSpecies
var ready_count: int = 0

var _game: MixingGame

@onready var table: MixingTable = $Model
@onready var view: Marker3D = $View


func get_prompt(player: Node3D) -> String:
	if ready_count > 0:
		return "Take %d %s Seeds" % [ready_count, ready_seeds.display_name] if can_press(player) else "Inventory full"
	return "Continue mixing" if batch else "Mix seeds" + _lift_hint(player)


## Ingen prompt medan spelaren redan står och blandar.
func can_interact(_player: Node3D) -> bool:
	return not is_instance_valid(_game)


func can_press(player: Node3D) -> bool:
	return ready_count == 0 or HeldSeeds.of(player).can_pick_up(ready_seeds)


func interact(player: Node3D) -> void:
	if ready_count > 0:
		_give_seeds(player)
	elif not is_instance_valid(_game):
		_game = MixingGame.new()
		_game.player = player as FirstPersonController
		_game.station = self
		# Sist i trädet, så att blandningen får tangenterna före spelarens föremål.
		get_tree().root.add_child(_game)
	super(player)


func is_movable() -> bool:
	return batch == null and ready_count == 0


## Hur många frön det räcker till, högst MixBatch.MAX_SEEDS.
func possible_count(player: Node3D, seeds: BeanSpecies, a: BeanSpecies, b: BeanSpecies) -> int:
	var inventory := player.get_node("Inventory") as Inventory
	var powder: int = mini(inventory.count_of(a.powder_id()), inventory.count_of(b.powder_id()))
	if a == b:
		powder = inventory.count_of(a.powder_id()) / 2
	return mini(mini(powder, HeldSeeds.of(player).count(seeds)), MixBatch.MAX_SEEDS)


## Tar ingredienserna och ställer dem på bordet. False om inget händer med den blandningen.
func start(player: Node3D, seeds: BeanSpecies, a: BeanSpecies, b: BeanSpecies) -> bool:
	var result: BeanSpecies = MixRecipes.result(seeds, a, b)
	var amount: int = possible_count(player, seeds, a, b)
	if batch or result == null or amount == 0:
		return false
	var inventory := player.get_node("Inventory") as Inventory
	inventory.remove_amount(a.powder_id(), amount)
	inventory.remove_amount(b.powder_id(), amount)
	HeldSeeds.of(player).add_seeds(seeds, -amount)
	batch = MixBatch.new()
	batch.seeds = seeds
	batch.powders = [a, b]
	batch.result = result
	batch.count = amount
	table.clear()
	table.show_choice(batch.powders, seeds, amount)
	table.show_batch(batch)
	return true


## Blandningen är klar. Ger fröna direkt om de får plats, och svarar med antalet.
func finish(player: Node3D) -> int:
	var amount: int = batch.count + (1 if batch.has_bonus() else 0)
	ready_seeds = batch.result
	ready_count = amount
	batch = null
	if not MixRecipes.discovered.has(ready_seeds):
		MixRecipes.discovered.append(ready_seeds)
	_give_seeds(player)
	return amount


func _give_seeds(player: Node3D) -> void:
	if HeldSeeds.of(player).can_pick_up(ready_seeds):
		HeldSeeds.of(player).add_seeds(ready_seeds, ready_count)
		ready_count = 0
