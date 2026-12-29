# Карта локаций трилогии

Список снят с локальных распакованных папок: каталог считается сюжетной локацией, если в нём есть файл `level` и имя не начинается с `mp_`/`testers_mp_`. Счётчик «все level folders» ниже включает сетевые тестовые карты; сюжетные локации — отдельной колонкой.

## Схема мира (не в масштабе)

```text
                         [Янтарь / X-16]
                                |
[Кордон] — [Свалка] — [Агропром] — [Бар / Росток] — [Армейские склады]
    |           |            |            |                 |
    |       [Тёмная долина] [Подземелье] [Радар] ———— [Припять]
    |                                           \             |
    +——— ЧН: [Болота] — [Красный лес] — [Лиманск] — [Госпиталь] — [ЧАЭС]
                                                              
                         ЗП: [Затон] — [Юпитер] — [Припять] — [Лаборатория X-8]
```

Это только ориентировочная схема по связям/смыслу названий. Геометрия и реальные переходы проверяются по `level_changer`, `game_levels.ltx` и графам; схема не означает, что все уровни можно соединить без адаптации.

## Тень Чернобыля (18 сюжетных уровней; 30 папок с MP)

```text
l01_escape
l02_garbage
l03_agroprom
l03u_agr_underground
l04_darkvalley
l04u_labx18
l05_bar
l06_rostok
l07_military
l08_yantar
l08u_brainlab
l10_radar
l10u_bunker
l11_pripyat
l12_stancia
l12_stancia_2
l12u_control_monolith
l12u_sarcofag
```

Сетевые тестовые папки: `testers_mp_agroprom`, `testers_mp_atp`, `testers_mp_bath`, `testers_mp_darkvalley`, `testers_mp_factory`, `testers_mp_lost_village`, `testers_mp_military_1`, `testers_mp_military_2`, `testers_mp_pool`, `testers_mp_railroad`, `testers_mp_rostok`, `testers_mp_workshop`.

## Чистое Небо (12 сюжетных уровней; 31 папка с MP)

```text
escape
garbage
agroprom
agroprom_underground
darkvalley
yantar
military
stancia_2
red_forest
limansk
hospital
marsh
```

MP-папки: `mp_agroprom`, `mp_atp`, `mp_autostation`, `mp_bath`, `mp_darkvalley`, `mp_factory`, `mp_firestation`, `mp_garbage`, `mp_limansk`, `mp_lost_village`, `mp_military_1`, `mp_military_2`, `mp_pool`, `mp_railroad`, `mp_rembasa`, `mp_rostok`, `mp_sport_center`, `mp_training_camp`, `mp_workshop`.

## Зов Припяти (5 сюжетных уровней; 22 папки с MP)

```text
zaton
jupiter
jupiter_underground
pripyat
labx8
```

MP-папки: `mp_agroprom`, `mp_atp`, `mp_autostation`, `mp_bath`, `mp_darkvalley`, `mp_factory`, `mp_firestation`, `mp_garbage`, `mp_limansk`, `mp_lost_village`, `mp_pool`, `mp_pripyat`, `mp_railroad`, `mp_rembasa`, `mp_rostok`, `mp_sport_center`, `mp_workshop`.

## Пересечения по смыслу

| Тема | ТЧ | ЧН | ЗП |
|---|---|---|---|
| Кордон / Escape | `l01_escape` | `escape` | — |
| Свалка / Garbage | `l02_garbage` | `garbage` | — |
| Агропром | `l03_agroprom` | `agroprom` | — |
| Тёмная долина | `l04_darkvalley` | `darkvalley` | — |
| Янтарь | `l08_yantar` | `yantar` | — |
| Военные | `l07_military` | `military` | — |
| Припять | `l11_pripyat` | — | `pripyat` |
| Станция / ЧАЭС | `l12_stancia*` | `stancia_2` | — |
| Подземелья | `l03u_agr_underground`, `l04u_labx18`, `l08u_brainlab`, `l10u_bunker`, `l12u_*` | `agroprom_underground` | `jupiter_underground`, `labx8` |
| Только ЧН | — | `marsh`, `red_forest`, `limansk`, `hospital` | — |
| Только ЗП | — | — | `zaton`, `jupiter` |
| Только ТЧ (среди крупных сюжетных) | `l05_bar`, `l06_rostok`, `l10_radar` | — | — |

## Проверка переносимости в OGSR CoP

- `game_levels.ltx` в OGSR CoP уже содержит имена `escape`, `garbage`, `agroprom`, `darkvalley`, `military`, `yantar`, `marsh`, `limansk`, `red_forest`, `hospital`, `stancia_2`. На диске в OGSR из сюжетных уровней ЗП пока только `zaton`, `jupiter`, `jupiter_underground`, `pripyat`, `labx8`.
- Бинарный `level` у ЧН и ЗП имеет одинаковый magic/version в заголовке: `01 00 00 00 04 00 00 00 0E 00 02 00 ...`; у ТЧ отличается: `... 0E 00 01 00 ...`. Значит, **ЧН — более разумный первый порт**, ТЧ потенциально потребует конвертации/пересборки.
- Первый тест: папка ЧН `escape` скопирована в тестовую сборку как `gamedata\levels\escape` (106 файлов, ~199,6 MB); файл `level` совпал по SHA-256 с источником. Переключение уровня пока не проверено.
- Карта уровня — не только geometry: нужны level assets, `level.spawn`, текстуры/материалы, named level в `game_levels.ltx`, подходящий `level.graph` и совместимый global `game.graph`; NPC/симуляция, переходы и задания требуют отдельной адаптации.
- В нашей распакованной CoP-копии нет открытого `game.graph`, в ЧН также не найдено открытых `.graph`; оригинальные архивы уровней — пакетированные/зашифрованные, 7-Zip их как обычный архив не читает. У SDK `rawdata\levels` пуст.

## Очерёдность переноса

1. **`escape` из ЧН** — уже скопирован, проверить фактическую загрузку в игре/тестовом профиле.
2. **Остальные 11 локаций ЧН** — копировать только после проверки графов, регистрации и недостающих ресурсов; `marsh`, `limansk`, `red_forest`, `hospital` особенно важны как уникальные.
3. **ЗП** — база уже содержит 5 сюжетных уровней; отдельно подключать отсутствующие дополнительные/MP карты только если они нужны кампании.
4. **ТЧ** — после решения по преобразованию бинарного формата и построению graph-данных; не просто переименовывать `l01_escape` в `escape`.

Критерий готовности уровня: старт через тестовую загрузку, видимая геометрия, работа коллизий/AI, карта и текстуры, отсутствие критических ошибок, корректное сохранение/загрузка и переход на соседний уровень.
