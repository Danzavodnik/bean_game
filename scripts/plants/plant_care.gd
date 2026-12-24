class_name PlantCare
extends RefCounted
## Håller reda på hur väl en planta har vattnats, och ger bönans kvalitet och skörd.

enum Quality { LOW, NORMAL, PERFECT }

const NAMES: Array[String] = ["Low", "Normal", "Perfect"]
## Antal bönor som fienden tappar för varje kvalitet.
const YIELDS: Array[int] = [1, 2, 3]
## Priset för varje kvalitet, gånger bönans grundpris.
const PRICE_FACTORS: Array[float] = [0.5, 1.0, 1.5]
## Så många gånger får plantan torka ut innan kvaliteten blir låg.
const DRY_SPELLS_FOR_LOW: int = 2
## Så stor del av växandet måste ske i det gula fältet för högsta kvalitet.
const PERFECT_SHARE: float = 0.8
## Vattnet måste upp så här mycket över gränsen innan en ny uttorkning räknas.
const DRY_MARGIN: float = 5.0

var dry_spells: int = 0

var _grown: float = 0.0
var _grown_in_sweet_spot: float = 0.0
## Falskt från början, så att den nyplanterade torra jorden inte räknas.
var _can_dry_out: bool = false


func track_water(level: float, dry_below: float) -> void:
	if level >= dry_below + DRY_MARGIN:
		_can_dry_out = true
	elif level < dry_below and _can_dry_out:
		_can_dry_out = false
		dry_spells += 1


func track_growth(amount: float, in_sweet_spot: bool) -> void:
	_grown += amount
	if in_sweet_spot:
		_grown_in_sweet_spot += amount


func sweet_spot_share() -> float:
	return _grown_in_sweet_spot / _grown if _grown > 0.0 else 0.0


func quality() -> Quality:
	if dry_spells >= DRY_SPELLS_FOR_LOW:
		return Quality.LOW
	return Quality.PERFECT if sweet_spot_share() >= PERFECT_SHARE else Quality.NORMAL
