class_name GalaxyState
extends RefCounted

var systems: Dictionary[int, SolarSystemData] = {}

func get_system(system_id: int) -> SolarSystemData:
    if not systems.has(system_id):
        Log.error("System not found: %d" % system_id)
        return null
    return systems[system_id]

func to_dict() -> Dictionary:
    return {"systems": Serialize.to_id_array(systems)}

static func from_dict(data: Dictionary) -> GalaxyState:
    var galaxy: GalaxyState = GalaxyState.new()
    for entry: Dictionary in data.get("systems", []):
        var system: SolarSystemData = SolarSystemData.from_dict(entry.get("value", {}))
        galaxy.systems[int(entry.get("id", 0))] = system
    return galaxy
