# Northline Dev Kit · Quick start

[Русское руководство](../../README.md) · [Vehicle catalog](Vehicle-Catalog.md) · [Fitting a car](Vehicle-Setup.md) · [Other vehicles](Other-Vehicles.md) · [NLWDrive reference in Russian](NLWDrive.md)

Use Node.js 22.12 or newer, the s&box editor and a subscription to [Northline Vehicles](https://steamcommunity.com/sharedfiles/filedetails/?id=3856802766). Run the following from the root of the extracted kit. No npm installation is required.

```sh
node Tools/Creator/Test.cjs
node Tools/Creator/Build.cjs Tools/Creator/Vehicle.cjs ../northline-touring
node Tools/Creator/Check.cjs ../northline-touring
```

Open the new project's `.sbproj` in the editor. In a Sandbox session with the base and your item enabled on the host, open **Q → Northline**. A standalone author editor can lack shared models or script components. Back up the generated prefab and avoid resaving missing components. The kit contains template data only. Do not mount or publish the kit itself.

## Make your own copy

Copy [Vehicle.cjs](Vehicle.cjs), [Helicopter.cjs](Examples/Helicopter.cjs), [Plane.cjs](Examples/Plane.cjs) or [SkySix.cjs](Examples/SkySix.cjs) alongside the original. Change the author, ID, title, description and icon. A unique lowercase author and vehicle ID keep registrations, asset paths, GUIDs and presets separate. Each ID must start with a letter, have 3–20 characters and use letters, numbers and single underscores. Avoid trailing underscores and reserved device names. Keep the IDs stable after release. Replace the sample PNG before publishing.

Choose the closest base by its physics and seating layout. You can try any catalog ID with the last argument below. Give each finished vehicle its own identity. The generic example reuses the same prototype identity.

```sh
node Tools/Creator/Build.cjs Tools/Creator/Examples/FromCatalog.cjs ../northline-prototype nlw_wave_2
node Tools/Creator/Build.cjs Tools/Creator/Examples/SkySix.cjs ../northline-sky-six
```

## Configuration API

The synchronous `configure` function receives the following helpers. The file runs locally at build time. Only run code you trust. Use `Check.cjs` to inspect someone else's generated project without running its configuration.

| Helper | Use |
|---|---|
| `drive`, `kind`, `root`, `registration`, `base` | Access the one shared NLWDrive, its mode, the prefab root, spawn registration and original ID. Select a different base for a different rig. |
| `node(name)`, `component(type)`, `object(link)` | Get a uniquely named node, a single root component or the target of an existing reference. |
| `vector([x,y,z])` | Serialize an XYZ position. Use local inches with X forward, Y left, Z up. |
| `setMass(kg)` | Synchronize body and drive mass and rescale existing road spring, damping and anti-roll values. |
| `setBody('body.vmdl')` | Change the body renderer, matching model collider and craft shell. Rebuild the hull points separately. |
| `setWheel(i,'wheel.vmdl')` | Replace a visible wheel mesh at its existing hub. Wheel order is front left, front right, rear left, rear right for cars. |
| `thirdAxle(spacing,models)` | Add a pair behind the rear axle with the same suspension geometry. Omit models to mirror the rear pair or supply two complete wheel files, left and right. |
| `hover({speed,jets,fold})` | Enable hover flight on Road or tune Hovercar. Supply positive controller speed, an array of XYZ outlets and optional wheel folding. Hold H to switch with the engine running. Jump climbs and Duck descends. |
| `fixedGuns(mounts,barrel)` | Add fixed forward guns to Road, Hovercar or Rocket. Supply one or more local XYZ mounts and an optional barrel length. Driver Attack1 alternates mounts. |
| `replaceAsset(from,to)`, `dir`, `guid(label)` | Replace all exact resource strings, access the project namespace, or generate a stable GUID for a custom object. Keep every label unique. |

The shared weather key and modular road equipment require the corresponding Northline Vehicles update. If your installed base predates it, update the subscription before testing. The kit alone cannot upgrade the runtime.

## Local assets and publishing

Set `assets: 'Assets'` in the configuration. Paths are relative to that file. For author `studio` and vehicle `skysix`, put your files under `Assets/models/nlw_addons/studio/skysix/`, `Assets/sounds/nlw_addons/studio/skysix/` or `Assets/vehicles/nlw_addons/studio/skysix/`. Include the original metadata for your own resources. Point all model inputs, material textures, collision files and custom sounds at your local assets. Ship only material you can distribute. Keep the [credits](../../LICENSE).

The output directory must be new. A rebuild does not merge editor changes or retain the Workshop ID of a previous output. Merge changes into your existing author project and preserve its ID and metadata. Check the actual package in the Workshop Publisher Files tab, especially raw PNGs and sound files loaded by path.

Publish the generated project as your own Sandbox item. Add **Northline Vehicles** under Steam **Required Items**. Never reuse the base item ID. Test on a clean client without the kit or local assets, enable both items, spawn from Q and check handling, seats, damage, service where available, and late joining. Verify the base catalog still works with your add-on disabled.
