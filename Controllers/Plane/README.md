# Northline · Plane

[Project](nlw_studio__trainer.sbproj) · [NLWDrive settings](Assets/vehicles/nlw_addons/studio/trainer.prefab#L368) · [Spawn card](Assets/registrations/nlw_addons/studio/trainer.sent)

Copy the entire Plane folder. Open `nlw_studio__trainer.sbproj` in the s&box editor. The host enables this project and [Northline Vehicles](https://steamcommunity.com/sharedfiles/filedetails/?id=3856802766) together in Sandbox.

**Drive mode** `Plane` · **Seats** 1

## What to edit

[`Rotor`](Assets/vehicles/nlw_addons/studio/trainer.prefab#L412) · [`Yoke`](Assets/vehicles/nlw_addons/studio/trainer.prefab#L416) · [`Wheels`](Assets/vehicles/nlw_addons/studio/trainer.prefab#L384) · [`WheelRadii`](Assets/vehicles/nlw_addons/studio/trainer.prefab#L398) · [`Speed`](Assets/vehicles/nlw_addons/studio/trainer.prefab#L375) · [`Response`](Assets/vehicles/nlw_addons/studio/trainer.prefab#L376)

Align the propeller pivot and all three wheel centers. This example has fixed gear. Start with nlw_f_20 in Catalog/Planes for retractable gear.

## Test in Sandbox

Test taxiing. Increase throttle with W, raise the nose, fly a circuit and land.

Before publishing, change the project identifiers, paths, metadata and placeholder icon. See the [step-by-step guide](https://github.com/dispersivia-oss/northline-devkit/blob/main/docs/First-Addon.md).
