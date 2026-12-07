class_name GameConstants
extends RefCounted
# game_constants.gd — добавить:
const TACTICAL_FIELD_SIZE: float = 24.0
const TACTICAL_DEPLOY_ZONE_WIDTH: float = 4.0
const INVALID_ID: int = -1
const SAVE_VERSION: int = 1
const POPULATION_VIABLE_MIN: int = 100
const POPULATION_GROWTH_RATE: float = 0.01
const POPULATION_DECLINE_RATE: float = 0.01
const TAX_PER_POPULATION: int = 2
const BASE_URB_STORAGE: int = 100
const BASE_ENERGY_STORAGE: int = 50
const BASE_HOUSING: int = 10
const CONSTRUCTION_URB_PER_TURN: int = 3
const CONSTRUCTION_ENERGY_PER_TURN: int = 3
const CONSTRUCTION_UPU_PER_TURN: int = 3
const CONSTRUCTION_POPULATION_PER_TURN: int = 1
const SHIELD_REGEN_PERCENT: float = 0.25
const SQUAD_SIZE_SMALL: int = 3
const SQUAD_SIZE_LARGE: int = 9
const COLLISION_EPSILON: float = 0.01
const LAND_RANGE: float = 3.0
const HYPER_SPEED_BASE: float = 1.0
const MIN_SOLAR_DISTANCE_SQ: float = 1.0
const PLANET_RESERVE_BASE: int = 500
const DISTANCE_FACTOR: float = 0.1
const TURNS_NEVER_DEPLETED: int = -1
const SHIELD_OVERKILL_REQUIRED: int = 1
# unit_database.gd — добавить (нужно для тестов/демо без .tres):
func register(data: UnitData) -> void:
    if data == null or data.unit_id == &"":
        Log.warn("UnitDatabase.register: пустой шаблон")
        return
    _by_id[data.unit_id] = data