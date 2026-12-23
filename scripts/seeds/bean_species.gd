class_name BeanSpecies
extends Resource
## Grunddata för en bönart. Värdena kommer från Docs/05_BeanCatalog.md.

@export var id: StringName
@export var display_name: String
@export var seed_price: int = 0
@export var base_sell_price: int = 0
## Sekunder från sådd till mogen.
@export var grow_time: float = 60.0
## Meter.
@export var max_height: float = 1.5
## Valfri modell med en AnimationPlayer som har animationen "grow" (se WORKDISTRIBUTION.md).
## Utan modell byggs en enkel greybox-växt.
@export var model_scene: PackedScene
