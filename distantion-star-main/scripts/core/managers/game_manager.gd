class_name GameManager
extends Node

signal mode_changed(mode: int)
signal game_ready(turn_number: int)
signal turn_finished(turn_number: int)

enum GameMode { MAIN_MENU, GALAXY_MAP, SYSTEM_MAP, COLONY, TACTICAL_BATTLE }

# Единственный инстанс для UI; доступ из headless-тестов — через UnitDatabase.game_manager().
static var instance: GameManager = null

var game_state: GameState = null
var current_mode: GameMode = GameMode.MAIN_MENU
var battle_screen: BattleScreen = null
var _mode_before_battle: GameMode = GameMode.SYSTEM_MAP

@onready var turn_manager: TurnManager = $TurnManager
@onready var economy_manager: EconomyManager = $EconomyManager
@onready var construction_manager: ConstructionManager = $ConstructionManager
@onready var fleet_manager: FleetManager = $FleetManager
@onready var battle_manager: BattleManager = $BattleManager
@onready var save_manager: SaveManager = $SaveManager
@onready var ai_manager: AiManager = $AiManager

func _ready() -> void:
    instance = self
    turn_manager.turn_finished.connect(_on_turn_finished)

func _exit_tree() -> void:
    if instance == self:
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
    if mode == current_mode:
        return
    if current_mode == GameMode.TACTICAL_BATTLE:
        _free_battle_screen()
    current_mode = mode
    mode_changed.emit(mode)

# Вход в бой только отсюда (вызов из логики атаки флота); change_mode экран не создаёт.
func open_battle(battle_id: int) -> void:
    var battle: BattleState = _find_battle(battle_id)
    if battle == null:
        Log.warn("Бой %d не найден" % battle_id)
        return
    _free_battle_screen()
    _mode_before_battle = current_mode
    battle_screen = BattleScreen.new()
    add_child(battle_screen)
    # TODO: local_player_id из профиля игрока, пока атакующий
    battle_screen.bind(battle, battle_manager, battle.attacker_player_id)
    battle_screen.close_requested.connect(_on_battle_screen_closed)
    current_mode = GameMode.TACTICAL_BATTLE
    mode_changed.emit(current_mode)

func _bind_state(state: GameState) -> void:
    turn_manager.game_state = state
    economy_manager.game_state = state
    construction_manager.game_state = state
    fleet_manager.game_state = state
    battle_manager.game_state = state
    save_manager.game_state = state
    ai_manager.game_state = state

func _free_battle_screen() -> void:
    if battle_screen != null:
        battle_screen.queue_free()
        battle_screen = null

func _on_battle_screen_closed() -> void:
    _free_battle_screen()
    current_mode = _mode_before_battle
    mode_changed.emit(current_mode)

func _find_battle(battle_id: int) -> BattleState:
    if game_state == null:
        return null
    for battle: BattleState in game_state.active_battles:
        if battle.battle_id == battle_id:
            return battle
    return null

func _on_turn_finished(turn_number: int) -> void:
    turn_finished.emit(turn_number)