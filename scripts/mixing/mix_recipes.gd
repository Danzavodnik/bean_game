class_name MixRecipes
extends RefCounted
## Reglerna för blandning: ett frö och två pulver ger ett nytt frö. Se Docs/05_BeanCatalog.md.

## Bönor som spelaren har blandat fram. Andra visas som "???".
static var discovered: Array[BeanSpecies] = []


## Fröna som går att blanda: Boring och kombinationerna.
static func is_base(seeds: BeanSpecies) -> bool:
	return seeds == BeanCatalog.BORING or not seeds.parents.is_empty()


## Sorten som blandningen ger, eller null om inget händer.
static func result(seeds: BeanSpecies, a: BeanSpecies, b: BeanSpecies) -> BeanSpecies:
	if seeds == BeanCatalog.BORING:
		if a == BeanCatalog.BORING or b == BeanCatalog.BORING:
			return null
		return a if a == b else BeanCatalog.combo_of(a, b)
	# Boring Powder tar bort ett element; det andra pulvret är det som blir kvar.
	if a == BeanCatalog.BORING and seeds.parents.has(b):
		return b
	if b == BeanCatalog.BORING and seeds.parents.has(a):
		return a
	return null
