# Northline Dev Kit

Build a separate vehicle add-on for [Northline Vehicles](https://steamcommunity.com/sharedfiles/filedetails/?id=3856802766) in s&box Sandbox. Edit a small JavaScript configuration, build a project, fit your own artwork and publish it under **your own Steam Workshop item ID**. The host enables Northline Vehicles and your item together. Northline supplies the shared controller, so your item ships without a copy of the game scripts.

**Compatibility** · The new road equipment and shared weather keys require the Northline Vehicles update with `HoverEnabled`, `TrailingWheelModels`, road guns and `AtlasKey`. Earlier builds can ignore these fields. Check your installation before reporting missing features. This repository does not update the Steam item.

[English quick start](Tools/Creator/README.md) · [Руководство по NLWDrive](Tools/Creator/NLWDrive.md) · [169 templates](Tools/Creator/Vehicle-Catalog.md) · [Car setup](Tools/Creator/Vehicle-Setup.md) · [Other vehicles](Tools/Creator/Other-Vehicles.md)

## Создать первый аддон

Понадобятся редактор s&box, [Node.js 22.12 или новее](https://nodejs.org/) и подписка на [Northline Vehicles](https://steamcommunity.com/sharedfiles/filedetails/?id=3856802766). Скачайте весь репозиторий через **Code → Download ZIP** и распакуйте в отдельную папку вне игровых аддонов. Сторонние библиотеки npm не нужны. В терминале из корня выполните

```sh
node Tools/Creator/Test.cjs
node Tools/Creator/Build.cjs Tools/Creator/Examples/SkySix.cjs ../northline-sky-six
node Tools/Creator/Check.cjs ../northline-sky-six
```

Откройте в редакторе созданный `../northline-sky-six/nlw_studio__skysix.sbproj`. Папка самого Dev Kit служит библиотекой шаблонов. Публиковать её целиком нельзя. Для езды запустите Sandbox с обоими аддонами и найдите **Northline Sky Six** в **Q → Northline → Весь транспорт**. В отдельном редакторе без подключённой базы могут отсутствовать общие модели и типы компонентов. Сохраните исходный префаб перед редактированием. Не пересохраняйте его с потерянными компонентами.

### Шесть колёс, полёт и две пушки

[SkySix.cjs](Tools/Creator/Examples/SkySix.cjs) использует трёхосный грузовик. Его штатный кузов служит примером. Контроллер создаёт третью пару колёс, использует две точки тяги и стреляет поочерёдно из двух фиксированных точек. Видимые стволы и другие декоративные детали автор добавляет в свою модель.

```js
configure({ thirdAxle, hover, fixedGuns }) {
  thirdAxle(57);
  hover({ speed: 1320, jets: [[-362,43,13], [-362,-43,13]], fold: false });
  fixedGuns([[198,42,18], [198,-42,18]], 24);
}
```

При работающем двигателе удерживайте **H** для смены режима. В полёте используйте **W/S** для тяги, **A/D** для поворота, **Пробел** для набора высоты и действие приседания для снижения. **ЛКМ** управляет курсовыми пушками и на земле, и в полёте. Перед посадкой снизьте высоту. Третья ось повторяет работу задней подвески с дополнительными точками контакта. Все шесть колёс могут иметь свои модели. Независимую трансмиссию для шести колёс этот пример не добавляет.

### Выбрать другой тип

| Нужная техника | Стартовый файл или ключ |
|---|---|
| Автомобиль с коробкой передач и покраской | [Vehicle.cjs](Tools/Creator/Vehicle.cjs) |
| Пятиместный вертолёт | [Helicopter.cjs](Tools/Creator/Examples/Helicopter.cjs) |
| Самолёт с винтом и фиксированным шасси | [Plane.cjs](Tools/Creator/Examples/Plane.cjs) |
| Мотоцикл, квадроцикл, прицеп, танк, водный транспорт и другие варианты | [FromCatalog.cjs](Tools/Creator/Examples/FromCatalog.cjs) и [каталог](Tools/Creator/Vehicle-Catalog.md) |

```sh
node Tools/Creator/Build.cjs Tools/Creator/Vehicle.cjs ../northline-car
node Tools/Creator/Build.cjs Tools/Creator/Examples/Helicopter.cjs ../northline-heli
node Tools/Creator/Build.cjs Tools/Creator/Examples/Plane.cjs ../northline-plane
node Tools/Creator/Build.cjs Tools/Creator/Examples/FromCatalog.cjs ../northline-bike nlw_r_9
```

Для своей работы скопируйте выбранный файл рядом с оригиналом и замените `author`, `id`, `title`, `description` и `icon`. Демонстрационная иконка Aster — заглушка. Не выпускайте разные проекты с одинаковыми идентификаторами. Храните код сборки и исходные ресурсы отдельно от результата. Запускайте только доверенные файлы `.cjs`, поскольку они выполняются на компьютере с правами текущего пользователя.

## Выпустить свой предмет в Steam Workshop

1. Подгоните кузов, коллизии, сиденья, камеры и точки выхода. Пройдите [проверки по типу техники](Tools/Creator/NLWDrive.md). Проверьте проект через `Check.cjs`. Генератор всегда пишет в **новую папку**, чтобы сохранить правки и Workshop ID существующего проекта.
2. В редакторе откройте сгенерированный проект. Проверьте содержимое пакета в **Publish → Files**. В нём должны быть ваша регистрация, префаб, иконка, скомпилированные ресурсы, необходимые PNG и сведения об авторах. Уберите из поставки временные файлы и копии базового аддона.
3. При первой публикации создайте **собственный предмет** для Sandbox. Для первой проверки удобно ограничить видимость. На странице этого предмета Steam выберите **Add/Remove Required Items** и добавьте **Northline Vehicles** с ID `3856802766`. Это ID зависимости. Его нельзя записывать как ID своего проекта.
4. На чистом клиенте без локальных исходников включите обе подписки. Проверьте спавн через Q, посадку, управление, выход, повторное создание, сетевую синхронизацию с пассажиром и позднее подключение. После проверки выберите желаемую видимость своего предмета.
5. Для обновлений сохраняйте свой Workshop ID, пути и метаданные `.meta`. Сравнивайте результат новой сборки с действующим проектом перед переносом. Обновляйте созданный ранее предмет.

## Состав и права

Шаблоны содержат параметры, ссылки и геометрию коллизий. Базовые модели, звуки, материалы и игровые скрипты предоставляет Northline Vehicles. Используйте собственное оформление и материалы, на распространение которых у вас есть права. Сохраняйте [лицензию и сведения об авторах](LICENSE).
