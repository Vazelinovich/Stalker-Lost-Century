# База: Call of Chernobyl 1.5b R6 (рабочая сборка «Сталкер: Потерянный век»)

Статус: рабочая копия создана, запуск проверен, первый overlay установлен.
Дата: 2026-12-29.

## Что реально установлено

- Пользователь скачал **Call of Chernobyl 1.5b R6 Full** (`CoC_1.5_R6_full`), распаковал в `C:\Users\chelo\Downloads\CoC_1.5_R6_full` (6,15 ГБ, 76 файлов).
  Это **не 1.4.22**, как планировалось изначально, а 1.5b R6 (2017): 32-битный движок, 33 карты в `database\maps` (включая `k02_trucks_cemetery`, `l13_generators`, `l13u_warlab`, `fake_start`).
- Сделана рабочая копия: `D:\Stalker\Games\CallOfChernobyl_1.5_R6`.
- Оригинал-источник (`Downloads\CoC_1.5_R6_full`) не тронут — держим как эталон.
- Свой appdata: `D:\Stalker\Data\appdata_coc_1.5r6` (в `fsgame.ltx` рабочей копии `$app_data_root$` переписан; бэкап `D:\Stalker\Tools\backups\CoC_1.5_R6_fsgame_original.ltx`).
- С рабочей копии сняты read-only атрибуты (`attrib -R`), файлы разблокированы.
- Чистые скрипты и конфиги для исследования распакованы из архивов игры через `xrUnpacker32.exe`:
  - `D:\Stalker\Tools\research\coc_r6\configs\configs\` (3171 файл),
  - `D:\Stalker\Tools\research\coc_r6\scripts\scripts\` (320 файлов).
  Это исследовательские копии, игра их не читает.

## Проверка запуска

- Запуск: `bin\xrEngine.exe`, рабочая папка = корень копии. Окно «S.T.A.L.K.E.R.: Call of Pripyat».
- Первый запуск чистой CoC: процесс жив, создан `gamedata\configs\axr_options.ltx`.
- После overlay: меню на русском, внизу «СТАЛКЕР: Потерянный век» (скриншот в `D:\Stalker\Downloads\coc_r6_menu_check.png`).
- Лог `appdata_coc_1.5r6\logs\xray_chelo.log` остаётся 0 байт (не сбрасывается на диск до нормального выхода) — для отладки запускать с `-dbg` или иначе.

## Overlay сборки (лежит в `gamedata` рабочей копии)

Файлы overlay сохранены в репозитории: `overlay\coc_1.5R6\gamedata\...`.

| Файл | Что сделано |
|---|---|
| `configs\localization.ltx` | `language = rus` — русская локализация (в CoC есть оба языка: rus 67 файлов, eng 66). |
| `configs\plugins\quick_travel.ltx` | `enable = true` — включён встроенный модуль быстрого перемещения (проводник по смартам, только посещённые точки, проверки боя/перегруза/радиации/выброса). |
| `scripts\ui_main_menu.script` | `SKIP_FACTION_SELECTION = true` (старт без меню выбора фракции); версия в меню → «СТАЛКЕР: Потерянный век». |
| `scripts\_g.script` | `GAME_VERSION` → отметка о базе CoC 1.5b r6. |
| `configs\axr_options.ltx` | `[character_creation]`: `new_game_faction = stalker`, `new_game_faction_position = rookie_village` (Кордон, деревня новичков), имя `Strelok`, иконка `ui_inGame2_Strelok`, стартовый набор `money = 500, wpn_pm, ammo_9x18_fmj = 2, novice_outfit, device_torch, bandage = 2, medkit = 1`. |

Копия `axr_options.template.ltx` в репозитории — шаблон; сама игра перезаписывает `axr_options.ltx` при смене настроек.

## Как устроен старт новой игры в CoC 1.5b R6 (важно для дальнейшей интеграции)

- `ui_main_menu.script`: `OnButton_new_*_game()` → `ShowFactionUI()`. Если `SKIP_FACTION_SELECTION = true` → сразу `self:StartGame()`.
- `axr_main.config` = `ini_file_ex("axr_options.ltx", true)` (`axr_main.script`).
- `ui_mm_faction_select.script`:
  - `on_game_load` читает `character_creation.new_game_*` из `axr_options.ltx`: фракцию, точку старта, имя, иконку, экипировку;
  - выставляет `db.actor:set_character_community("actor_"..faction, 0, 0)`;
  - `set_profile_name("actor_"..faction)`, выдаёт деньги/предметы из `new_game_loadout`;
  - при `new_game_story_mode` выдаёт главные квесты CoC (`mar_find_doctor_task`, `turn_off_brain_scorcher`, `turn_off_brain_machine`) — **для нашей кампании это нужно отключать/заменять**;
  - `actor_on_first_update` делает `ChangeLevel(start_pos, lvid, gvid, VEC_ZERO)`.
- Точка `rookie_village` в `plugins\player_start_locations.ltx`: gvid=453, lvid=45298, x=-207.87, y=-22.54, z=-128.48.
- Список фракций жёстко в `faction_ui` (`stalker, bandit, csky, dolg, freedom, killer, army, ecolog, monolith`); в `ui_mm_faction_select.script` есть `story_factions` таблица.
- **Старт новой игры через `SKIP_FACTION_SELECTION` ещё не подтверждён в игре**: нужно проверить кликом «Новая игра» (пользователь тестирует вручную).

## Что уже есть в CoC 1.5b R6 (полезно для нашей цели)

- `scripts\fast_travel.script` + `plugins\quick_travel.ltx`: быстрые перемещения (настраивается по фракциям; список смартов).
- `plugins\`: `coc_treasure_manager.ltx`, `encyclopedia.ltx`, `itms_manager.ltx`, `news_tips_icons.ltx`, `nimble_orders.ltx`, `pda_map_spots.ltx`, `player_loadouts.ltx`, `player_portraits.ltx`, `player_start_locations.ltx`, `quick_travel.ltx`, `radio_music.ltx`, `sleep_deprivation.ltx`, `spawner_blacklist.ltx`.
- Механики CoC 1.5b R6 (по changelog): A-Life на 32 уровня, выбросы/psi-штормы, артефакты, сон, голод (опция `sleep_deprived`), апгрейды, случайные задания, война группировок (в 1.5 R6 есть `warfare_presets`), костры, компаньоны.
- Карта: `game_maps_single.ltx` — единая раскладка на 1024×2634, `ui_global_map`; список `[level_maps_single]` содержит все 32 уровня, включая `l13_generators`, `k01_darkscape`, `k02_trucks_cemetery`, `l09_deadcity`.
- В архиве `database\configs` есть `text\rus` (русская локализация CoC).

## Важные заметки на будущее

- Наша задача — не CoC-свободная игра, а кампания вокруг Меченого по ТЧ. Поэтому от CoC берём мир, локации, механики, но сюжетную логику (story mode, старт, швы) придётся заменять своей.
- CoC 1.5b R6 — 32-битная сборка (x86 dll в `bin`). OGSR x64 как альтернатива остаётся в стороне: решение о движке отложено до сравнения, но фактическая база сейчас — CoC 1.5b R6.
- Старая OGSR-копия `D:\Stalker\Games\CallOfPripyat_OGSR_3.615` оставлена как есть (по просьбе пользователя).
- Настройки графики по умолчанию: средне-низкий, ванильно (пока не выставлялись — CoC создаст `axr_options.ltx` / `user.ltx` при запуске; `appdata_coc_1.5r6` пока без `user.ltx`).

## Что сделано дополнительно (следом, 2026-12-29)

- Конфиги (3171 файл) и скрипты (320 файлов) CoC 1.5b R6 разложены из исследовательской распаковки в рабочую копию `gamedata\configs` и `gamedata\scripts` — теперь их можно править напрямую. Overlay-файлы при этом не перезаписывались (`localization`, `quick_travel`, `ui_main_menu` остались с нашими правками; `axr_options.ltx` CoC нормализовала по пробелам, значения сохранились).
- Распакован уровень `l01_escape` (Кордон) из `database\maps\l01_escape.db` в `gamedata\levels\l01_escape` (89 файлов, ~203 МБ). При распаковке `xrUnpacker32` создаёт вложенную `levels\l01_escape` — файлы подняты наверх, лишняя папка удалена. `level.ltx`: `texture = map\map_escape`, `bound_rect = -335.0,-630.0,415.0,870.0`.
- Добавлен скрипт `tools\unpack_coc_level.ps1` (распаковка уровня с разворачиванием вложенной папки) и `tools\install_coc_overlay.ps1` (идемпотентная установка overlay с бэкапами `coc_overlay_*`).
- Игра запущена с этими файлами: процесс отвечает, окно «S.T.A.L.K.E.R.: Call of Pripyat». Лог пока 0 байт — движок CoC не сбрасывает его на диск до нормального выхода; для отладки запускать с `-dbg`.
- Остальные 32 уровня из `database\maps` пока не распакованы: их можно добавить тем же `unpack_coc_level.ps1` по мере надобности (в рабочей копии остаётся `database\maps\*.db` для всех).

## Проверено в игре: новая игра стартует на Кордоне

- В overlay `ui_main_menu.script` добавлен тестовый автозапуск по флагу командной строки `-autostart` (через 45 кадров меню вызывает `OnButton_new_novice_game()`). Он нужен только для автоматической проверки; при обычном запуске без флага не срабатывает.
- Запуск: `bin\xrEngine.exe -autostart` в рабочей копии. Через ~20 секунд игра дошла до загрузочного экрана Кордона с надписью «Нажмите любую клавишу для перехода к игре» (скриншот `D:\Stalker\Downloads\coc_r6_ingame_check.png`), загрузила уровень `l01_escape` (распакован в `gamedata\levels`) и записала автосохранение в `D:\Stalker\Data\appdata_coc_1.5r6\savedgames\` (`chelo - autosave.scop` 1 382 621 байт + `.scoc`). Процесс отвечал, ~1.3 ГБ памяти.
- Это подтверждает: старт новой игры без выбора фракции работает, стартовая точка `rookie_village` (Кордон) достижима, `axr_options.ltx` с настройками персонажа читается.
- Прочие 32 уровня не распаковывались в gamedata — игра использует их из `database\maps\*.db`.

## Повторный запуск после теста пользователя (13:00)

- Пользователь заходил в игру (автосейв 12:46, `axr_options.ltx` сохранён 12:47).
- **Найдено:** CoC после применения `new_game_*` из `axr_options.ltx` очищает их (в файле после запуска в `[character_creation]` пустые значения `new_game_faction`, `new_game_faction_position`, `new_game_loadout`, `new_game_character_name`, `new_game_character_icon`, `new_game_story_mode`). Значит, полагаться на статический `axr_options.ltx` нельзя.
- **Исправлено:** в overlay `gamedata\scripts\ui_main_menu.script` добавлена `lc_preset_character_creation()`. При `SKIP_FACTION_SELECTION = true` перед `self:StartGame()` она заново пишет пресет (`character_creation`: `stalker`, `rookie_village`, `Strelok`, `ui_inGame2_Strelok`, loadout) через `axr_main.config:w_value(...)` и `save()`.
- **Проверено:** запуск `bin\xrEngine.exe -autostart` снова дошёл до загрузочного экрана Кордона, автосейв обновлён 13:02, после старта `character_creation` снова очищен (пресет применялся).
- Копия обновлённого `ui_main_menu.script` лежит в `overlay\coc_1.5R6\gamedata\scripts\`.

## Все уровни CoC 1.5b R6 распакованы в рабочую gamedata

- Через `tools\unpack_coc_levels_all.ps1` распакованы все 33 архива из `database\maps\*.db`: `l01_escape` (уже был) + 32 остальных, включая `k00_marsh`, `k01_darkscape`, `k02_trucks_cemetery`, `l09_deadcity`, `l10_limansk`, `l10_red_forest`, `l11_hospital`, `l13_generators`, `l13u_warlab`, `fake_start`.
- Итог: в `gamedata\levels` 33 папки, у всех есть файл `level`; всего в `gamedata` 5525 файлов, 4.64 ГБ. Ошибок распаковки нет, время ~35 с.
- Вложенные папки `levels\<name>` от `xrUnpacker32` разворачиваются скриптом автоматически.
- Скрипт можно запускать повторно: уже распакованные уровни (с файлом `level`) пропускаются.

## Как CoC 1.5b R6 выдаёт главный сюжет (важно для кампании Меченого)

- Выдача главных квестов CoC («Найти Доктора», «Выключить выжигатель», «Выключить Miracle Machine») — в `scripts\ui_mm_faction_select.script`, функция `on_game_load` (строки ~96-116). Читается `config:r_value("character_creation","new_game_story_mode",1)` из `axr_options.ltx`.
- Условие выдачи: `new_game_story_mode == true and story_factions[faction] and not has_alife_info("story_mode_disabled")`.
  - Тогда выдаёт `mar_find_doctor_task`, `turn_off_brain_scorcher`, `turn_off_brain_machine`.
  - Иначе (в т.ч. когда мы пропускаем фракционное меню и `new_game_story_mode` не записан) ставит `story_mode_disabled` и выключает Miracle Machine (`yan_labx16_switcher_*_off`), Brain Scorcher (`bar_deactivate_radar_done`), Generators (`warlab_deactivate_generators_done`).
- `ini_file_ex:r_value(s,k,typ,def)` (`_g.script:1692`): при `typ=1` возвращает булево/строку, при отсутствии ключа — `def`. Отсутствующий `new_game_story_mode` = falsy → ветка свободной игры.
- Сюжетные задачи (`storyline = true`) лежат в `configs\misc\tm_*.ltx` (marsh, radar, sarcofag, warlab, yantar) и в `main_1..7_search_*` (поиск документов по лабораториям X-18/X-16/X-8/X-10, монолит-контроль, код варлаба).
- Для кампании Меченого нужно: (1) НЕ ставить `story_mode_disabled`, а выдавать свои задачи ТЧ; (2) держать Brain Scorcher / Miracle Machine / Generators включёнными до нужной главы; (3) заменить/адаптировать `mar_find_doctor_task` и `turn_off_*` цепочку своей (ТЧ: Сидорович → поиск Стрелка → X-18/X-16 → выключение выжигателя → Припять → ЧАЭС; вставка ЗП до Радара; после Припяти — Рыжий лес/Лиманск/Госпиталь/ЧАЭС ЧН).

## Карта КПК CoC (уже готова как каркас)

- `configs\game_maps_single.ltx`: `[level_maps_single]` содержит все 33 уровня; `[global_map]` bound_rect 0,0,1024,2634, `ui\ui_global_map`.
- `configs\plugins\pda_map_spots.ltx`: «важные области» (аномалии и ключевые места) с русскими подписями `st_*` — переключаются кнопкой «Important areas».
- Тайники CoC: `scripts\coc_treasure_manager.script` + `plugins\coc_treasure_manager.ltx` (маркер/наводка); рядом `plugins\nimble_orders.ltx` (заказ у Шустрого).
- Все 33 уровня распакованы в `gamedata\levels` — карту можно дополнять нашими точками, не трогая `database\maps`.
