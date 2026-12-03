1. Стиль GDScript
Именование:
snake_case для переменных и функций: current_hp, take_damage()
PascalCase для классов: UnitData, FleetManager
UPPER_SNAKE_CASE для констант: MAX_SQUAD_SIZE
Префикс _ для приватных методов: _recalculate_production()
Сигналы в snake_case: resources_changed, fleet_added
Типизация:
Всегда указывать тип, где возможно:
  var current_hp: int = 0
  func calculate_damage(attacker: UnitData) -> int:
  Использовать var result: Dictionary = {} вместо var result = {}
Форматирование:
Отступы: 4 пробела (не табы)
Максимальная длина строки: 100-120 символов
Пустые строки между методами
Группировка связанных переменных
2. Обязательные паттерны
Данные vs Логика vs Визуал
# ПРАВИЛЬНО:
# 1. Resource для данных (UnitData.tres)
# 2. Класс состояния (UnitInstance)
# 3. Node2D для визуала (TacticalUnitView)

# НЕПРАВИЛЬНО:
# Хранить HP прямо в Sprite2D
# Писать всю логику в одном скрипте
# ПРАВИЛЬНО:
class_name ColonyData
extends Resource

signal resources_changed()

func process_turn() -> void:
    urb += production
    resources_changed.emit()  # UI подписывается и обновляется
# ПРАВИЛЬНО:
# Все характеристики юнита в UnitData.tres
@export var armor: int = 10
@export var main_weapon_damage: int = 5

# НЕПРАВИЛЬНО:
# Хардкод в коде
const TANK_HP = 10
const TANK_DAMAGE = 5

3. Запреты (НЕ ДЕЛАТЬ)
Никогда не делать:
Не использовать Godot 3.x синтаксис:

   # ЗАПРЕЩЕНО (Godot 3):
   export var hp: int
   onready var sprite = $Sprite
   
   # ПРАВИЛЬНО (Godot 4):
   @export var hp: int
   @onready var sprite: Sprite2D = $Sprite
   Не хранить состояние в Node2D:
      # ЗАПРЕЩЕНО:
   class_name Tank
   extends Node2D
   var hp: int = 10  # Состояние в визуале
   
   # ПРАВИЛЬНО:
   class_name TacticalUnitView
   extends Node2D
   var unit_instance: UnitInstance  # Ссылка на данные
   Не менять экономику из UI напрямую:
      # ЗАПРАЩЕНО:
   func _on_build_button_pressed():
       colony.urb -= 10  # Прямое изменение
       
   # ПРАВИЛЬНО:
   func _on_build_button_pressed():
       EconomyManager.request_building(colony_id, building_id)

       Не писать огромные скрипты:
Если скрипт > 500 строк — разбить на части
Если функция > 50 строк — вынести подфункции
Не использовать магические числа:
   # ЗАПРЕЩЕНО:
   if distance > 15.5:  # Что за 15.5?
   
   # ПРАВИЛЬНО:
   const MAX_ATTACK_RANGE = 15.5
   if distance > MAX_ATTACK_RANGE:

   Не дублировать логику:
Если один и тот же расчет нужен в 2+ местах — вынести в функцию/менеджер


Правила работы с данными
UnitData vs UnitInstance
# UnitData — шаблон типа юнита (Resource, .tres файл)
# Хранит: armor, damage, movement_range, cost
# НЕ МЕНЯЕТСЯ во время игры

# UnitInstance — конкретный экземпляр юнита
# Хранит: current_hp, current_shield, position, cargo
# МЕНЯЕТСЯ во время игры

# ПРАВИЛЬНО:
var tank_data: UnitData = preload("res://data/units/tank.tres")
var tank_instance = UnitInstance.new()
tank_instance.unit_data = tank_data
tank_instance.current_hp = tank_data.armor

ID вместо ссылок
# ПРАВИЛЬНО:
@export var unit_data_id: StringName = &"tank"
# Загружать UnitData по ID из базы ресурсов

# НЕПРАВИЛЬНО:
@export var unit_data: UnitData  # Прямая ссылка может сломать сохранение

Правила сохранения
Сериализация
# Все классы состояния должны иметь to_dict() / from_dict()

class_name ColonyData
extends Resource

func to_dict() -> Dictionary:
    return {
        "colony_id": colony_id,
        "urb": urb,
        "buildings": buildings.map(func(b): return b.to_dict())
    }

static func from_dict(data: Dictionary) -> ColonyData:
    var colony = ColonyData.new()
    colony.colony_id = data["colony_id"]
    colony.urb = data["urb"]
    colony.buildings = data["buildings"].map(func(b): return BuildingInstance.from_dict(b))
    return colony

Что сохранять
Все счетчики ID (_next_fleet_id, _next_unit_id)
Все очереди (construction_queue, production_queue)
Все повреждения юнитов (current_hp, current_shield)
Все грузы (cargo_urb, cargo_population, embarked_units)
Все открытые технологии
Текущий номер хода

# ПРАВИЛЬНО:
func get_fleet(fleet_id: int) -> FleetData:
    if not fleets.has(fleet_id):
        push_error("Fleet not found: " + str(fleet_id))
        return null
    return fleets[fleet_id]

# НЕПРАВИЛЬНО:
func get_fleet(fleet_id: int) -> FleetData:
    return fleets[fleet_id]  # Может упасть, если fleet_id не существует


Использовать:
push_error() для критических ошибок
push_warning() для предупреждений
assert() для отладочных проверок


7. Комментарии и документация
Когда комментировать

# ПРАВИЛЬНО:
# Рассчитывает урон по скваду с учетом правила оверхита
# Если юнит убит, следующее орудие стреляет по следующему юниту
# Избыточный урон НЕ переносится
func resolve_squadron_damage(targets: Array, attackers: Array) -> void:

# НЕПРАВИЛЬНО:
# Увеличивает hp на damage
func take_damage(damage: int) -> void:
    hp -= damage

    Комментировать:
Сложную бизнес-логику
Неочевидные правила (overkill, щиты, сквады)
TODO для будущих улучшений
Не комментировать:
Очевидный код (hp -= damage)
Каждую строку
Добавление новых юнитов
Чеклист
Создать UnitData.tres в res://data/units/
Заполнить все поля:
unit_id (StringName)
display_name
environment (GROUND/SPACE)
size (11-34)
Боевые характеристики
Стоимость строительства
Способности (can_transport, can_form_squad, etc.)
Добавить иконку/спрайт (опционально)
Протестировать в игре
Пример создания нового юнита
# 1. Создать файл: res://data/units/space/cruiser.tres
# 2. Заполнить поля через Godot Inspector
# 3. Использовать в коде:
var cruiser_data: UnitData = preload("res://data/units/space/cruiser.tres")
var cruiser_instance = player.create_ship_instance(cruiser_data)

Тестирование
Минимальные тесты
Перед коммитом проверить:
Проект открывается в Godot без ошибок
Можно создать GameState
Можно создать колонию с зданиями
Можно сделать глобальный ход
Можно создать флот с кораблями
Можно начать тактический бой
Отладочный вывод


# Использовать для отладки:
print("[ColonyData] URB after turn: ", urb)
print("[FleetData] Ships count: ", ships.size())

# Не оставлять в продакшене:
# print("test")
# print("!!!")

10. Примеры правильного кода
Менеджер
class_name EconomyManager
extends Node

func calculate_colony_forecast(colony: ColonyData) -> Dictionary:
    var forecast: Dictionary = {}
    
    var urb_production: int = 0
    var energy_consumption: int = 0
    
    for building in colony.buildings:
        if not building.is_active:
            continue
        urb_production += building.unit_data.urb_production
        energy_consumption += building.unit_data.energy_consumption
    
    forecast["urb_net"] = urb_production
    forecast["energy_net"] = -energy_consumption
    
    return forecast

Боевой расчет
class_name SquadCombatResolver

static func resolve_squadron_damage(targets: Array[UnitInstance], attackers: Array[Weapon]) -> void:
    var current_target_index: int = 0
    
    for weapon in attackers:
        if current_target_index >= targets.size():
            break
        
        var target: UnitInstance = targets[current_target_index]
        var damage: int = weapon.calculate_damage()
        
        target.take_damage(damage)
        
        if target.is_destroyed():
            current_target_index += 1

11. Структура файла скрипта
# 1. class_name и extends
class_name ColonyData
extends Resource

# 2. Сигналы
signal resources_changed()
signal building_constructed(building: BuildingInstance)

# 3. Enum (если есть)
enum ColonyType { NORMAL, CAPITAL, OUTPOST }

# 4. @export переменные
@export var colony_id: int = 0
@export var colony_name: String = ""

# 5. Обычные переменные
var production_forecast: Dictionary = {}

# 6. Публичные методы
func process_turn() -> void:
    pass

# 7. Приватные методы
func _recalculate_production() -> void:
    pass

12. Работа с массивами и словарями

# ПРАВИЛЬНО:
var fleets: Dictionary = {}  # fleet_id -> FleetData
var ships: Array[ShipInstance] = []

# Типизированные массивы:
var buildings: Array[BuildingInstance] = []

# Итерация:
for fleet_id in fleets:
    var fleet: FleetData = fleets[fleet_id]
    # ...

# Фильтрация:
var active_buildings = buildings.filter(func(b): return b.is_active)

# НЕПРАВИЛЬНО:
var fleets = {}  # Без типизации
var ships = []  # Без типизации

13. Константы и конфигурация

# Глобальные константы — в отдельном файле или autoload
class_name GameConstants
extends Node

const MAX_SQUAD_SIZE: int = 9
const MIN_SQUAD_SIZE: int = 3
const SHIELD_REGEN_PERCENT: float = 0.25
const CONSTRUCTION_URB_PER_TURN: int = 3

# Локальные константы — в классе
class_name ColonyData
extends Resource

const HOUSING_PER_COMPLEX: int = 10
const TAX_PER_POPULATION: int = 2

14. Производительность
# ПРАВИЛЬНО:
# Кэшировать результаты тяжелых вычислений
var _combat_power_cache: int = -1

func get_combat_power() -> int:
    if _combat_power_cache == -1:
        _combat_power_cache = _calculate_combat_power()
    return _combat_power_cache

# НЕПРАВИЛЬНО:
# Пересчитывать каждый раз
func get_combat_power() -> int:
    var power = 0
    for ship in ships:
        power += ship.calculate_power()  # Тяжелый расчет
    return power

15. Что делать перед коммитом
Чеклист:
Код компилируется без ошибок в Godot
Нет print() для отладки (заменить на осмысленный вывод или убрать)
Нет закомментированных блоков кода
Все новые классы имеют class_name
Все @export переменные имеют значения по умолчанию
Сложная логика прокомментирована
Проверить, что сохранение/загрузка работает
