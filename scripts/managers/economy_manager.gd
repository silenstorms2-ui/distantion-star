class_name EconomyManager
extends Node

func get_forecast(colony: ColonyData, planet: PlanetData) -> Dictionary:
    return ForecastCalculator.build_forecast(colony, planet)

func request_pause_item(colony: ColonyData, item_id: int, paused: bool) -> void:
    for item: QueueItem in colony.construction_queue + colony.production_queue:
        if item.item_id == item_id:
            item.is_paused = paused
            item.pause_reason = QueueItem.PauseReason.MANUAL if paused else QueueItem.PauseReason.NONE
            return
    Log.warn("Queue item not found: %d" % item_id)