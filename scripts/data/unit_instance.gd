class_name UnitInstance
extends RefCounted

var instance_id: int = GameConstants.INVALID_ID
var owner_id: int = GameConstants.INVALID_ID
var unit_data_id: StringName = &""
var current_armor: int = 0
var current_shield: int = 0
var experience: int = 0
var is_active: bool = true
var system_id: int = GameConstants.INVALID_ID
var local_position: Vector2 = Vector2.ZERO
var tactical_position: Vector2 = Vector2.ZERO
var cargo_urb: int = 0
var cargo_population: int = 0
var embarked_units: Array[UnitInstance] = []
var is_squad: bool = false
var squad_members: Array[UnitInstance] = []
var shield_broken_this_round: bool = false
var acted_this_round: bool = false

var _data_cache: UnitData = null

func get_data() -> UnitData:
    if _data_cache == null:
        _data_cache = UnitDatabase.get_data(unit_data_id)
    return _data_cache

func is_destroyed() -> bool:
    if is_squad:
        return living_members().is_empty()
    return current_armor <= 0

func is_damaged() -> bool:
    var data: UnitData = get_data()
    return data != null and current_armor < data.armor_points

func living_members() -> Array[UnitInstance]:
    var alive: Array[UnitInstance] = []
    for member: UnitInstance in squad_members:
        if not member.is_destroyed():
            alive.append(member)
    return alive

func total_armor() -> int:
    if not is_squad:
        return maxi(0, current_armor)
    var total: int = 0
    for member: UnitInstance in living_members():
        total += maxi(0, member.current_armor)
    return total

func take_damage(damage: int) -> void:
    var remaining: int = maxi(0, damage)
    if current_shield > 0:
        var absorbed: int = mini(current_shield, remaining)
        current_shield -= absorbed
        remaining -= absorbed
        if current_shield <= 0:
            shield_broken_this_round = true
    current_armor -= remaining

func to_dict() -> Dictionary:
    return {
        "instance_id": instance_id,
        "owner_id": owner_id,
        "unit_data_id": String(unit_data_id),
        "current_armor": current_armor,
        "current_shield": current_shield,
        "experience": experience,
        "is_active": is_active,
        "system_id": system_id,
        "local_position": Serialize.vec2_to_dict(local_position),
        "tactical_position": Serialize.vec2_to_dict(tactical_position),
        "cargo_urb": cargo_urb,
        "cargo_population": cargo_population,
        "is_squad": is_squad,
        "embarked_units": embarked_units.map(func(u: UnitInstance) -> Dictionary: return u.to_dict()),
        "squad_members": squad_members.map(func(u: UnitInstance) -> Dictionary: return u.to_dict()),
    }

static func from_dict(data: Dictionary) -> UnitInstance:
    var unit: UnitInstance = UnitInstance.new()
    unit.instance_id = data.get("instance_id", GameConstants.INVALID_ID)
    unit.owner_id = data.get("owner_id", GameConstants.INVALID_ID)
    unit.unit_data_id = StringName(data.get("unit_data_id", ""))
    unit.current_armor = data.get("current_armor", 0)
    unit.current_shield = data.get("current_shield", 0)
    unit.experience = data.get("experience", 0)
    unit.is_active = data.get("is_active", true)
    unit.system_id = data.get("system_id", GameConstants.INVALID_ID)
    unit.local_position = Serialize.vec2_from_dict(data.get("local_position", {}))
    unit.tactical_position = Serialize.vec2_from_dict(data.get("tactical_position", {}))
    unit.cargo_urb = data.get("cargo_urb", 0)
    unit.cargo_population = data.get("cargo_population", 0)
    unit.is_squad = data.get("is_squad", false)
    for raw: Dictionary in data.get("embarked_units", []):
        unit.embarked_units.append(UnitInstance.from_dict(raw))
    for raw: Dictionary in data.get("squad_members", []):
        unit.squad_members.append(UnitInstance.from_dict(raw))
    return unit
