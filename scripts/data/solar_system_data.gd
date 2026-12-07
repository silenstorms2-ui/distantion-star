class_name SolarSystemData
extends RefCounted

enum StarType { DWARF, MAIN_SEQUENCE, GIANT, SUPERGIANT }

var system_id: int = GameConstants.INVALID_ID
var galaxy_position: Vector2 = Vector2.ZERO
var star_type: StarType = StarType.MAIN_SEQUENCE
var planets: Dictionary[int, PlanetData] = {}
var asteroid_belts: int = 0
var gas_clouds: int = 0

func to_dict() -> Dictionary:
    return {
        "system_id": system_id, "galaxy_position": Serialize.vec2_to_dict(galaxy_position),
        "star_type": star_type, "asteroid_belts": asteroid_belts, "gas_clouds": gas_clouds,
        "planets": Serialize.to_id_array(planets),
    }

static func from_dict(data: Dictionary) -> SolarSystemData:
    var system: SolarSystemData = SolarSystemData.new()
    system.system_id = data.get("system_id", GameConstants.INVALID_ID)
    system.galaxy_position = Serialize.vec2_from_dict(data.get("galaxy_position", {}))
    system.star_type = data.get("star_type", StarType.MAIN_SEQUENCE)
    system.asteroid_belts = data.get("asteroid_belts", 0)
    system.gas_clouds = data.get("gas_clouds", 0)
    for entry: Dictionary in data.get("planets", []):
        var planet: PlanetData = PlanetData.from_dict(entry.get("value", {}))
        system.planets[int(entry.get("id", 0))] = planet
    return system
