# Игры: состояние и распаковка

Все три игры установлены, пропатчены и распакованы в `D:\Stalker\Games\`.

| Игра | Папка | Версия | Патчи | gamedata |
|---|---|---|---|---|
| Тень Чернобыля | `ShadowOfChernobyl_1.0006` | 1.0006 | финальный | 25 684 файла, 5,73 ГБ |
| Чистое Небо | `ClearSky_1.5.10` | 1.5.10 | 1.5.03 → 1.5.10 | 26 086 файлов, 4,80 ГБ |
| Зов Припяти | `CallOfPripyat_1.6.02` | 1.6.02 | 1.6.01, 1.6.02 + noDVD | 36 922 файла, 4,69 ГБ |

Полный размер папок (с `bin`, `resources`): ТЧ ≈ 12,16 ГБ, ЧН ≈ 10,75 ГБ, ЗП ≈ 9,91 ГБ.

## Структура gamedata

ТЧ: `ai anims config levels meshes scripts shaders sounds spawns textures` — обрати внимание: **`config`**, не `configs`.
ЧН и ЗП: `ai anims configs levels meshes scripts shaders sounds spawns textures`.

| Метрика | ТЧ | ЧН | ЗП |
|---|---|---|---|
| Файлов конфигов | 899 | 1 931 | 1 659 |
| `weapons\w_*.ltx` | 40 | 43 | 44 |
| `creatures\*.ltx` | 35 | 44 | 31 |
| Скриптов `.script` | 440 | 361 | 273 |
| Файлов текстур | 5 095 | 5 409 | 6 275 |
| Уровней (`levels\*\level`) | 30 | 31 | 22 |

## Запуск

Запускать **из корня игры**, не из `bin`. Иначе Windows выдаёт ошибки «Не удаётся продолжить выполнение кода… xrCore.dll / xrNetServer.dll / xrAPI.dll / xrSound.dll» и `Cannot open file fsgame.ltx`.

```
cd /d D:\Stalker\Games\CallOfPripyat_1.6.02
start "" bin\xrEngine.exe
```

## Распаковка `.db`

`tools/unpack_all.ps1` сам находит все архивы в папке игры и раскладывает их в `gamedata`:

```
powershell -ExecutionPolicy Bypass -File D:\Stalker\Stalker-Lost-Century\tools\unpack_all.ps1
```

или без диалога:

```
powershell -ExecutionPolicy Bypass -File ...\unpack_all.ps1 -GamePath "D:\Stalker\Games\ClearSky_1.5.10"
```

Что важно знать:
- формат ЧН/ЗП — `xdb`, ТЧ — `2947ru` (определяется автоматически);
- патчи (`patches\`) распаковываются последними;
- ядро `xrUnpacker32.exe` умеет принимать список файлов, но оболочки STK_Unpacker/sue2 передают по одному — поэтому ЧН ими «не распаковывался»;
- запуск через `Start-Process` с перенаправлением stderr в файл: в PowerShell 5.1 вывод нативного exe в stderr ломает `try/catch` и всё помечается ERROR;
- запасной путь — `D:\Фигня\sue2.exe` (положить архивы в папку, «Найти архив» → выбрать папку → «Распаковать все архивы»).

## Сохранения

Путь задаётся в `fsgame.ltx` переменной `$app_data_root$`. Для каждой сборки лучше отдельная папка в `D:\Stalker\Data\`, иначе конфликтуют `user.ltx` и профили.
