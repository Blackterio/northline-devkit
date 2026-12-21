# Northline Vehicles

[**Steam Workshop**](https://steamcommunity.com/sharedfiles/filedetails/?id=3856802766) · [**Download ZIP**](https://github.com/dispersivia-oss/northline-devkit/archive/refs/heads/main.zip) · [**Documentation**](docs/README.md) · [**Report an issue**](https://github.com/dispersivia-oss/northline-devkit/issues/new/choose)

Build and publish a vehicle for **Sandbox in s&box**. Copy one complete project from [Controllers](Controllers/README.md), open its `.sbproj` in the s&box editor and edit the `.prefab` and `.sent` as text. No external build tools are required. The host enables [Northline Vehicles](https://steamcommunity.com/sharedfiles/filedetails/?id=3856802766) and your item together. Northline provides the shared controller, models and sounds.

[**English quick start**](docs/First-Addon.md#quick-start) · [**Vehicle setup**](docs/Vehicle-Setup.md) · [**Other vehicle types**](docs/Other-Vehicles.md) · [**How to contribute**](CONTRIBUTING.md)

## Создать свой транспорт

1. Подпишитесь на [Northline Vehicles](https://steamcommunity.com/sharedfiles/filedetails/?id=3856802766). [Скачайте архив](https://github.com/dispersivia-oss/northline-devkit/archive/refs/heads/main.zip) и распакуйте вне папки игровых аддонов.
2. Скопируйте **одну папку проекта целиком**, например [Controllers/Car](Controllers/Car/). Откройте `nlw_studio__aster64.sbproj` в редакторе s&box. Для первой правки найдите `TankCapacity` в [префабе](Controllers/Car/Assets/vehicles/nlw_addons/studio/aster64.prefab) и замените `72` на `90`.
3. Включите оба аддона в Sandbox. Создайте машину через **Q → Northline**. Для публикации задайте свои идентификаторы, модель и иконку, затем добавьте Northline Vehicles в обязательные предметы.

**[Первый аддон от копирования до Steam](docs/First-Addon.md)** · **[Все настройки NLWDrive](docs/NLWDrive.md)** · **[Игрокам и хостам](docs/Players.md)**

## Примеры контроллеров

В [Controllers](Controllers/README.md) лежат 16 проектов для всех 14 режимов `NLWDrive`. В [каталоге](docs/Vehicle-Catalog.md) можно выбрать ещё 170 проектов по 20 категориям. Каждый проект содержит свои настройки и ссылки на общий контроллер из подписки.

| Что собрать | Открыть проект |
|---|---|
| Автомобиль, мотоцикл, квадроцикл | [Car](Controllers/Car/) · [Motorcycle](Controllers/Motorcycle/) · [ATV](Controllers/ATV/) |
| Тягач и прицеп | [Tractor](Controllers/Tractor/) · [Trailer](Controllers/Trailer/) |
| Летающий автомобиль, ракетный ускоритель | [Hovercar](Controllers/Hovercar/) · [Rocket](Controllers/Rocket/) |
| Вертолёт, самолёт, дирижабль, ранец, летающий байк | [Helicopter](Controllers/Helicopter/) · [Plane](Controllers/Plane/) · [Airship](Controllers/Airship/) · [Jetpack](Controllers/Jetpack/) · [Hoverbike](Controllers/Hoverbike/) |
| Водный транспорт, пожарная машина, танк | [Watercraft](Controllers/Watercraft/) · [FireEngine](Controllers/FireEngine/) · [Tank](Controllers/Tank/) |
| Грузовик с шестью колёсами, полётом и пушками | [SkySix](Controllers/SkySix/) · [Разбор по шагам](docs/Sky-Six.md) |

**Совместимость.** Для полёта и пушек на обычном шасси, отдельных моделей третьей оси и общих карт окраски требуется версия Northline Vehicles с поддержкой `HoverEnabled`, `TrailingWheelModels`, курсовых пушек и `AtlasKey`. Предыдущие версии могут пропустить эти поля. Обновление этого репозитория не обновляет подписку Steam.

## Участие в проекте

Выпускайте свои аддоны самостоятельно. Предложения и исправления примеров принимаются через [Issues](https://github.com/dispersivia-oss/northline-devkit/issues) и [Pull Requests](CONTRIBUTING.md). Сохраняйте [лицензию и сведения об авторах](LICENSE). Используйте графику и звук, на распространение которых у вас есть права.
