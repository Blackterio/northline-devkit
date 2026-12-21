# Первый аддон Northline

[На главную](../README.md) · [Проекты](../Controllers/README.md) · [Устройство префаба](NLWDrive.md) · [Игрокам](Players.md)

## Quick start

1. Subscribe to [Northline Vehicles](https://steamcommunity.com/sharedfiles/filedetails/?id=3856802766). Extract this repository outside the game's add-ons directory. Copy one **whole folder** from [Controllers](../Controllers/README.md) or the [vehicle catalog](Vehicle-Catalog.md) to a separate working directory.
2. Open that project's `.sbproj` in the s&box editor. Edit the prefab as JSON. For [Car](../Controllers/Car/) try changing `TankCapacity` from 72 to 90. Keep the vehicle links, component names and 64-bit masks intact. If the editor cannot resolve the base types, avoid saving the prefab from the Inspector.
3. Test the item alongside Northline in Sandbox. Open **Q → Northline**. Check handling, seats, exits and equipment. See [car fitting](Vehicle-Setup.md) and [other vehicles](Other-Vehicles.md).
4. Before release, give your copy a unique project ID, paths, asset GUIDs, preset name and icon. Update `Resources` and the registration. Create your own Steam item. Add Northline Vehicles **3856802766** under **Required Items**, then verify both subscriptions on a clean client. Preserve your own Workshop ID and GUIDs on updates.

## Первая машина без сборщика

Нужны редактор s&box, текстовый редактор и [Northline Vehicles](https://steamcommunity.com/sharedfiles/filedetails/?id=3856802766). Java, Node.js и npm не нужны. Распакуйте [ZIP](https://github.com/dispersivia-oss/northline-devkit/archive/refs/heads/main.zip) отдельно от папки аддонов. Скопируйте [Controllers/Car](../Controllers/Car/) целиком в новую рабочую папку. Для другого транспорта выберите [свой тип](../Controllers/README.md) или [модель](Vehicle-Catalog.md).

В `Car` уже есть проект, регистрация, префаб, тестовая иконка и метаданные. Все примеры используют один контроллер `NLWDrive` из Northline. Каждый подтип получает нужные точки посадки, коллизии и привязки деталей из префаба. Никаких дополнительных скриптов устанавливать не нужно.

| Открыть | Что поменять для первой проверки |
|---|---|
| [nlw_studio__aster64.sbproj](../Controllers/Car/nlw_studio__aster64.sbproj) | Откройте проект в s&box. Оставьте тип `addon` и родителя `facepunch.sandbox`. |
| [aster64.sent](../Controllers/Car/Assets/registrations/nlw_addons/studio/aster64.sent) | Задайте собственные `Title` и `Description`. Оставьте исходный `Category`. |
| [aster64.prefab](../Controllers/Car/Assets/vehicles/nlw_addons/studio/aster64.prefab) | Найдите `"__type": "NLWDrive"`, затем `Handling` и `TankCapacity`. Поменяйте 72 на 90. В `NorthlineService.CarTitle` повторите название из `.sent`. |

Редактируйте JSON в UTF-8 без комментариев и запятых после последнего элемента. Используйте точку для дробей. Сохраняйте большие целые числа масок без округления. Проект дополнения не содержит самостоятельной сцены. Если типы или модели из подписки в отдельном редакторе недоступны, не сохраняйте префаб с пропавшими компонентами. Редактируйте файл как текст.

Для проверки поведения запустите Sandbox с включённым Northline и своим дополнением. Если локальный проект недоступен в списке аддонов, используйте собственный тестовый предмет с ограниченной видимостью и обе подписки. Создайте **новую** машину в **Q → Northline** или **Q → Сущности → Транспорт**, сядьте через **E** и проверьте бак, поездку, камеры и выход. Для прицепа проверьте сцепку с подходящим тягачом.

## Свой идентификатор

Пример переименования `studio__aster64` в `orion__comet`. Выполняйте это **до первой публикации**, в копии проекта при закрытом редакторе. Сначала сохраните резервную копию. Для проектов из каталога исходный префикс — `sample`.

| Где | Было | Стало |
|---|---|---|
| Имя файла проекта и его поле `Ident` без расширения | `nlw_studio__aster64` | `nlw_orion__comet` |
| Путь под `Assets/registrations/` | `nlw_addons/studio/aster64.sent` | `nlw_addons/orion/comet.sent` |
| Пути под `Assets/vehicles/` | `nlw_addons/studio/aster64.prefab` и `.png` | `nlw_addons/orion/comet.prefab` и `.png` |
| `RootObject.Name` и, если есть, `NorthlineService.PresetModel` | `studio__aster64` | `orion__comet` |
| Собственные модели под `Assets/` | Папки может ещё не быть | `models/nlw_addons/orion/comet/` |

- В `.sbproj` измените `Title` и все вхождения `nlw_addons/studio/aster64` в `Resources`. Повторите замену в `Prefab` и `LocalIcon` регистрации и в путях **своих** ресурсов в префабе. Ссылки на общие файлы `models/nlw_catalog/` и `sounds/nlw/` оставляйте до замены соответствующей детали.
- Выберите для автора и модели по 3–20 строчных латинских букв, цифр или одиночных подчёркиваний. Начинайте с буквы. Два подчёркивания разделяют автора и модель. Название в меню задаётся отдельно. Замените демонстрационную PNG-иконку своей.
- Для нового предмета выдайте каждой из трёх копий ресурсов собственный GUID. Переименуйте парные `.meta` вместе с файлами и замените в каждом `guid` отдельным новым UUID. В Windows его можно получить встроенной командой PowerShell `New-Guid`. Повторите три раза. Внутренние ссылки `__guid`, `go` и `component_id` в префабе оставьте согласованными. Для следующей версии своего предмета сохраняйте метаданные.
- Добавьте модели, материалы и звуки в свои папки. В `Resources` перечислите файлы, которые используются по строковому пути, включая PNG и ресурсы из вложенных папок. Проверьте в редакторе скомпилированные модели, материалы и звуки. [Подробнее о кузове, подвеске и местах](Vehicle-Setup.md).

## Выпустить свой предмет в Steam Workshop

1. В редакторе откройте только свой проект. В **Publish → Files** проверьте регистрацию, префаб, PNG и все собственные ресурсы. Исключите скрипты и копии базового аддона, кэш и чужие проекты. Сохраните сведения об авторах.
2. Создайте новый предмет Sandbox. Для первой проверки ограничьте видимость. Сохраните полученный Workshop ID своего предмета. Номер `3856802766` принадлежит базовой подписке и используется только как зависимость.
3. На странице своего предмета в Steam откройте **Add/Remove Required Items** и добавьте [Northline Vehicles](https://steamcommunity.com/sharedfiles/filedetails/?id=3856802766). В описании укажите управление, необходимые дополнения и требуемые возможности версии базы.
4. На клиенте без локальных исходников проверьте загрузку с двумя подписками. Проверьте спавн и удаление, повторное создание, физику, посадку и выход. Проверьте синхронизацию с другим игроком, работу оборудования и сохранение пресетов, если они есть. После проверки выберите желаемую видимость.
5. Обновляйте тот же предмет из своей рабочей папки. Сохраняйте его ID, пути, `.meta` и ключ пресетов. Для установки новой версии Dev Kit достаточно сравнить изменившийся пример со своей копией.
