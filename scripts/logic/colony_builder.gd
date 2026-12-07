class_name ColonyBuilder
extends RefCounted

const STARTING_COLONY_NAME: String = "Capital"
const STARTING_POPULATION: int = GameConstants.POPULATION_VIABLE_MIN * 2
const STARTING_URB: int = 100
const STARTING_ENERGY: int = 50
const STARTING_UPU: int = 100

static func found_colony(state: GameState, player: PlayerState, system_id: int, planet_id: int) -> ColonyData:
    var system: SolarSystemData = state.galaxy.get_system(system_id)
    if system == null:
        return null
    var planet: PlanetData = system.planets.get(planet_id)
    if planet == null or planet.colony_id != GameConstants.INVALID_ID:
        Log.warn("Планета %d недоступна для колонизации" % planet_id)
        return null
    var colony: ColonyData = ColonyData.new()
    colony.colony_id = state.allocate_id(&"colony")
    colony.owner_id = player.player_id
    colony.system_id = system_id
    colony.planet_id = planet_id
    colony.colony_name = STARTING_COLONY_NAME
    colony.population = STARTING_POPULATION
    colony.urb_stock = STARTING_URB
    colony.energy = STARTING_ENERGY
    planet.colony_id = colony.colony_id
    player.colonies[colony.colony_id] = colony
    # TODO: стартовые здания из .tres шаблонов faction (UnitDatabase пуст до добавления ресурсов)
    colony.resources_changed.emit()
    return colony
