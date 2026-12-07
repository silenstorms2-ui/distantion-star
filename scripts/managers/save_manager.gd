class_name SaveManager
extends Node

const SAVE_PATH: String = "user://savegame.json"
const AUTOLOAD_PATH: String = "user://autosave.json"

var game_state: GameState = null

func save_game(path: String = SAVE_PATH) -> bool:
    if game_state == null:
        Log.error("SaveManager: game_state не задан")
        return false
    var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
    if file == null:
        Log.error("Не удалось открыть сейв: %s" % path)
        return false
    file.store_string(JSON.stringify(game_state.to_dict(), "\t"))
    file.close()
    return true

func autosave() -> bool:
    return save_game(AUTOLOAD_PATH)

func has_save(path: String = SAVE_PATH) -> bool:
    return FileAccess.file_exists(path)

func load_game(path: String = SAVE_PATH) -> GameState:
    if not FileAccess.file_exists(path):
        return null
    var file: FileAccess = FileAccess.open(path, FileAccess.READ)
    if file == null:
        return null
    var text: String = file.get_as_text()
    file.close()
    var raw: Variant = JSON.parse_string(text)
    if raw == null or not (raw is Dictionary):
        Log.error("Сейв повреждён: %s" % path)
        return null
    var state: GameState = GameState.from_dict(_migrate(raw))
    game_state = state
    return state

# Миграция по save_version; текущая версия 1 — изменений нет.
func _migrate(data: Dictionary) -> Dictionary:
    var version: int = int(data.get("save_version", GameConstants.SAVE_VERSION))
    if version > GameConstants.SAVE_VERSION:
        Log.error("Сейв из будущей версии: %d" % version)
    elif version < GameConstants.SAVE_VERSION:
        # TODO: цепочка миграций при bump SAVE_VERSION
        Log.warn("Миграция сейва с %d до %d не реализована" % [version, GameConstants.SAVE_VERSION])
    return data
