# Уровни трёх игр

Подсчёт по файлам `gamedata\levels\<имя>\level`.

## Тень Чернобыля (30)

Сюжетные: `l01_escape`, `l02_garbage`, `l03_agroprom`, `l03u_agr_underground`, `l04_darkvalley`, `l04u_labx18`, `l05_bar`, `l06_rostok`, `l07_military`, `l08_yantar`, `l08u_brainlab`, `l10_radar`, `l10u_bunker`, `l11_pripyat`, `l12_stancia`, `l12_stancia_2`, `l12u_control_monolith`, `l12u_sarcofag`.

Плюс тестовые `testers_mp_*` (agroprom, atp, bath, darkvalley, factory, lost_village, military_1, military_2, pool, railroad, rostok, workshop).

## Чистое Небо (31)

Сюжетные/локации: `escape`, `garbage`, `agroprom`, `agroprom_underground`, `darkvalley`, `yantar`, `military`, `stancia_2`, `red_forest`, `limansk`, `hospital`, `marsh`.

Плюс `mp_*` (agroprom, atp, autostation, bath, darkvalley, factory, firestation, garbage, limansk, lost_village, military_1, military_2, pool, railroad, rembasa, rostok, sport_center, training_camp, workshop).

## Зов Припяти (22)

Сюжетные: `zaton`, `jupiter`, `jupiter_underground`, `pripyat`, `labx8`.

Плюс `mp_*` (agroprom, atp, autostation, bath, darkvalley, factory, firestation, garbage, limansk, lost_village, pool, pripyat, railroad, rembasa, rostok, sport_center, workshop).

## Пересечения по смыслу

| Тема | ТЧ | ЧН | ЗП |
|---|---|---|---|
| Кордон / Escape | `l01_escape` | `escape` | — |
| Свалка / Garbage | `l02_garbage` | `garbage` | — |
| Агропром | `l03_agroprom` | `agroprom` | — |
| Тёмная долина | `l04_darkvalley` | `darkvalley` | — |
| Янтарь | `l08_yantar` | `yantar` | — |
| Военные / база | `l07_military` | `military` | — |
| Припять | `l11_pripyat` | — | `pripyat` |
| Станция / ЧАЭС | `l12_stancia*` | `stancia_2` | — |
| Подземелья | `l03u_agr_underground`, `l04u_labx18`, `l08u_brainlab`, `l10u_bunker` | `agroprom_underground` | `jupiter_underground`, `labx8` |

Уникальное: ЧН — `marsh`, `red_forest`, `limansk`, `hospital`; ЗП — `zaton`, `jupiter`, `pripyat`, `jupiter_underground`, `labx8`; ТЧ — `l05_bar`, `l06_rostok`, `l10_radar`, `l12u_control_monolith`, `l12u_sarcofag`.

## Кандидаты на первый перенос

Выбор сознательно консервативный: сначала локации, у которых меньше всего зависимостей от скриптовых систем.

1. **`zaton` (ЗП)** — крупная, но «бытовая» локация (лодки, вода, лагеря); нужны только её спавн, текстуры и логика, без выброса.
2. **`limansk` (ЧН)** — линейная, мало скриптов, хороший тест на перенос геометрии и материалов.
3. **`marsh` (ЧН)** — много воды и аномалий; проверит перенос партиклов и болотных зон.
4. **`jupiter` (ЗП)** — после того как `zaton` заработает: проверит взаимодействие с НПС и заданиями.
5. **`red_forest` (ЧН)** — отложить: нужны телепорты и скриптовые переходы.

Критерий готовности локации: грузится через `level.ltx`, не падает на загрузке сохранения, видна геометрия и текстуры, NPC/аномалии работают.
