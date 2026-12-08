class_name EconomyManager
extends Node

signal research_progressed(player_id: int, progress: int)
signal technology_researched(player_id: int, tech_id: StringName)

var game_state: GameState = null

func get_forecast(colony: ColonyData, planet: PlanetData) -> Dictionary:
    return ForecastCalculator.build_forecast(colony, planet)

func process_turn(player: PlayerState) -> void:
    _process_research(player)

func request_research(player: PlayerState, tech_id: StringName) -> bool:
    # TODO: проверка prerequisites из TechnologyData после появления .tres технологий
    if player.current_research == tech_id:
        return false
    player.current_research = tech_id
    player.research_progress = 0
    return true

func _process_research(player: PlayerState) -> void:
    if player.current_research == &"":
        return
    var science: int = _science_income(player)
    player.research_progress += science
    research_progressed.emit(player.player_id, player.research_progress)
    # TODO: сравнение с TechnologyData.cost_science и применение TechModifier
    Log.debug("Наука %s: %d" % [player.current_research, player.research_progress])

func _science_income(player: PlayerState) -> int:
    var total: int = 0
    var colony_ids: Array[int] = []
    colony_ids.assign(player.colonies.keys())
    colony_ids.sort()
    for colony_id: int in colony_ids:
        var colony: ColonyData = player.colonies[colony_id]
        for building: UnitInstance in colony.buildings:
            var data: UnitData = building.get_data()
            if data != null and building.is_active:
                total += data.science_per_turn
    return total

func request_pause_item(colony: ColonyData, item_id: int, paused: bool) -> void:
    for item: QueueItem in colony.construction_queue + colony.production_queue:
        if item.item_id == item_id:
            item.is_paused = paused
            item.pause_reason = QueueItem.PauseReason.MANUAL if paused else QueueItem.PauseReason.NONE
            return
    Log.warn("Queue item not found: %d" % item_id)
