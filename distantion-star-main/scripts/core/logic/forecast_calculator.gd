class_name ForecastCalculator
extends RefCounted

static func build_forecast(colony: ColonyData, planet: PlanetData) -> Dictionary:
    var mining: int = 0
    var energy_production: int = 0
    var energy_consumption: int = 0
    for building: UnitInstance in colony.buildings:
        var data: UnitData = building.get_data()
        if data == null or not building.is_active:
            continue
        mining += data.urb_production_per_turn
        energy_production += data.energy_production_per_turn
        energy_consumption += data.energy_consumption_per_turn
    var construction_spend: int = 0
    var production_spend: int = 0
    for item: QueueItem in colony.construction_queue:
        construction_spend += mini(item.remaining_urb(), item.urb_per_turn)
    for item: QueueItem in colony.production_queue:
        production_spend += mini(item.remaining_urb(), item.urb_per_turn)
    var reserve: int = 0 if planet == null else planet.urb_reserve_remaining
    return {
        "urb_stock": colony.urb_stock,
        "urb_mining_next_turn": mining,
        "urb_construction_spend_next_turn": construction_spend,
        "urb_production_spend_next_turn": production_spend,
        "urb_net_next_turn": mining - construction_spend - production_spend,
        "planet_urb_reserve": reserve,
        "planet_reserve_depletion_turns": depletion_turns(reserve, mining),
        "energy": colony.energy,
        "energy_production_next_turn": energy_production,
        "energy_consumption_next_turn": energy_consumption,
        "energy_net_next_turn": energy_production - energy_consumption,
        "population": colony.population,
        "population_growth_next_turn": mini(colony.get_free_housing(),
            floori(float(colony.population) * GameConstants.POPULATION_GROWTH_RATE)),
        "upu_income_next_turn": EconomyCalculator.tax_income(colony),
    }

static func depletion_turns(stock: int, per_turn: int) -> int:
    if per_turn <= 0:
        return GameConstants.TURNS_NEVER_DEPLETED
    return ceili(float(stock) / float(per_turn))
