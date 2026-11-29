# LiteGlass12 — v0.1.0

An experimental jailbreak tweak prototype that adds a dark UIKit blur layer to the iOS SpringBoard Dock (`SBIconDockView`). It is a starting point, not a guaranteed working tweak across every iOS 12 build/device.

## Build using GitHub Actions (Windows-friendly)

1. Upload the repository files to your GitHub repository.
2. The workflow in `.github/workflows/build.yml` will run when you push or manually start it from the Actions tab.
3. When it finishes, download the `LiteGlass12-deb` artifact from the run's Artifacts section.

## Notes

- This first prototype has no settings panel yet.
- The Dock view class/hierarchy can differ across iOS versions, so test cautiously and keep a way to disable/remove the tweak if SpringBoard fails to start.
- The workflow/toolchain setup may need adjustment if upstream Theos or SDK download sources change.
