class_name PlanetData
extends RefCounted

enum PlanetSize { TINY, SMALL, MEDIUM, LARGE, VERY_LARGE, GIANT }

var planet_id: int = GameConstants.INVALID_ID
var system_id: int = GameConstants.INVALID_ID
var size: PlanetSize = PlanetSize.MEDIUM
var distance_from_star: float = 1.0
var position_in_system: Vector2 = Vector2.ZERO
var urb_reserve_initial: int = 0
var urb_reserve_remaining: int = 0
var colony_id: int = GameConstants.INVALID_ID

func to_dict() -> Dictionary:
    return {
        "planet_id": planet_id, "system_id": system_id, "size": size,
        "distance_from_star": distance_from_star,
        "position_in_system": Serialize.vec2_to_dict(position_in_system),
        "urb_reserve_initial": urb_reserve_initial,
        "urb_reserve_remaining": urb_reserve_remaining, "colony_id": colony_id,
    }

static func from_dict(data: Dictionary) -> PlanetData:
    var planet: PlanetData = PlanetData.new()
    planet.planet_id = data.get("planet_id", GameConstants.INVALID_ID)
    planet.system_id = data.get("system_id", GameConstants.INVALID_ID)
    planet.size = data.get("size", PlanetSize.MEDIUM)
    planet.distance_from_star = data.get("distance_from_star", 1.0)
    planet.position_in_system = Serialize.vec2_from_dict(data.get("position_in_system", {}))
    planet.urb_reserve_initial = data.get("urb_reserve_initial", 0)
    planet.urb_reserve_remaining = data.get("urb_reserve_remaining", 0)
    planet.colony_id = data.get("colony_id", GameConstants.INVALID_ID)
    return planet
