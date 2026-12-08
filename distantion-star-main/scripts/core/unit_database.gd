extends Node

const GAME_MANAGER_PATH: NodePath = NodePath("/Main")
const SAVE_PATH: String = "user://savegame.json"

var _by_id: Dictionary[StringName, UnitData] = {}

func _ready() -> void:
    reload()

func reload() -> void:
    _by_id.clear()
    for dir_path: String in _unit_dirs():
        _scan(dir_path)
    Log.info("UnitDatabase: %d шаблонов" % _by_id.size())

func get_data(unit_id: StringName) -> UnitData:
    if not _by_id.has(unit_id):
        Log.error("UnitData not found: %s" % unit_id)
        return null
    return _by_id[unit_id]

func has_data(unit_id: StringName) -> bool:
    return _by_id.has(unit_id)

func all_ids() -> Array[StringName]:
    var ids: Array[StringName] = []
    ids.assign(_by_id.keys())
    ids.sort()
    return ids

func register(data: UnitData) -> void:
    if data == null or data.unit_id == &"":
        Log.warn("UnitDatabase.register: пустой шаблон")
        return
    _by_id[data.unit_id] = data

# Единственная точка доступа к менеджерам сцены /Main; в headless-тестах возвращает null.
func game_manager() -> GameManager:
    var node: Node = get_node_or_null(GAME_MANAGER_PATH)
    if node is GameManager:
        return node as GameManager
    push_warning("GameManager не найден по пути %s (сцена /Main не запущена)" % GAME_MANAGER_PATH)
    return null

func turn_manager() -> TurnManager:
    var manager: GameManager = game_manager()
    return manager.turn_manager if manager != null else null

func economy_manager() -> EconomyManager:
    var manager: GameManager = game_manager()
    return manager.economy_manager if manager != null else null

func construction_manager() -> ConstructionManager:
    var manager: GameManager = game_manager()
    return manager.construction_manager if manager != null else null

func fleet_manager() -> FleetManager:
    var manager: GameManager = game_manager()
    return manager.fleet_manager if manager != null else null

func battle_manager() -> BattleManager:
    var manager: GameManager = game_manager()
    return manager.battle_manager if manager != null else null

func save_manager() -> SaveManager:
    var manager: GameManager = game_manager()
    return manager.save_manager if manager != null else null

func ai_manager() -> AiManager:
    var manager: GameManager = game_manager()
    return manager.ai_manager if manager != null else null

func _unit_dirs() -> Array[String]:
    return [
        "res://data/units/buildings",
        "res://data/units/ground",
        "res://data/units/space",
    ]

func _scan(dir_path: String) -> void:
    var dir: DirAccess = DirAccess.open(dir_path)
    if dir == null:
        return
    dir.list_dir_begin()
    var file_name: String = dir.get_next()
    while file_name != "":
        var full_path: String = dir_path.path_join(file_name)
        if dir.current_is_dir():
            _scan(full_path)
        elif file_name.ends_with(".tres") or file_name.ends_with(".res"):
            var data: UnitData = load(full_path) as UnitData
            if data != null and data.unit_id != &"":
                _by_id[data.unit_id] = data
        file_name = dir.get_next()
    dir.list_dir_end()
