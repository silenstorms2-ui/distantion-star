class_name FleetManager
extends Node

signal fleet_added(fleet_id: int)
signal fleet_destroyed(fleet_id: int)
signal fleets_engaged(attacker_fleet_id: int, defender_fleet_id: int)

var game_state: GameState = null

func create_fleet(player: PlayerState, system_id: int, fleet_name: String = "") -> FleetData:
    var system: SolarSystemData = game_state.galaxy.get_system(system_id)
    if system == null:
        return null
    var fleet: FleetData = FleetData.new()
    fleet.fleet_id = game_state.allocate_id(&"fleet")
    fleet.owner_id = player.player_id
    fleet.fleet_name = fleet_name
    fleet.current_system_id = system_id
    fleet.current_galaxy_position = system.galaxy_position
    fleet.composition_changed.connect(func() -> void: fleet.invalidate_cache())
    player.fleets[fleet.fleet_id] = fleet
    fleet_added.emit(fleet.fleet_id)
    return fleet

func disband_fleet(player: PlayerState, fleet_id: int) -> void:
    if not player.fleets.has(fleet_id):
        Log.warn("Fleet not found: %d" % fleet_id)
        return
    player.fleets.erase(fleet_id)
    fleet_destroyed.emit(fleet_id)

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
    fleet.fleet_moved.emit()

func process_movement(fleet: FleetData) -> void:
    if not fleet.is_in_hyperspace:
        _apply_system_movement(fleet)
        return
    if fleet.travel_turns_remaining == GameConstants.TURNS_NEVER_DEPLETED:
        Log.warn("Флот %d без гиперскорости застрял в hyperspace" % fleet.fleet_id)
        return
    fleet.travel_turns_remaining -= 1
    if fleet.travel_turns_remaining > 0:
        return
    _arrive_at_destination(fleet)

# Встречи флотов проверяются по возрастанию fleet_id — детерминированный порядок боёв.
func resolve_encounters(player_ids: Array[int]) -> void:
    if game_state == null:
        return
    for player_id: int in player_ids:
        var fleet_ids: Array[int] = game_state.players[player_id].fleets.keys()
        fleet_ids.sort()
    # TODO: сравнение позиций всех флотов и запуск BattleManager.start_battle при контакте

func _apply_system_movement(fleet: FleetData) -> void:
    if fleet.destination_system_position == Vector2.ZERO:
        return
    var step: float = fleet.get_speed()
    var distance: float = fleet.current_system_position.distance_to(fleet.destination_system_position)
    if distance <= step:
        fleet.current_system_position = fleet.destination_system_position
    else:
        fleet.current_system_position += fleet.current_system_position.direction_to(
            fleet.destination_system_position) * step
    fleet.fleet_moved.emit()

func _arrive_at_destination(fleet: FleetData) -> void:
    var system: SolarSystemData = game_state.galaxy.get_system(fleet.destination_system_id)
    if system == null:
        return
    fleet.is_in_hyperspace = false
    fleet.current_system_id = system.system_id
    fleet.current_galaxy_position = system.galaxy_position
    fleet.destination_system_id = GameConstants.INVALID_ID
    fleet.fleet_moved.emit()
    # TODO: обнаружение флотов/колоний противника в системе и запрос боя
