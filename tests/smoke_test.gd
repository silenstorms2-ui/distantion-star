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
    if ok:
        print("smoke: OK")
        quit(0)
    else:
        print("smoke: FAILED")
        quit(1)
