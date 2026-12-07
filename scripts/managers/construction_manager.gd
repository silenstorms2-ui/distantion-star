class_name ConstructionManager
extends Node

signal queue_item_added(colony_id: int, item_id: int)
signal queue_item_completed(colony_id: int, item_id: int)

var game_state: GameState = null

func request_building(colony: ColonyData, unit_id: StringName) -> QueueItem:
    return _enqueue(colony, unit_id, QueueItem.ItemType.BUILDING, QueueItem.SpawnTarget.COLONY_BUILDING)

func request_unit(colony: ColonyData, unit_id: StringName, fleet_id: int = GameConstants.INVALID_ID) -> QueueItem:
    var item_type: QueueItem.ItemType = QueueItem.ItemType.UNIT
    var target: QueueItem.SpawnTarget = QueueItem.SpawnTarget.COLONY_GARRISON
    if fleet_id != GameConstants.INVALID_ID:
        target = QueueItem.SpawnTarget.FLEET
    return _enqueue(colony, unit_id, item_type, target, fleet_id)

func request_station(colony: ColonyData, unit_id: StringName) -> QueueItem:
    return _enqueue(colony, unit_id, QueueItem.ItemType.STATION, QueueItem.SpawnTarget.ORBIT)

func request_satellite(colony: ColonyData, unit_id: StringName) -> QueueItem:
    return _enqueue(colony, unit_id, QueueItem.ItemType.SATELLITE, QueueItem.SpawnTarget.ORBIT)

func request_squad(colony: ColonyData, unit_id: StringName, squad_size: int) -> QueueItem:
    var item: QueueItem = _enqueue(colony, unit_id, QueueItem.ItemType.SQUAD, QueueItem.SpawnTarget.COLONY_GARRISON)
    if item != null:
        item.squad_size = clampi(squad_size, 1, GameConstants.SQUAD_SIZE_LARGE)
    return item

func process_turn(colony: ColonyData, player: PlayerState) -> void:
    ConstructionCalculator.process_queues(colony, player)
    spawn_completed(colony)

func spawn_completed(colony: ColonyData) -> void:
    _spawn_from(colony, colony.construction_queue)
    _spawn_from(colony, colony.production_queue)

func _spawn_from(colony: ColonyData, queue: Array[QueueItem]) -> void:
    var pending: Array[QueueItem] = []
    pending.assign(queue)
    for item: QueueItem in pending:
        if not item.is_complete():
            continue
        _spawn_item(colony, item)
        queue.erase(item)
        queue_item_completed.emit(colony.colony_id, item.item_id)

func _spawn_item(colony: ColonyData, item: QueueItem) -> void:
    match item.target:
        QueueItem.SpawnTarget.COLONY_BUILDING:
            colony.buildings.append(_create_instance(colony, item))
        QueueItem.SpawnTarget.COLONY_GARRISON:
            colony.garrison.append(_create_instance(colony, item))
        QueueItem.SpawnTarget.FLEET:
            _add_to_fleet(colony.owner_id, item)
        QueueItem.SpawnTarget.ORBIT:
            # TODO: размещение станции/спутника на орбите системы
            Log.warn("SpawnTarget.ORBIT не реализован: %s" % item.unit_data_id)

func _create_instance(colony: ColonyData, item: QueueItem) -> UnitInstance:
    var unit: UnitInstance = _new_instance(colony.owner_id, item.unit_data_id)
    unit.system_id = colony.system_id
    if item.item_type == QueueItem.ItemType.SQUAD:
        unit.is_squad = true
        for i: int in range(maxi(1, item.squad_size)):
            unit.squad_members.append(_new_instance(colony.owner_id, item.unit_data_id))
    return unit

func _new_instance(owner_id: int, unit_data_id: StringName) -> UnitInstance:
    var unit: UnitInstance = UnitInstance.new()
    unit.instance_id = game_state.allocate_id(&"unit") if game_state != null else GameConstants.INVALID_ID
    unit.owner_id = owner_id
    unit.unit_data_id = unit_data_id
    var data: UnitData = UnitDatabase.get_data(unit_data_id)
    if data != null:
        unit.current_armor = data.armor_points
        unit.current_shield = data.shield_max
    return unit

func _add_to_fleet(owner_id: int, item: QueueItem) -> void:
    if game_state == null or not game_state.players.has(owner_id):
        return
    var player: PlayerState = game_state.players[owner_id]
    var fleet: FleetData = player.fleets.get(item.target_fleet_id)
    if fleet == null:
        Log.warn("Флот %d не найден для заказа %d" % [item.target_fleet_id, item.item_id])
        return
    fleet.add_ship(_new_instance(owner_id, item.unit_data_id))

func _enqueue(colony: ColonyData, unit_id: StringName, item_type: QueueItem.ItemType,
        target: QueueItem.SpawnTarget, fleet_id: int = GameConstants.INVALID_ID) -> QueueItem:
    var data: UnitData = UnitDatabase.get_data(unit_id)
    if data == null:
        return null
    var item: QueueItem = QueueItem.new()
    item.item_id = game_state.allocate_id(&"item") if game_state != null else GameConstants.INVALID_ID
    item.item_type = item_type
    item.unit_data_id = unit_id
    item.target = target
    item.target_fleet_id = fleet_id
    item.total_cost_urb = data.construction_cost_urb
    item.total_cost_energy = data.construction_cost_energy
    item.total_cost_upu = data.construction_cost_upu
    item.total_cost_population = data.construction_cost_population
    colony.production_queue.append(item)
    queue_item_added.emit(colony.colony_id, item.item_id)
    return item
