# Northline Vehicles

[Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3856802766) · [Download the Dev Kit](https://github.com/dispersivia-oss/northline-devkit/archive/refs/heads/main.zip) · [Documentation](docs/README.md) · [Report an issue](https://github.com/dispersivia-oss/northline-devkit/issues/new/choose)

Build and publish your own vehicle for **Sandbox in s&box**. Each example is a complete project with a spawn card, a prefab and an icon. Edit the files directly in a text editor. Northline supplies the shared `NLWDrive` controller, models and sounds through Steam Workshop. You only need the s&box editor and a text editor to get started.

**Here to play?** Subscribe to [Northline Vehicles](https://steamcommunity.com/sharedfiles/filedetails/?id=3856802766) and any vehicles you want to use. The host enables those items together. See [installation and controls](docs/Players.md).

## Explore the base project

Open [Base/northline_workshop.sbproj](https://github.com/dispersivia-oss/northline-devkit/blob/main/Base/northline_workshop.sbproj) in the s&box editor to inspect the shared controller, vehicle prefabs, shaders and source assets. The [Base guide](https://github.com/dispersivia-oss/northline-devkit/blob/main/Base/README.md) identifies the matching Steam release and lists the credits. Let the editor compile the assets before testing.

For your own add-on, start with a project in `Controllers/` or `Catalog/`. Keep its files separate from `Base/`. The base project retains the official Workshop ID.

## Make your first vehicle

1. Download the [ZIP](https://github.com/dispersivia-oss/northline-devkit/archive/refs/heads/main.zip) and extract it outside your game's add-ons folder. Copy one complete project, such as [Controllers/Car](Controllers/Car/), into its own working directory.
2. Open `nlw_studio__aster64.sbproj` in the s&box editor. In a text editor, change `TankCapacity` from `72` to `90` in the [car prefab](Controllers/Car/Assets/vehicles/nlw_addons/studio/aster64.prefab).
3. Start Sandbox with both items enabled. Spawn a new car from **Q → Northline** and check its fuel capacity.
4. Give your copy a unique identity, fit your model and publish it as your own Workshop item. Add Northline Vehicles to **Required Items**.

[First add-on tutorial](docs/First-Addon.md) · [Controller settings](docs/NLWDrive.md) · [Fitting a car](docs/Vehicle-Setup.md) · [Building other vehicle types](docs/Other-Vehicles.md)

## Choose a starting project

[Controllers](Controllers/README.md) contains 16 examples covering all 14 drive modes. For a closer match to your model, browse [170 vehicle projects in 20 categories](docs/Vehicle-Catalog.md). Choose a vehicle with the right physics, seat layout and moving parts before replacing the artwork.

| Vehicle | Example projects |
|---|---|
| Car, motorcycle or quad | [Car](Controllers/Car/) · [Motorcycle](Controllers/Motorcycle/) · [ATV](Controllers/ATV/) |
| Tractor unit or trailer | [Tractor](Controllers/Tractor/) · [Trailer](Controllers/Trailer/) |
| Flying car or rocket booster | [Hovercar](Controllers/Hovercar/) · [Rocket](Controllers/Rocket/) |
| Aircraft and personal flight | [Helicopter](Controllers/Helicopter/) · [Plane](Controllers/Plane/) · [Airship](Controllers/Airship/) · [Jetpack](Controllers/Jetpack/) · [Hoverbike](Controllers/Hoverbike/) |
| Watercraft, fire engine or tank | [Watercraft](Controllers/Watercraft/) · [FireEngine](Controllers/FireEngine/) · [Tank](Controllers/Tank/) |
| Six wheels, hover flight and twin guns | [Sky Six](Controllers/SkySix/) · [Step-by-step build](docs/Sky-Six.md) |

**Compatibility.** Sky Six requires a version of Northline Vehicles that supports `HoverEnabled`, `TrailingWheelModels` and fixed guns on road vehicles. Shared weather maps use `AtlasKey`. Older versions can ignore these settings. The ZIP includes the editable base and the examples. Update the Steam subscription separately and restart Sandbox after a controller update.

## Publishing and contributions

You can publish your vehicles independently. To improve the examples or guides, see [Contributing](CONTRIBUTING.md). Keep the [license and credits](LICENSE) with your work and use artwork and sounds you have permission to distribute.
