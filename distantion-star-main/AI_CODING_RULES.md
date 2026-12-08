# AI_CODING_RULES.md
Версия 0.3 · 2026-12-08 · Godot 4.4+ · GDScript. Игровые правила: `AI_CONTEXT.md`.

## 1. Платформа
- Godot 4.4+ (типизированные `Dictionary[K, V]` и `Array[T]`), синтаксис Godot 3 запрещён.
- Отступы 4 пробела, длина строки ≤ 120, пустая строка между методами.
- Один класс = один файл, `snake_case.gd` совпадает с `class_name`.
- CI: `godot --headless --import` + прогон тестов.

## 2. Слои
| Слой | Базовый тип | Содержимое |
|---|---|---|
| Шаблон | `Resource` (.tres) | баланс, неизменяем |
| Состояние | `RefCounted` | изменяемые данные, `to_dict/from_dict` |
| Логика | `Node` (менеджер) | правила, расчёты, команды |
| Визуал | `Node2D` / `Control` | спрайт, анимация, бары, радиусы |

Состояние в `Node2D` запрещено. Визуал читает состояние и подписывается на сигналы.

## 3. Именование и типизация
- `snake_case` — переменные, функции, сигналы; `PascalCase` — классы и enum; `UPPER_SNAKE_CASE` — константы; `_` — приватное.
- Тип указывается всегда: переменные, параметры, возврат, лямбды, циклы.
- Сигналы в прошедшем времени: `resources_changed`, `fleet_added`, `unit_destroyed`.
- Скрипт > 500 строк или функция > 50 строк — декомпозиция.

```gdscript
var active: Array[UnitInstance] = []
active.assign(buildings.filter(func(b: UnitInstance) -> bool: return b.is_active))
```

## 4. Структура файла
`class_name` / `extends` → сигналы → enum → константы → `@export` → переменные → публичные методы → приватные методы.
Все `@export` имеют значения по умолчанию.

## 5. Данные и ID
- Шаблон referenced только по `unit_data_id: StringName`; загрузка через `UnitDatabase.get_data(id)`.
- `unit_data` — runtime-кэш, не `@export`, не сериализуется.
- `preload` юнитов допустим только в тестах и редакторских утилитах.
- Баланс — в `.tres`, системные числа — в `GameConstants`. Магические числа запрещены.
- Отсутствие id: `GameConstants.INVALID_ID (-1)`.
- Доступ к словарям только через guard:

```gdscript
func get_fleet(fleet_id: int) -> FleetData:
    if not fleets.has(fleet_id):
        push_error("Fleet not found: %d" % fleet_id)
        return null
    return fleets[fleet_id]
```

## 6. Сериализация
Формат сейва — JSON, `user://savegame.json`, поле `save_version`, миграции по версии. `ResourceSaver` для сейвов запрещён.

| Тип | В JSON |
|---|---|
| `Vector2` | `{"x": float, "y": float}` |
| `StringName` | `String` |
| enum | `int` |
| `Array[T]` | массив словарей/примитивов |
| `Dictionary[int, T]` | массив `{"id": int, "value": ...}` |
| ссылка на шаблон | `unit_data_id: String` |
| кэш, прогноз, производное | не сохраняется |

- Чтение только через `data.get(key, default)`; отсутствие ключа — `push_warning`.
- Поля, помеченные в `AI_CONTEXT.md` как «Производные», запрещено включать в `to_dict`/`from_dict`.
- Добавил поле состояния — обновил `to_dict` и `from_dict` в том же коммите.

```gdscript
class_name ColonyData
extends RefCounted

signal resources_changed

var colony_id: int = GameConstants.INVALID_ID
var urb_stock: int = 0
var buildings: Array[UnitInstance] = []

func to_dict() -> Dictionary:
    return {
        "colony_id": colony_id,
        "urb_stock": urb_stock,
        "buildings": buildings.map(func(b: UnitInstance) -> Dictionary: return b.to_dict()),
    }

static func from_dict(data: Dictionary) -> ColonyData:
    var colony: ColonyData = ColonyData.new()
    colony.colony_id = data.get("colony_id", GameConstants.INVALID_ID)
    colony.urb_stock = data.get("urb_stock", 0)
    for raw: Dictionary in data.get("buildings", []):
        colony.buildings.append(UnitInstance.from_dict(raw))
    return colony
```

## 7. Детерминизм и математика
- Всё округление вниз: `floori`, `ceili` для длительностей, `maxi(0, ...)` для урона.
- Итерация словарей в игровой логике — только по отсортированным ключам.
- Случайность — только через `RandomNumberGenerator` из `GameState`, поток на систему `hash(seed, system_id)`. Глобальные `randi/randf` запрещены.
- Боевая и экономическая логика не зависит от `_process(delta)` и порядка узлов сцены.

### 7.1 Решение вне `AI_CONTEXT.md` → обязательная правка `docs/DECISIONS.md` в том же изменении.
Триггеры: MVP-выбор, разрешение неоднозначности, новая механика, отклонение от правил,
   выбор константы/баланса, архитектурное изменение, любой `# TODO:`, порождённый неопределённостью.
   Агент ОБЯЗАН отредактировать файл `docs/DECISIONS.md` (не только предложить текст) в том же
   коммите/PR, что и код. Код с таким решением без записи в DECISIONS считается незавершённым.
   Каждый `# TODO:` из-за неопределённости дублируется записью в DECISIONS.
   Формат записи:
   ## YYYY-MM-DD · <тема>
   - Решение: <что выбрано>
   - Причина: <какая неоднозначность / почему так>
   - Статус: MVP | временно | окончательно
   - Влияет на: <файлы / разделы AI_CONTEXT>
   Исключение: рефакторинг, форматирование, опечатки без смысловых решений — запись не нужна.

## 8. Кэши
Кэш инвалидируется любым мутатором состава, повреждений или активности.

```gdscript
var _combat_power_cache: int = -1

func get_combat_power() -> int:
    if _combat_power_cache < 0:
        _combat_power_cache = _calculate_combat_power()
    return _combat_power_cache

func invalidate_cache() -> void:
    _combat_power_cache = -1
```

## 9. UI и сигналы
Цепочка: UI → команда менеджеру → проверка → изменение состояния → сигнал → обновление UI.
UI и View не меняют состояние напрямую. Менеджеры — инстансы, доступ через `UnitDatabase.*_manager()` (не статические вызовы).

```gdscript
func _on_pause_button_pressed() -> void:
    UnitDatabase.economy_manager().request_pause_item(colony, item_id, true)
```

## 10. Ошибки и логирование
- `push_error` — критическое, `push_warning` — подозрительное, `assert` — инварианты отладки.
- Логи через `Log.debug/info/warn` с уровнем; `print()` в коммите запрещён (кроме тестов).

## 11. Тесты
Автотесты (SceneTree-скрипты в `tests/`, либо GdUnit4/GUT) обязательны для:
очередь 100 → 97/94/91 · атомарный пропуск заказа · overkill сквада · реген щита · суммы коллизий ·
рост населения при < 100 · порядок отключений при дефиците · `ceili` перелёта · round-trip save/load · ключи прогноза.

## 12. Правила генерации кода
1. Определи слой и путь файла до написания кода; проверь существующие классы в `AI_CONTEXT.md` §3 (модель) и §10 (пути).
2. Используй только существующие имена сущностей и полей; новые вводи через обновление `AI_CONTEXT.md`. Запрещено добавлять поля в классы состояния без описания в §3 и обновления `to_dict`/`from_dict`.
3. Выдавай полный компилируемый файл или точечный дифф с указанием пути; без псевдокода и пустых заглушек.
4. Новое поле состояния → `to_dict`/`from_dict` + тест round-trip; ломающее изменение → `save_version` + миграция.
5. Новый юнит → `.tres`, а не код; новая механика → раздел в `AI_CONTEXT.md`.
6. Повторный расчёт в 2+ местах → вынос в менеджер или калькулятор.
7. Неопределённое правило → простое MVP-решение, одна строка `# TODO:` и запись в `docs/DECISIONS.md` (текст записи предоставить в том же ответе).
8. Комментарии только к неочевидным правилам (overkill, приоритеты, коллизии); очевидный код не комментируется.

## 13. Антипаттерны
| Запрещено | Правильно |
|---|---|
| `export var`, `onready var` | `@export`, `@onready` |
| состояние в `Node2D` | `RefCounted` + View |
| `colony.urb_stock -= 10` из UI | команда менеджеру через `UnitDatabase` |
| `var x = {}` / `var x = []` | `var x: Dictionary = {}` / `Array[T]` |
| `@export var unit_data: UnitData` | `unit_data_id` + runtime-кэш |
| `preload` юнита в логике | `UnitDatabase.get_data(id)` |
| `EconomyManager.method()` (статически) | `UnitDatabase.economy_manager().method()` |
| `print()` | `Log.*` |
| `randi()` | RNG из `GameState` |
| дробный урон без округления | `floori` |
| обход словаря без сортировки | сортированные ключи |
| `filter()` в типизированный массив | `.assign()` |
| `ResourceSaver` для сейва | JSON + `save_version` |
| баланс константой в коде | `.tres` |

## 14. Чеклисты
**Новый юнит:** `.tres` в `data/` → `unit_id`, `display_name`, `environment`, `size`, бой, экономика, стоимость, способности → запись в ростер `AI_CONTEXT.md` §9 → тест создания и save/load.
**Коммит:** компиляция без ошибок → тесты зелёные → нет `print` и закомментированного кода →
типизация и `class_name` → сериализация обновлена → сложная логика прокомментирована →
если принималось решение — есть запись в docs/DECISIONS.md.
