# Cosmic Strategy (Distantion Star)

Глобальная 2D пошаговая космическая стратегия с тактическими боями. Godot 4.4+.

## Запуск
1. Открыть `project.godot` в Godot 4.4 или новее.
2. Главная сцена — `scenes/main_menu.tscn` (пока заглушка). Ноды менеджеров — `scenes/main.tscn`.
3. Проверка тактического боя: `godot -s tests/battle_ui_demo.gd` (в CI: `--headless`).
4. Smoke-тест: `godot --headless -s tests/smoke_test.gd`.

Сейвы: `user://savegame.json`.

## Документация
- `AI_CONTEXT.md` — игровые правила, модель данных, порядок хода и боя.
- `AI_CODING_RULES.md` — стиль, сериализация, правила генерации кода.
- `docs/DECISIONS.md` — принятые решения и открытые вопросы.

## Структура
| Папка | Содержимое |
|---|---|
| `scripts/core/` | game_constants, unit_database (autoload), log, serialize |
| `scripts/core/data/` | классы данных и шаблоны (RefCounted / Resource) |
| `scripts/core/logic/` | калькуляторы, резолверы, генераторы |
| `scripts/core/managers/` | Node-менеджеры: game, turn, economy, construction, fleet, battle, save, ai |
| `scripts/core/view/` | tactical_unit_view |
| `scripts/ui/battle/` | программный UI тактического боя |
| `data/` | шаблоны .tres: units/{buildings,ground,space}, technologies, factions |
| `scenes/` | main.tscn, main_menu.tscn |
| `tests/` | smoke_test, battle_ui_demo |
| `docs/` | DECISIONS.md |
| `assets/` | icons, ui, audio |