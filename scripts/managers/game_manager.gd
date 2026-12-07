class_name GameManager
extends Node

signal mode_changed(mode: int)
signal game_ready(turn_number: int)
signal turn_finished(turn_number: int)

enum GameMode { MAIN_MENU, GALAXY_MAP, SYSTEM_MAP, COLONY, TACTICAL_BATTLE }

const MAIN_MENU_SCENE: String = "res://scenes/main_menu.tscn"
const GALAXY_MAP_SCENE: String = "res://scenes/galaxy_map.tscn"

# Статический доступ UI к синглам менеджеров (цепочка UI → команда менеджеру).
static var instance: GameManager = null
static var turn_manager: TurnManager = null
static var economy_manager: EconomyManager = null
static var construction_manager: ConstructionManager = null
static var fleet_manager: FleetManager = null
static var battle_manager: BattleManager = null
static var save_manager: SaveManager = null
static var ai_manager: AiManager = null

var game_state: GameState = null
var current_mode: GameMode = GameMode.MAIN_MENU

func _ready() -> void:
    instance = this
    turn_manager = $TurnManager
    economy_manager = $EconomyManager
    construction_manager = $ConstructionManager
    fleet_manager = $FleetManager
    battle_manager = $BattleManager
    save_manager = $SaveManager
    ai_manager = $AiManager
    turn_manager.turn_finished.connect(_on_turn_finished)
    _bind_state(game_state)

func _exit_tree() -> void:
    if instance == this:
        instance = null

func new_game(seed_value: int, system_count: int = 10, richness: float = 1.0) -> void:
    game_state = GameState.new()
    game_state.rng_seed = seed_value
    GalaxyGenerator.generate(game_state, system_count, richness)
    _bind_state(game_state)
    # TODO: стартовые колонии и флоты игрока и AI
    Log.info("Новая игра: систем %d" % game_state.galaxy.systems.size())
    game_ready.emit(game_state.turn_number)

func load_game(path: String = SaveManager.SAVE_PATH) -> bool:
    var state: GameState = save_manager.load_game(path)
    if state == null:
        return false
    game_state = state
    _bind_state(state)
    game_ready.emit(state.turn_number)
    return true

func save_game(path: String = SaveManager.SAVE_PATH) -> bool:
    return save_manager.save_game(path)

func end_turn() -> void:
    turn_manager.process_turn()

func change_mode(mode: GameMode) -> void:
    current_mode = mode
    mode_changed.emit(mode)
    _change_scene_for_mode(mode)

func _bind_state(state: GameState) -> void:
    turn_manager.game_state = state
    save_manager.game_state = state
    ai_manager.game_state = state
    construction_manager.game_state = state
    fleet_manager.game_state = state
    battle_manager.game_state = state

func _change_scene_for_mode(mode: GameMode) -> void:
    match mode:
        GameMode.MAIN_MENU:
            get_tree().change_scene_to_file(MAIN_MENU_SCENE)
        GameMode.GALAXY_MAP:
            get_tree().change_scene_to_file(GALAXY_MAP_SCENE)
        _:
            # TODO: сцены SYSTEM_MAP / COLONY / TACTICAL_BATTLE
            Log.warn("Сцена для режима %d не реализована" % mode)

func _on_turn_finished(turn_number: int) -> void:
    turn_finished.emit(turn_number)
