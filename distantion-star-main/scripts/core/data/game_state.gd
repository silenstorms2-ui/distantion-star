class_name GameState
extends RefCounted

var save_version: int = GameConstants.SAVE_VERSION
var turn_number: int = 0
var rng_seed: int = 0
var players: Dictionary[int, PlayerState] = {}
var galaxy: GalaxyState = GalaxyState.new()
var active_battles: Array[BattleState] = []
var next_unit_id: int = 1
var next_fleet_id: int = 1
var next_colony_id: int = 1
var next_planet_id: int = 1
var next_system_id: int = 1
var next_item_id: int = 1
var next_battle_id: int = 1

func allocate_id(kind: StringName) -> int:
    var value: int = GameConstants.INVALID_ID
    match kind:
        &"unit":
            value = next_unit_id
            next_unit_id += 1
        &"fleet":
            value = next_fleet_id
            next_fleet_id += 1
        &"colony":
            value = next_colony_id
            next_colony_id += 1
        &"planet":
            value = next_planet_id
            next_planet_id += 1
        &"system":
            value = next_system_id
            next_system_id += 1
        &"item":
            value = next_item_id
            next_item_id += 1
        &"battle":
            value = next_battle_id
            next_battle_id += 1
        _:
            Log.error("Unknown id kind: %s" % kind)
    return value

func create_rng(system_id: int) -> RandomNumberGenerator:
    var rng: RandomNumberGenerator = RandomNumberGenerator.new()
    rng.seed = hash("%d:%d" % [rng_seed, system_id])
    return rng

func to_dict() -> Dictionary:
    return {
        "save_version": save_version, "turn_number": turn_number, "rng_seed": rng_seed,
        "next_unit_id": next_unit_id, "next_fleet_id": next_fleet_id,
        "next_colony_id": next_colony_id, "next_planet_id": next_planet_id,
        "next_system_id": next_system_id, "next_item_id": next_item_id,
        "next_battle_id": next_battle_id,
        "players": Serialize.to_id_array(players),
        "galaxy": galaxy.to_dict(),
        "active_battles": active_battles.map(func(b: BattleState) -> Dictionary: return b.to_dict()),
    }

static func from_dict(data: Dictionary) -> GameState:
    var state: GameState = GameState.new()
    state.save_version = data.get("save_version", GameConstants.SAVE_VERSION)
    state.turn_number = data.get("turn_number", 0)
    state.rng_seed = data.get("rng_seed", 0)
    state.next_unit_id = data.get("next_unit_id", 1)
    state.next_fleet_id = data.get("next_fleet_id", 1)
    state.next_colony_id = data.get("next_colony_id", 1)
    state.next_planet_id = data.get("next_planet_id", 1)
    state.next_system_id = data.get("next_system_id", 1)
    state.next_item_id = data.get("next_item_id", 1)
    state.next_battle_id = data.get("next_battle_id", 1)
    for entry: Dictionary in data.get("players", []):
        state.players[int(entry.get("id", 0))] = PlayerState.from_dict(entry.get("value", {}))
    state.galaxy = GalaxyState.from_dict(data.get("galaxy", {}))
    for raw: Dictionary in data.get("active_battles", []):
        state.active_battles.append(BattleState.from_dict(raw))
    return state
