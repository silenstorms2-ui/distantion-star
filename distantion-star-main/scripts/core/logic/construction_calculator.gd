class_name ConstructionCalculator
extends RefCounted

static func process_queues(colony: ColonyData, player: PlayerState) -> void:
    _process_queue(colony.construction_queue, colony, player)
    _process_queue(colony.production_queue, colony, player)

static func _process_queue(queue: Array[QueueItem], colony: ColonyData, player: PlayerState) -> void:
    for item: QueueItem in queue:
        if item.is_paused or item.is_complete():
            continue
        if not can_pay(item, colony, player):
            item.pause_reason = QueueItem.PauseReason.NO_RESOURCE
            continue
        pay_turn(item, colony, player)
        item.turns_in_construction += 1
        item.pause_reason = QueueItem.PauseReason.NONE

# Атомарность: если хотя бы один обязательный ресурс недоступен, заказ пропускает ход целиком.
static func can_pay(item: QueueItem, colony: ColonyData, player: PlayerState) -> bool:
    if item.remaining_urb() > 0 and colony.urb_stock <= 0:
        return false
    if item.remaining_energy() > 0 and colony.energy <= 0:
        return false
    if item.remaining_upu() > 0 and player.upu <= 0:
        return false
    if item.remaining_population() > 0 and colony.population <= 0:
        return false
    return true

static func pay_turn(item: QueueItem, colony: ColonyData, player: PlayerState) -> void:
    var urb: int = mini(mini(item.remaining_urb(), item.urb_per_turn), colony.urb_stock)
    var energy: int = mini(mini(item.remaining_energy(), item.energy_per_turn), colony.energy)
    var upu: int = mini(mini(item.remaining_upu(), item.upu_per_turn), player.upu)
    var pop: int = mini(mini(item.remaining_population(), item.population_per_turn), colony.population)
    item.spent_urb += urb
    item.spent_energy += energy
    item.spent_upu += upu
    item.spent_population += pop
    colony.urb_stock -= urb
    colony.energy -= energy
    player.upu -= upu
    colony.population -= pop
