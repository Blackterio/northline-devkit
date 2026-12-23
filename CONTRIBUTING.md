# Contributing to Northline

Use [Issues](https://github.com/dispersivia-oss/northline-devkit/issues/new/choose) for reproducible problems or feature requests. If you want to release your own vehicle, follow the [Workshop guide](docs/First-Addon.md). Vehicle authors can publish their own items independently of this repository.

## Propose a change

1. Reproduce the issue with an unchanged project from [Controllers](Controllers/README.md). Include the project name, s&box version and enabled subscriptions. For physics or networking reports, specify whether you tested on the host or a client.
2. Fork the repository and create a branch. Keep changes focused on the affected projects and documentation. Preserve credits and permissions. Exclude secrets, personal paths, logs, editor caches and compiled files. Keep the release snapshot in `Base/` separate from `Controllers/` and `Catalog/`. Examples use the shared controller through the Workshop subscription.
3. For each changed project, verify the paths in `.sbproj` and `.sent`, the GUIDs and the `go` and `component_id` references. Check for one `NLWDrive` and one rigidbody on the root. Keep the Workshop item ID out of the template.
4. Start Sandbox with both the base and your test add-on. Spawn the vehicle through Q. Check controls, seats, exits and removal. For trailers, test coupling and release. Record the results, include screenshots where useful and list anything you could not test.
5. Open a pull request against `main`. Explain the problem and how you verified the change. If the feature requires a shared controller change, describe the fields you need, the expected behavior and any effects on existing vehicles.
