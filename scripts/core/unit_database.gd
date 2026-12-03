extends Node

const UNIT_DIRS: Array[String] = [
    "res://data/units/buildings",
    "res://data/units/ground",
    "res://data/units/space",
]

var _by_id: Dictionary[StringName, UnitData] = {}

func _ready() -> void:
    reload()

func reload() -> void:
    _by_id.clear()
    for dir_path: String in UNIT_DIRS:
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