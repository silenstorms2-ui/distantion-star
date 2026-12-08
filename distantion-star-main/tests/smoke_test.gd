extends SceneTree

func _initialize() -> void:
    var colony: ColonyData = ColonyData.new()
    colony.colony_id = 1
    colony.urb_stock = 100
    var restored: ColonyData = ColonyData.from_dict(colony.to_dict())
    var item: QueueItem = QueueItem.new()
    item.total_cost_urb = 10
    item.spent_urb = 3
    var ok: bool = restored.urb_stock == 100 and is_equal_approx(item.get_overall_progress(), 0.3)
    for path: String in [
        "res://scripts/core/managers/ai_manager.gd",
        "res://scripts/core/managers/battle_manager.gd",
        "res://scripts/core/managers/game_manager.gd",
        "res://scripts/core/managers/fleet_manager.gd",
        "res://scripts/core/managers/economy_manager.gd",
        "res://scripts/core/managers/construction_manager.gd",
        "res://scripts/core/managers/save_manager.gd",
        "res://scripts/core/managers/turn_manager.gd",
    ]:
        ok = ok and load(path) != null
    ok = ok and not FileAccess.file_exists("res://scripts/core/managers/ai_manager.gd.new")
    if ok:
        print("smoke: OK")
        quit(0)
    else:
        print("smoke: FAILED")
        quit(1)