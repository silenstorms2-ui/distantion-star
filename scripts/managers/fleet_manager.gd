class_name FleetManager
extends Node

var game_state: GameState = null

func can_attack(attacker: FleetData, target: FleetData) -> bool:
    if attacker.current_system_id != target.current_system_id:
        return false
    if attacker.is_in_hyperspace or target.is_in_hyperspace:
        return false
    var distance: float = attacker.current_system_position.distance_to(target.current_system_position)
    return distance <= attacker.get_speed()

func order_hyper_jump(fleet: FleetData, system_id: int) -> void:
    var system: SolarSystemData = game_state.galaxy.get_system(system_id)
    if system == null:
        return
    fleet.destination_system_id = system_id
    fleet.destination_galaxy_position = system.galaxy_position
    fleet.is_in_hyperspace = true
    fleet.travel_turns_remaining = ResourceCalculator.travel_turns(
        fleet.current_galaxy_position.distance_to(system.galaxy_position),
        GameConstants.HYPER_SPEED_BASE)