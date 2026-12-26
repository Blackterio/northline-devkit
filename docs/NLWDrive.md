# NLWDrive reference

[Example projects](../Controllers/README.md) · [First add-on](First-Addon.md) · [Six custom wheels](Sky-Six.md) · [Vehicle catalog](Vehicle-Catalog.md)

## Project layout

Open a `.prefab` file as JSON. Find the single component with `"__type": "NLWDrive"` in `RootObject.Components`. The **NLWDrive** links in the [example index](../Controllers/README.md) take you straight to it. Sandbox loads its code from the Northline subscription.

`Kind` selects the physics. `Category` in the `.sent` file controls where the vehicle appears in the menu. When a prefab omits `Kind`, it defaults to `Road`. To switch vehicle types, start from a project with the right mode and keep its linked parts, seats and collision. Changing `Kind` alone cannot create a landing gear assembly or a rotor.

The example below uses Sky Six. All paths are relative to `Assets/`.

| Path | Purpose |
|---|---|
| `registrations/nlw_addons/studio/skysix.sent` | Title, description, category, prefab and icon references |
| `vehicles/nlw_addons/studio/skysix.prefab` | One NLWDrive, one rigidbody and the linked components |
| `vehicles/nlw_addons/studio/skysix.png` | PNG icon up to 2048 × 2048 pixels and 4 MiB |
| `models/nlw_addons/studio/skysix/` | Your models, materials, textures and collision |
| `sounds/nlw_addons/studio/skysix/` | Your WAV files and sound settings |
| `vehicles/nlw_addons/studio/skysix/weather.png` | Projection map for a custom body |

## Vehicle HUD

The HUD settings require the 2026-12-27 release of [Northline Vehicles](https://steamcommunity.com/sharedfiles/filedetails/?id=3856802766) (Steam manifest `3112060782925670597`) or later. Keep the base subscription in **Required Items**. Existing prefabs pick up the dashboard automatically. Each player selects a display, color and scale in [Settings → HUD](Players.md).

`NLWDrive.CraftCluster` returns true for `Water` as well as aircraft and tanks. Use `FlightView` for flight-specific behavior. All aircraft, including armed models, use the **Aircraft** group's single compact crew HUD. Only `Kind = Tank` draws the dedicated tank instruments and gun sight. Road vehicles fitted with weapons, tracks, armor plates or armored glass share the **Military** group with tanks and keep the **Northline** and **Mesa** dashboard options. Only **Watercraft** offers **Tactical** alongside **Northline** and **Mesa**. The display group does not change the vehicle's spawn category.

## Reading a prefab

- Positions are strings such as `"148,54,-22"` in inches. At the root, +X points forward, +Y left and +Z up. A child's position is relative to its parent. Apply each offset once.
- A `go` reference contains the target object's `__guid`. A `component_id` identifies a particular component in that object's `Components` array. Search for the matching `__guid` to find the part. Names can repeat, so preserve the links when replacing a model.
- Use forward slashes in resource paths, for example `models/nlw_addons/studio/skysix/body.vmdl`. Give new objects and components unique GUIDs. Preserve every digit of `BodyGroups` masks.

## Settings to adjust first

| Component or field | How to set it | What to test |
|---|---|---|
| `Sandbox.Rigidbody.MassOverride` and `NLWDrive.CurbMass` | Use the same mass in kilograms for both on road vehicles. Start by scaling `SpringRate`, `DampingRate` and any `FrontAntiRollRate` and `RearAntiRollRate` by the new mass divided by the original mass. | Suspension sag at rest and after landing |
| `Handling` | `TankCapacity` in litres, `ForwardRatios` from first gear to top gear, `FinalDrive` for the final ratio and `RearDriveBias` from 0 to 1 for the share sent to the rear | Launch, shifts and refueling |
| `EngineTorqueScale`, `TireGripScale` and `MaxSteerAngle` | Adjust the torque multiplier, grip multiplier and steering angle in degrees. | Braking, turning and sliding |
| `DriverSeat` and `RiderSeats` | Include the driver in the seat list. Keep the vehicle root in **Object** mode and every `SeatPosition` object in **Snapshot** mode. Trailers have no seats. | A second player can board, drive and leave. Both players see the same occupied seat. |
| Road seats | Use `NLWSeat` for door animations and `Sandbox.BaseChair` for seats without a dedicated door. Match the order of `RiderSeats` and `NLWCamera.Seats`. | Switch between the two types in both directions. Occupied seats stay unavailable. |
| `TrailingAxle`, `ExtraAxles` and `ShowExtraWheels` | Keep four main wheel references. Give the trailing pair a positive spacing and [additional axles](Other-Vehicles.md#additional-axles) an array of local X coordinates in inches. Enable `ShowExtraWheels` to have Northline draw and customize those wheels. | Raise each axle separately and check suspension travel. Swap rims on the lift and reset to stock. |
| `Speed`, `Response` and `ViewDistance` | Reference speed in inches per second, control response and camera distance in inches. For `Plane` and `Heli`, use the [flight settings](#flight-settings) below. | Test on a real map at the original mass first |
| `NLWAppearance` | `FactoryPaint` uses RGBA values from 0 to 1. `Chassis` links to the body. Use `AtlasKey` for a shared map or `AtlasPath` for your own PNG. | Paint, dirt and decals |
| `NorthlineService` | Match `CarTitle` to the registration title and `PresetModel` to the unique root name. | Verify that different vehicles keep separate presets |

### Flight settings

Keep [Northline Vehicles](https://steamcommunity.com/sharedfiles/filedetails/?id=3856802766) in **Required Items**. The flight settings and component damage described here require Steam manifest `8117190296506227153` or a later release. Older projects can keep their existing `Speed`, `Response`, seats and part links. The updated controller supplies the defaults below when the optional fields are absent or zero. If you also support an older subscription, test that version separately and avoid depending on the new fields or HUD behavior there.

For `Plane` and `Heli`, set `Speed` to the intended sea-level speed in km/h divided by `0.09144`. For example, 300 km/h is about `3280.84` inches per second. The aircraft reaches its level-flight speed through the balance of thrust and drag. A dive can exceed it. Use `LinearDamping = 0` on the aircraft rigidbody for the stock calibration. Changing `ViewDistance` only affects framing. The wing calculation uses `WingSpanMeters` and rotor spin-up uses `DiscRadius`.

| Optional NLWDrive field | Meaning | Default |
|---|---|---|
| `WingSpanMeters` | Full wingspan in meters | 8 for a propeller plane, 10 for a jet |
| `StallKmh` | Reference stall speed in km/h with flaps retracted | 29.1% of the propeller plane's reference speed, 25% for a jet |
| `MaxNormalLoad` | Positive structural load limit in G, greater than 1 | 6 for a propeller plane, 8 for a jet |
| `ThrustRatio` | Peak thrust divided by weight | 0.43 for a propeller plane, 0.82 for a jet |
| `HighAltitudeKmh` | Jet speed at 11,000 m. A value above the sea-level speed in km/h enables afterburner. | 0, afterburner off |
| `RotorClimbRate` | Helicopter climb command in meters per second | 21% of the reference speed converted to m/s |

On a plane, a linked `Rotor` selects propeller behavior. Keep the nose and wing axes aligned with the root. Recheck takeoff, stall recovery, engine-off gliding and turns in both directions. Compare the signed `FlightLoad` and `AttackAngle` in degrees. The pilot warning thresholds (+5.5 G and −2.5 G) are independent of the structural limit. On a helicopter, verify that `Power` tracks rotor speed and `Collective` tracks blade pitch. Test coasting, braking to a hover and loss of the tail rotor. On a tandem, the aft rotor supplies lift.

Use the existing `NLWDamage` and one `NLWDrive` for planes, helicopters and tanks. Check local hit locations after moving the body, wheels, rotor hubs, jet outlets or turret. The host tracks component health and applies its effects. With a second player, verify that both clients see the same failures and repairs. Stop on dry ground, aim the service wrench at the body and left-click. A module repair seals leaks and preserves the remaining fuel. Burning vehicles and exploded wrecks cannot be repaired.

### Engine and gearbox tuning

The tuning menus require a subscription to [Northline Vehicles](https://steamcommunity.com/sharedfiles/filedetails/?id=3856802766) with the 2026-12-26 update (Steam manifest `5578865794999421788`) or later. Existing vehicles with `NorthlineService` can use them without changing their prefabs.

Set `CurbMass` and `MassOverride` to the vehicle's total mass **including the factory engine**. On a swap, the host subtracts the factory engine mass and adds the replacement and its upgrades. Keep `EngineTorqueScale` at 1 for standard ratings. Selecting parts sets the scale from their combined grades. A full Pro set gives 2.0 before boost and nitrous.

Keep the factory ratios in `Handling.ForwardRatios` and `Handling.FinalDrive`. The host stores a driver's custom settings separately in `NorthlineService.CustomRatios` and `CustomFinal`. The six-gear limit applies to the custom setup. Selecting Stock restores the complete factory gearbox. Test a swap, save the vehicle preset, reload it and check both mass and shift speeds.

## Equipment compatibility

| Base | Third axle | Hover flight | Fixed forward guns |
|---|---|---|---|
| Road | Yes | Yes | Yes |
| Hovercar | Yes | Built in and adjustable | Yes |
| Rocket | Yes | No | Yes |
| Fire | Yes | No | Built-in water cannon |
| Bike, Quad | No | No | No |
| Aircraft, watercraft, tank and trailer | Mode-specific running gear | Mode-specific physics | Equipment supplied by the selected template |

On `Road` you can combine all three options without changing the category. Set `HoverEnabled` to `true`, use a positive `Speed` and provide at least one local position in `Jets`. Hold **H** for roughly half a second. Flight requires a running engine and an intact fuel tank. Towing in either direction blocks flight. Set `FoldHoverWheels` to `false` to leave the wheels deployed. The car keeps its normal camera.

For fixed guns set `Armament` to `1`. Define local points in `Guns` and the barrel length in `Barrel`. The guns fire along the vehicle's forward X axis. The driver uses the left mouse button. The host checks input, seat occupancy, engine state, safety and service status. Northline supplies the effects and firing interval. Use a standard `Road` vehicle without flight or built-in guns for equipment from the military workshop. For armed aircraft start with `nlw_h_2` or `nlw_f_20`.

See [Sky Six](Sky-Six.md) for all three options in one project.

## Fitting a car

1. Set the body scale to 1. Check the origin and orientation. Change the renderer model and `Sandbox.ModelCollider`. Rebuild the convex hulls and the `FramePoints` and `FrameCounts` arrays. The counts must sum to the number of points.
2. Position all four main wheel centers. Match `Wheelbase`, `TrackWidth`, `RearTrackWidth`, `WheelRadius` and `RearWheelRadius`. Check suspension travel and the center of mass. Set the fuel tank, gearbox, final drive and power distribution in `Handling`.
3. Fit each `NLWSeat`, eye point, entry zone and exit. Check the doors, steering wheel, pedals, instruments and both cameras. Match `NLWLamps` and the bodygroups to the lights. Add [light sprites](Vehicle-Setup.md#add-light-sprites) for glows with their own size, color and intensity. Adjust `NLWAudio` and its sound paths. Move the engine, tank and glass damage zones in `NLWDamage`.
4. Configure `NLWAppearance` for paint and decals. Stock bodies use `AtlasKey` from the base subscription. For your own body, supply a 1024 × 1024 PNG and set up the projections. The [vehicle setup guide](Vehicle-Setup.md) covers the atlas, materials and service tests.
5. Check refueling, washing, repairs, wheel customization and preset saving and loading. For flight, check that wheel contact stops in the air and returns on landing. Test engine shutdown and driver exit.

## Drive mode checklist

| Mode and example | Parts and checks |
|---|---|
| Road · [Car](../Controllers/Car/) | Keep the four main hubs, steering geometry and running gear. Verify handling, fuel use, camera changes and service. |
| Bike · `nlw_r_9` | Preserve four distinct hub links arranged in front and rear pairs. Visible wheels use indices 0 and 2. Check the fork, hands, feet and lean. |
| Quad · `nlw_blazer` | Keep four separate hubs. Check the steering column, riding position and stability on slopes. |
| Fire · `nlw_rescue_12` | Keep the water cannon, `Turret`, `Cannon` and `NLWSignals`. Test rotation, elevation and water flow. |
| Heli · `nlw_frogger` | Link the body through `Housing` and `Shell`. Set `Rotor`, `Tail`, `DiscRadius`, `TailRadius` and `Yoke`. For tandem rotors, use `nlw_tandem_90` with `Tandem` enabled. Test clearances, hover, yaw and landing. |
| Plane · `nlw_s_3` | Set the propeller pivot and three wheels. On `nlw_f_20` keep all three entries in each of `GearHubs`, `GearPins` and `GearBoxes`, plus bones `gear_nose`, `gear_left` and `gear_right`. Test takeoff, gear retraction, low-speed flight and touchdown. |
| Airship · `nlw_aurora` and Pack · `nlw_vector` | Preserve propeller axes and directions. Position the pilot, camera and exits. Check altitude hold. |
| Hoverbike · `nlw_aggressor_mk3` | Keep `Fork`, `Headlamps`, `Rails`, `Jets` and `Armament = 5`. Check boost, altitude and the host's spawn restriction. |
| Water · `nlw_wave_2` | Set the waterline and rider height. Use a map with physical water. This example is a personal watercraft. |
| Tank · `nlw_t_42` | Keep ten `Hubs` points, five per side, and ten wheels. Test each track, the transmission and the cannon separately. Rotate the turret before testing armor hits and check the gun sight and reload timer. |
| Trailer · `nlw_utility` and `nlw_deck` | Leave out the driver's seat. Match `Hitch` to the tow ball or fifth wheel. Test coupling, reversing and release. |
| Hovercar · `nlw_deluxo` and Rocket · `nlw_voltic2` | Keep the road setup. Align the jets and test folding wheels or the booster, as appropriate. |

For piloted vehicles outside the road group, check `NLWPilot`, `DriverSeat`, `RiderSeats`, eye and exit markers, `Housing`, `Shell`, convex collision and sounds. See [Other vehicle types](Other-Vehicles.md).

## Vehicle controls from another add-on

Subscribe to [Northline Vehicles](https://steamcommunity.com/sharedfiles/filedetails/?id=3856802766) and list it as a required item. These calls need Steam manifest `318509920793204498` or later. Existing prefabs work without changes.

Only the host can change vehicle state. Each peer can listen for changes. Read the current value when attaching a dashboard, then subscribe for updates.

| Component | Host method | Current value | Subscribe |
|---|---|---|---|
| `NLWDrive` | `SetIgnition(bool)` | `EngineRunning` | `SubscribeEngineChanged` |
| `NLWLamps` | `SetHeadlights(int)` | `Mode` | `SubscribeHeadlightsChanged` |
| `NLWLamps` | `SetSignals(int)` | `Signals` | `SubscribeSignalsChanged` |
| `NLWPanel` | `SetOpen(bool)` | `IsOpen` | `SubscribeOpenChanged` |

For headlights, use 0 for off, 1 for low beam and 2 for high beam. For signals, use 0 for off, 1 for left, 2 for right and 3 for hazards. The engine callback reports actual running state. Turning on the ignition alone cannot start an empty car.

Road vehicles use the host's impact speed along the surface normal, limited by the collision impulse. A serious collision cuts the ignition. Check `CanStartEngine` before requesting a restart. A critical collision disables the engine until repair. A failed engine can catch fire when hit by another bullet. Test the placement of `NLWDamage.EngineCenter`, `EngineSize` and both pairs of wheel anchors on custom bodies. These positions determine where the flames and smoke appear.

The current Northline Vehicles subscription supplies the fire and restart logic. Read `NLWDrive.StalledUntil` and `NLWDamage.DetonateAt` as host-controlled deadlines in scene seconds. A zero value means the corresponding timer is inactive. Compare deadlines with `Time.Now`. The built-in prompt uses the local driver's radial menu binding.

Keep the action returned by each subscription. Call it when your component disconnects or changes vehicles. Call `Watch` with the new car when the driver changes vehicles.

```csharp
private Action stopListening;

public void Watch(NLWDrive car)
{
    stopListening?.Invoke();
    ShowEngine(car.EngineRunning);
    stopListening = car.SubscribeEngineChanged(ShowEngine);
}

private void ShowEngine(bool running)
{
    Log.Info(running ? "Engine running" : "Engine stopped");
}

protected override void OnDestroy()
{
    stopListening?.Invoke();
}
```

A failing handler logs a warning. The other subscribers still receive the update.

## Your own list in the Northline tab

Subscribe to [Northline Vehicles](https://steamcommunity.com/sharedfiles/filedetails/?id=3856802766) and add it to **Required Items**. Custom lists require the release of 2026-12-24 (Steam manifest `736220585098042267`) or later. A list appears after the stock categories and before **Settings**. Vehicles keep their original categories. Each player sees matching vehicles available in their session, including when searching. Service equipment stays in **Service**.

For the [Car example](../Controllers/Car/), add `Assets/scripts/studio_lists.csx` to your own project and include `scripts/studio_lists.csx` in **Resource Files**. Match the registration path of the [spawn card](../Controllers/Car/Assets/registrations/nlw_addons/studio/aster64.sent). Replace `studio` with your own author prefix in the class name, id, path and filename.

```csharp
public sealed class StudioVehicleLists : GameObjectSystem
{
    public StudioVehicleLists(Scene scene) : base(scene)
    {
        try { AddLists(); }
        catch (Exception ex) { Log.Warning($"Studio lists unavailable: {ex.Message}"); }
    }

    private void AddLists()
    {
        NLWMenu.AddList("studio.cars", "Studio cars",
            e => e.ResourcePath.StartsWith("registrations/nlw_addons/studio/"), "directions_car");
    }
}
```

Keep the call in a separate method. On older releases without `NLWMenu`, the constructor catches the missing call and the standard categories still work. You can omit this script if you only need the standard categories.

Use a unique, stable id. Registering it again replaces that list in place, including its filter and title. Pass a lambda for the filter and a Material icon name for the optional fourth argument. A fifth `Texture` argument replaces the icon. Keep filters fast and free of side effects. If a filter throws, Northline logs one warning and stops calling it until the list is registered again. Other lists continue working.

## Troubleshooting

- **No card in Q.** Check the registration, category, unique key, icon and both enabled subscriptions. Start in **All vehicles**. Some specialized filters depend on stock vehicle IDs.
- **The editor asks for a stock PNG.** Check `AtlasKey` against the original example. For a custom body, clear the key and set `AtlasPath` to a PNG that ships with your item.
- **Missing model.** Check path spelling, case, materials and **Publish → Files**. For shared models, enable the base on the host. Test on a client without local sources.
- **Flight, paint or guns do not work after an update.** Restart the Sandbox session to reload cached prefabs. Verify the base version, engine state, tow connections, service status, safety, open menus and the `Speed`, `Jets`, `Guns` and `Armament` fields.
- **The new body hits invisible obstacles.** Refit `FramePoints`, `FrameCounts` and the model collision. Verify the origin and scale.

[Release checklist](First-Addon.md#publish-on-steam-workshop)
