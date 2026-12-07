extends SceneTree

func _initialize() -> void:
    var tank: UnitData = UnitData.new()
    tank.unit_id = &"demo_tank"
    tank.display_name = "Танк"
    tank.size = UnitData.UnitSize.GROUND_MEDIUM
    tank.armor_points = 40
    tank.shield_max = 10
    tank.tactical_radius = 0.6
    tank.tactical_movement_range = 4.0
    tank.main_weapon_shots = 1
    tank.main_weapon_damage = 8
    tank.main_weapon_range = 5.0
    UnitDatabase.register(tank)
    var state: GameState = GameState.new()
    var manager: BattleManager = BattleManager.new()
    manager.game_state = state
    root.add_child(manager)
    var battle: BattleState = manager.start_battle(1, 1, 1, 2)
    _spawn(state, battle, tank, 1, Vector2(3.0, 12.0))
    _spawn(state, battle, tank, 1, Vector2(3.0, 8.0))
    _spawn(state, battle, tank, 2, Vector2(21.0, 12.0))
    _spawn(state, battle, tank, 2, Vector2(21.0, 16.0))
    manager.confirm_deploy(battle)
    var ok: bool = manager.request_move(battle, 1, 1, Vector2(6.0, 12.0))
    var rejected: bool = not manager.request_move(battle, 1, 1, Vector2(20.0, 12.0))
    var alien: bool = not manager.request_move(battle, 3, 1, Vector2(20.0, 12.0))
    var screen: BattleScreen = BattleScreen.new()
    root.add_child(screen)
    screen.bind(battle, manager, 1)
    if ok and rejected and alien:
        print("battle_ui_demo: OK")
    else:
        print("battle_ui_demo: FAILED")
    if DisplayServer.get_name() == "headless":
        quit(0 if ok and rejected and alien else 1)

func _spawn(state: GameState, battle: BattleState, data: UnitData, owner_id: int, pos: Vector2) -> void:
    var unit: UnitInstance = UnitInstance.new()
    unit.instance_id = state.allocate_id(&"unit")
    unit.owner_id = owner_id
    unit.unit_data_id = data.unit_id
    unit.current_armor = data.armor_points
    unit.current_shield = data.shield_max
    unit.tactical_position = pos
    battle.units.append(unit)
    