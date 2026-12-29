# Сюжет ТЧ — инвентаризация для переноса в CoC

Источник: `D:\Stalker\Games\ShadowOfChernobyl_1.0006\gamedata\config\`.
Цель: составить карту главной кампании Меченого, чтобы перенести её как единую линию поверх CoC 1.5b R6 (вместо story mode CoC).

## Как устроен сюжет ТЧ

- Задачи: `gameplay\tasks_*.xml` (по локациям), каждая `<game_task id=...>` с title/objective/icon.
- Список выдачи: `misc\task_manager.ltx` → секции `[id]` с `type = storyline` (главная линия) или `type = secondary` (побочные). В `[list]` — все генерируемые/сюжетные id.
- Infoportions: `gameplay\info_*.xml` (по локациям) — условия/флаги квестов.
- Диалоги: `gameplay\dialogs_*.xml` (по локациям), русские строки в `text\rus\stable_dialogs_*.xml`, названия задач — `text\rus\stable_tasks_*.xml`.
- Story IDs (нумерация level+actor): `config\game_story_ids.ltx` — привязка объектов/спавна к сюжетным id (Escape 0-99, Garbage 100-199, Agroprom 300-399, DarkValley 400-499, Bar/Rostok 500-699, Military 700-799, Pripyat 800-899, Yantar 900-999, Radar 1000-1099, AES 1100-1199, DeadCity 1200-1299, Sarcofag/Monolith 1300-1399, Warlab 1400-1499).
- Infoportion-статьи (`info_stories.xml`): `stalker_story_1..N` — история в КПК.

## Главная цепочка ТЧ (каркас, по задачам/локациям)

1. **Кордон (Escape):** `storyline_eliminate_gunslinger`, `tutorial_find_artefact`, `esc_help_wounded_from_raid`, `esc_blockpost_case_to_trader`, `esc_dinamit_to_volk`, `esc_defend_lager`, `doctor_meet`. Стартовая задача — от Сидоровича.
2. **Свалка (Garbage):** `garbage_meet_stalker`, `gar_kill_boars`, `gar_help_dymon`, `gar_car_graveyard_quest`.
3. **Агропром (Agroprom):** `agroprom_get_military_documents`, `agr_meet_krot_band`, `agroprom_find_gunslinger_cache`, `agroprom_find_stalker_phantom`, `agr_help_stalkers`, `agr_help_krot`, `agr_find_ghost`.
4. **Тёмная долина (Dark Valley):** `val_come_to_trader`, `val_prisoner_help`, `val_captive_help`, `bar_darklab_documents` (+`_2`), `dar_codedoor_1/2` — X-18.
5. **Бар/Росток (Bar):** `bar_resque_information` (+`_2`), `bar_x16_documents`, `bar_radar_deactivate`, побочные (`bar_dolg_*`, `bar_hunter_rifle`, `bar_crazy_veterans_quest`).
6. **Янтарь (Yantar):** `yan_kill_brain_task` (+`_2`), `yan_find_scientist*`, `yan_find_ghost_task`, `yan_provodnik_task`, `yan_scientist_return_task` — X-16.
7. **Военные склады (Military):** `mil_*` — в основном побочные/свобода, `mil_kill_lukash` и т.п.
8. **Радар (Radar):** `rad_get_to_aes`, `pripyat_task_1`.
9. **Припять (Pripyat):** сюжетные инфопорции/цели в `info_l11pripyat.xml`.
10. **ЧАЭС/Саркофаг:** `sar_monolith`, `sar_secret_lab`, `sar_monolith_destroy`, `sar_warlab` (финал).

## Финал ТЧ (по `tasks_sarcofag.xml`)

- `sar_monolith` — дойти до Монолита; `sar_secret_lab` — секретная лаборатория; `sar_monolith_destroy` — уничтожить Монолит (истинный финал C-Consciousness); `sar_warlab` — варлаб.
- Остальные концовки (Исполнитель желаний и т.д.) реализованы в `info_l12u_sarcofag.xml`/`dialogs_aes.xml`, не отдельными задачами.

## Что переносить в CoC (план)

1. **Мир/локации уже есть** в CoC (все 33 уровня распакованы). ТЧ-локации называются `l01_escape`, `l02_garbage`, `l03_agroprom`, `l04_darkvalley`, `l05_bar`, `l06_rostok`, `l07_military`, `l08_yantar`, `l10_radar`, `l11_pripyat`, `l12_stancia*`, `l12u_sarcofag`, `l12u_control_monolith`, подземелья `l03u_agr_underground`, `l04u_labx18`, `l08u_brainlab`, `l10u_bunker`.
2. **Сюжет ТЧ** — как наша цепочка задач поверх CoC. Заменяем story mode CoC (`mar_find_doctor_task`, `turn_off_brain_scorcher`, `turn_off_brain_machine`) на: Сидорович → поиск Стрелка → X-18 → X-16 → выключение выжигателя → Припять → ЧАЭС. Вставка ЗП (через Бар, до Радара), после Припяти — ЧН-блок (Рыжий лес → Лиманск → Госпиталь → ЧАЭС ЧН).
3. **NPC ТЧ** (Сидорович, Волк, Фанат, Бармен, учёные Янтаря, Стрелок) — в CoC уже есть многие; сверить имена/секции.
4. **Предметы/квест-документы ТЧ** (`main_story_*` в CoC отсутствуют) — переносить по мере построения цепочки.

## Дальнейшие шаги (не сделано)

- [ ] Сопоставить имена NPC ТЧ ↔ CoC (`character_desc_escape.xml` vs `character_desc_escape.xml` CoC).
- [ ] Перенести/адаптировать `tasks_escape.xml` и `info_escape.xml` ТЧ как стартовую главу.
- [ ] Заменить `story_mode_disabled` на выдачу задач ТЧ (в overlay `ui_mm_faction_select.script` или отдельном сценарии).
- [ ] Проверить вертикальный срез: «Сидорович → задание → выполнение → награда → сейв/загрузка».

## Сопоставление NPC Кордона: ТЧ ↔ CoC 1.5b R6

CoC переименовал NPC Кордона на «2.12» (поселение), а не скопировал ТЧ-имена:

| ТЧ (`character_desc_escape.xml`) | CoC 1.5b R6 (`character_desc_escape.xml`) |
|---|---|
| `escape_trader` (Сидорович) | `esc_2_12_stalker_trader` |
| `esc_shustryi` (Шустрый) | `esc_2_12_stalker_nimble` |
| `esc_wolf` (Волк) | `esc_2_12_stalker_wolf` |
| `esc_fanat` (Фанат) | `esc_2_12_stalker_fanat` |
| — | `esc_smart_terrain_5_7_loner_mechanic_stalker` (механик, нового нет в ТЧ) |

ТЧ-имена `escape_trader`/`esc_wolf`/`esc_fanat`/`esc_shustryi` в CoC отсутствуют как id. Значит, перенос квестов ТЧ требует либо (а) ссылаться на CoC-имена NPC, либо (б) добавить ТЧ-профили как доп. NPC. Проще (а): использовать CoC-персонажей, привязав к ним сюжетные диалоги/задачи ТЧ.

Прочие ТЧ-NPC Кордона (раненый `esc_tutorial_wounded`, проводник `esc_provodnik`, военные на блокпосте) в CoC-списке нет — их роль покрыта механиками CoC (проводник = fast_travel) или переносится отдельно.
