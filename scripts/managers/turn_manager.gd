class_name TurnManager
extends Node

signal turn_finished(turn_number: int)

var game_state: GameState = null

func process_turn() -> void:
    if game_state == null:
        Log.error("TurnManager: game_state не задан")
        return
    var player_ids: Array = game_state.players.keys()
    player_ids.sort()
    for player_id: int in player_ids:
        _process_player(game_state.players[player_id])
    game_state.turn_number += 1
    turn_finished.emit(game_state.turn_number)

func _process_player(player: PlayerState) -> void:
    var colony_ids: Array = player.colonies.keys()
    colony_ids.sort()
    for colony_id: int in colony_ids:
        var colony: ColonyData = player.colonies[colony_id]
        var planet: PlanetData = _find_planet(colony)
        EconomyCalculator.process_resources(colony, planet)
        EconomyCalculator.process_upkeep(colony, player)
        ConstructionCalculator.process_queues(colony, player)
        EconomyCalculator.process_population(colony)
        player.upu += EconomyCalculator.tax_income(colony)
        colony.last_turn_report = ForecastCalculator.build_forecast(colony, planet)
        colony.resources_changed.emit()
    # TODO: наука, движение флотов, встречи флотов по возрастанию fleet_id

func _find_planet(colony: ColonyData) -> PlanetData:
    var system: SolarSystemData = game_state.galaxy.get_system(colony.system_id)
    if system == null:
        return null
    return system.planets.get(colony.planet_id)
