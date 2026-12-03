class_name ConstructionManager
extends Node

var game_state: GameState = null

func request_building(colony: ColonyData, unit_id: StringName) -> QueueItem:
    var data: UnitData = UnitDatabase.get_data(unit_id)
    if data == null:
        return null
    var item: QueueItem = QueueItem.new()
    item.item_id = game_state.allocate_id(&"item")
    item.item_type = QueueItem.ItemType.BUILDING
    item.unit_data_id = unit_id
    item.target = QueueItem.SpawnTarget.COLONY_BUILDING
    item.total_cost_urb = data.construction_cost_urb
    item.total_cost_energy = data.construction_cost_energy
    item.total_cost_upu = data.construction_cost_upu
    item.total_cost_population = data.construction_cost_population
    colony.construction_queue.append(item)
    return item

func spawn_completed(colony: ColonyData) -> void:
    pass # TODO: перенос готовых заказов в buildings/garrison/fleet по SpawnTarget