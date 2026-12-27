# Northline for players and hosts

[Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3856802766) · [Documentation](README.md) · [Make your own add-on](First-Addon.md)

## Install and enable Northline

Subscribe to Northline Vehicles on Steam. For another author's vehicle, subscribe to their item as well. The host enables both items for the Sandbox session. Restart the session after updating either subscription so Sandbox reloads vehicle settings. Players only need the subscriptions. The GitHub projects are for vehicle authors.

Open **Q → Northline → All vehicles** and spawn the vehicle in a clear area. You can also use **Q → Entities → Vehicles**. If the card is missing, check the host's enabled items. A missing model or unresponsive vehicle can indicate a missing base subscription, incompatible versions or an incomplete package.

An add-on can group its vehicles in a [custom list](NLWDrive.md#your-own-list-in-the-northline-tab) above **Settings**. Those vehicles also remain in their normal categories.

## Controls

Open **Q → Northline → Settings → Keymap** to change a shortcut. Select an action and click a key on the diagram. Teal keys are assigned. The selected key lights up in amber. If another action uses that key, confirm the swap or pick a different key. Use **Restore key** for one action or **Reset all** for the whole layout. Each player’s choices are saved locally. Sandbox handles reserved keys and vehicle entry. The controls below show the defaults.

Press **E** at a door, saddle or hull to enter. **B** or **V** switches cameras. Hold the middle mouse button, point at a radial menu option and release. Right-click to cancel. Available actions depend on the vehicle.

To switch seats, press **1–9** or pick a free seat in the radial menu. Use the menu for the tenth seat. In add-on cars and buses you can switch to a seat without its own door. Passengers can change seats while the driver uses the radial menu.

In road cars the driver reaches for the lever before the gear changes. Power briefly cuts out during the shift. The gear display changes when the new gear engages, and occupants hear a click in first person. The **Engine** volume slider also controls the click.

| Vehicle | Controls |
|---|---|
| Car and ATV | **WASD** drives, **Shift** gives full throttle by default and **Space** applies the handbrake. Tap **E** to exit or hold it beside a door to open it. |
| Motorcycle | **W/S** control throttle and braking, **A/D** steer and the arrow keys adjust lean. |
| Hovercar and flight-equipped Sky Six | With the engine running, hold **H** for about half a second and release. **Space** climbs and **Ctrl** descends. Repeat the **H** hold near the ground to land. |
| Rocket car | Hold **Alt** to boost. Watch the dashboard charge indicator. |
| Helicopter | Let the rotors spin up. **W/S** change altitude. Release both near level flight to hold altitude. Lower the nose to accelerate and hold **Space** to brake and hover. |
| Plane | **W/S** adjust throttle. Steer on the runway with **A/D** or **←/→**. Build speed and guide the ring above the horizon to take off. Press **G** on models with retractable gear. Hold **Shift** at full throttle for afterburner on the P-996 LAZER. **Space** brakes and reduces throttle on the ground. |
| Planes and helicopters | **A/D** roll, **↑/↓** lower and raise the nose and **←/→** control yaw. Hold **Alt** to look around without changing your mouse command or **Ctrl** to zoom. |
| Airship and jetpack | **W/S** change altitude, **A/D** move sideways and **Space** brakes and holds position. |
| Hoverbike | **W/S** control thrust, **A/D** steer, **Space** and **Ctrl** change altitude and **Shift** boosts. The host can restrict Aggressor spawning. |
| Tank and fire engine | **WASD** drives. Aim the turret or water cannon with the mouse. Left-click to fire or spray water. Right-click operates the tank's upper machine gun. |
| Watercraft | Spawn on water. **W/S** control thrust and **A/D** steer while moving. |
| Trailer | Align the tow ball and drawbar or the fifth wheel and kingpin. Press **R** to couple. Hold **R** to uncouple. |

### Flight and vehicle damage

The ring shows your mouse command, the cross shows gun or nose direction and the winged marker shows the flight path or helicopter drift. On approach, watch the descent rate and ground clearance. To recover from a stall, lower the nose, increase throttle and regain speed before leveling out.

The pilot warning appears above **+5.5 G** or below **−2.5 G**. Ease out of the maneuver if the view darkens or turns red. Sustained G can briefly leave the pilot unable to respond. Exceeding the airframe limit can damage the wings.

The diagram highlights damaged components. A damaged wing reduces lift on one side. A failed tail rotor can spin the helicopter. On the Rhino, damage to a track limits movement, while a turret or cannon failure affects aiming or firing. **AP FAIL** means the cannon is disabled.

For a plane, helicopter or tank, stop on dry ground, equip the **Wrench** from **Q → Northline → Service**, aim at the body and left-click. Keep the vehicle in view until the repair finishes. Replace lost fuel separately. Leave a burning vehicle. The wrench cannot restore burning vehicles or exploded wrecks.

## Settings and service

To equip a compatible car, spawn the **Military workshop** under **Service**, park on the lift and press **R**. Under **Weapons**, choose a mounting point and fit a machine gun, minigun or rocket launcher. Lower the lift and start the engine. As the driver, hold the right mouse button to aim and the left button to fire. Allow the minigun to spin up. The host applies hit damage for everyone in the session.

On the lift, open **Wheels and suspension**. Choose front, rear or both, then select **Rims** or **Tires**. Motorcycles have separate front and rear settings. On a truck, the trailing pair follows the rear wheels. Additional wheels drawn by Northline follow the nearest main axle. Reset both rims and tires to restore the original complete wheels.

In the driver's seat, the view widens at speed and follows the direction of travel during a slide. Look around with the mouse to take over. Under **Q → Northline → Settings → Camera → Cockpit view**, adjust **Cockpit inertia and impacts** for movement under acceleration and braking, or **Cockpit turn and drift look ahead** for automatic turning. Set both to zero for a fixed view relative to the vehicle.

On the road, the chase camera pulls back from 120 to 200 km/h (75 to 124 mph). The field of view widens, the edges of the screen blur, colors become more vivid and the camera shakes slightly. The effect stays at full strength above 200 km/h. Nitro and hard acceleration can increase it further. Releasing the throttle or nitro keeps the effect at a steady speed. Slowing down reduces it until it disappears at 120 km/h.

Open **Q → Northline → Settings → Camera → Speed effect** to adjust camera movement, motion blur and color. Set any slider to 0% to turn that part off. Planes and helicopters use **Camera pullback and FOV** and **Camera shake**. Their response depends on the aircraft's speed range and afterburner.

Open **Q → Northline → Settings → HUD**. Pick a group, choose a color and set the scale from 65% to 150%. Each group remembers your choices locally.

- **Cars** offers **Northline** and **Mesa** dashboards.
- **Aircraft** uses one compact crew HUD for the entire group, including armed models.
- **Military** keeps **Northline** and **Mesa** for road vehicles fitted with weapons, tracks, armor plates or armored glass. The Rhino always displays its own turret heading, gun status and reload timer.
- **Watercraft** offers **Northline**, **Mesa** and the full-screen **Tactical** display exclusive to this group.

Open **Q → Northline → Settings → General → Interface** to choose speed units or turn off **Show vehicle HUD**. This hides on-screen instruments, prompts, tank sights, aircraft markers and missile lock indicators. The radial menu and cabin instruments stay available. The HUD starts enabled and each player’s choice is saved locally.

Under **General → Performance**, turn off **Show dirt on vehicles** to hide dirt on bodywork, windows and wheels. This setting is saved locally. Other players still see the dirt. Turn it back on to see the current dirt level after driving or washing.

Use **General** for driving controls, **Keymap** for shortcuts, **Camera** for the view and **Audio** for volume levels. The host also has a **Server** tab for spawn restrictions and damage.

For compatible road vehicles, place a fuel pump or lift from **Service** on level ground. Stop beside a pump and press **R**. Press **R** again to stop refueling. Repair a leaking tank first. Raise the vehicle on the workshop lift to customize it.

On road vehicles a serious collision cuts the ignition. Hold the radial menu button shown on screen and choose **Start engine**. A critical collision disables the motor until you repair it. Each subsequent bullet that hits the disabled motor has a 50% chance of igniting the car. Burning fuel on the ground can ignite nearby vehicles too.

If flames appear at the engine cover and wheel arches, get out and move away. The car explodes after about ten seconds of burning. Players within 20 metres feel the blast through a brief camera shake.

Whole-body designs follow the doors, hood and trunk lid as they open. The artwork faces the front of the vehicle even when the imported model uses reversed axes.

On supported cars, choose a gear lever or handbrake under **Body and interior → Wheels and levers**. Choose the stock option to undo a swap. Factory handles animate only when the model has a separate movable part. Shifting, pulling the handbrake and swapping controls leave the body panels in place.

On the lift, open **Engine and gearbox → Swap engine**. Click an engine or use **W/S** to preview it under the hood. Press **Enter** to install it or **Backspace** to leave the current engine in place. A replacement has its own torque curve, rev limit and mass. With the same parts and boost, it produces the same power in every car. Compare power per tonne to see the effect of vehicle weight. If you have a supercharger fitted, the preview includes the matching manifold and belt drive. Removing the supercharger restores the stock intake.

Under **Engine parts**, use **A/D** or **−/+** to change the intake, fuel system, cams, pistons, block and cooling. Porting, rotors and housing take the place of cams, pistons and block on a rotary. A complete Pro set doubles engine power before boost and nitrous. Grades carry over to a replacement engine. Reset parts to remove these upgrades.

Under **Gearbox**, choose Stock, Sport, Race, Long or Custom. Custom supports one to six forward gears. Adjust the final drive and individual ratios in steps of 0.01, or hold the full-throttle key for 0.10. Converting a seven- or eight-speed box keeps the first five and the highest gear. Stock restores all original gears. Save a vehicle preset to keep your parts and gearbox together.

Use **Listen to engine** on the lift to preview a swap. The 12 car engines and three stock motorcycle profiles blend the original Northline loops with field recordings. The original tone leads at idle and on deceleration. The field recordings come forward as the engine revs higher. Each profile has six rev ranges, two deceleration layers, intake and mechanical detail. Engine swaps carry the same mix onto the road. The sound credits are in LICENSE.

If the problem persists with updated subscriptions, [report it](https://github.com/dispersivia-oss/northline-devkit/issues/new/choose). Include the vehicle, version, enabled add-ons and steps to reproduce it.
