extends SceneTree

func _initialize() -> void:
    var colony: ColonyData = ColonyData.new()
    colony.colony_id = 1
    colony.urb_stock = 100
    var restored: ColonyData = ColonyData.from_dict(colony.to_dict())
    var item: QueueItem = QueueItem.new()
    item.total_cost_urb = 10
    item.spent_urb = 3

    var ok: bool = restored.urb_stock == 10
    if ok:
        print("smoke: OK")
        quit(0)
    else:
        print("smoke: FAILED")
        quit(1)

extends Node

func _ready():
    # Проверка ссылки на несуществующий файл
    var ai_manager = load("scripts/core/managers/ai_manager.gd")
    var battle_manager = load("scripts/core/managers/battle_manager.gd")
    var game_manager = load("scripts/core/managers/game_manager.gd")
    var fleet_manager = load("scripts/core/managers/fleet_manager.gd")
    var economy_manager = load("scripts/core/managers/economy_manager.gd")
    var construction_manager = load("scripts/core/managers/construction_manager.gd")
    var save_manager = load("scripts/core/managers/save_manager.gd")
    var turn_manager = load("scripts/core/managers/turn_manager.gd")
    var ai_manager_new = load("scripts/core/managers/ai_manager.gd.new")  # Проверка на несуществующий файл

    assert(ai_manager != null, "AI Manager не загружен!")
    assert(battle_manager != null, "Battle Manager не загружен!")
    assert(game_manager != null, "Game Manager не загружен!")
    assert(fleet_manager != null, "Fleet Manager не загружен!")
    assert(economy_manager != null, "Economy Manager не загружен!")
    assert(construction_manager != null, "Construction Manager не загружен!")
    assert(save_manager != null, "Save Manager не загружен!")
    assert(turn_manager != null, "Turn Manager не загружен!")
    assert(ai_manager_new == null, "Файл ai_manager.gd.new не должен существовать!")

