# Окружение и инструменты

## Машина
- Windows, диск проекта `D:`, свободно ~226 ГБ (проверить: `Get-PSDrive D`).
- PowerShell 5.1 в системе; `pwsh` (7) доступен только из инструментов агента.
- Процессорного запаса мало: графика встроенная (Intel UHD), тяжёлые текстурные паки и HD-шейдеры просаживают FPS.

## Пути

| Что | Где |
|---|---|
| Игры | `D:\Stalker\Games\{ShadowOfChernobyl_1.0006, ClearSky_1.5.10, CallOfPripyat_1.6.02}` |
| Инструменты | `D:\Stalker\Tools\STK_Unpacker`, `D:\Stalker\Tools\Modding` |
| Скачанное | `D:\Stalker\Downloads` |
| Проект | `D:\Stalker\Stalker-Lost-Century` |
| Blender + blender-xray | `D:\Stalker\Tools\Modding\Blender-5.2.6\blender-5.2.6-windows-x64\blender.exe` |
| X-Ray SDK | `D:\Stalker\Tools\Modding\SDK-Farkashed-Edition` |
| Запасной распаковщик | `D:\Фигня\sue2.exe` |

## Git и GitHub
- Git: `C:\Program Files\Git\cmd\git.exe`.
- Репозиторий: `https://github.com/Vazelinovich/Stalker-Lost-Century` (ветка `main`).
- Авторизация — Credential Manager (пользователь `Vazelinovich`). Токен достаётся через `git credential fill`; у него нет права `delete_repo`.
- Коммиты от `Vazelinovich <196895448+Vazelinovich@users.noreply.github.com>`.
- Описание репозитория через API обновлять только в UTF-8 (`curl.exe` + `--data-binary`), иначе кириллица превращается в `?????`.

## Ограничения GitHub
- Файл — до 100 МБ, репозиторий — единицы ГБ. Трилогия ~30 ГБ и коммерческая: **в репозиторий игры не выкладываем**, только текст, манифесты, скрипты.

## Инструменты моддинга
- `xrUnpacker32.exe -unpack -xdb <архив> -dir <папка>` — распаковка ЧН/ЗП; `-2947ru` — ТЧ.
- `sue2.exe` — графическая оболочка распаковки (запасной вариант).
- Blender 5.2.6 + аддон blender-xray 2.47.0 — импорт `.ogf`/`.anm`, правка моделей и HUD-положений.
- Farkashed SDK x64 — компиляция уровней; нужны `rawdata` уровней, которых у нас нет.
- Проверка синтаксиса Lua — `lua51.dll` из `SDK-Farkashed-Edition\Compiler\bin` через P/Invoke `luaL_loadfile`.

## Практические грабли (проверено на прошлой сборке)
- Файлы игры в Windows-1251 и CRLF. Править их инструментами, которые пишут UTF-8, нельзя — получаются битые файлы (был случай: `actor.ltx` превратился в 47 байт и игра падала при загрузке).
- Скопированные из архива файлы могут быть «только для чтения»: перед правкой `attrib -R <папка>\* /S /D`.
- Скрипты PowerShell сохранять с CRLF и BOM, иначе PowerShell 5.1 ломается на here-string.
- В PowerShell не делать `[regex]('p').Replace(...)` без присваивания — легко получить шаблон вместо результата.
- Console-команды `fov` в оригинальном движке 1.0006 **нет** (`! Unknown command: fov` в логе). FOV меняется только в OGSR/патченных движках.
- Логи игры смотреть в `<app_data_root>\logs\`, при вылете — `*.mdmp.log`.
