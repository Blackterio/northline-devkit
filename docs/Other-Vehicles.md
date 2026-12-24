# Building a motorcycle, truck, aircraft, boat or other Northline vehicle

Choose a base vehicle by **how it moves and what the driver controls**. To build a rescue helicopter, start from a helicopter with the right rotor layout and seats. To build a fire engine, start from the fire engine with its water cannon. Changing the menu category cannot add either system.

## 1. Choose a starting prefab

Follow [README.md](README.md) to create a separate Sandbox add-on. Find the matching key in the [vehicle catalog](Vehicle-Catalog.md) and copy its complete project folder. The right column shows the value to preserve on `NLWDrive.Kind`. If a road prefab omits that field, its default is `Road`.

| Vehicle | Base key | Kind |
| --- | --- | --- |
| Pickup, off-road buggy, monster truck | `bravado_bison`, `bf_dune_buggy`, `cheval_marshall` | `Road` |
| Van, box truck, tandem truck | `vapid_speedo`, `nlw_maibatsu_mule`, `nlw_mtl_pounder` | `Road` |
| Tractor with a fifth wheel | `jobuilt_hauler_270` | `Road` |
| Airport bus, taxi, armored van | `nlw_terminal`, `nlw_esperanto_taxi`, `nlw_riot` | `Road` |
| Sport bike, dirt bike, cruiser, patrol bike | `nlw_r_9`, `nlw_trail_450`, `nlw_cruiser_81`, `nlw_patrol_m_8` | `Bike` |
| ATV | `nlw_blazer`, `nlw_blazer_custom`, `nlw_blazer_hotrod` | `Quad` |
| Fire engine | `nlw_rescue_12` | `Fire` |
| Hover car, rocket car | `nlw_deluxo`, `nlw_voltic2` | `Hovercar`, `Rocket` |
| Small trailer, flat semitrailer | `nlw_utility`, `nlw_deck` | `Trailer` |
| Propeller plane, jets | `nlw_s_3`, `nlw_f_20`, `nlw_a_15` | `Plane` |
| Light, passenger, tandem or armed helicopter | `nlw_havok`, `nlw_frogger`, `nlw_tandem_90`, `nlw_h_2` | `Heli` |
| Blimp, personal flight pack | `nlw_aurora`, `nlw_vector` | `Airship`, `Pack` |
| Flying bike | `nlw_aggressor_mk3` | `Hoverbike` |
| Personal watercraft | `nlw_wave_2` | `Water` |
| Tracked tank | `nlw_t_42` | `Tank` |

The Hoverbike uses `Fork`, `Headlamps`, `Jets`, `Rails` and `Armament = 5`. Keep the host restriction on Aggressor spawning in mind when testing. The base add-on supplies the supported driving and flight modes. A new mode such as rail travel or diving would require changes to the shared Northline controller.

## 2. Make a working copy first

1. Give the vehicle its own author ID, vehicle ID, title, description and icon. Keep the starting vehicle's category and mechanical setup for the first run. If you have a choice of two similar models, pick the one with the right seat count and moving parts.
2. Open the project separately. Have the host enable both [Northline Vehicles](https://steamcommunity.com/sharedfiles/filedetails/?id=3856802766) and your add-on in Sandbox. Spawn the new entry next to the original. Confirm that each works independently. Test coupling for a trailer and entry, operation and exit for a powered vehicle.
3. Save this first working version outside your project. The prefab still points to shared Northline artwork and sounds. Put your own assets under unique paths such as `models/nlw_addons/studio/rescue/body.vmdl` relative to `Assets/`. Keep shared references in place until you replace them.
4. Edit your own `.prefab`. Keep its root `Sandbox.Rigidbody`, one `NLWDrive` and the existing component references. Change the models on the linked objects in place. If you replace an object, reconnect every field pointing to it. An identical object name does not restore a link.
5. Keep your working copy under version control. Compare updated examples with your own files before replacing anything. Check that the `.sent` points to your prefab and icon and that `NorthlineService.PresetModel`, where present, still uses your own identity.

Use **inches** for distances. At the vehicle root, **+X points forward, +Y left and +Z up**. Keep child pivots in their parent's local space. Match the starting prefab's origin and orientation in your modeling tool. A craft's visible shell can sit well above the root. Moving the root to the center of the mesh can change how it lands or floats.

## 3. Fit the body, collision and driver

For every occupied vehicle, use **Object** network mode on the root and **Snapshot** on each driver and passenger `SeatPosition` object. This also applies when `NLWPilot` is on the root and the seat marker is a separate child. Check that the host sees the second player in the same seat.

### Road vehicles, bikes, ATVs and special cars

Follow [Vehicle-Setup.md](Vehicle-Setup.md) for bodywork, suspension, materials, lights, sound and service setup. Use the measurements and component layout from your chosen prefab. The Aster measurements in that guide apply to the Aster only.

1. Match the body renderer and `Sandbox.ModelCollider.Model` to your new body. Refit the collision hulls and the corresponding `FramePoints` and `FrameCounts`. Check the chassis references on `NLWDamage`, `NLWAppearance` and `NLWLamps`. Preserve `NLWRig` where supplied.
2. Reposition the four hub objects and set `Wheelbase`, `TrackWidth`, `RearTrackWidth`, `WheelRadius` and `RearWheelRadius` to suit the new geometry. Follow the special bike and tandem layouts below. Adjust `CurbMass` and the rigidbody mass together before tuning suspension.
3. Keep `DriverSeat` and the `RiderSeats` list connected to the appropriate `NLWSeat` components. Fit `SeatPosition`, `EyePosition`, `PreferredExit` and `ExitPoints`. Move each entry panel and its interaction box to the corresponding door or riding position. Check the driver in both camera views.

### Aircraft, flight packs, watercraft, tanks and trailers

1. Set `NLWDrive.Housing` to the shell object. Assign your `.vmdl` to the shell renderer and put the same resource path in `NLWDrive.Shell`. Keep the original renderer type, especially on aircraft with skinned landing gear. Preserve the shell offset when the new mesh uses the same origin.
2. Refit the root `Sandbox.HullCollider` components to the new shape. Each convex piece needs at least four points enclosing a volume. Inspect any `Sandbox.BoxCollider` components individually. Some belong to landing gear or passenger interaction. Keep moving parts clear of fixed hulls.
3. For a powered craft, retain the root `NLWPilot`. Its `SeatPosition` and `EyePosition` refer to separate objects. Place the two exit points clear of the body and moving parts. Keep the driver in `DriverSeat` and `RiderSeats`. Check every additional passenger's `NLWPilot`, interaction box and exit. A trailer has no pilot.
4. On powered craft, check `NLWDamage.Drive` and `Chassis`, then move the engine, tank and glass damage regions. Keep `NLWAudio.Car` connected to the drive. If replacing engine sounds, check both `Engine` and `LoadSound` on the drive and the idle, low, high and coast sounds on `NLWAudio`. Use valid `.vsnd` paths.
5. Keep matching arrays in the same order. For example, each `LensKeys` entry corresponds to a `LensZones` entry, and each `Wheels` entry has a matching `WheelRadii` value where the base uses them. Test the original `Speed`, `Response` and `ViewDistance` first. Change one value at a time. `Speed` participates in motion calculations and is not a speedometer reading in km/h.

## 4. Fit the parts specific to your vehicle

### Motorcycle or ATV

1. On a bike, keep all **four** entries in `Wheels`. Hubs 0 and 1 share the front position, and 2 and 3 share the rear position. The visible wheel models sit under hubs 0 and 2 on `nlw_r_9`. Keep each pair together on the centerline. On a quad, keep four distinct wheel positions.
2. Move the bike's `Fork` pivot to the steering head. Align `ForkAxis` with the steering stem. On `nlw_blazer` the `Fork` link points to the steering column. Retain the quad's own steering setup.
3. Fit `Grip` and `Peg` to the handlebars and footrests. Review `Sweep` and `Toe` against the rider pose. Check the hands and feet while turning, accelerating and braking. On the bike, watch the front wheel through a full turn and check the lean at speed.

### Trucks, utility vehicles, buses and service vehicles

1. Start from the closest road layout. An airport bus body does not create passenger seats. The stock `nlw_terminal` has one entry in `RiderSeats`. To add passengers, give each a separate seat, eye, exit and entry interaction, then add its seat reference to the list.
2. For tandem rear axles keep four main wheel entries. Set `TrailingAxle` to the positive distance between the rear axles. The controller builds the trailing pair. The Pounder uses `57` inches. On a renamed Hauler, verify `TrailingAxle` is set to `59.8` for stock spacing. The original Hauler has a fallback tied to its exact title. Each tandem side shares **one** spring: the drive wheel and its trailing wheel act as a single support, so size `SpringRate` and `DampingRate` for four supports, not six. For an axle beyond those, such as the middle drive axle of an 8x6 or the second steering axle of an 8x2, add its position along the vehicle to `ExtraAxles`, in inches from the root. It shares the spring of the nearest main axle on each side, so the body follows the average height of the group. The controller does not draw these wheels: add your own models and place them on the ground with `NLWGround.Sweep`.
3. Set `MaxTireSink` on heavy vehicles. It caps how deep the tires sink into grass, soil, sand and mud, in inches. At zero a heavy bus sinks about six inches in soil. The Pounder and the airport bus use `2.7`.
4. Place `FrontSocket` and `RearSocket` just beyond the corresponding ends of the body. For a tractor preserve `FifthWheel` and place `Saddle` at the coupling point above the frame. Test the matching trailer through a tight turn.
5. For patrol lights and sirens choose a prefab already equipped with `NLWSignals`, such as `nlw_patrol_m_8`. Reposition its light objects. An armored body, a taxi sign or an emergency paint scheme alone adds no special controls.

### Fire engine

1. Keep `Kind` set to `Fire` and preserve `Armament = 4` for the water cannon. Verify that `Turret` turns in yaw and its `Cannon` child pivots in pitch.
2. Set `Mount` to the pivot in vehicle coordinates and `Barrel` to the distance from the pivot to the nozzle. Refit the `NLWSignals` lights and check the water stream at low and high elevation.

### Hover car or rocket car

1. Preserve the road setup, including all four wheel pivots. On the hover car, leave clearance for the wheels to fold and move the two `Jets` positions to the outlets. Test deployment, altitude control, landing and return to driving.
2. On the rocket car keep `NitroInstalled` and align the rear `Jets` position with the nozzle. Check boost, braking and recovery. Features tied to a specific factory preset, such as the special engine check for `nlw_deluxo_time`, may be unavailable under a new ID.

### Trailer

1. Keep `Kind = Trailer` and the unpowered root. Place `Hitch` at the front attachment point. Set the main `WheelRadius` as well as the individual radii. The contact checks use the main radius.
2. Pair `Deck = false` on the small trailer with a road vehicle fitted with a rear hitch. Pair `Deck = true` on the flat semitrailer with a tractor's fifth wheel. Match the hitch height to `RearSocket` or `Saddle` on the towing vehicle.
3. Align the couplings at low speed. Check attachment, braking, reverse turns, lights, release and stability when parked. If the trailer swings or jumps, inspect overlap between the tractor and trailer hulls before changing mass.

### Plane

1. For a propeller plane use `nlw_s_3`. Put `Rotor` on the propeller shaft so it spins about the forward axis. Place `Yoke` in the pilot's reach and move the three wheel objects and their collision shapes. Keep this plane's fixed gear layout.
2. For a retractable jet use `nlw_f_20` or `nlw_a_15`. Preserve **three** aligned entries each in `GearHubs`, `GearPins`, `GearBoxes` and `Wheels`, ordered nose, left, right. Set hub centers, hinge positions and the corresponding box collider links. Match the skinned gear bones `gear_nose`, `gear_left` and `gear_right`.
3. Align `Jets` with the exhausts. Where present, move `Guns` and `Rails` to the matching outlets on the model. Test taxiing, takeoff, gear movement in flight, slow flight and touchdown. The controller prevents gear retraction on the runway.

### Helicopter

1. Place `Rotor` at the main hub and `Tail` at the tail rotor. Set `DiscRadius` and `TailRadius` to the blade lengths measured from each pivot. Check rotor clearance against obstacles and the cabin.
2. For a tandem helicopter start with `nlw_tandem_90` and preserve `Tandem = true`. The `Tail` link is the second horizontal rotor in this configuration. On a conventional helicopter it spins on a different axis.
3. Align `Yoke`, the pilot and every passenger. Test lift, hover, yaw, forward flight and landing. Check any original equipment separately. For example, `nlw_lift_70` has no lifting magnet.

### Airship or personal flight pack

1. Keep both `Rotor` and `Tail` links. On `nlw_aurora` these are opposing propellers. Place each pivot on its shaft. On `nlw_vector` keep the two fan positions and the original `Tandem` setting.
2. Fit the pilot and camera to the cabin or harness. Check the pack's `Grip` and `Peg` positions. Test climb, descent, yaw and stopping at altitude. Make sure both exits clear the hull or fans.

### Watercraft

1. Start from `nlw_wave_2` for a small powered craft. Fit the hull around the original waterline, then move the pilot, grips, footrests and exits. Leave the wheel list empty.
2. Test in a map with a working water volume. The controller samples water at the root and at 5, 10, 15 and 20 inches above it. A decorative water surface may produce no buoyancy. If the craft sits too high or low, check the volume and shell offset first.
3. Check rest, acceleration, turns, beaching and re-entry. This mode models a personal watercraft. A long ship needing independent bow and stern buoyancy would require additional controller support.

### Tank

1. Keep **ten** `Hubs` positions and **ten** matching `Wheels` references. Order the first five on the left and the next five on the right, rear to front on each side. Follow the reference array order even when the child names appear in a different order. The track simulation requires ten hubs.
2. Retain `Turret` and its `Cannon` and `MachineGun` children. Place `Mount` at the turret pivot, set `Barrel` to the main muzzle distance and check `MachineMuzzle` in the secondary gun's local aim frame. Preserve the tank's `Armament` setting.
3. Drive across uneven ground, turn in place and check both tracks. The shell material needs to consume the controller's `BogieL`, `BogieR` and `Belt` attributes for the original animated track effect. Check turret rotation and elevation for clipping.

## 5. Verify the separate add-on

- Spawn both the original and your version. Check the new title, icon and saved identity. The starting category determines the normal registration path. Extra service and armed-vehicle lists can depend on exact base resource paths.
- Test the relevant steps above as the host and with a second player. Check entry from both sides where available, passenger cameras, exit clearance, moving parts, sound, damage and respawning. For a trailer check the connection from both clients.
- Repeat on a clean client with only the required content. Missing meshes or sounds usually point to a local-only path, a missing dependency or a resource omitted from your package. Check custom files referenced by string paths as well as objects linked in the editor.
- Publish your own item and list **Northline Vehicles** (`3856802766`) under Steam **Required Items**. Include only your project's resources and appropriate credits. Leave the shared controllers, base assets and Workshop ID with the original add-on.
