class_name FleetData
extends RefCounted

signal composition_changed
signal fleet_moved

enum Stance { AGGRESSIVE, DEFENSIVE, HOLD }

var fleet_id: int = GameConstants.INVALID_ID
var owner_id: int = GameConstants.INVALID_ID
var fleet_name: String = ""
var stance: Stance = Stance.AGGRESSIVE
var current_galaxy_position: Vector2 = Vector2.ZERO
var current_system_position: Vector2 = Vector2.ZERO
var destination_galaxy_position: Vector2 = Vector2.ZERO
var destination_system_position: Vector2 = Vector2.ZERO
var current_system_id: int = GameConstants.INVALID_ID
var destination_system_id: int = GameConstants.INVALID_ID
var is_in_hyperspace: bool = false
var travel_turns_remaining: int = 0
var ships: Array[UnitInstance] = []

var _combat_power_cache: int = -1
var _speed_cache: float = -1.0

func invalidate_cache() -> void:
    _combat_power_cache = -1
    _speed_cache = -1.0

func add_ship(ship: UnitInstance) -> void:
    ships.append(ship)
    invalidate_cache()
    composition_changed.emit()

func remove_ship(instance_id: int) -> void:
    var kept: Array[UnitInstance] = []
    for ship: UnitInstance in ships:
        if ship.instance_id != instance_id:
            kept.append(ship)
    ships = kept
    invalidate_cache()
    composition_changed.emit()

func get_speed() -> float:
    if _speed_cache < 0.0:
        _speed_cache = 0.0
        var first: bool = true
        for ship: UnitInstance in ships:
            var data: UnitData = ship.get_data()
            if data == null:
                continue
            if first or data.strategic_movement_range < _speed_cache:
                _speed_cache = data.strategic_movement_range
                first = false
    return _speed_cache

func get_combat_power() -> int:
    if _combat_power_cache < 0:
        var total: int = 0
        for ship: UnitInstance in ships:
            var data: UnitData = ship.get_data()
            if data == null:
                continue
            total += data.main_weapon_damage * data.main_weapon_shots
            total += data.secondary_weapon_damage * data.secondary_weapon_shots
        _combat_power_cache = total
    return _combat_power_cache

func get_cargo_urb() -> int:
    var total: int = 0
    for ship: UnitInstance in ships:
        total += ship.cargo_urb
    return total

func get_cargo_population() -> int:
    var total: int = 0
    for ship: UnitInstance in ships:
        total += ship.cargo_population
    return total

func to_dict() -> Dictionary:
    return {
        "fleet_id": fleet_id, "owner_id": owner_id, "fleet_name": fleet_name, "stance": stance,
        "current_galaxy_position": Serialize.vec2_to_dict(current_galaxy_position),
        "current_system_position": Serialize.vec2_to_dict(current_system_position),
        "destination_galaxy_position": Serialize.vec2_to_dict(destination_galaxy_position),
        "destination_system_position": Serialize.vec2_to_dict(destination_system_position),
        "current_system_id": current_system_id, "destination_system_id": destination_system_id,
        "is_in_hyperspace": is_in_hyperspace, "travel_turns_remaining": travel_turns_remaining,
        "ships": ships.map(func(s: UnitInstance) -> Dictionary: return s.to_dict()),
    }

static func from_dict(data: Dictionary) -> FleetData:
    var fleet: FleetData = FleetData.new()
    fleet.fleet_id = data.get("fleet_id", GameConstants.INVALID_ID)
    fleet.owner_id = data.get("owner_id", GameConstants.INVALID_ID)
    fleet.fleet_name = data.get("fleet_name", "")
    fleet.stance = data.get("stance", Stance.AGGRESSIVE)
    fleet.current_galaxy_position = Serialize.vec2_from_dict(data.get("current_galaxy_position", {}))
    fleet.current_system_position = Serialize.vec2_from_dict(data.get("current_system_position", {}))
    fleet.destination_galaxy_position = Serialize.vec2_from_dict(data.get("destination_galaxy_position", {}))
    fleet.destination_system_position = Serialize.vec2_from_dict(data.get("destination_system_position", {}))
    fleet.current_system_id = data.get("current_system_id", GameConstants.INVALID_ID)
    fleet.destination_system_id = data.get("destination_system_id", GameConstants.INVALID_ID)
    fleet.is_in_hyperspace = data.get("is_in_hyperspace", false)
    fleet.travel_turns_remaining = data.get("travel_turns_remaining", 0)
    for raw: Dictionary in data.get("ships", []):
        fleet.ships.append(UnitInstance.from_dict(raw))
    return fleet
