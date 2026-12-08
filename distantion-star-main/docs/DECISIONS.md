# Решения
## 2026-12-07 · Тактический UI
- Поле 24×24 мировых единиц, зоны расстановки 4 ед. (MVP, баланс не проверен).
- Интерфейс боя строится программно (BattleScreen), .tscn не используется; экран — оверлей /Main.
- Выбранный юнит (selected_unit_id) — UI-состояние, в сейв не входит.
- Приказ движения вне дальности хода отклоняется целиком (MVP вместо обрезки траектории).
- Экран боя открывается через GameManager.open_battle(battle_id), local_player_id пока = атакующий.

## 2026-12-08 · Структура
- Все скрипты консолидированы в scripts/core/{data,logic,managers,view}; боевой UI — scripts/ui/battle.
- main.tscn ext_resource обновлены на res://scripts/core/managers/*.gd.
- UI-сироты (main_menu/galaxy_map/colony_panel) удалены до перестройки сцен.
- Оптимизация промтов README, AI_CONTEXT, AI_CODING_RULES