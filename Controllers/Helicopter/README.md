# Northline · Helicopter

[Project](nlw_studio__rescue.sbproj) · [NLWDrive settings](Assets/vehicles/nlw_addons/studio/rescue.prefab#L189) · [Spawn card](Assets/registrations/nlw_addons/studio/rescue.sent)

Copy the entire Helicopter folder. Open `nlw_studio__rescue.sbproj` in the s&box editor. The host enables this project and [Northline Vehicles](https://steamcommunity.com/sharedfiles/filedetails/?id=3856802766) together in Sandbox.

**Drive mode** `Heli` · **Seats** 5

## What to edit

[`Rotor`](Assets/vehicles/nlw_addons/studio/rescue.prefab#L217) · [`Tail`](Assets/vehicles/nlw_addons/studio/rescue.prefab#L221) · [`DiscRadius`](Assets/vehicles/nlw_addons/studio/rescue.prefab#L229) · [`TailRadius`](Assets/vehicles/nlw_addons/studio/rescue.prefab#L230) · [`Yoke`](Assets/vehicles/nlw_addons/studio/rescue.prefab#L225) · [`Speed`](Assets/vehicles/nlw_addons/studio/rescue.prefab#L196) · [`Response`](Assets/vehicles/nlw_addons/studio/rescue.prefab#L197) · [`RotorClimbRate`](Assets/vehicles/nlw_addons/studio/rescue.prefab#L211)

Align the main and tail rotor axes. Match both radii to your model and preserve all five seats. This example has a reference speed of 142 km/h. Set RotorClimbRate in meters per second.

## Test in Sandbox

Wait for the rotors to spin up. Hold W to climb, release it to check altitude hold, then descend with S. Accelerate with the nose down and hold Space to brake into a hover.

Before publishing, change the project identifiers, paths, metadata and placeholder icon. See the [step-by-step guide](https://github.com/dispersivia-oss/northline-devkit/blob/main/docs/First-Addon.md).
