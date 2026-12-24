class_name BeanCatalog
extends RefCounted
## Alla bönsorter i spelet. Hittar sorten för ett föremål i snabbfältet.

const GREEN: BeanSpecies = preload("res://data/beans/green_bean_species.tres")
const FIRE: BeanSpecies = preload("res://data/beans/fire_bean_species.tres")
const WATER: BeanSpecies = preload("res://data/beans/water_bean_species.tres")
const ALL: Array[BeanSpecies] = [GREEN, FIRE, WATER]


## Sorten för en böna i snabbfältet, eller null.
static func of_bean(item_id: StringName) -> BeanSpecies:
	for species: BeanSpecies in ALL:
		if species.is_bean(item_id):
			return species
	return null


## Sorten för en fröpåse i snabbfältet, eller null.
static func of_seeds(item_id: StringName) -> BeanSpecies:
	for species: BeanSpecies in ALL:
		if species.seed_id() == item_id:
			return species
	return null
