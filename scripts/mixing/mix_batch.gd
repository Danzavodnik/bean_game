class_name MixBatch
extends RefCounted
## En pågående blandning. Ligger kvar i stationen om spelaren avbryter, så att det går att fortsätta.

enum Step { POUR, STIR, SEEDS, STIR_SEEDS, DONE }

const MAX_SEEDS: int = 5
## Varv med skeden för varje omrörning.
const STIR_TURNS: float = 4.0
const SEED_STIR_TURNS: float = 3.0
## Så här många varv i sekunden är lagom.
const STEADY_MIN: float = 0.6
const STEADY_MAX: float = 1.7
## Så stor del av omrörningen måste vara lagom snabb för ett extra frö.
const BONUS_SHARE: float = 0.6

var seeds: BeanSpecies
var powders: Array[BeanSpecies] = []
var result: BeanSpecies
var count: int = 0

## Pulver kvar i varje skål, 0-1.
var powder_left: Array[float] = [1.0, 1.0]
var stirred: float = 0.0
var seeds_in: int = 0
var seeds_stirred: float = 0.0
## Skedens vinkel sammanlagt, för virveln.
var turned: float = 0.0

var _stir_time: float = 0.0
var _steady_time: float = 0.0


func step() -> Step:
	if powder_left[0] > 0.0 or powder_left[1] > 0.0:
		return Step.POUR
	if stirred < 1.0:
		return Step.STIR
	if seeds_in < count:
		return Step.SEEDS
	return Step.STIR_SEEDS if seeds_stirred < 1.0 else Step.DONE


## Rör om. turns är hur långt skeden gick, turns_per_second hur fort.
func stir(turns: float, turns_per_second: float, delta: float) -> void:
	match step():
		Step.STIR:
			stirred = minf(stirred + turns / STIR_TURNS, 1.0)
		Step.STIR_SEEDS:
			seeds_stirred = minf(seeds_stirred + turns / SEED_STIR_TURNS, 1.0)
		_:
			return
	turned += turns
	_stir_time += delta
	if is_steady(turns_per_second):
		_steady_time += delta


static func is_steady(turns_per_second: float) -> bool:
	return turns_per_second >= STEADY_MIN and turns_per_second <= STEADY_MAX


func has_bonus() -> bool:
	return _stir_time > 0.0 and _steady_time / _stir_time >= BONUS_SHARE


## Hela blandningen, 0-1.
func progress() -> float:
	var poured: float = 2.0 - powder_left[0] - powder_left[1]
	return (poured / 2.0 + stirred + float(seeds_in) / count + seeds_stirred) / 4.0
