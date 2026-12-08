class_name UnitData
extends Resource

enum Environment { GROUND, SPACE }
enum UnitSize {
    BUILDING_SMALL = 11,
    BUILDING_LARGE = 12,
    GROUND_SMALL = 21,
    GROUND_MEDIUM = 22,
    GROUND_LARGE = 23,
    SPACE_LIGHT = 31,
    SPACE_MEDIUM_LIGHT = 32,
    SPACE_MEDIUM = 33,
    SPACE_LARGE = 34,
}
enum ArmorClass { LIGHT, MEDIUM, HEAVY }
enum OrbitalRole { NONE, TURRET, SHIELD }

@export var unit_id: StringName = &""
@export var display_name: String = ""
@export var description: String = ""
@export var icon: Texture2D = null
@export var sprite: Texture2D = null

@export var environment: Environment = Environment.GROUND
@export var size: UnitSize = UnitSize.GROUND_SMALL

@export var armor_points: int = 1
@export var shield_max: int = 0
@export var shield_regen_percent: float = GameConstants.SHIELD_REGEN_PERCENT
@export var shield_regen_flat: int = 0
@export var tactical_radius: float = 0.5
@export var tactical_movement_range: float = 0.0
@export var strategic_movement_range: float = 0.0
@export var is_immobile: bool = false

@export var main_weapon_shots: int = 0
@export var main_weapon_damage: int = 0
@export var main_weapon_range: float = 0.0
@export var secondary_weapon_shots: int = 0
@export var secondary_weapon_damage: int = 0
@export var secondary_weapon_range: float = 0.0

@export var damage_multiplier_vs_light_armor: float = 1.0
@export var damage_multiplier_vs_medium_armor: float = 1.0
@export var damage_multiplier_vs_heavy_armor: float = 1.0

@export var energy_production_per_turn: int = 0
@export var energy_consumption_per_turn: int = 0
@export var urb_production_per_turn: int = 0
@export var urb_consumption_per_turn: int = 0
@export var upu_upkeep_per_turn: int = 0
@export var science_per_turn: int = 0
@export var housing_capacity: int = 0
@export var energy_storage_capacity: int = 0
@export var urb_storage_capacity: int = 0
@export var population_required: int = 0
@export var urb_from_planet_reserve: bool = false
@export var solar_dependent: bool = false

@export var construction_cost_urb: int = 0
@export var construction_cost_energy: int = 0
@export var construction_cost_upu: int = 0
@export var construction_cost_population: int = 0
@export var construction_turns_min: int = 1

@export var produces_unit_ids: Array[StringName] = []

@export var can_transport_units: bool = false
@export var transport_capacity_urb: int = 0
@export var transport_capacity_population: int = 0
@export var transport_allowed_unit_ids: Array[StringName] = []

@export var can_form_squad: bool = false
@export var squad_min_size: int = GameConstants.SQUAD_SIZE_SMALL
@export var squad_max_size: int = GameConstants.SQUAD_SIZE_LARGE

@export var can_build_colony: bool = false
@export var can_build_station: bool = false
@export var can_build_satellite: bool = false
@export var can_land_units: bool = false
@export var can_be_embarked: bool = false
@export var can_repair: bool = false
@export var is_critical_building: bool = false
@export var blocks_movement: bool = false
@export var blocks_los: bool = false

@export var orbital_role: OrbitalRole = OrbitalRole.NONE

func get_armor_class() -> ArmorClass:
    match size:
        UnitSize.BUILDING_LARGE, UnitSize.GROUND_LARGE, UnitSize.SPACE_LARGE:
            return ArmorClass.HEAVY
        UnitSize.GROUND_MEDIUM, UnitSize.SPACE_MEDIUM:
            return ArmorClass.MEDIUM
        _:
            return ArmorClass.LIGHT

func is_building() -> bool:
    return size == UnitSize.BUILDING_SMALL or size == UnitSize.BUILDING_LARGE
