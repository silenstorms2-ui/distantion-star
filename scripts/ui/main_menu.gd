class_name MainMenu
extends Control

signal new_game_requested(seed_value: int, system_count: int, richness: float)
signal load_game_requested
signal quit_requested

@export var default_seed: int = 20261207
@export var default_system_count: int = 10
@export var default_richness: float = 1.0

var _seed_edit: LineEdit = null
var _systems_edit: LineEdit = null

@onready var new_game_button: Button = $Center/Panel/VBox/NewGameButton
@onready var load_game_button: Button = $Center/Panel/VBox/LoadGameButton
@onready var quit_button: Button = $Center/Panel/VBox/QuitButton
@onready var status_label: Label = $Center/Panel/VBox/StatusLabel

func _ready() -> void:
    new_game_button.pressed.connect(_on_new_game_pressed)
    load_game_button.pressed.connect(_on_load_game_pressed)
    quit_button.pressed.connect(_on_quit_pressed)
    GameManager.game_ready.connect(_on_game_ready)
    _set_status("Готова к запуску")

func _on_new_game_pressed() -> void:
    var seed_value: int = _read_int(_seed_edit, default_seed)
    var system_count: int = _read_int(_systems_edit, default_system_count)
    new_game_requested.emit(seed_value, system_count, default_richness)
    # TODO: запуск scenes/main.tscn после реализации стартовых колоний и флотов
    _set_status("Новая игра запрошена (заглушка)")

func _on_load_game_pressed() -> void:
    load_game_requested.emit()
    # TODO: SaveManager.load_game() + переход в GALAXY_MAP
    _set_status("Загрузка сейва не реализована")

func _on_quit_pressed() -> void:
    quit_requested.emit()
    get_tree().quit()

func _on_game_ready(turn_number: int) -> void:
    _set_status("Ход %d" % turn_number)

func _read_int(field: LineEdit, fallback: int) -> int:
    if field == null or not field.text.is_valid_int():
        return fallback
    return int(field.text)

func _set_status(message: String) -> void:
    if status_label != null:
        status_label.text = message
