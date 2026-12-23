# Your first Northline add-on

[Home](../README.md) · [Examples](../Controllers/README.md) · [Controller settings](NLWDrive.md) · [Players and hosts](Players.md)

## Quick start

1. Subscribe to [Northline Vehicles](https://steamcommunity.com/sharedfiles/filedetails/?id=3856802766). Extract the [Dev Kit ZIP](https://github.com/dispersivia-oss/northline-devkit/archive/refs/heads/main.zip) outside the game's add-ons directory. The `Base/` directory contains the original project for reference. Leave it out of your vehicle package.
2. Copy one **whole project folder** from [Controllers](../Controllers/README.md) or the [vehicle catalog](Vehicle-Catalog.md) into a separate working directory. Start with [Car](../Controllers/Car/) for this tutorial.
3. Open the copied `.sbproj` in the s&box editor and edit the `.sent` and `.prefab` in a text editor. You do not need Java, Node.js, npm or an external build tool.
4. Start Sandbox with both the base and your item enabled. Spawn a new vehicle under **Q → Northline**. Check handling, seats, exits and equipment.
5. [Give the project its own identity](#give-your-project-a-unique-identity), install your artwork and [publish it as your own Workshop item](#publish-on-steam-workshop).

## Change the fuel tank on a car

The Car project includes a spawn registration, a prefab, a temporary icon and their metadata. Northline supplies the vehicle code. The prefab gives the controller its settings, collision geometry, seat locations and links to moving parts.

| Open in your copy | First edit |
|---|---|
| [nlw_studio__aster64.sbproj](../Controllers/Car/nlw_studio__aster64.sbproj) | Open this file in the s&box editor. Keep the project type `addon` and parent `facepunch.sandbox`. |
| [aster64.sent](../Controllers/Car/Assets/registrations/nlw_addons/studio/aster64.sent) | Set your own `Title` and `Description`. Keep the existing `Category` for the first test. |
| [aster64.prefab](../Controllers/Car/Assets/vehicles/nlw_addons/studio/aster64.prefab) | Find `"__type": "NLWDrive"` and its `Handling` object. Change `TankCapacity` from `72` to `90`. Copy the title from the registration to `NorthlineService.CarTitle`. |

Save the JSON as UTF-8. Use a decimal point for fractions and omit comments and trailing commas. Preserve all digits in large bodygroup masks. Some JSON formatters round 64-bit integers.

An add-on runs inside Sandbox and has no startup scene of its own. If the editor cannot resolve a component or model from the base subscription, keep editing the JSON as text. Saving an incomplete prefab in the Inspector can discard missing components.

Start a Sandbox session with the host running both items. If the local add-on is unavailable in the list, use your own test item with limited visibility and subscribe to it alongside the base. Spawn a **new** car from **Q → Northline** or **Q → Entities → Vehicles**. Press **E** to enter. Check the 90-litre tank, drive, switch cameras and get out. For a trailer, test coupling to a compatible tow vehicle instead.

## Give your project a unique identity

This example changes `studio__aster64` to `orion__comet`. Make a backup, close the editor and rename your copy **before the first public release**. Projects in the catalog use `sample` as the original author prefix. Use the actual names from the project you copied.

| Location | Original | Your copy |
|---|---|---|
| Project filename and `Ident`, without the extension | `nlw_studio__aster64` | `nlw_orion__comet` |
| Path under `Assets/registrations/` | `nlw_addons/studio/aster64.sent` | `nlw_addons/orion/comet.sent` |
| Paths under `Assets/vehicles/` | `nlw_addons/studio/aster64.prefab` and `.png` | `nlw_addons/orion/comet.prefab` and `.png` |
| `RootObject.Name` and, where present, `NorthlineService.PresetModel` | `studio__aster64` | `orion__comet` |
| Your model folder under `Assets/` | May be absent | `models/nlw_addons/orion/comet/` |

- Choose author and vehicle IDs of 3–20 lowercase Latin letters, digits or single underscores. Begin with a letter and end with a letter or digit. The two underscores between the IDs form the project key. The display name is independent of that key.
- Update `Title` in the project file. Replace every `nlw_addons/studio/aster64` in `Resources` with `nlw_addons/orion/comet`. Update `Prefab` and `LocalIcon` in the registration. Update paths to your own assets in the prefab. Keep references to shared assets under `models/nlw_catalog/` and `sounds/nlw/` until you replace each part.
- Replace the temporary PNG with your own icon. Rename the three matching `.meta` files alongside the assets. For a new item, generate **three different UUIDs**, one for each file's `guid`. On Windows, run `New-Guid` in PowerShell once per file. Keep internal `__guid`, `go` and `component_id` references consistent. Preserve your new metadata on subsequent updates.
- Put models, materials and sounds in your own folders. List assets loaded by path in `Resources`, including raw PNGs and any files in nested folders. Check the compiled models, materials and sounds in the editor. See [Fitting a car](Vehicle-Setup.md) or [Building other vehicle types](Other-Vehicles.md).

## Publish on Steam Workshop

1. Open just your add-on project. In **Publish → Files**, check for the registration, prefab, PNGs and all your compiled assets. Leave out temporary files, other projects and copies of the Northline base scripts and assets. Keep the license and credits.
2. Create a new Sandbox Workshop item. Start with limited visibility for testing. Save the ID Steam assigns to your item. The ID `3856802766` belongs to the Northline dependency. Never assign it to your project.
3. On your item's Steam page, open **Add/Remove Required Items** and add [Northline Vehicles](https://steamcommunity.com/sharedfiles/filedetails/?id=3856802766). Explain the controls and any required controller features in your description.
4. On a client without local sources, enable both subscriptions. Spawn, remove and respawn the vehicle. Check collision, seats, exits and all equipment. Test movement and passenger views with another player. Save and reload a preset where supported. Once testing is complete, choose the intended visibility.
5. Publish updates to the same Workshop item from your working copy. Preserve the ID, asset paths, `.meta` files and preset key. Compare updated Dev Kit examples with your files before bringing changes across.
