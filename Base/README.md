# Northline Vehicles

[Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3856802766) · [Vehicle Dev Kit](https://github.com/dispersivia-oss/northline-devkit) · [Player guide](#player-guide) · [Vehicle credits](#additional-model-credits)

Northline adds 170 vehicles, a fuel pump and two service lifts to Sandbox in s&box. The host enables the add-on for the session. The Workshop item includes vehicle models, collision meshes, sounds, scripts and service menus. It runs in Sandbox without external mounts, a separate code installation or a custom startup scene.

## Source snapshot

**Workshop release 2026-12-27** (UTC+03:00) · Steam manifest `6542282280791413381` · Tested with s&box 26.12.26

**Multiplayer and mounted weapons**

Machine guns and miniguns fitted at the military workshop now damage targets for both the host and connected drivers. A passenger changing seats no longer interrupts the driver’s radial menu. Seats recover their exit points when a vehicle arrives in several network updates.

This release also restores lights on five cars for joining players, synchronizes both exhaust stacks on the JoBuilt Hauler 270 and improves the precision of side-facing passenger seats in four helicopters.

**Vehicle dirt visibility** · Steam manifest `961558583553044774`

You can now hide dirt on bodywork, windows and wheels. Open **Q → Northline → Settings → General → Performance** and turn off **Show dirt on vehicles**. The game saves your choice locally. Other players keep their own settings.

**Smoother motion blur at high speed** · Steam manifest `7257841632043205619`

The chase camera keeps the vehicle sharp while motion blur builds gradually around it. This removes the rectangular patch of sharp road that appeared at high speed, especially with nitro active.

**HUD settings memory fix** · Steam manifest `560186152542038394`

Opening **Q → Northline → Settings → HUD** could cause the game to freeze as the menu created more and more nested panels. The color and scale controls now show only the four intended sliders. Thanks to [Blackterio](https://github.com/Blackterio) for identifying the cause and contributing [the fix](https://github.com/dispersivia-oss/northline-devkit/pull/15).

**Aircraft controls and component damage** · Steam manifest `8117190296506227153`

Point the mouse to guide a plane or helicopter. Hold **Alt** to look around without changing course or **Ctrl** to zoom. Tight turns cost airspeed. A flashing G warning and dark or red edges signal sustained loads. The crew display highlights damage to aircraft and Rhino components, including wings, rotors, tracks and the gun.

**Dashboard settings** · Steam manifest `3112060782925670597`

Open **Q → Northline → Settings → HUD** to set the color and scale for each vehicle group. Pilots and tank crews use dedicated instruments. Road vehicles offer **Northline** and **Mesa** dashboards. Watercraft also offer a full-screen **Tactical** display.

**Collision damage and fire** · Steam manifest `4624895600256394378`

Serious collisions now cut the ignition and display the driver's radial menu key for a restart. Critical collisions disable the engine until repair. Burning fuel can ignite a nearby car. Each subsequent shot to a failed engine has a 50% chance of starting a fire. The body chars before the explosion, which shakes cameras within 20 metres.

**Chase camera speed effects** · Steam manifest `371162303676626633`

The chase camera now pulls back and widens its field of view as you accelerate from 120 to 200 km/h. Nitro and hard acceleration intensify the effect. It holds at steady speed and fades as you slow down. Open **Q → Northline → Settings → Camera → Speed effect** to adjust the view, motion blur, colors and camera shake.

**Engine tuning and suspension** · Steam manifest `5578865794999421788`

On the service lift, open **Engine and gearbox** to upgrade six groups of engine parts or tune a gearbox with up to six forward gears. Engine swaps use the replacement's torque curve and mass. With the same unmodified V12 6.5 R, the Futo and Gauntlet Facelift both produce 843 hp. Their different weights give them 717 and 430 hp per tonne, respectively.

The suspension now uses measured wheel travel to control damper forces at road joints. In a local test at a fixed 120 km/h, the stock Dukes Jalopy's peak vertical displacement over 3 mm joints fell from 13.2 cm to 0.4 cm.

**Earlier wheel physics benchmark** · Steam manifest `7533949821466174556`

Wheel and suspension calculations took **72% less CPU time** in a local test with 24 moving vehicles and 144 wheels. The fleet included eight cars, eight six-wheel trucks and eight trucks with an additional axle. Each wheel still checks for ground contact on every physics step at 50 Hz.

| Metric | Previous release | This release |
| --- | ---: | ---: |
| Wheel and suspension time per step, mean | 25.29 ms | 7.00 ms |
| Wheel and suspension time per step, 95th percentile | 33.56 ms | 7.93 ms |
| Full physics step, mean | 46.34 ms | 13.57 ms |
| Steps longer than 20 ms | 300 of 300 | 0 of 300 |
| Average frame rate | 7.5 FPS | 19.1 FPS |

Each run used a single local host on a flat surface with one seated driver per vehicle. We measured 300 steps after warmup and timed the wheel solver in separate instrumented runs. Results vary with hardware, scene complexity and background load. A separate controller test at the final vehicle positions recorded an increase in temporary allocations from 9,803 to 13,030 bytes per vehicle per call. The test did not establish a sustained reduction in memory use.

Engine sounds travel 50% farther on all 168 powered vehicles. On most cars the range increases from 142 m to 213 m. Both emergency siren tones reach up to 381 m. The default volume is 35% for rolling tires and 25% for wheelspin and skidding. At the same slider settings, gunfire and missile launches are 30% louder and explosions are 40% louder. Breaking glass no longer silences a vehicle explosion.

The optional [`NLWLightSprites` component](../docs/Vehicle-Setup.md#add-light-sprites) adds individual glows for headlights, running lights, brake lights, reverse lights and indicators. Sprites follow moving panels, lamp damage, repairs and workshop colors. Existing vehicles keep their lighting. Thanks to [Blackterio](https://github.com/Blackterio) for [PR #14](https://github.com/dispersivia-oss/northline-devkit/pull/14).

Motorcycles now support front and rear wheel tuning on the service lift. Trailing wheels follow the rear axle. For [additional axles](../docs/Other-Vehicles.md#additional-axles), enable `ShowExtraWheels` to apply the nearest axle’s settings. [Seat transfers](../docs/NLWDrive.md) work in both directions between `NLWSeat` and `Sandbox.BaseChair`. Thanks to [Blackterio](https://github.com/Blackterio) for [#9](https://github.com/dispersivia-oss/northline-devkit/pull/9) and [#13](https://github.com/dispersivia-oss/northline-devkit/pull/13).

This editable project matches the [Northline Vehicles release on Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3856802766). Open **Q → Northline → Settings → General → Interface** and turn off **Show vehicle HUD** to hide gauges, prompts and weapon sights. The setting is saved per player. **Keymap**, **Camera**, **Audio** and **HUD** have their own tabs under **Settings**. Hosts also have a **Server** tab.

Heavy vehicles retain suspension support when tires sink deep into [soft ground](../docs/Other-Vehicles.md#trucks-utility-vehicles-buses-and-service-vehicles). A driver in a plain `BaseChair` can turn their head without pulling their hands off the wheel. The flashlight key controls the headlights in vehicles without `NorthlineService`.

For a quieter custom engine, [configure `NLWAudio.RideMix`](../docs/Vehicle-Setup.md). Thanks to [Blackterio](https://github.com/Blackterio) for [#8](https://github.com/dispersivia-oss/northline-devkit/pull/8), [#10](https://github.com/dispersivia-oss/northline-devkit/pull/10), [#11](https://github.com/dispersivia-oss/northline-devkit/pull/11) and [#12](https://github.com/dispersivia-oss/northline-devkit/pull/12).

Existing presets retain the previous fixes for vinyl on moving panels, gear lever animation and handbrake animation.

All 12 car engines and three stock motorcycle profiles blend the original Northline loops with field recordings. The original sound leads at idle and on deceleration. The mix also restores part of the original sound to 24 aircraft and specialty vehicle tracks. The Workshop package keeps the recordings in 48 kHz, 16-bit PCM. See [LICENSE](LICENSE) for credits. Existing presets and vehicle projects pick up the changes automatically.

All 12 engines have new meshes and illustrated previews. Each of the five superchargers uses the mounting plate and belt drive for the selected engine. The two turbochargers share a new material with the engines. Existing saves and vehicle projects need no changes.

The [first-person camera](../docs/Players.md#settings-and-service) follows the direction of travel during slides, eases back under acceleration and leans forward under braking. Existing vehicles pick up the changes without prefab edits.

Authors can add [custom vehicle lists](../docs/NLWDrive.md#your-own-list-in-the-northline-tab) above **Settings**. Searches stay within the list, and a broken filter stops after one warning. Thanks to [Blackterio](https://github.com/Blackterio) for [PR #7](https://github.com/dispersivia-oss/northline-devkit/pull/7). In road cars the driver reaches for the lever before a shift. The gear display and first-person click now coincide with engagement.

Players can remap 49 vehicle controls in **Q → Northline → Settings → Keymap**. Parked vehicles spend less time updating damage and exhaust effects. The Sandbox Color tool can tint a body on the vehicle root. A static steering wheel can turn with the driver's hands, and braking works without a separate brake light array. Road vehicles without a service component can use the built-in horn binding. Thanks to [Blackterio](https://github.com/Blackterio) for contributions #1, #2, #3 and #5.

Vehicle authors can use [host controls and change notifications](../docs/NLWDrive.md#vehicle-controls-from-another-add-on) and configure [up to 64 breakable glass panes](../docs/Vehicle-Setup.md#7-fit-the-fuel-system-damage-zones-and-windows) per vehicle. Thanks to [Blackterio](https://github.com/Blackterio) for contributions #4 and #6.

For multiplayer, the host attaches each rider to the seat anchor before handing control to the rider. When updating an older [vehicle project](../docs/Vehicle-Setup.md), keep the root in **Object** mode and set each `SeatPosition` object to **Snapshot**. Test entry, driving and exit with a second player.

Open [northline_workshop.sbproj](northline_workshop.sbproj) directly in the s&box editor and let it compile the assets. The parent game supplies the Sandbox scene. The project retains the official Workshop ID. For your own vehicle, copy one [example](../Controllers/), assign a unique project identity and publish a separate Workshop item that requires Northline Vehicles.

| Path | Contents |
| --- | --- |
| [northline_workshop.sbproj](northline_workshop.sbproj) | Add-on settings, resource rules and Workshop metadata |
| [Assets/scripts](Assets/scripts/) | Vehicle controller, spawn menu and service tools |
| [Assets/models](Assets/models/) | Model definitions, DMX meshes, levels of detail, OBJ collision hulls, materials and textures |
| [Assets/registrations](Assets/registrations/) and [Assets/vehicles](Assets/vehicles/) | Spawn entries, vehicle and service prefabs, artwork and in-game localization |
| [Assets/sounds](Assets/sounds/) | 189 WAV source clips |
| [Assets/shaders](Assets/shaders/), [Assets/surface](Assets/surface/) and [Assets/ui](Assets/ui/) | Shaders and includes, surface properties, styles, icons and the radio page |
| [Tools](Tools/) | Optional host utility for importing public Steam badges |

Keep each .meta file with its asset to preserve its identifier. The editor regenerates compiled resources and local caches. This snapshot omits local editor preferences and Blender file paths embedded in PNG metadata. The [authoring examples](../Controllers/) and [catalog](../Catalog/) are separate projects and depend on Northline Vehicles.

The [license and credits](LICENSE) distinguish the software from third-party models, textures and audio. Check the original terms before redistributing assets.

## In game

Open **Q → Northline** to spawn a vehicle. Press **E** by the door to get in, **WASD** to drive and **B** or **V** to switch cameras. Hold the middle mouse button to open the radial menu.

Find the Rhino tank under **Special vehicles**. To fit a regular car with armor, tracks or machine guns, spawn the **Military workshop** under **Service**, park on the wide lift and press **R**.

## Working with the project

Open [northline_workshop.sbproj](northline_workshop.sbproj) in the s&box editor. This is the editable base project for `facepunch.sandbox`. The editor builds the compiled assets locally.

Follow the [Dukes registration](Assets/registrations/nlw/dukes.sent) to its [prefab](Assets/vehicles/nlw/dukes.prefab) to see how a vehicle uses the [shared controller](Assets/scripts/northline.csx). The [spawn menu](Assets/scripts/nlw_menu.csx) and [workshop tools](Assets/scripts/nlw_tools.csx) use the same vehicle definitions.

To create a separate vehicle, start with the [public examples](https://github.com/dispersivia-oss/northline-devkit/tree/main/Controllers). Vehicle authors publish their own items and list Northline Vehicles as a required item. The host enables both subscriptions. [Sky Six](https://github.com/dispersivia-oss/northline-devkit/blob/main/docs/Sky-Six.md) demonstrates optional hover flight, a third axle and fixed guns on a road chassis. The base also resolves shared weather maps through `AtlasKey` and supports custom third-axle wheel models through `TrailingWheelModels`.

See [LICENSE](LICENSE) and the [vehicle credits](#additional-model-credits) for attribution. Third-party models, textures and audio retain their original terms.

## Player guide

Open **Q → Northline → Settings → Keymap**, select an action and click a key on the diagram. Teal keys have assignments. The selected key lights up in amber. For an occupied key, confirm the swap or pick another key. **Restore key** restores one default and **Reset all** restores the whole layout. Changes are saved locally for each player. Sandbox still handles reserved keys and vehicle entry with **E**. This guide lists the default shortcuts.

[Vehicle controls](#vehicle-controls) · [Military workshop](#military-workshop) · [Driving](#driving) · [Settings](#settings-and-tuning) · [Service](#fuel-and-service) · [Customization](#workshop-customization) · [Steam badges](#steam-badges)

Bodywork and stock wheels automatically switch detail levels at approximately 25 and 60 meters from the camera. Your own vehicle stays at full detail. Empty vehicles with the engine off go to sleep on stable, level ground. The suspension wakes when someone gets in, the vehicle moves or the support underneath it disappears.

### Finding a vehicle

- **Dukes** includes the two-seat Dukes Jalopy with an exposed V8 and off-road tires. To remove or restore its trunk stripes, choose **Body → Stripes** in the workshop.
- **Sports cars** and **Other aircraft** both include the Northline Deluxo Time Machine. It has twin headlights, illuminated arcs, date displays and a distinct stock V6 sound. Hold **H** with the engine running to switch flight modes.
- **Special vehicles** includes the Albany Esperanto Taxi. Motorcycles, planes and helicopters have their own categories. The 147 road vehicles share instruments, radial menus, fuel and service systems. Motorcycles use their own wheel and balance settings and support servicing, presets, paint, vinyl, lights and engine tuning.

Hosts can enable **Q → Northline → Settings → Server → Vehicle spawning → Prevent players from spawning the Aggressor**. By default everyone can spawn it. With the restriction enabled, only the host and administrators can create one. Existing bikes stay in play. The game saves the host's choice.

Under **Q → Northline → Settings → General → Performance**, turn off **Show dirt on vehicles** to hide dirt on bodywork, windows and wheels. The game saves this setting for each player. Turning it back on shows the current dirt level, including any changes from driving or washing.

Use **Q → Northline → Settings → General → Performance → Preload textures** to disable background loading of vehicle materials and textures if memory is tight. This option starts enabled and is saved per player.

## Vehicle controls

Press **E** by a car door, motorcycle saddle or aircraft body to board. **B** or **V** changes the camera.

When driving a road vehicle, tap **E** once to get out and turn off the engine. Tap **E** twice within 0.35 seconds to leave the engine idling. It will keep consuming fuel. In both cases the steering wheel and front wheels retain the angle they had on the first press.

| Vehicle or feature | Controls |
|---|---|
| Imponte Deluxo | Hold **H** for 0.45 seconds and release. The wheels rotate and the car stays in flight. **Space** climbs, **Ctrl** descends, **W/S** control thrust and **A/D** steer. Descend near the ground and hold **H** again to land. Use the radial menu for the horn. The engine is under the rear glass cover. |
| Coil Rocket Voltic | Hold the nitro key, **Alt**, for rocket thrust. The dashboard shows charge and recovery. |
| Nagasaki Blazer | Find the standard, Custom and Hot Rod versions under **ATVs**. Each wheel has its own ground contact. |
| Aggressor Mk III | Find it under **Other aircraft**. **W** accelerates, **S** brakes and reverses, **A/D** bank into turns and the mouse aims. **Space** climbs and **Ctrl** descends. Release both to hold altitude. **Shift** gives a short boost. Ease off the throttle to recharge. Either mouse button fires a missile. Hold the reticle over a player, NPC or Northline vehicle until the double beep at 100% lock. Without a lock, missiles fly straight. The launch interval is five seconds. |
| Plane | **W/S** adjust throttle. Steer on the runway with **A/D** or **←/→**. Hold **W** and guide the ring just above the horizon to take off. On the P-996 LAZER, hold **Shift** at full throttle for afterburner. **Space** applies the air brake in flight. On the runway it cuts afterburner, reduces throttle and applies the wheel brakes. |
| Helicopter | Allow 4–5 seconds for the rotors to spin up. **W** climbs and **S** descends. Release both near level flight to hold altitude. Point the nose down to accelerate. The helicopter coasts when you level out. Hold **Space** to brake and hover. |
| Planes and helicopters | Point the mouse where you want to go. **A/D** roll, **↑/↓** lower and raise the nose and **←/→** control yaw. Hold **Alt** to look around or **Ctrl** to zoom. |
| Airship and jetpack | **W/S** change altitude. Release both to hold it. **A/D** move sideways, **↑/↓** move forward or back and **←/→** turn. Aim below the horizon to accelerate or above it to reverse. **Space** brakes and holds position. The unarmed jetpack responds quickly. The airship carries momentum. |
| Armed aircraft | Left-click to fire. On missile-equipped aircraft, right-click to launch a missile. |
| Tank | **W/S** drive. **A/D** turn even at a standstill. Aim the turret with the mouse. Left-click fires the cannon and right-click fires the upper machine gun. **B** or **V** switches to the gun sight. In third person, a white cross predicts the impact point and a thin arc shows reload progress. The gunner’s sight shows range, elevation, azimuth and reload time. **AP FAIL** indicates a disabled cannon. |
| Landing gear | On the P-996 LAZER and B-11 Strikeforce, press **G** to retract or extend the gear. Wait until clear of the runway before retracting. Check for a downward arrow on the instrument panel before landing. The Mallard has fixed gear. |
| Motorcycle | **W/S** control throttle and braking, **A/D** steer. While moving, hold **W + ↓** to lift the front wheel or **S + ↑** to lift the rear wheel under braking. **←/→** adjust lean. The arrow keys rotate the motorcycle in the air. A hard impact or rollover can throw the rider off. |
| Signals | Hold **H** for the horn. Use the radial menu for the Deluxo's horn. On emergency vehicles, **J** toggles the beacons and **K** cycles through the siren tones and off. |
| Cargo | Open both rear doors of the Maibatsu Mule or MTL Pounder, place cargo on the floor and close the doors before moving. |
| Taxi, bus and fire engine | Use **WASD** and **Space**. The taxi has four working doors. Tap **E** to enter or hold it to open or close a door. On the fire engine, aim the water cannon with the mouse and left-click to spray. |
| Lights | Tap the flashlight key to toggle headlights. Hold it for 0.35 seconds to switch between low and high beams. Models with brake and reverse lights use them automatically. |
| Small trailer | On the lift, select **Towing → Tow hitch**. Align the tow ball with the drawbar and press **R** from the driver's seat or beside the hitch. Hold **R** for about 0.7 seconds to uncouple. |
| Flat Trailer | Back the JoBuilt Hauler 270's fifth wheel under the kingpin and press **R**. Hold **R** to release. The tractor already has the required coupling. |
| Winch | On the lift, choose **Towing → Winch**. This removes the tow hitch. Reverse toward either end of an empty vehicle. Within 5 meters, press **R** at low speed to attach the cable. Press it again to release. |
| Personal watercraft | Spawn on water. **W/S** control thrust and **A/D** change heading while moving. |

Hold the **middle mouse button** to open the current vehicle's radial menu. Point at a sector and release. Right-click to cancel. Passengers can change seats. Additional options include a weapon safety switch, helicopter hover lock, aircraft air brake and tank parking brake.

**Full throttle without Shift** reverses the default throttle behavior. Normally **W** gives half throttle and **Shift + W** gives full throttle. With this option enabled, **W** gives full throttle and **Shift + W** gives half. This per-player setting affects keyboard input on the road, in tanks and on personal watercraft. In aircraft, **W** continues to control thrust or altitude.

### Flying by the instruments

The ring marks your mouse command. The plane banks to follow it. The cross shows where the gun or nose points. The small winged marker shows the plane's actual flight path or a helicopter's drift relative to the camera. On approach, watch this marker, the descent rate and ground clearance. Altitude is relative to the map origin.

Hold **Alt** to look around without changing your mouse command. Release it to ease back to the flight view. Zooming with **Ctrl** reduces sensitivity and shake. Under **Q → Northline → Settings → Camera → Speed effect**, adjust **Camera pullback and FOV** and **Camera shake** separately. In flight the effect scales with the aircraft's own speed range and increases on afterburner.

Tight turns cost speed. Extended gear and the air brake increase drag. Flaps deploy automatically at low speed. To recover from a stall, release **↓**, lower the nose, increase throttle and regain speed before gently leveling out.

The load warning appears above **+5.5 G** or below **−2.5 G**. Sustained positive G darkens the view. Negative G turns it red. The pilot can temporarily lose control. Ease out of the maneuver to recover. Exceeding the airframe's load limit for too long damages the wings.

### Damage and field repairs

The vehicle diagram marks damaged components in yellow or orange and failed components in red.

- **Planes.** A damaged wing loses lift and the plane rolls toward it. Control surface damage limits maneuvering. A failed landing gear actuator can jam the gear. If the engine stops, keep enough speed to glide and choose a landing site.
- **Helicopters.** Losing a conventional tail rotor causes a spin. On the tandem Cargobob the rear rotor also provides lift. If the engine fails, air flowing up through an intact rotor during descent can keep it turning. Leave room to level out.
- **Rhino tank.** Impact location and angle affect armor penetration. Losing a track limits movement. Turret and cannon failures affect aiming and firing independently. A destroyed ammunition rack can detonate.

Leave a burning vehicle. For field repairs, stop on dry ground, equip the **Wrench** from **Q → Northline → Service**, aim at the body and left-click. Keep the vehicle in view until the job finishes. Repairs restore components and seal leaks. Lost fuel must be replaced separately. Burning vehicles and exploded wrecks cannot be repaired.

## Military workshop

Open **Q → Northline → Service → Military workshop**. Drive a regular car onto the wide rails, stop and press **R**. Wait for the lift to rise. Select a section with the mouse or **W/S** and **Enter**. Use **−/+** or **A/D** to change options. **Backspace** returns to the menu and **R** lowers the car.

- **Tracks** let you turn in place. Release the throttle and brake, then hold **A** or **D**. The two sides move in opposite directions. While moving, the difference in drive force between the sides steers the vehicle, including in reverse. The rollers and track belts follow the terrain. Two long tracks limit top speed to half of stock. Four short tracks allow two thirds of stock. Switching back to wheels restores speed and tire settings.
- **Suspension and wheels** let you raise the body by up to 102 cm, increase tire diameter to 180% and width to 205% of the current values. Off-road vehicles and pickups have more downward wheel travel over rough ground. Pickup rear wheels tilt with the axle.
- **Cheval Marshall** has front and rear axles that follow the wheels. When driving over another Northline car, the tires transfer their load to the vehicle underneath. Heavy pressure can dent the body if the server allows body damage. This effect is disabled on a lift.
- **Camber** changes under load. The top of the wheel tilts inward as the suspension compresses and outward as it extends. Softer springs allow larger changes. In the regular workshop, adjust **Spring stiffness** per axle from 70% to 150%. The military workshop applies it to the whole car. Stock is 100%. The original camber setting is retained. Sports cars and supercars limit tilt and engage the bump stops earlier.
- **Body protection** adds dark armored glass with viewing slits. Removing the protection restores the previous tint. Choose a small bar, double bar, grille, ram or plow independently for the front and rear.
- **Armor plates** have adjustable shape, size and angle. Left-click a painted surface to install a mirrored pair on the sides or one plate elsewhere. Undo removes the entire last placement. The limit is 24 plates. Hold the right mouse button to rotate the workshop camera.
- **Weapons** can use a mount, machine gun, minigun or rocket launcher on the roof, trunk sides or front fenders. Hold the right mouse button while driving an equipped car to enter combat mode. Aim with the mouse and hold the left button to fire with the engine running. Minigun barrels spin up gradually. Release the right button to restore the previous camera. The horn remains available on **H** and in the radial menu.
- **Presets** save military equipment with other vehicle settings. Apply these presets on the wide lift. To restore a regular configuration on the same lift, load a regular preset.

## Driving

Open **Q → Northline** and choose a vehicle from the full list or by class. The pump and both lifts appear under **Service**. If the tab is missing, verify that the host enabled the add-on in the current Sandbox session. Restart the session after updating so cached vehicle settings reload. Vehicles are also available through **Q → Entities → Vehicles**.

Tap **E** by a door to enter. Hold **E** to open or close it. Drive with **WASD**, hold **Shift** for full throttle and press **Space** for the handbrake. **B** or **V** switches between the cabin and chase cameras. Press **1–9** or choose a free seat in the radial menu, including seats without their own door. Use the menu for the tenth seat.

- **H** sounds the horn on ordinary road vehicles. Use **I** and **P** for the indicators and **O** for the hazard lights.
- Tap the flashlight key for headlights. Hold it to switch between low and high beams.
- With hydraulics installed, **Num +/−** raises or lowers the vehicle. **Num 5** resets the suspension. **Num 8/2** controls the front and rear axles. **Num 4/6** controls the left and right sides. The corner keys move individual wheels.

Hold the **middle mouse button**, point at a sector and release. Left-click a submenu action or right-click to close. The driver can control ignition, headlights, indicators, horn, seats and cameras. Neon, hydraulics and the receiver appear after installation. Extra lamps and beacons depend on the parts fitted under **Body**. On equipped vehicles, open **Emergency signals** to switch on the beacons, choose a long or short siren tone or mute it. Passengers can select a seat and a camera.

In the driver's seat, the camera eases back under acceleration and leans forward under braking. The view widens at speed. During a slide, your gaze follows the direction of travel even as you countersteer. Automatic steering of the view fades as you look around with the mouse. Under **Q → Northline → Settings → Camera → Cockpit view**, adjust **Cockpit inertia and impacts** and **Cockpit turn and drift look ahead** separately. Set both to zero to disable these effects.

Rotate the chase camera through 360° with the mouse. It holds its angle while parked and eases back behind the vehicle after a delay when moving. At speed the camera lowers, widens its field of view and looks into corners. During a slide it follows the direction of travel and moves slightly farther back. Adjust the strength under **Camera → Camera movement → Dynamic effects**.

From 120 to 200 km/h (75 to 124 mph), the chase camera gradually pulls back and widens its field of view. Motion blur builds around the edges of the screen, colors gain contrast and saturation, and the camera shakes slightly. The effect levels off above 200 km/h. Hard acceleration and nitro intensify it. Lifting off the throttle or releasing nitro preserves the effect at a steady speed. It fades as you slow down and disappears at 120 km/h. Under **Q → Northline → Settings → Camera → Speed effect**, adjust camera pullback and FOV, motion blur, contrast and saturation, and camera shake separately. Set any slider to 0% to disable that part of the effect.

A new car starts with a full tank. The center of the round speedometer shows speed and gear. The left side shows engine and fuel indicators, RPM and seat prompts. A nitro gauge appears when equipped. Tires leave marks on the road. Loose ground and mud change traction and dirty the body. Collisions can dent panels, break glass and lights, move wheel mounts or cause a fuel leak.

A serious impact cuts the ignition. Hold the radial menu button shown in the prompt (middle mouse by default) and select **Start engine**. A critical impact disables the engine until it is repaired. Each subsequent bullet that hits the failed engine has a 50% chance of starting a fire.

Burning fuel on the ground can ignite nearby cars. If you see flames and smoke coming from the engine compartment and wheel arches, get out and move away. The paint chars over about ten seconds before the vehicle explodes. The blast shakes the camera within 20 metres.

Install nitro at the workshop. Hold **Alt** while accelerating forward. At high speed the camera rises and pulls back slightly. After two seconds of continuous use, two jets of vapor escape from the edges of the engine cover. Release **Alt** to stop injection. It stops automatically when the bottle is empty.

## Settings and tuning

### HUD profiles

Open **Q → Northline → Settings → HUD** and pick **Cars**, **Aircraft**, **Watercraft** or **Military**. Each group remembers its own selection. Aircraft includes helicopters and armed aircraft. Tanks and road vehicles with weapons, tracks, armor plates or armored glass use Military. Motorcycles and quads use Cars.

All aircraft share one compact crew HUD with information around the edges of the screen. The Rhino always displays its own turret heading, gun status and reload timer. The **Northline** and **Mesa** dashboard choices apply to road vehicles, including those fitted with tracks or armor.

Choose a swatch or adjust the red, green and blue sliders, then set the scale from 65% to 150%. The preview and the active dashboard update as you edit. Each group saves its color and scale locally. **Reset** restores the default color and size while keeping the selected display. Warnings retain their own colors.

Watercraft offer **Northline**, **Mesa** and **Tactical**. The full-screen **Tactical** display is exclusive to watercraft. It shows heading, course over ground (COG), speed in knots, turn rate, heel and trim.

### General settings

- Open **Q → Northline → Settings → General → Interface** and turn off **Show vehicle HUD** to hide gauges, prompts, tank sights, flight markers and missile lock indicators across all Northline vehicles. Cabin instruments and the radial menu stay available. The HUD is on by default. Changes apply immediately and are saved per player.
- **Show speed in mph** in the same section switches the HUD scale, speed readout and digital cabin displays from km/h to mph. Printed analog gauge markings stay the same. Each player keeps their own preference.
- **Audio** sets vehicle volume for each player. The defaults are 130% overall, 150% for the engine and exhaust, 35% for tire rolling noise and 25% for wheelspin and skidding. The supercharger starts at 145%, the turbo at 55% and impacts at 150%. Other channels start at 100%. Each slider goes from 0% (muted) to 150%. The master volume scales every channel. **Collisions and glass** also controls gunfire, missile launches and explosions. Older profiles with all eleven sliders at 100% get the new defaults. Any other saved mix stays intact.
- **General → Driving controls** covers steering response, throttle response and drift assistance. Only the host sees **Server**, with spawning and damage controls. Under **Camera**, adjust distance, height, movement, return delay and interior camera effects. The game saves these preferences.
- **Q → Tools → Northline Vehicles · Workshop** contains 12 tuning tools. Right-click a vehicle to read a setting. To apply it with the left mouse button or reset it with **R**, the car must be on a fully raised workshop lift.

## Fuel and service

Place **Northline • Fuel pump** and **Northline • Vehicle lift** on level ground using the spawn menu. Leave clearance on both sides and overhead. The driver can operate the station with the mouse or keyboard.

**Q → Northline → Service** also offers roadside tools. Choose a tool, aim at the relevant part and left-click. Keep the part in view until the job finishes.

- On a road vehicle, a wrench can realign a wheel mount or partly repair a failed engine. Open the engine cover for engine work. On planes, helicopters and the Rhino, [aim at the body](#damage-and-field-repairs).
- A fuel can holds 20 liters. Fill it at the pump, then transfer fuel to a vehicle. Any unused fuel stays in the can.
- A sponge lasts five washes. Administrators also have a wrench that fully repairs engines and wheel mounts.

### At the station

1. Stop beside the pump and press **R**. The engine shuts down. Refueling stops when the tank is full or you press **R** again. Repair a leaking tank before refueling.
2. Move an empty lift by its post or rail. Set it upright on flat ground and release it. A frozen lift stays frozen after service.
3. Drive between the posts along the rails, stop over the center and press **R**. Controls stay locked while the platform moves. Moving the lift during service interrupts the session.
4. Under **Body**, select a part at the top and a variant below. A crossed-out circle means no part. Under **Wheels and suspension**, choose an axle and open the **Rim catalog**. Click a card to install. **F** and **R** mark front and rear installation. Scroll over the list or drag the scrollbar on the right to move quickly through long lists.
5. Select a row and use **−/+** or the color swatches. To adjust the second pattern color, select **Second color** and choose a swatch.
6. The camera frames the selected section and part. **Reset view** restores this angle. Hold the left mouse button outside the menu and move the mouse to inspect the vehicle. Scroll over the car to zoom. Use the controls for going back, lowering the car or stopping refueling to leave the current mode.
7. **W/S** select a row, **Enter** opens a section and **A/D** changes a value. **Z/X** cycle through sections and **Backspace** goes back. Hover over **−/+** to compare options. The gauges on the right show current values and the change for the selected option. Power and torque assume a healthy engine at full throttle. Peak power with nitro is shown separately.
8. **Engine and gearbox → Swap engine** lists the other engines by power. Click an illustrated entry or use **W/S** to see it in the engine bay. Select the install button or press **Enter** to swap. **Backspace** restores the original view without installing. After a swap, the factory engine appears in the catalog. With a supercharger fitted, the preview shows the mounting plate and belt drive for the selected engine. Removing the supercharger restores the stock intake.
9. **Repair** restores the mechanical parts and removes dents. **Wash** removes road dirt. Adjust corrosion separately. Start at 30% for moderate wear.
10. Press **R** to lower the lift and wait for the platform to stop. If the driver gets out, the current operation ends.

Service uses no in-game currency. The server verifies the driver and the occupied station. Tuning applies to the selected vehicle in the current session. Sandbox controls spawn protection, player permissions and access to menus.

## Workshop customization

### Paint, glass and vinyl

- **Paint** includes 64 color swatches, three RGB channels and gloss, satin, matte, metallic and pearlescent finishes. Reset restores the factory color and finish.
- **Paint → Window Tint** lets you choose a shade. Selecting a color while tint is off turns it on at 50%. **A/D** adjusts tint from 0% to 100% in 5% steps. At 0% the glass looks stock. The Window Tint tool accepts custom colors and 1% steps.
- **Sunstrips and visors** are optional. The windshield extends to the roof with either option on or off. If the windshield shatters, its sunstrip disappears until you repair the glass. A roof-mounted visor stays in place.
- **Vinyl** offers 23 patterns under **Wrap 1** and **Wrap 2**. Select **Base** or **Pattern** above the palette, then pick a color. Each wrap keeps its own colors, size, angle and opacity.
- **Entire body** offers 11 sets for the sides and hood. Whole-body designs follow the doors, hood and trunk lid as they open. The artwork faces the front of the vehicle even when the imported model uses reversed axes. Adjust opacity with **−/+**. **Remove** clears only the set. You can remove a factory livery saved in an older preset separately.
- **Decal layers A–J** offer 11 decals under **General**, four under **Ponies**, 14 under **Furry** and eight under **GMod**. Click a thumbnail. For full-color art, choose both sides, a single side, the hood, roof, trunk lid or rear panel. Drag with the left mouse button and rotate the camera with the right. **Reset view** reframes the part. Select **Left** or **Right**, then **Mirror**, to reflect the artwork onto the opposite side. **Other side** turns the camera around. Mirroring reverses text. Choose **Sides** without mirroring to keep text readable on both sides. Stripes support custom colors.

### Body, cabin and lighting

- **Body** lets you select a part and click a variant card. You can also use **W/S** and **A/D**. The parts list at the top and the variants below it scroll independently. **Z/X** moves the selection between rows of parts. Available parts vary by model.
- **Body and interior → Wheels and levers** includes 52 factory and 10 aftermarket steering wheels under **Steering wheels**. Click a card to install. Click the selected wheel again to cycle through available finishes. Choose **Stock wheel** to restore the original. Motorcycles and ATVs retain their handlebars.
- On supported cars, choose a gear lever or handbrake under **Body and interior → Wheels and levers**. Choose the stock option to undo a swap. Factory handles animate only when the model has a separate movable part. Shifting, pulling the handbrake and swapping controls leave the body panels in place.
- **Body and interior → Gear indicator** lets you choose a dashboard mounting point. The center shows the gear, the ring shows RPM and the gauge below shows remaining fuel. The red light flashes above 90% of maximum RPM when a higher gear is available. Choose **No indicator** to remove it.
- **Body → Dashboard plush toys** offers 13 toys. Choose one with the mouse or **A/D**. Usual the pony has a black mane with a pink streak. Focus the owl holds a camera, Sprout the dragon grows a succulent and Sundae the penguin fishes. Select **Nod head** to preview movement or **No plush** to remove the toy.
- **Plush toys → Position and size** offers left, center and right placement. Left-drag to move the toy and right-drag to rotate the camera. Use **−/+** to adjust position, height, rotation and size. Size ranges from 50% to 300% in 5% steps. The 100%, 200% and 300% buttons change only the size. **Reset all** restores the toy's defaults.
- **Body → Tsurikawa straps** lets you select one of four mounts and a hanging shape. Click the body or a bumper to place it. Color the ring and strap separately. The straps swing as the vehicle moves.
- **Lights and neon** offers five neon modes, separate colors for neon, headlights and taillights, and headlight brightness. The headlights come on for inspection. Leaving the section restores the previous light mode.

### Wheels and suspension

Motorcycles have separate front and rear wheel settings. Spacers and hydraulics are unavailable on motorcycles. The trailing axle on a truck takes the rear wheel settings. When an add-on enables `ShowExtraWheels`, additional wheels use the closest main axle's settings. For a complete custom wheel outside the catalog, choosing one part fits a matching pair. You can then customize each part separately. Reset both rims and tires to restore the original model.

- Choose an axle or both axles. Under **Rims**, open **Rim model**. **W/S** moves the cursor, **Z/X** moves one row and **Enter** installs the selected rims. **A/D** immediately installs the neighboring option. **F** and **R** mark front and rear. Diameter and spacers apply to the selected axle. Ride height applies to the whole vehicle.
- **Hydraulics** offers 10, 19 or 27 cm of travel. Choose **Lower**, **Center** or **Higher**. Hold **Num 8/2** for the front or rear axle and **Num 4/6** for the left or right side.
- **Rims** lets you choose model, radius, material and color. On **Rim radius**, use **−/+** or **A/D** to change the radius from 50% to 86% of wheel radius in one-percentage-point increments. Larger rims reduce tire sidewall height while keeping overall wheel diameter constant. **Reset rims** restores the original rims on the selected axle. Finishes include factory, matte, satin, gloss, aluminum and chrome. Outside the catalog, **Z/X** switches between rims and tires.
- **Tires** include Street, Sport, Semi-slick, All-terrain, Dirt, Mud, Drift and Extreme 4×4. Each changes the tread and surface grip. Extreme 4×4 tires are 35% wider and have studs. Changing a rim preserves the tire. Stock tires use the vehicle's profile. A stripe width of zero hides both stripes. For lettering, enter up to 12 characters and press **Enter** or select **Apply**. Choose stripe and lettering colors separately. Resetting tires preserves the rims.

### Engine, transmission and handling

- **Engine swaps.** Each replacement has its own torque curve, idle speed, rev limit, fuel consumption and mass. With the same parts and boost, the same engine produces the same power in every car. The new vehicle mass equals the original curb mass minus the factory engine plus the replacement and its upgrades. Compare power per tonne before installing. Part grades carry over to the next engine. To restore the original power and mass, reinstall the factory engine, reset its parts and remove any added boost.
- **Engine and gearbox → Engine parts.** Use **A/D** or **−/+** to upgrade the intake, fuel system, cams, pistons, block and cooling. Rotary engines use ports, rotors and a housing. A complete Pro set doubles the chosen engine’s output before boost and nitrous. Parts also change the vehicle’s mass. Resetting parts keeps the engine, induction and gearbox. Save the build in a vehicle preset.
- **Engine and gearbox → Gearbox.** Pick Stock, Sport, Race, Long or Custom. Custom allows one to six forward gears plus reverse. Editing a seven- or eight-speed box keeps the first five gears and the highest gear. Returning to Stock restores every original ratio.
- **Gear ratios.** Use **A/D** or **−/+** to change the final drive or a gear ratio by 0.01. Hold the full-throttle key (default **Shift**) for steps of 0.10. A higher ratio gives more wheel torque and less speed at the rev limit. The speed chart assumes no slip or air resistance. Save the active custom gearbox in a vehicle preset.
- **Engine sound.** Use **Listen to engine** on the lift to preview a swap. The 12 car engines and three stock motorcycle profiles blend the original Northline loops with field recordings. The original tone leads at idle and on deceleration. The field recordings come forward as the engine revs higher. Each profile has six rev ranges, two deceleration layers, intake and mechanical detail. Engine swaps carry the same mix onto the road. The sound credits are in LICENSE.
- **Gear changes.** The driver reaches for the lever as a shift approaches. Power pauses while the lever crosses neutral. The gear display changes when the new gear engages. The driver and passengers hear the click in first person. The installed gearbox sets the duration of the throw, and the engine volume control also adjusts the click.
- **Revving.** While stationary, hold **Space** and repeatedly press and release the throttle. The body rocks on the suspension, especially with a powerful engine. The rocking settles at steady RPM. The engine and accessories also rock around the crankshaft axis. Increasing power above stock raises engine pitch, especially at high RPM. You can hear this under **Listen to engine**.
- **Drag launch.** Use rear-wheel drive, at least 820 hp without nitro and a Stage 3 supercharger. Under **Wheels and suspension → Tires → Tread**, select **Drag slick** on the rear. Set **Tire size** to 100% at the front and at least 112% at the rear. For other sizes, use a rear percentage at least 12% larger than the front. At rest, hold **Space** and apply full throttle, normally **Shift + W**. At 90–100% of the rev limit, release only **Space**. More RPM and power lift the front higher. More power sustains the wheelie longer. Easing off the throttle brings the front down sooner.
- **Engine and gearbox.** Fit a supercharger, a single turbo or twin turbos. An engine swap changes the torque curve, rev limit and sound. **Listen to engine** plays a short rev. Enable sport backfires and choose a flame color. **Test backfire** previews it while parked. On the road, it triggers at high RPM on throttle lift, upshifts and the limiter. Sport, racing and long-ratio gearboxes change ratios and shift speed. For nitro, install the kit and hold **Alt** while accelerating forward.
- **Drivetrain and steering.** Street and Pro drift modes engage rear-wheel drive and differential locking. They adjust steering lock, camber, steering response and rear lateral grip. **Off** restores the settings from before drift mode was enabled.
- **Maintenance.** Click repair or wash, or select a service with the keyboard and press **Enter**.

## Northline 97 radio and SoundCloud

The [radio page](Assets/ui/nlw_radio.html) ships with the add-on. Its controls use Russian labels. The following steps identify them by location and function.

1. Install the receiver at the workshop and choose a station on the vehicle display. Open the local HTML file in Chrome or Edge. The left button below the presets starts or stops playback. The slider sets volume. The three equalizer sliders adjust bass, midrange and treble.
2. To follow the vehicle, click the button to the right of the volume slider and select only the `sbox\data\facepunch\sandbox\nlw\radio` folder. The player reads `state.json` and writes levels to `meter.json`. Leave the tab open. If the connection drops, select the folder again.
3. The connected player follows your car or the nearest active receiver. The driver selects the shared station. Changing the channel in the car switches between stations saved in the tab. Some streams allow playback and volume control only.
4. Use the station search box to search by name or filter by genre and country. The button next to the search heading restores the presets. The SoundCloud field accepts an artist or track search, or a full public track or playlist URL. Searching opens the browser. Playing a SoundCloud link disconnects the vehicle radio and moves playback controls to the embedded player.

## Steam badges

In **Vinyl**, select a layer from A to J and open the Steam tab. Choose a badge from the driver's public profile and click the body. Each click places another decal. One Steam layer holds up to eight decals. Adjust size and angle before placement. Undo the last decal or clear the layer. Scroll down to load more badges. **Refresh** reloads the list.

For the Workshop add-on, an administrator must populate the host's badge cache with the [import utility](Tools/Import-SteamBadges.ps1) from this project. Supply the player's SteamID64 and the host data directory corresponding to `FileSystem.Data`. Replace the placeholders below and select **Refresh** in game after the import.

```powershell
.\Tools\Import-SteamBadges.ps1 -SteamId <SteamID64> -DataDirectory "<host data directory>"
```

The utility saves public badge pages in the `nlw` folder under the host's data directory. Run it again to refresh the cache. Other decal categories work without importing badges.

## Civilian and police vehicles

The Vapid Cruiser, Vapid Interceptor and Hellenbach 450 SSC each have separate civilian and police versions. In police vehicles, **J** toggles the beacons and **K** cycles through two siren tones and off. Switching off the beacons also silences the siren.

## Additional model credits

Credits follow the local Garry’s Mod packages. The add-on includes the models and materials. Verify redistribution rights before publishing. See [LICENSE](LICENSE) for additional credits and terms.

| Model | Authors | Steam Workshop |
|---|---|---|
| Vapid Police Cruiser and Police Interceptor | Rockstar Games, Exidnost | [3686765438](https://steamcommunity.com/sharedfiles/filedetails/?id=3686765438) |
| Vapid Dominator 645 soft top | Rockstar Games, johndoe968, Rodger Dodger, Exidnost | [3662669868](https://steamcommunity.com/sharedfiles/filedetails/?id=3662669868) |
| Declasse Vigero Bandit | JohnDoe968, RooST4R, Exidnost | [3850693224](https://steamcommunity.com/sharedfiles/filedetails/?id=3850693224) |
| Übermacht Sentinel XS4 Custom | Rockstar Games, GRtanto, Exidnost | [3850693224](https://steamcommunity.com/sharedfiles/filedetails/?id=3850693224) |
| Annis Elegy RH6 | Rockstar Games, Hasher, Vanillaworks Team & Community, Exidnost | [3799671083](https://steamcommunity.com/sharedfiles/filedetails/?id=3799671083) |
| Hellenbach 450 SSC and Police | Rockstar Games, WibFlip, Exidnost | [3625134552](https://steamcommunity.com/sharedfiles/filedetails/?id=3625134552) |
| Karin Borneo I | Rockstar Games, WibFlip, Exidnost | [3617598134](https://steamcommunity.com/sharedfiles/filedetails/?id=3617598134) |
| Shared materials | Exidnost | [3673926486](https://steamcommunity.com/sharedfiles/filedetails/?id=3673926486) |
