class_name QueueItem
extends RefCounted

enum ItemType { BUILDING, UNIT, STATION, SATELLITE, SQUAD }
enum SpawnTarget { COLONY_BUILDING, COLONY_GARRISON, FLEET, ORBIT }
enum PauseReason { NONE, NO_RESOURCE, NO_PRODUCER, NO_HOUSING, MANUAL }

var item_id: int = GameConstants.INVALID_ID
var item_type: ItemType = ItemType.BUILDING
var unit_data_id: StringName = &""
var squad_size: int = 1
var total_cost_urb: int = 0
var total_cost_energy: int = 0
var total_cost_upu: int = 0
var total_cost_population: int = 0
var spent_urb: int = 0
var spent_energy: int = 0
var spent_upu: int = 0
var spent_population: int = 0
var urb_per_turn: int = GameConstants.CONSTRUCTION_URB_PER_TURN
var energy_per_turn: int = GameConstants.CONSTRUCTION_ENERGY_PER_TURN
var upu_per_turn: int = GameConstants.CONSTRUCTION_UPU_PER_TURN
var population_per_turn: int = GameConstants.CONSTRUCTION_POPULATION_PER_TURN
var target: SpawnTarget = SpawnTarget.COLONY_BUILDING
var target_fleet_id: int = GameConstants.INVALID_ID
var is_paused: bool = false
var pause_reason: PauseReason = PauseReason.NONE
var turns_in_construction: int = 0

func remaining_urb() -> int:
    return maxi(0, total_cost_urb - spent_urb)

func remaining_energy() -> int:
    return maxi(0, total_cost_energy - spent_energy)

func remaining_upu() -> int:
    return maxi(0, total_cost_upu - spent_upu)

func remaining_population() -> int:
    return maxi(0, total_cost_population - spent_population)

func is_complete() -> bool:
    return remaining_urb() == 0 and remaining_energy() == 0 \
        and remaining_upu() == 0 and remaining_population() == 0

func get_overall_progress() -> float:
    var progress: float = 1.0
    if total_cost_urb > 0:
        progress = minf(progress, float(spent_urb) / float(total_cost_urb))
    if total_cost_energy > 0:
        progress = minf(progress, float(spent_energy) / float(total_cost_energy))
    if total_cost_upu > 0:
        progress = minf(progress, float(spent_upu) / float(total_cost_upu))
    if total_cost_population > 0:
        progress = minf(progress, float(spent_population) / float(total_cost_population))
    return progress

func to_dict() -> Dictionary:
    return {
        "item_id": item_id, "item_type": item_type, "unit_data_id": String(unit_data_id),
        "squad_size": squad_size, "total_cost_urb": total_cost_urb,
        "total_cost_energy": total_cost_energy, "total_cost_upu": total_cost_upu,
        "total_cost_population": total_cost_population, "spent_urb": spent_urb,
        "spent_energy": spent_energy, "spent_upu": spent_upu,
        "spent_population": spent_population, "urb_per_turn": urb_per_turn,
        "energy_per_turn": energy_per_turn, "upu_per_turn": upu_per_turn,
        "population_per_turn": population_per_turn, "target": target,
        "target_fleet_id": target_fleet_id, "is_paused": is_paused,
        "pause_reason": pause_reason, "turns_in_construction": turns_in_construction,
    }

static func from_dict(data: Dictionary) -> QueueItem:
    var item: QueueItem = QueueItem.new()
    item.item_id = data.get("item_id", GameConstants.INVALID_ID)
    item.item_type = data.get("item_type", ItemType.BUILDING)
    item.unit_data_id = StringName(data.get("unit_data_id", ""))
    item.squad_size = data.get("squad_size", 1)
    item.total_cost_urb = data.get("total_cost_urb", 0)
    item.total_cost_energy = data.get("total_cost_energy", 0)
    item.total_cost_upu = data.get("total_cost_upu", 0)
    item.total_cost_population = data.get("total_cost_population", 0)
    item.spent_urb = data.get("spent_urb", 0)
    item.spent_energy = data.get("spent_energy", 0)
    item.spent_upu = data.get("spent_upu", 0)
    item.spent_population = data.get("spent_population", 0)
    item.urb_per_turn = data.get("urb_per_turn", GameConstants.CONSTRUCTION_URB_PER_TURN)
    item.energy_per_turn = data.get("energy_per_turn", GameConstants.CONSTRUCTION_ENERGY_PER_TURN)
    item.upu_per_turn = data.get("upu_per_turn", GameConstants.CONSTRUCTION_UPU_PER_TURN)
    item.population_per_turn = data.get("population_per_turn", GameConstants.CONSTRUCTION_POPULATION_PER_TURN)
    item.target = data.get("target", SpawnTarget.COLONY_BUILDING)
    item.target_fleet_id = data.get("target_fleet_id", GameConstants.INVALID_ID)
    item.is_paused = data.get("is_paused", false)
    item.pause_reason = data.get("pause_reason", PauseReason.NONE)
    item.turns_in_construction = data.get("turns_in_construction", 0)
    return item
