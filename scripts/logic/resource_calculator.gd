class_name ResourceCalculator
extends RefCounted

const STAR_MULTIPLIERS: Array[float] = [0.5, 1.0, 2.0, 4.0]
const SIZE_MULTIPLIERS: Array[float] = [0.4, 0.7, 1.0, 1.5, 2.0, 3.0]

static func solar_output(base_output: int, star_type: int, distance: float) -> int:
    var multiplier: float = STAR_MULTIPLIERS[clampi(star_type, 0, STAR_MULTIPLIERS.size() - 1)]
    var divisor: float = maxf(distance * distance, GameConstants.MIN_SOLAR_DISTANCE_SQ)
    return floori(float(base_output) * multiplier / divisor)

static func planet_reserve(size: int, distance: float, richness: float) -> int:
    var multiplier: float = SIZE_MULTIPLIERS[clampi(size, 0, SIZE_MULTIPLIERS.size() - 1)]
    var value: float = GameConstants.PLANET_RESERVE_BASE * multiplier
    value *= (1.0 + distance * GameConstants.DISTANCE_FACTOR) * richness
    return floori(value)

static func travel_turns(distance: float, hyper_speed: float) -> int:
    if hyper_speed <= 0.0:
        return GameConstants.TURNS_NEVER_DEPLETED
    return ceili(distance / hyper_speed)
