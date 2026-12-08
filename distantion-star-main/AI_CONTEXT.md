# AI_CONTEXT.md — Distantion Star
Версия 0.3 · 2026-12-08 · Godot 4.4+ · GDScript · 2D top-down, свободное перемещение.
Правила кода: `AI_CODING_RULES.md`. Баланс юнитов: `data/**/*.tres`. Решения: `docs/DECISIONS.md`.

## 1. Инварианты
- Масштабы: галактика → звёздная система → тактический бой.
- UPU и наука глобальны для игрока; URB, энергия, население локальны.
- Планетарный запас URB конечен, при истощении добыча прекращается.
- Прогресс стройки = фактически оплачено / цена.
- Бой одновременный, детерминированный, попадание 100%, округление вниз.
- Сквад управляется как один юнит; overkill не переносится.
- В гиперпространстве боёв и столкновений нет.
- Победа в бою не даёт наград: цель — выгодный размен ресурсов.
- Источник истины — данные состояния, не Node2D.

## 2. Ресурсы
| Ресурс | Область | Где хранится | Источник | Расход |
|---|---|---|---|---|
| UPU | глобальный | `PlayerState.upu` | налоги колоний | стройка, производство, содержание, наука |
| URB | локальный | планета / склад колонии / груз юнита | добыча из планеты, материализатор | стройка, производство |
| Energy | локальный | колония, станция | генераторы, спутники, станции | жизнеобеспечение, добыча, стройка, щиты |
| Population | локальный + сумма | колония, груз юнита | рост 1%/ход | производство, потери |
| Science | глобальный | `PlayerState.research_progress` | лаборатории | исследования |

- Налоги платят только колонии: `population * TAX_PER_POPULATION`.
- `total_population` игрока = население колоний + население во всех грузах.
- Груз фиксируется при погрузке/выгрузке; уничтоженный носитель теряет груз и десант.
- Материализатор и сборочный конвейер создают URB из энергии мимо планетарного запаса.

## 3. Модель данных

### 3.1 Слои
`Resource` (.tres, шаблон) → `RefCounted` (состояние) → `Node` (менеджер) → `Node2D` (визуал).

### 3.2 Владение
Юнит хранится ровно в одном контейнере и сериализуется рекурсивно:
`fleet.ships`, `ship.embarked_units`, `squad.squad_members`, `colony.buildings`, `colony.garrison`,
`player.stations`, `player.satellites`, `battle.units`.
Между объектами — только id. Шаблон — только `unit_data_id`; ссылка `unit_data` — runtime-кэш из `UnitDatabase`, не сериализуется.

### 3.3 UnitData (Resource, `scripts/core/data/unit_data.gd`)
**Базовое:** `unit_id: StringName`, `display_name: String`, `description: String`, `icon: Texture2D`, `sprite: Texture2D`.
**Тип:** `environment: Environment {GROUND, SPACE}`, `size: UnitSize`, `armor_class` — вычисляется из `size` по таблице 3.4.
**Бой:** `armor_points: int` (максимум прочности), `shield_max: int`, `shield_regen_percent: float`, `shield_regen_flat: int`, `tactical_radius: float`, `tactical_movement_range: float`, `strategic_movement_range: float`, `is_immobile: bool`.
**Оружие:** `main_weapon_shots/damage: int`, `main_weapon_range: float`, `secondary_weapon_shots/damage: int`, `secondary_weapon_range: float`.
**Модификаторы:** `damage_multiplier_vs_light_armor/medium/heavy: float`.
**Экономика:** `energy_production_per_turn: int`, `energy_consumption_per_turn: int`, `urb_production_per_turn: int`, `urb_consumption_per_turn: int`, `upu_upkeep_per_turn: int`, `science_per_turn: int`, `housing_capacity: int`, `energy_storage_capacity: int`, `urb_storage_capacity: int`, `population_required: int`, `urb_from_planet_reserve: bool`, `solar_dependent: bool`.
**Стоимость:** `construction_cost_urb/energy/upu/population: int`, `construction_turns_min: int`.
**Производство:** `produces_unit_ids: Array[StringName]`.
**Транспорт:** `can_transport_units: bool`, `transport_capacity_urb: int`, `transport_capacity_population: int`, `transport_allowed_unit_ids: Array[StringName]`.
**Сквад:** `can_form_squad: bool`, `squad_min_size: int`, `squad_max_size: int`.
**Способности:** `can_build_colony`, `can_build_station`, `can_build_satellite`, `can_land_units`, `can_be_embarked`, `can_repair`, `is_critical_building`, `blocks_movement`, `blocks_los: bool`.
**Орбита:** `orbital_role: OrbitalRole {NONE, TURRET, SHIELD}`.

### 3.4 Типоразмер → класс брони
| Size | Значение | Класс брони |
|---|---|---|
| 11 | BUILDING_SMALL | light |
| 12 | BUILDING_LARGE | heavy |
| 21 | GROUND_SMALL | light |
| 22 | GROUND_MEDIUM | medium |
| 23 | GROUND_LARGE | heavy |
| 31 | SPACE_LIGHT | light |
| 32 | SPACE_MEDIUM_LIGHT | light |
| 33 | SPACE_MEDIUM | medium |
| 34 | SPACE_LARGE | heavy |

### 3.5 UnitInstance (RefCounted)
`instance_id`, `owner_id: int`, `unit_data_id: StringName`, `current_armor`, `current_shield`, `experience: int`, `is_active: bool`,
`system_id: int`, `local_position`, `tactical_position: Vector2`,
`cargo_urb`, `cargo_population: int`, `embarked_units: Array[UnitInstance]`,
`is_squad: bool`, `squad_members: Array[UnitInstance]`,
`shield_broken_this_round`, `acted_this_round: bool`.
Производные (не хранятся): `unit_data` (через `get_data()`), `is_destroyed`, `is_damaged`, `total_armor` (для сквада — сумма живых членов).

### 3.6 FleetData
`fleet_id`, `owner_id: int`, `fleet_name: String`, `stance: Stance {AGGRESSIVE, DEFENSIVE, HOLD}`,
`current_galaxy_position`, `current_system_position`, `destination_galaxy_position`, `destination_system_position: Vector2`,
`current_system_id`, `destination_system_id: int`, `is_in_hyperspace: bool`, `travel_turns_remaining: int`,
`ships: Array[UnitInstance]`.
Производные: `combat_power`, `speed` (min `strategic_movement_range`), `cargo_urb`, `cargo_population` — суммы по кораблям, кэшируются с инвалидацией.

### 3.7 ColonyData
`colony_id`, `owner_id`, `system_id`, `planet_id: int`, `colony_name: String`,
`urb_stock`, `energy`, `population: int`,
`buildings`, `garrison: Array[UnitInstance]`,
`construction_queue`, `production_queue: Array[QueueItem]`,
`last_turn_report: Dictionary`.
Производные: `urb_storage_max`, `energy_max`, `population_max` = база из `GameConstants` + бонусы активных зданий; `forecast` — считается по запросу, не сохраняется.
Планетарный запас хранится только в `PlanetData`.

### 3.8 PlayerState
`player_id: int`, `player_name: String`, `faction_id: StringName`, `upu: int`,
`researched_technologies: Array[StringName]`, `current_research: StringName`, `research_progress: int`,
`fleets`, `colonies`, `stations`, `satellites: Dictionary[int, ...]` (станции и спутники — `UnitInstance`).
Метод: `get_total_population() -> int`.

### 3.9 GameState
`save_version: int`, `turn_number: int`, `rng_seed: int`,
`players: Dictionary[int, PlayerState]`, `galaxy: GalaxyState`, `active_battles: Array[BattleState]`,
счётчики id (`next_unit_id`, `next_fleet_id`, `next_colony_id`, `next_planet_id`, `next_system_id`, `next_item_id`, `next_battle_id`), метод `allocate_id(kind)`.
Режим карты и UI-состояние в сейв не входят.

### 3.10 PlanetData / SolarSystemData
`PlanetData`: `planet_id`, `system_id: int`, `size: PlanetSize`, `distance_from_star: float`, `position_in_system: Vector2`, `urb_reserve_initial`, `urb_reserve_remaining`, `colony_id: int`.
`SolarSystemData`: `system_id: int`, `galaxy_position: Vector2`, `star_type: StarType`, `planets: Dictionary[int, PlanetData]`, `asteroid_belts: int`, `gas_clouds: int`.

### 3.11 QueueItem (единый класс для стройки и производства)
`item_id: int`, `item_type: ItemType {BUILDING, UNIT, STATION, SATELLITE, SQUAD}`, `unit_data_id: StringName`, `squad_size: int`,
`total_cost_urb/energy/upu/population: int`, `spent_urb/energy/upu/population: int`,
`urb_per_turn`, `energy_per_turn`, `upu_per_turn`, `population_per_turn: int`,
`target: SpawnTarget {COLONY_BUILDING, COLONY_GARRISON, FLEET, ORBIT}`, `target_fleet_id: int`,
`is_paused: bool`, `pause_reason: PauseReason {NONE, NO_RESOURCE, NO_PRODUCER, NO_HOUSING, MANUAL}`, `turns_in_construction: int`.
`is_complete` — производное: все обязательные затраты оплачены.

### 3.12 BattleState
`battle_id`, `system_id`, `planet_id`, `attacker_player_id`, `defender_player_id`, `round_number: int`,
`units: Array[UnitInstance]`, `move_commands: Array[PlannedMoveCommand]`, `action_commands: Array[PlannedActionCommand]`,
`phase: BattlePhase {DEPLOY, PLAN_MOVE, PLAN_ACTION, RESOLVE, FINISHED}`, `result: BattleResult {NONE, ATTACKER_WIN, DEFENDER_WIN, MUTUAL_LOSS, RETREAT}`.

### 3.13 TechnologyData
`tech_id: StringName`, `display_name`, `description: String`, `cost_science: int`,
`prerequisites`, `unlocked_unit_ids: Array[StringName]`, `modifiers: Array[TechModifier]`.
`TechModifier`: `target: StatTarget`, `operation: Operation {ADD, MUL}`, `value: float`.

## 4. Глобальный ход

### 4.1 Порядок расчёта
Обработка игроков по возрастанию `player_id`, колоний — по возрастанию `colony_id`, флотов — по возрастанию `fleet_id`.
1. Добыча и производство ресурсов (планета → склад, энергия).
2. Содержание зданий и юнитов.
3. Очереди строительства и производства.
4. Население (рост/убыль) и налоги.
5. Наука.
6. Движение флотов.
7. Уведомления о встречах флотов и инициация боёв — по возрастанию `fleet_id`.

### 4.2 Приоритет обеспечения при дефиците
| Приоритет | Потребитель | Отключается |
|---|---|---|
| 1 | жизнеобеспечение (жильё, население) | последним |
| 2 | добыча ресурсов | 5-м |
| 3 | строительство зданий | 4-м |
| 4 | производство юнитов | 3-м |
| 5 | ремонт и тренировка | 2-м |
| 6 | исследования | первым |

Отключение идёт строго в обратном порядке приоритета. Здание без обеспечения получает `is_active = false` и не даёт бонусов.

### 4.3 Очереди
- Очередь обрабатывается сверху вниз, каждый заказ имеет **свой** per-turn лимит (по умолчанию 3 URB).
- Оплата атомарна: если хотя бы один обязательный ресурс недоступен (остаток 0) — заказ пропускает ход целиком, ничего не списывается.
- Иначе списывается `min(need_remaining, per_turn_limit, available)` по каждому ресурсу.
- Прогресс по ресурсу = `spent / total`; не требуемый ресурс = 1.0; общий прогресс = минимум среди обязательных.
- Готовый объект появляется в `target` и включается со следующего хода.
- Сквад: `total_cost = cost * squad_size`, оплата через очередь как у обычного заказа.

### 4.4 Прогноз колонии
Ключи Dictionary (без пробелов, все `int`):
`urb_stock`, `urb_mining_next_turn`, `urb_construction_spend_next_turn`, `urb_production_spend_next_turn`, `urb_net_next_turn`,
`planet_urb_reserve`, `planet_reserve_depletion_turns`, `energy`, `energy_production_next_turn`, `energy_consumption_next_turn`,
`energy_net_next_turn`, `population`, `population_growth_next_turn`, `upu_income_next_turn`.
Если баланс ≥ 0, срок истощения = `TURNS_NEVER_DEPLETED (-1)`.

### 4.5 Население
- Рост: `mini(free_housing, floori(population * 0.01))`, только при работающем жизнеобеспечении.
- При населении < 100 прироста нет (следствие округления вниз).
- Дефицит жизнеобеспечения → убыль 1% за ход, минимум 1. `TODO: баланс убыли`.
- Население 0 не теряет колонию; здания без требования населения работают.

### 4.6 Победа в партии
Игрок проигрывает при `total_population < POPULATION_VIABLE_MIN (100)` — такая популяция не восстанавливается.

## 5. Стратегический уровень

### 5.1 Флоты
- Гиперпространство: `travel_turns = ceili(distance / hyper_speed)`, скорость единая для всех флотов, растёт от технологии «Гипердвигатель».
- Внутри системы: скорость флота = минимальная `strategic_movement_range` корабля.
- Атака доступна, если дистанция до вражеского флота ≤ дальности хода флота (кнопка «Атака»).
- В бою участвуют все юниты обоих флотов, включая десант на носителях.

### 5.2 Колонизация
Конструктор в системе → приказ «Колонизировать» (1 ход) → конструктор уничтожается, появляется Командный центр (`is_critical_building = true`), груз URB переходит на склад. Без груза склад = 0.

### 5.3 Потеря колонии
Уничтожен Командный центр → колония потеряна: здания разрушены, наземные юниты уничтожены, колония переходит захватчику или нейтральна.

### 5.4 Видимость
Галактика, системы, колонии и флоты видны всегда. Состав колонии (здания, гарнизон, ресурсы) открывается только после высадки десанта. Туман войны на тактике отсутствует.

## 6. Тактический бой

### 6.1 Пайплайн раунда
1. Планирование движения обеими сторонами.
2. Планирование действий.
3. Применение движения в порядке `instance_id`, с учётом препятствий.
4. Расчёт действий по **финальным** позициям: дальность + LoS, урон копится в аккумулятор.
5. Расчёт коллизий по финальным позициям → в тот же аккумулятор.
6. Одновременное применение всего урона (щит → броня).
7. Удаление уничтоженных, потеря груза и десанта.
8. Регенерация щитов.
9. Проверка исхода, следующий раунд.

Юнит, живой на начало раунда, стреляет даже если уничтожен в этом раунде. Инициативы нет.

### 6.2 Урон
`final_damage = maxi(0, floori(base_damage * armor_modifier))`, попадание 100%, критов нет.
Урон сначала в щит, остаток в броню. Все дроби округляются вниз.

### 6.3 Коллизии
Контакт: `distance <= a.tactical_radius + b.tactical_radius + COLLISION_EPSILON`.
Урон каждого = сумма `current_armor` всех остальных юнитов в контакте, включая союзников. Для сквада используется сумма живых членов.

### 6.4 Щиты
Реген в конце раунда: `floori(shield_max * shield_regen_percent) + shield_regen_flat`, только если щит не был пробит до 0 в этом раунде (`shield_broken_this_round`).

### 6.5 Сквады
Размер фиксируется при заказе: 3 или 9. Каждый член имеет свои броню и щит.
Залп: цель — первый живой член; следующее орудие бьёт по нему же, пока он жив; после смерти — следующий член; избыточный урон не переносится.
Каждый атакующий разрешает залп по состоянию сквада на **начало раунда**; порядок выстрелов — `instance_id`, основное оружие, дополнительное, индекс выстрела.
Сквады нельзя объединять и разделять.

### 6.6 Десант
Действие носителя в фазе стрельбы; движение и высадка в одном раунде несовместимы.
Точка высадки — в пределах `LAND_RANGE` от носителя. Орбитальный щит блокирует высадку.

### 6.7 Орбитальные объекты
- **Турель** (`orbital_role = TURRET`): владелец выбирает одну цель на турель за раунд при наличии энергии; с орбиты неуничтожима (уничтожается только наземными юнитами после высадки).
- **Щит** (`orbital_role = SHIELD`): запрещает высадку; уничтожается только в орбитальном бою, если суммарный урон атакующего за раунд ≥ `current_armor + 1`.

### 6.8 Отступление и исход
- Обороняющийся отступить не может.
- Атакующий может отступить, только если ни один его юнит не находится в радиусе поражения обороняющегося (у планеты с турелями отступление невозможно).
- Бой заканчивается при отсутствии юнитов у стороны; взаимное уничтожение допустимо (`MUTUAL_LOSS`).
- Наград за победу нет.

### 6.9 Расстановка
Квадратное поле 24×24 мировых единиц (`GameConstants.TACTICAL_FIELD_SIZE`).
Зоны расстановки — 4 ед. (`GameConstants.TACTICAL_DEPLOY_ZONE_WIDTH`): атакующий слева, обороняющийся справа; оба подтверждают готовность.
UI боя программный: `scripts/ui/battle/` (`BattleScreen` — оверлей `/Main`, `.tscn` не используется).

## 7. Генерация
| Параметр | Диапазон |
|---|---|
| Систем | 10–50 |
| Планет в системе | 1–12 |
| Астероидных поясов | 0–3 |
| Газовых облаков | 0–1 |
| Заселённость | 20–50% |
| Богатство ресурсов | 0.5–2.0 |

`StarType`: DWARF 0.5, MAIN_SEQUENCE 1.0, GIANT 2.0, SUPERGIANT 4.0.
`PlanetSize`: TINY 0.4, SMALL 0.7, MEDIUM 1.0, LARGE 1.5, VERY_LARGE 2.0, GIANT 3.0.

Формулы:
- `solar_output = floori(base_output * star_multiplier / maxf(distance * distance, MIN_SOLAR_DISTANCE_SQ))`
- `urb_reserve = floori(PLANET_RESERVE_BASE * size_multiplier * (1.0 + distance * DISTANCE_FACTOR) * richness)`
- RNG системы: `seed = hash(global_seed, system_id)`, отдельный поток на систему.

Стартовые системы игрока и AI — на максимальном удалении, планета MEDIUM, высокий запас.

## 8. Технологии
Ветви: военные (броня, щиты, реген, оружие, дальность, сквады), гражданские (налоги, добыча, разведка запасов, конверсия энергии, рост, хранение, стройка), корабельные (двигатели, грузовые и десантные отсеки, станции, спутники).
Модификаторы применяются через `TechModifier`, не хардкодятся.

## 9. Рост юнитов

### 9.1 Здания
| unit_id | size | Назначение |
|---|---|---|
| command_center | 12 | стартовое, критическое, базовые жильё и энергия |
| urb_factory | 11 | URB из планетарного запаса |
| housing_complex | 11 | +жильё |
| accumulator_station | 11 | +лимит энергии |
| barracks | 11 | пехота |
| wall | 11 | препятствие, блокирует движение и LoS |
| auto_turret | 11 | наземная оборона |
| vehicle_factory | 12 | наземная техника |
| spaceport | 12 | малые и средние корабли |
| solar_generator | 12 | энергия, зависит от звезды и дистанции |
| fusion_generator | 12 | энергия из URB и UPU |
| assembly_line | 12 | URB из энергии |
| orbital_turret | 12 | оборона с орбиты, неуничтожима из космоса |
| orbital_shield | 12 | блокирует высадку |
| materializer | 12 | URB из энергии, высокий расход |
| laboratory | 12 | +1 наука/ход |

### 9.2 Наземные
| unit_id | size | Особенности |
|---|---|---|
| infantry | 21 | сквад 3–9, десантируемая |
| robot_infantry | 21 | без населения, десантируемая |
| heavy_infantry | 21 | сквад 3–9, десантируемая |
| ifv | 21 | перевозит десант |
| heavy_transport | 22 | перевозит десант |
| tank | 22 | средняя броня |
| heavy_tank | 22 | средняя броня |
| mobile_fortress | 23 | тяжёлая броня |

### 9.3 Космические
| unit_id | size | Особенности |
|---|---|---|
| fighter | 31 | эскадрилья 3–9, десантируемая |
| heavy_fighter | 31 | эскадрилья 3–9, десантируемая |
| gunboat | 32 | лёгкая броня |
| corvette | 33 | средняя броня |
| battlecruiser | 33 | возит десант |
| torpedo_cruiser | 33 | бонус по тяжёлой броне |
| shield_cruiser | 33 | усиленные щиты |
| assault_shuttle | 34 | десант |
| battleship | 34 | возит десант |
| dreadnought | 34 | тяжёлая броня |
| space_station | 34 | энергия, производство всех космических юнитов |
| constructor | 31 | груз URB, колонии, станции, спутники |
| transport | 31 | груз URB и населения |
| solar_satellite | 31 | неподвижен, энергия ближайшей колонии |

## 10. Архитектура
Эталонная структура. Переходные отклонения и задачи уборки — в `docs/DECISIONS.md`.

```
res://
├── project.godot
├── AI_CONTEXT.md
├── AI_CODING_RULES.md
├── README.md
├── docs/
│   └── DECISIONS.md
├── scenes/
│   ├── main.tscn                 # /Main + 7 нод менеджеров
│   └── main_menu.tscn            # заглушка меню (без скрипта)
├── scripts/
│   ├── core/
│   │   ├── game_constants.gd
│   │   ├── log.gd
│   │   ├── serialize.gd
│   │   ├── unit_database.gd      # autoload
│   │   ├── data/                 # шаблоны (Resource) и состояние (RefCounted)
│   │   │   ├── unit_data.gd, unit_instance.gd, queue_item.gd
│   │   │   ├── fleet_data.gd, colony_data.gd, player_state.gd, game_state.gd
│   │   │   ├── planet_data.gd, solar_system_data.gd, galaxy_state.gd
│   │   │   ├── battle_state.gd, planned_move_command.gd, planned_action_command.gd
│   │   │   └── technology_data.gd, tech_modifier.gd
│   │   ├── logic/                # калькуляторы, резолверы, генераторы
│   │   │   ├── combat_resolver.gd, squad_combat_resolver.gd, collision_resolver.gd
│   │   │   ├── economy_calculator.gd, construction_calculator.gd
│   │   │   ├── forecast_calculator.gd, resource_calculator.gd
│   │   │   ├── galaxy_generator.gd, solar_system_generator.gd
│   │   │   └── colony_builder.gd
│   │   ├── managers/             # Node-менеджеры
│   │   │   ├── game_manager.gd, turn_manager.gd, economy_manager.gd
│   │   │   ├── construction_manager.gd, fleet_manager.gd, battle_manager.gd
│   │   │   └── save_manager.gd, ai_manager.gd
│   │   └── view/
│   │       └── tactical_unit_view.gd
│   └── ui/
│       └── battle/               # программный UI боя (без .tscn)
│           ├── battle_screen.gd, battle_field_view.gd
│           └── unit_info_panel.gd, battle_ui_style.gd
├── data/
│   ├── units/{buildings,ground,space}/   # .tres шаблоны (пока пусто)
│   ├── technologies/
│   └── factions/
├── tests/
│   ├── smoke_test.gd
│   └── battle_ui_demo.gd
├── assets/{icons,ui,audio}/
└── addons/
```

Автозагрузка: `UnitDatabase`. Сейв: `user://savegame.json`.

## 11. MVP по вехам
- **M0:** шаблоны .tres, `UnitDatabase`, `GameState`, JSON save/load.
- **M1:** колония, здания, очереди, прогноз, глобальный ход, приоритеты дефицита.
- **M2:** галактика, флоты, гиперперелёты, колонизация, транспорт населения.
- **M3:** тактический бой 2×2, сквады, коллизии, орбитальные объекты, простой AI.

Старт игрока: колония (население 10, склад 50 URB, планета 500 URB), Командный центр, жилой комплекс, солнечный генератор, фабрика URB; флот: конструктор (20 URB), транспорт, эскадрилья из 3 истребителей; UPU 100. AI — аналогично.

## 12. TODO
Ремонт вне боя и в бою · энергия содержания флотов · бомбардировка колонии · влияние поясов и облаков · население как рабочая сила · дипломатия · туман войны и разведка · уровни сложности AI · баланс убыли населения · переполнение складов.
Реализация боя: `_deploy_units`, `_collect_weapon_damage` (дальность/LoS/сквады), препятствия при движении, ограничения отступления (§6.8), орбитальные объекты.
Новые решения фиксировать в `docs/DECISIONS.md`.