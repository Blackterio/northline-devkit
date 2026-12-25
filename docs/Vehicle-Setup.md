# Fitting your own car to Northline

Start with the working car in your copied Sandbox add-on. Spawn it once and check that you can drive, switch cameras and enter the service bay. Keep a backup outside the project. From here on, edit your copy of the prefab directly. Northline supplies the controllers through the base subscription. Your project supplies the model, configuration and artwork. It needs no scripts.

This guide uses **stock Aster 64** measurements from `vehicles/nlw/aster_64.prefab` as a reference. The Touring example has custom paint, gearing and tank capacity. Keep those changes unless you intend to retune them.

## 1. Keep the vehicle identity and replace its assets

For the Northline Aster 64 Touring example (`studio` and `aster64`), the project looks like this. The filenames for custom artwork are examples.

| File under `Assets/` | Purpose |
| --- | --- |
| `vehicles/nlw_addons/studio/aster64.prefab` | Edit as JSON when the shared types are unavailable |
| `registrations/nlw_addons/studio/aster64.sent` | Sandbox registration, with `Prefab` pointing at the edited car |
| `models/nlw_addons/studio/aster64/body.vmdl` | Your skinned body, materials, bodygroups, LODs and collision |
| `models/nlw_addons/studio/aster64/wheel.vmdl` | Your wheel, including the tire |
| `vehicles/nlw_addons/studio/aster64/weather.png` | Body projection map for weather and decal placement |
| `sounds/nlw_addons/studio/aster64/` | Optional custom audio |

After renaming, keep your own `NorthlineService.PresetModel` (the sample uses `studio__aster64`, **two underscores**). Keep `CarTitle` and the registration title in sync. In asset properties use paths relative to `Assets/` with forward slashes and source resource names such as `body.vmdl`. The editor manages compiled copies. Keep your files in your own folders and reference shared Northline assets in place. Only distribute artwork and sounds you have rights to use.

**Edit the linked objects in place.** Replacing a renderer or a seat with another object of the same name can leave broken component references. Use the Inspector to reconnect any references you change. Save, close and reopen the prefab after each section.

## 2. Establish one coordinate system

Use inches in the prefab. From the driver's perspective, **+X is forward, +Y is left and +Z is up**. Work in the vehicle root's local coordinates unless a field explicitly uses a different space. Set the root and `Original chassis visual` to zero position, identity rotation and unit scale. Apply scale and orientation in the source artwork before export.

With the wheels straight, doors closed and suspension at rest, record the four hub centers, tire radii, tread widths, hinge pivots, steering column, seat and eye positions, lights, tank, engine and tailpipes. A known distance such as the wheelbase should measure the same in ModelDoc and the prefab. Fix any mismatch in the export before fitting parts.

1. Import the skinned body in ModelDoc. Keep the wheels separate. Assign your materials and check all LODs in the closed pose. Preserve bones used by moving parts.
2. On `Original chassis visual` set `Sandbox.SkinnedModelRenderer.Model` to your body. Keep `CreateBoneObjects` enabled and `UseAnimGraph` disabled. Select the correct default bodygroups for the new model. Aster's numeric mask `2731` belongs to its own model.
3. Check `NLWRig.Rig` and `Chassis` on `NLWAppearance`, `NLWDamage`, `NLWLamps` and each rigged `NLWPanel`. All should refer to that same renderer.
4. Assign the **same body model** to the root `Sandbox.ModelCollider.Model`. Aster uses `Static = false`, `IsTrigger = false` and `surfaces/metal.surface`.

### Match both collision representations

In ModelDoc build a few convex pieces around the body. Keep wheel wells clear, leave wheels out and avoid one large hull that seals off empty space. Aster uses `PhysicsHullFile` with `SingleHull`, `metal` and `solid`. Inspect the compiled physics overlay against the body.

The drive controller also builds collision from `NLWDrive.FramePoints` and `FrameCounts`. When those hulls are active, it disables the model collider. **Changing only the model can leave an invisible Aster-shaped body.**

* Export the vertices of each convex piece in the same root space as the hubs. Use at least four non-coplanar points per piece.
* Append each piece's XYZ points consecutively to `FramePoints`. Write one integer per piece to `FrameCounts`, in the same order. No triangle indices or separators.
* The stock counts `[16, 24, 24, 24]` describe 88 points. The first hull uses indices 0–15, the second 16–39, the third 40–63 and the last 64–87. Check that the sum of your counts equals your point count.

Keep one root `Sandbox.Rigidbody`. Set `MassOverride` and `NLWDrive.CurbMass` to the same mass in kg (Aster uses `1350`). With `OverrideMassCenter` enabled, start near the center of the loaded body and tune `MassCenterOverride` (Aster `0,0,3`). Test gentle contact at the nose, tail and each side before tuning the handling.

## 3. Fit the wheels and suspension

`NLWDrive.Wheels` links to four **hub objects**. Each hub contains a `Tire mesh` child with a `Sandbox.ModelRenderer`. Assign your wheel model to all four renderers. Center its origin on the axle, with the axle along Y and the visible rim facing left on the left side. Keep the hubs at unit scale. The right-hand mesh children turn 180° around Z.

| Index | Hub | Aster position | Mesh yaw |
| --- | --- | --- | --- |
| 0 | Front left | `62,36,-13.75` | 0° |
| 1 | Front right | `62,-36,-13.75` | 180° |
| 2 | Rear left | `-62,36,-13.75` | 0° |
| 3 | Rear right | `-62,-36,-13.75` | 180° |

Measure the front and rear axle X coordinates and the distance between wheel centers on each axle. Set `Wheelbase` to front X minus rear X, `TrackWidth` to the front center spacing, and `RearTrackWidth` to the rear spacing. Aster uses `124`, `72` and `0` respectively. Zero rear track inherits the front value. Set `WheelRadius` to the **outer tire radius** (`15.55`). `RearWheelRadius = 0` also inherits. Set `Handling.FrontWidth` and `RearWidth` to the tire widths (`11.56` each).

Set `WheelAnchorOffset.x` halfway between axles and `.y` on their centerline. The controller places the anchors half a wheelbase forward/back and half a track left/right of this point. It calculates anchor Z separately from the editor mesh height. With stock settings, `WheelAnchorOffset.z = -4.6` minus `Handling.RideHeightOffset = 3` gives `-7.6`. The front also subtracts `Handling.FrontRideHeight` (`0`). Copying the parked mesh Z of `-13.75` into this field changes the suspension.

Check ground contact while stationary, then drive across a low curb with one wheel. Watch for clipping at full lock and under compression. The controller fits the wheel mesh from its bounds, so remove stray vertices or offset accessories before adjusting suspension.

| Field on `NLWDrive` | Aster | What to check |
| --- | --- | --- |
| `SuspensionLength`, `RideFrequency` | `15`, `1.08` | Droop and return to rest |
| `Handling.BumpTravel`, `SpringRate`, `DampingRate` | `5`, `31950`, `4930` | Bottoming out or repeated bouncing |
| `MaxSteerAngle`, `Handling.FrontBrakeBias` | `40`, `0.594` | Low-speed turning and straight braking |
| `FrontSocket`, `RearSocket` | `118,0,-6.5`, `-122,0,-6.9` | Tow equipment clears the bumpers |

Change one setting per run. In `NLWDrive.Handling` keep `IdleRpm < PeakTorqueRpm < RedlineRpm` (stock `760 < 3200 < 5400`). `PeakTorque` is in controller units (`869940` on Aster). Start from the existing torque curve. `ForwardRatios` runs from first to top gear (`[3.48, 2.05, 1.37, 1, 0.81]`). `ReverseRatio` is positive (`5.742`), `FinalDrive` is `3.069` and `RearDriveBias = 1` sends power to the rear.

## 4. Rig the moving parts and instruments

Use a chassis root and weight each moving mesh rigidly to its own bone. Keep the door glass and trim on the door bone. Place each bone origin at its real hinge or shaft. In `NLWRig` pair each `PoseBones` entry with the corresponding `RestPose` transform from your imported closed pose. Update position, rotation and scale together. Aster's bind rotation reflects its own export.

Aster lists `chassis`, `bonnet`, `boot`, `door_dside_f`, `door_pside_f`, `steering_wheel`, `speedometer` and `tachometer` in that order. Keeping these names avoids changing the existing links. Check each `NLWPanel.BoneName`, set `UseVehicleRig` for a bone-driven panel and move the panel object to its pivot.

| `PanelKind` | Bone | Closed pivot | `OpenAngles` (pitch, yaw, roll) |
| --- | --- | --- | --- |
| 0, driver | `door_dside_f` | `33.7,40.5,4` | `0,-62,0` |
| 1, passenger | `door_pside_f` | `33.7,-40.5,4` | `0,62,0` |
| 2, hood | `bonnet` | `40,0,13.2` | `-54,0,0` |
| 3, trunk | `boot` | `-76,0,15.2` | `67,0,0` |

Each panel has a `Sandbox.BoxCollider` with `IsTrigger` enabled and `Static` disabled. Fit the interaction box over the closed panel. Its center is **relative to the panel pivot**. The driver's box has `Center = -31,-4,3` and `Scale = 64,17,45`. Link `DriverSeat` on the driver's door and `PassengerSeat` on the passenger's door. Check that aiming at one panel never activates its neighbor.

For the steering wheel, Aster sets `NLWRig.BoneName = steering_wheel` and leaves `WheelPivot` empty. Fit `GripCenter` (`17.5,18.25,11`) and `GripRadius` (`6.86`) to the rim. Align `ColumnAxis` (`0.94275,0,-0.33349`) with the shaft. `WheelLock` (`115`) sets the visual turn of the steering wheel. Move the linked foot targets to the floor rest, brake and accelerator. The stock `LeftFootRest`, `BrakeFoot` and `AcceleratorFoot` positions are `27,24,-8`, `27,18,-8` and `27,11,-8`.

For a static body, leave `NLWRig.Rig` empty and assign the steering wheel object to `WheelPivot`. Put its origin on the steering shaft and set its rest rotation with the wheels straight. The same grip and pedal targets control the driver pose. Check the hands at both steering limits.

For moving needles, align `speedometer` and `tachometer` with the zero marks in the rest pose. Put their pivots on the dial shafts, away from the vehicle origin. Each needle turns around its local +Y axis. `NLWRig.GaugeScale` has six entries. Aster uses `[2624.671916010499, 6000, 125, 250, 125, 250]`.

* The first pair sets full speed in inches per second (dial km/h divided by `0.09144`) and full RPM (zero uses the car's redline).
* The second pair sets the speed needle's angle at half and full scale, in degrees. The last pair does the same for RPM. Check zero, midpoint and full sweep against your dial art.

## 5. Seat the occupants and frame both views

Keep the vehicle root in **Object** network mode. Set the object referenced by each `SeatPosition` to **Snapshot**. The game attaches the rider to that object. Giving it independent network ownership can leave a joining player at the world origin with an empty seat on the host. Test boarding, driving and leaving with a second player.

`NLWDrive.DriverSeat` points to the driver's `NLWSeat`. Keep `NLWDrive.RiderSeats` and `NLWCamera.Seats` in the same order, **including the driver**. Follow the actual `SeatPosition`, `EyePosition` and `ExitPoints` references. Several passenger helpers share a name.

| Seat | `SeatPosition` | `EyePosition` | First exit |
| --- | --- | --- | --- |
| Driver | `2,18.25,-23.37` | `-0.5,18.25,22.75` | `-8.5229,62.6716,-24.7557` |
| Front right | `2,-18.25,-23.37` | `-0.5,-18.25,22.75` | `-13,-62.6716,-24.7557` |
| Rear left | `-34.5,13,-21.37` | `-37,13,24` | `-34,62.6716,-24.7557` |
| Rear right | `-34.5,-13,-21.37` | `-37,-13,24` | `-34,-62.6716,-24.7557` |

Move the seat marker until the seated character's hips rest on the cushion. The pose has its own offset. Move the eye marker independently until the windshield, mirrors and gauges are visible. Keep exits as root children, clear of the body and open doors. Test both sides against a wall.

Aster uses `Seat 3 entry` and `Seat 4 entry` as separate `NLWPanel` triggers (kinds 4 and 5, `EntryOnly = true`, `UseVehicleRig = false`). Each links to its own `PassengerSeat`. For a two-seater, remove the rear references from both seat arrays, then remove the rear entry objects, seats, eyes and exits. Check for remaining links.

Switch cameras with **V** or **B**. For the chase view tune `NLWCamera.Distance` (`211.6048`), `Height` (`63.5137`), `LookHeight` (`17.0562`) and `LookAhead` (`48`) before adjusting `FollowRate` (`3.6`). Inspect a steep rise, reverse and tight turns. Check the first-person view separately for every seat. The live rear-view mirror is specific to the Aster model. Give your own mirror a suitable static material.

To check the driver's `EyePosition`, set both [cockpit effects](Players.md#settings-and-service) to zero. Confirm the road is visible from the seat, then restore both settings. Accelerate, brake and slide in both directions. Check that the camera stays clear of the seat and windshield and that you can see the instruments when the view widens. The shared controller handles these movements without any extra prefab fields.

## 6. Align lamps, sounds and exhaust

Move the `NLWLamps.LowBeams` and `HighBeams` spotlights to the headlights (Aster `107,±29,2.75`). Aim the low beams slightly downward. Aster's `LowBeamRange` and `LowBeamCone` are `1780` and `35`. The high beam values are `3240` and `27`. Align the `HeadlightGlows` sprites and all point light references in `FrontLamps`, `TailLamps`, `BrakeLamps`, `ReverseLamps`, `LeftSignals` and `RightSignals`. Aster has `SeparateStop` enabled.

For switched lens meshes, create off/on bodygroup choices 0 and 1. Keep the indices in `LensGroups` stable. Aster uses 0 for `Headlight`, 2 for `Taillight`, 3 for `Brakelight`, 4 for `Reversinglight`, 5 for `Indicator Left` and 8 for `Indicator Right`. Leave unused slots empty. Test running lights and brakes together, then reverse, both indicators and hazards.

For materials using `shaders/nlw_lamp_lens.shader`, pair `LensKeys` and `LensZones` by index. The stock `FrontLensForward` value `100,106,1,0` selects a forward range of 100 to 106. `FrontLensSection0` is `22.35,-0.35,28.55,5.85`, a rectangle in absolute lateral distance and height (min, then max). Fit these to your lenses using the material's forward, left and up axes.

### Add light sprites

Add `NLWLightSprites` to the vehicle root for a glow on any lamp. It follows `NLWLamps`, so headlights, high beams, brakes, reverse, signals, broken lamps and workshop colors need no extra setup. Existing prefabs work without changes. This component needs a Northline Vehicles release that includes `scripts/nlw_light_sprites.csx`.

Each entry in `Points` is one sprite, in units from the object that holds the component. The other lists pair with it by index. Leave a list empty or short to use its defaults.

| List | Value | Default |
|---|---|---|
| `Kinds` | 0 headlight in both modes, 1 low beam only, 2 high beam only, 3 running, 4 brake, 5 reverse, 6 left signal, 7 right signal, 8 running with high beam only | 0 |
| `SignalSides` | 1 left, 2 right. The sprite blinks with that signal while it is on, whatever its kind | 0, no signal |
| `Directions` | Where the lamp shines | Forward for headlights, backward for running, brake and reverse lamps, the nearer end for signals |
| `Sizes` | Width in units, seen from the front of the lamp | 30 |
| `Tints` | Color. Zero alpha uses the lamp color | The lamp color |
| `Levels` | Intensity. 0 hides the sprite | 1 |
| `Groups` | `bodygroup=choice`, such as `Bumper Front=1`. The sprite shows with that choice only | Always shown |

This component gives the Aster larger brake lights and a wide signal at each corner. Paste it into the `Components` list of the root object in the prefab:

```json
{
  "__type": "NLWLightSprites",
  "__guid": "6f0b7c1e-2f0f-4c53-9a57-0c7d1f5f9b21",
  "__enabled": true,
  "Points": ["-109,27.5,5.55", "-109,-27.5,5.55", "-107,34,5.55", "-107,-34,5.55", "106,27.35,-8.61", "-110,27.35,-5.63", "106,-27.35,-8.61", "-110,-27.35,-5.63"],
  "Kinds": [3, 3, 4, 4, 6, 6, 7, 7],
  "Sizes": [20, 20, 40, 40, 24, 24, 24, 24],
  "Levels": [0.5, 0.5, 1, 1, 1, 1, 1, 1]
}
```

When running and brake lights share a lens, use one sprite of each kind at the same point. They add up while braking. If the same red lamp is also the turn signal, set `SignalSides` on its brake and running sprites. It blinks on the signaling side and keeps working as a brake light on the other.

A sprite is largest from straight ahead and disappears 60 degrees to the side. It also fades out when something covers the lamp. Place each point on the lens or slightly in front of it: a panel more than 8 units in front of the point starts to hide it. For headlights, use either `HeadlightGlows` or kinds 0 to 2, so the glows do not add up.

For a lamp on a trunk lid or a pop-up headlight, add a second `NLWLightSprites` to the moving object and give its points in that object's space. Call `Refresh()` after changing the lists from code. `SetState(int)` lights kinds without `NLWLamps`, one bit per kind (`1 << 4` for the brakes). A sprite with a signal side also lights with that signal. `SetState(-1)` returns to the lamps. The call affects only the client that calls it.

### Fit the sounds and exhaust

Keep the shared sounds while fitting the car. For custom sounds, import your own WAVs with their own metadata and appropriate loop settings. Assign the corresponding `.vsnd` resources to `NLWAudio.IdleSound`, `LowSound`, `HighSound`, `CoastSound`, `HornSound`, `StarterSound` and `SkidSound` as needed. `EngineRange` is `5600` on Aster. A service engine selection can supply a different sound bank. Test both the default and a swapped engine.

When the active idle clip ends in `/idle.vsnd`, the controller also looks in that directory for `mechanism.vsnd`, `intake.vsnd` and `wear.vsnd`. Include these compiled sounds in the package if using this convention. Move the particle effects linked by `NLWExhaust.Outlets` to the tailpipe tips (Aster `-112,±20,-10.4`). Aim them away from the car.

Starting with [Northline Vehicles](https://steamcommunity.com/sharedfiles/filedetails/?id=3856802766) from 2026-12-25 (Steam manifest `7919435720718760592`), you can clear `NLWAudio.RideMix` for a quieter custom engine. It defaults to `true`. Turning it off restores normal distance attenuation for tire, skid and suspension sounds, removes the chase-camera boost and silences the driver's gear lever. It also restores engine occlusion and changes how engine details and boost sounds carry. Closed-cabin filtering still applies in first person. Compare both camera views from the driver and passenger seats.

On a road vehicle without `NorthlineService`, assigning `NLWAudio.HornSound` enables the driver's **H** key. Remove any duplicate horn binding from your project. Hovercars reserve that key for their own controls. Test a press, a hold and a release.

With that release or later, `NLWLamps` reserves the driver's flashlight key even without `NorthlineService`. Test with the flashlight already on, then try it from a passenger seat and on foot. If using a plain `BaseChair` for the driver, keep `NLWRig` connected and check that looking around turns the head while the torso stays aligned with the wheel. Older releases lack these fixes and the `RideMix` option. Omit the field for projects that must also open on those releases.

## 7. Fit the fuel system, damage zones and windows

Fuel settings live under `NLWDrive.Handling`. Aster uses `TankCapacity = 65` litres, `IdleLitersPerHour = 2.2` and `FullThrottleLitersPerHour = 52`. The Touring example has a 72 litre tank. Check consumption at idle and under load, then stop at a fuel pump. A tank below 85% integrity needs repair before refueling.

Link `NLWDamage.Drive` to the root drive. Put `EngineCenter` on **both** components at the engine (Aster `64,0,1`). Fit `NLWDamage.EngineSize` (`42,34,22`), `TankCenter` (`-64,0,-9`) and `TankSize` (`31,38,12`) to the actual volumes. Aster has `EnclosedCabin` and `ImportedBody` enabled. Check the collision response, visible damage and repairs separately.

Every pane uses the same index in six arrays. Measure the closed glass in vehicle space. Use half extents for `PaneHalves`. A moving pane also needs the matching bone name and the offset from its hinge to the glass center.

| `NLWDamage` field | Windshield, index 0 | Driver glass, index 2 |
| --- | --- | --- |
| `PaneCenters` | `23.5,0,23` | `2.2,31.5,21` |
| `PaneHalves` | `4,30,14.4` | `31.5,5,10` |
| `PanePitch` | `-51.5` | `0` |
| `PaneBones` | empty string | `door_dside_f` |
| `PaneOffsets` | `0,0,0` | `-31.5,-9,17` |
| `PaneKinds` | `0` | `2` |

Aster's `PaneKinds` are `[0, 1, 2, 2, 3, 3]` for the windshield, rear window, two door windows and two fixed quarter windows. With `shaders/nlw_sports_glass.shader`, set U in the first UV channel to `33 + pane index` on every vertex of a pane, or `37 + pane index` from index 9 on (values 42 to 45 belong to the lamp covers). Use `33` for the windshield and `35` for the driver glass above. Split shared vertices at pane boundaries. A vehicle can have up to 64 panes. Check each pane closed and open, including after repair.

For more than nine panes, require Northline Vehicles from Steam manifest `318509920793204498` or later. The tenth pane uses U = 46 and the last supported pane uses U = 100. Test the first and last panes with armor fitted before any hits, then remove the armor and verify that each pane breaks independently.

## 8. Give the car paint, weather and decals

When the body renderer shares the root object with the model-free `Prop` used by `NLWDamage`, the Sandbox Color tool passes the prop tint to that renderer. Test both painting and resetting the tint. Aster keeps the body on a child object.

Use separate material slots for paint, fixed trim, interior, glass, lamps and tires. In a body paint material using `shaders/northline_auto.shader`, supply your own `TextureColor`, `TextureNormal` and `TextureRoughness`. Start with a neutral color on repaintable panels. `FactoryFinish` and `RoadMud` are detail inputs. Set `MetalTrim = 1` for fixed metal using this shader. Give rubber and the dash their own materials so a respray leaves them unchanged. `NLWAppearance.FactoryPaint = 1,1,1,1` selects a random factory color on the host. Pick a non-white color for a fixed finish.

### Bake the projection map

The sample project uses `NLWAppearance.AtlasKey` for a shared Northline weather map. For a new body, clear the key and set `AtlasPath` to your own **1024 × 1024 PNG**, for example `vehicles/nlw_addons/studio/aster64/weather.png`. The service decal picker needs the original PNG with depth data. Rebuild it when the body shape changes.

1. Assemble the painted shell in its closed pose. Transform each vehicle-space point `(x, y, z)` to atlas coordinates `q = (y, -x, z)`.
2. On each atlas axis, round the minimum down and subtract 2 for `MapMin`. Round the maximum up and add 2, then subtract `MapMin` to get `MapSpan`. Aster uses `-47,-114,-20` and `94,223,55` respectively.
3. Normalize each component with `p = (q - MapMin) / MapSpan`. Orthographically project the triangles into the five rectangles below. Pixel offsets are measured from the top left. U increases rightward and V downward.
4. Keep the nearest visible surface for each pixel, according to the final column. Write that **normalized depth** to blue, with zero for empty pixels. Preserve the same depth direction on opposite views. Red carries seam/cavity detail and green carries edge wear. Store the channels as data, without color correction.

| View | Origin px | Size px | U, V | Blue |
| --- | --- | --- | --- | --- |
| Left | `0,0` | 1024 × 256 | `p.y, p.z` | largest `p.x` |
| Right | `0,256` | 1024 × 256 | `p.y, p.z` | smallest `p.x` |
| Roof | `0,512` | 1024 × 320 | `p.y, p.x` | largest `p.z` |
| Rear | `0,832` | 512 × 192 | `p.x, p.z` | largest `p.y` |
| Front | `512,832` | 512 × 192 | `p.x, p.z` | smallest `p.y` |

`NLWAppearance.Hinges` supplies up to eight panel offsets to the paint shader. In Aster's bind orientation, a pivot `(x, y, z)` uses `(-x, -y, z)` here. Its hood, trunk and two doors use `-40,0,13.2`, `76,0,15.2`, `-33.7,-40.5,4` and `-33.7,40.5,4`. Check this basis with your own export. Apply a decal across a door seam, swing the door and close it again. If the hit is misplaced, check the atlas orientation and depth. If the paint shifts only during motion, inspect the bind pose and hinge offsets.

## 9. Verify service and packaging

* On the workshop lift, check repairs, repainting, decal placement and engine swaps. Stop the car upright and leave enough clear space overhead for the lift.
* **Choose how wheel customization should work.** For separate rim and tire swaps, keep the original Northline wheel models on the hubs and test both axles at the lift. A custom wheel outside `NorthlineService.RimPaths` stays a complete wheel. The service catalog has no matching rim and tire geometry for it. Keep the shared path list unchanged, as the entries correspond to prebuilt parts.
* Aster starts with empty `NorthlineService.Kits` and `Variants`. To offer a body kit, add its exact model bodygroup name to `Kits` and its number of options to the same index in `Variants`. Include stock choice 0 in that count. Test every option and stock reset. Save and reload a preset to verify the car's identity.
* Inspect the exported package. Include your compiled models, materials, texture dependencies and sounds, the registration, prefab, icon and raw weather PNG. If you add nested folders, check the project's `Resources` patterns for those paths, especially for files loaded by name. Leave authoring meshes, source audio and editor caches out of the player download.
* Test with only the base subscription and your packaged add-on enabled, with local source assets unavailable. Spawn from the menu, repeat the drive and service checks, then join as a passenger from another client. Compare visible wheels, occupants, opened panels, signals, damage and paint. Resolve missing-resource errors before release.
