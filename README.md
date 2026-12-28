# S.T.A.L.K.E.R. Trilogy — подготовка к объединению трёх игр

Проект-каркас для будущего объединения **Тени Чернобыля**, **Чистого Неба** и **Зова Припяти** в одну игру.

## Состояние игр

Все три игры установлены локально, обновлены последними официальными патчами и распакованы (gamedata извлечена из .db-архивов):

| Игра | Версия | Файлов в gamedata | Размер gamedata |
|---|---|---|---|
| Тень Чернобыля | 1.0006 | 25 684 | 5,73 ГБ |
| Чистое Небо | 1.5.10 | 26 086 | 4,80 ГБ |
| Зов Припяти | 1.6.02 | 36 922 | 4,69 ГБ |

Подробности — в `manifests/soh.json`, `manifests/cs.json`, `manifests/cop.json`.

## Структура локального хранилища (D:\Stalker)

```
Stalker\
  Games\
    ShadowOfChernobyl_1.0006\   # ТЧ 1.0006 (gamedata распакована)
    ClearSky_1.5.10\            # ЧН 1.5.10 (gamedata распакована)
    CallOfPripyat_1.6.02\       # ЗП 1.6.02 (gamedata распакована)
  Tools\
    STK_Unpacker\               # распаковщик .db (xrUnpacker32.exe)
    unpack_all.ps1              # пакетный распаковщик gamedata для всех трёх игр
  Downloads\
```

## Инструменты моддинга

- `Tools\Modding\Blender-5.2.6` — Blender с аддоном blender-xray (импорт OGF/ANM/уровней)
- `Tools\Modding\SDK-Farkashed-Edition` — X-Ray SDK (Launcher.exe, компилятор уровней)

## Инструменты

`tools/unpack_all.ps1` — пакетная распаковка всех `.db`-архивов игры в `gamedata`.
Автоматически находит архивы, сам определяет формат (`-xdb` для ЧН/ЗП, `-2947ru` для ТЧ), патчи применяет последними.

```powershell
powershell -ExecutionPolicy Bypass -File tools\unpack_all.ps1 -GamePath D:\Stalker\Games\ClearSky_1.5.10
```

Нужен `xrUnpacker32.exe` из STK_Unpacker (https://github.com/Rammaken/STK_Unpacker/releases).

## Важно

Файлы игр (gamedata, resources, .db-архивы) в репозиторий не входят — это данные коммерческих игр GSC Game World
объёмом около 30 ГБ; GitHub не принимает такие объёмы. В репозитории хранятся только описание, манифесты и скрипты.

## План

1. Изучение различий конфигов и скриптов трёх игр.
2. Структура единой игры: движок (OGSR x64), общие и уникальные конфиги, адаптеры локаций.
3. Перенос контента ЧН и ЗП в ТЧ.