# Sky Six with six wheels, hover flight and twin guns

[Project](../Controllers/SkySix/) · [Prefab](../Controllers/SkySix/Assets/vehicles/nlw_addons/studio/skysix.prefab) · [Spawn card](../Controllers/SkySix/Assets/registrations/nlw_addons/studio/skysix.sent) · [First add-on](First-Addon.md)

Sky Six combines three features on a single road chassis. The example uses a truck body and wheels from the base subscription. Use a version of Northline Vehicles that supports `HoverEnabled`, `TrailingWheelModels` and fixed guns on `Road`.

## 1. Check the controller settings

Copy `Controllers/SkySix`. Find the `NLWDrive` component in `skysix.prefab`. The following settings are already present. To adapt a different road vehicle, change the matching fields in its existing component and preserve the rest of the prefab.

```json
{
  "Kind": "Road",
  "TrailingAxle": 57,
  "HoverEnabled": true,
  "Speed": 1320,
  "Jets": ["-362,43,13", "-362,-43,13"],
  "FoldHoverWheels": false,
  "Armament": 1,
  "Guns": ["198,42,18", "198,-42,18"],
  "Barrel": 24
}
```

`TrailingAxle` is the distance in inches behind the second axle. `Jets` and `Guns` are positions relative to the root. `Barrel` measures the distance from each mount to its muzzle. The two fixed guns take turns firing forward. Add any visible barrels to your own model.

For an ordinary truck, set `HoverEnabled` to `false` and `Armament` to `0`, then remove `Guns`. For two axles, set `TrailingAxle` to `0` and remove `TrailingWheelModels` if present.

## 2. Fit your body

For a private test, keep the example paths under `studio/skysix`. [Rename the project](First-Addon.md#give-your-project-a-unique-identity) before release. Put `body.vmdl` and its materials in `Assets/models/nlw_addons/studio/skysix/`. Verify the model and collision in ModelDoc.

1. Replace `models/nlw_catalog/craft/nlw_mtl_pounder_shell.vmdl` with `models/nlw_addons/studio/skysix/body.vmdl` on both the `Shell` renderer and `Sandbox.ModelCollider`. Preserve the `NLWAppearance.Chassis` link.
2. Fit `FramePoints`, `FrameCounts`, mass, center of mass, seats, doors, lights, tank and engine. The sum of `FrameCounts` must equal the number of `FramePoints`. Remove dependencies on missing bones and bodygroups.
3. For custom paint and weathering, clear `NLWAppearance.AtlasKey` and set `AtlasPath` to `vehicles/nlw_addons/studio/skysix/weather.png`. Save the map in the corresponding folder under `Assets/`. See the [projection and collision guide](Vehicle-Setup.md).

## 3. Fit six different wheels

Add six complete wheel models, including rims, to the model folder. Change the renderer's `Model` field individually on each of `Wheel0` through `Wheel3`. A global search and replace can affect other wheels that share a model.

| Parent | Example position | Model filename |
|---|---|---|
| Hub 0 | `148,54,-22` | `front_l.vmdl` |
| Hub 1 | `148,-54,-22` | `front_r.vmdl` |
| Hub 2 | `-200,57,-22` | `rear_l.vmdl` |
| Hub 3 | `-200,-57,-22` | `rear_r.vmdl` |

The full path for the first wheel is `models/nlw_addons/studio/skysix/front_l.vmdl`. Add the following field to `NLWDrive` for the third pair. The first entry is the left wheel.

```json
{
  "TrailingWheelModels": [
    "models/nlw_addons/studio/skysix/trailing_l.vmdl",
    "models/nlw_addons/studio/skysix/trailing_r.vmdl"
  ]
}
```

Keep exactly four links in `Wheels`. Northline creates the third pair at runtime. If you omit the array, the third pair copies the rear wheels. Adjust `Wheelbase`, `TrackWidth`, `RearTrackWidth`, `WheelRadius` and `RearWheelRadius`. Both rear axles use the same radius. The third pair has extra ground contacts and follows the rear suspension. Six different wheel models still share the existing drivetrain.

## 4. Test in Sandbox

Enable both items on the host. Enter the cab, start the engine and drive over a curb. Watch all three axles. Hold **H** for roughly half a second and release to enter flight. **W/S** adjust thrust, **A/D** turn, **Space** climbs and crouch descends. With `FoldHoverWheels` set to `false` the wheels stay extended. Descend near the ground, then hold **H** again to land.

In a clear area, check the left mouse button from the driver's seat on the ground and in flight. Confirm the guns stop when the engine is off and cannot be fired from the passenger seat. Repeat on another client before [publishing](First-Addon.md#publish-on-steam-workshop).
