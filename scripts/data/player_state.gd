class_name PlayerState
extends RefCounted

signal resources_changed

var player_id: int = GameConstants.INVALID_ID
var player_name: String = ""
var faction_id: StringName = &""
var upu: int = 0
var researched_technologies: Array[StringName] = []
var current_research: StringName = &""
var research_progress: int = 0
var fleets: Dictionary[int, FleetData] = {}
var colonies: Dictionary[int, ColonyData] = {}
var stations: Dictionary[int, UnitInstance] = {}
var satellites: Dictionary[int, UnitInstance] = {}

func get_total_population() -> int:
    var total: int = 0
    for colony_id: int in colonies:
        total += colonies[colony_id].population
    for fleet_id: int in fleets:
        total += fleets[fleet_id].get_cargo_population()
    for station_id: int in stations:
        total += stations[station_id].cargo_population
    return total

func is_defeated() -> bool:
    return get_total_population() < GameConstants.POPULATION_VIABLE_MIN

func to_dict() -> Dictionary:
    return {
        "player_id": player_id, "player_name": player_name, "faction_id": String(faction_id),
        "upu": upu, "current_research": String(current_research),
        "research_progress": research_progress,
        "researched_technologies": researched_technologies.map(func(t: StringName) -> String: return String(t)),
        "fleets": Serialize.to_id_array(fleets),
        "colonies": Serialize.to_id_array(colonies),
        "stations": Serialize.to_id_array(stations),
        "satellites": Serialize.to_id_array(satellites),
    }

static func from_dict(data: Dictionary) -> PlayerState:
    var player: PlayerState = PlayerState.new()
    player.player_id = data.get("player_id", GameConstants.INVALID_ID)
    player.player_name = data.get("player_name", "")
    player.faction_id = StringName(data.get("faction_id", ""))
    player.upu = data.get("upu", 0)
    player.current_research = StringName(data.get("current_research", ""))
    player.research_progress = data.get("research_progress", 0)
    for raw: String in data.get("researched_technologies", []):
        player.researched_technologies.append(StringName(raw))
    for entry: Dictionary in data.get("fleets", []):
        player.fleets[int(entry.get("id", 0))] = FleetData.from_dict(entry.get("value", {}))
    for entry: Dictionary in data.get("colonies", []):
        player.colonies[int(entry.get("id", 0))] = ColonyData.from_dict(entry.get("value", {}))
    for entry: Dictionary in data.get("stations", []):
        player.stations[int(entry.get("id", 0))] = UnitInstance.from_dict(entry.get("value", {}))
    for entry: Dictionary in data.get("satellites", []):
        player.satellites[int(entry.get("id", 0))] = UnitInstance.from_dict(entry.get("value", {}))
    return player
