class_name ColonyData
extends RefCounted

signal resources_changed

var colony_id: int = GameConstants.INVALID_ID
var owner_id: int = GameConstants.INVALID_ID
var system_id: int = GameConstants.INVALID_ID
var planet_id: int = GameConstants.INVALID_ID
var colony_name: String = ""
var urb_stock: int = 0
var energy: int = 0
var population: int = 0
var buildings: Array[UnitInstance] = []
var garrison: Array[UnitInstance] = []
var construction_queue: Array[QueueItem] = []
var production_queue: Array[QueueItem] = []
var last_turn_report: Dictionary = {}

func get_urb_storage_max() -> int:
    var total: int = GameConstants.BASE_URB_STORAGE
    for building: UnitInstance in buildings:
        var data: UnitData = building.get_data()
        if building.is_active and data != null:
            total += data.urb_storage_capacity
    return total

func get_energy_max() -> int:
    var total: int = GameConstants.BASE_ENERGY_STORAGE
    for building: UnitInstance in buildings:
        var data: UnitData = building.get_data()
        if building.is_active and data != null:
            total += data.energy_storage_capacity
    return total

func get_population_max() -> int:
    var total: int = GameConstants.BASE_HOUSING
    for building: UnitInstance in buildings:
        var data: UnitData = building.get_data()
        if building.is_active and data != null:
            total += data.housing_capacity
    return total

func get_free_housing() -> int:
    return maxi(0, get_population_max() - population)

func to_dict() -> Dictionary:
    return {
        "colony_id": colony_id, "owner_id": owner_id, "system_id": system_id,
        "planet_id": planet_id, "colony_name": colony_name, "urb_stock": urb_stock,
        "energy": energy, "population": population, "last_turn_report": last_turn_report,
        "buildings": buildings.map(func(b: UnitInstance) -> Dictionary: return b.to_dict()),
        "garrison": garrison.map(func(u: UnitInstance) -> Dictionary: return u.to_dict()),
        "construction_queue": construction_queue.map(func(i: QueueItem) -> Dictionary: return i.to_dict()),
        "production_queue": production_queue.map(func(i: QueueItem) -> Dictionary: return i.to_dict()),
    }

static func from_dict(data: Dictionary) -> ColonyData:
    var colony: ColonyData = ColonyData.new()
    colony.colony_id = data.get("colony_id", GameConstants.INVALID_ID)
    colony.owner_id = data.get("owner_id", GameConstants.INVALID_ID)
    colony.system_id = data.get("system_id", GameConstants.INVALID_ID)
    colony.planet_id = data.get("planet_id", GameConstants.INVALID_ID)
    colony.colony_name = data.get("colony_name", "")
    colony.urb_stock = data.get("urb_stock", 0)
    colony.energy = data.get("energy", 0)
    colony.population = data.get("population", 0)
    colony.last_turn_report = data.get("last_turn_report", {})
    for raw: Dictionary in data.get("buildings", []):
        colony.buildings.append(UnitInstance.from_dict(raw))
    for raw: Dictionary in data.get("garrison", []):
        colony.garrison.append(UnitInstance.from_dict(raw))
    for raw: Dictionary in data.get("construction_queue", []):
        colony.construction_queue.append(QueueItem.from_dict(raw))
    for raw: Dictionary in data.get("production_queue", []):
        colony.production_queue.append(QueueItem.from_dict(raw))
    return colony
