class_name EconomyCalculator
extends RefCounted

# Приоритет обеспечения: жильё > добыча > стройка зданий > производство юнитов > ремонт > наука.
enum Priority { LIFE_SUPPORT, MINING, BUILDING, UNIT_PRODUCTION, REPAIR, RESEARCH }

static func process_resources(colony: ColonyData, planet: PlanetData) -> void:
    for building: UnitInstance in colony.buildings:
        var data: UnitData = building.get_data()
        if data == null or not building.is_active:
            continue
        colony.energy += data.energy_production_per_turn
        if data.urb_from_planet_reserve and planet != null:
            var mined: int = mini(data.urb_production_per_turn, planet.urb_reserve_remaining)
            planet.urb_reserve_remaining -= mined
            colony.urb_stock += mined
        else:
            colony.urb_stock += data.urb_production_per_turn
    colony.urb_stock = mini(colony.urb_stock, colony.get_urb_storage_max())
    colony.energy = mini(colony.energy, colony.get_energy_max())
    # TODO: полный каскад отключений при дефиците по Priority

static func process_upkeep(colony: ColonyData, player: PlayerState) -> void:
    for building: UnitInstance in colony.buildings:
        var data: UnitData = building.get_data()
        if data == null or not building.is_active:
            continue
        colony.energy = maxi(0, colony.energy - data.energy_consumption_per_turn)
        player.upu = maxi(0, player.upu - data.upu_upkeep_per_turn)

static func process_population(colony: ColonyData) -> void:
    var free_housing: int = colony.get_free_housing()
    if free_housing <= 0 or colony.energy <= 0:
        var decline: int = maxi(1, floori(float(colony.population) * GameConstants.POPULATION_DECLINE_RATE))
        colony.population = maxi(0, colony.population - decline)
        return
    var growth: int = mini(free_housing, floori(float(colony.population) * GameConstants.POPULATION_GROWTH_RATE))
    colony.population += growth

static func tax_income(colony: ColonyData) -> int:
    return colony.population * GameConstants.TAX_PER_POPULATION
