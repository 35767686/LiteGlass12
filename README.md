# LittleGlass 12

**Liquid Glass for iOS 12.** Clear glass surfaces with real light refraction, glass tiles behind your home screen icons, and a complete settings panel.

| | |
|---|---|
| **Developer** | 4nn0y3dd |
| **Bundle ID** | `com.4nn0yy.littleglass12` |
| **Version** | 0.9.5 |
| **Requires** | iOS 12, arm64, a jailbreak with Substrate/Substitute, PreferenceLoader |
| **License** | GPL-3.0 |

> **Made with AI.** The code and every description in this project were written by **Claude**, an AI assistant made by **Anthropic**, under the direction of the developer **4nn0y3dd**. The developer chose the goals, tested on a real device and steered every iteration. The code is shared openly so you can read and review exactly what it does.

---

## What is it?

iOS 26 introduced *Liquid Glass*: transparent, lens-like surfaces that bend the content behind them. iOS 12 has nothing like it, only frosted blur. **LittleGlass 12** brings that look to iOS 12:

- It hides the stock frosted material and draws **clear glass** in its place.
- A Metal shader **refracts the background** through a glass bezel at the edges of each surface (rounded-rectangle shape, convex bezel, Snell's-law displacement, optional chromatic dispersion).
- It adds a thin **specular rim** so the glass reads as a physical edge.
- It can put a **glass tile behind every home screen icon**, ideal for glass icon themes.

## Where it applies

| Surface | Effect |
|---|---|
| Dock | Real refraction, keeps the original full-width shape |
| Folders and folder icons | Refraction + glass rim |
| Notification banners and widgets | Refraction + glass rim |
| Lock screen passcode keypad | A glass disc behind every number button, plus a slider to lighten the stock blur behind the keypad |
| Home screen icons | Optional glass base and optional refraction behind each icon |
| Other blur surfaces (alerts, etc.) | Light glass rim over the original blur |
| Control Center | Experimental, **off by default** |

## Settings (Settings → LittleGlass 12)

Changes apply instantly, no respring needed.

| Setting | What it does |
|---|---|
| Enabled | Master switch |
| Real Liquid Glass (Metal refraction) | Turns the refraction engine on or off. When off, a lightweight glass look is used |
| Lite Glass (faster) | Cheaper shader, recommended for older devices |
| Glass Tone | Auto, Light or Dark tint |
| Dock / Dock refraction / Folders / Notifications & widgets / Control Center / Lock screen passcode keypad / Other | Choose exactly where the glass is applied |
| Icon glass base | Clear glass tile behind each home screen icon |
| Icon refraction (Metal, heavy) | Refracts the background through each icon tile |
| Icon glass strength | Tile tint and rim visibility |
| Keypad refraction (Metal) | Real refraction on the lock screen number buttons |
| Keypad button blur | The stock frosted disc behind each number (0 = clear glass) |
| Passcode background blur | How visible the stock blur behind the lock screen keypad is (1 = stock) |
| Original blur visibility | 0 = fully clear glass, 1 = stock blur |
| Glass tint | Amount of white or dark tint on the glass |
| Refraction strength | How strongly the background is bent |
| Bezel (edge thickness) | Width of the refracting edge |
| Chromatic dispersion | Colour fringing at the edges |
| Blur | Optional blur of the refracted background |
| Highlight intensity | Strength of the rim and highlights |
| Background resolution | Resolution of the captured background (lower = faster) |
| Refresh rate (FPS) | How often the background is captured |

## Optional: Liquid Tab integration

If you also use the **Liquid Tab** tweak (by PucPucPuc, not affiliated), LittleGlass 12 can replace Liquid Tab's frosted blur with its own glass in every app:

- **Tab bar glass** replaces the blur behind the floating tab bar.
- **Selection lens glass** replaces the blur inside the lens over the selected item.

How it works: LittleGlass 12 loads into app processes, waits for Liquid Tab to load, and then hides Liquid Tab's `blur` view and draws its own glass in its place. Liquid Tab's files are **not modified or redistributed**. Apps you excluded in Liquid Tab stay excluded. Inside apps the background is captured by rendering the app's own windows, so video, web view and Metal/OpenGL content will not appear in the refraction.

This depends on Liquid Tab's internal class names (`W12TabBack_tab`, `W12TabLens_tab`), so a future Liquid Tab update may break it. Turn the two switches off at any time to get Liquid Tab's original look back. Fully quit and reopen an app after changing them.

## How it works

1. Every glass surface is a `CAMetalLayer` drawn by one shared engine.
2. The engine captures the screen at a low resolution and low frame rate, and slows down automatically while the screen is static.
3. A fragment shader computes a rounded-rectangle signed distance field, builds a convex bezel profile, refracts the sample position with Snell's law, optionally splits colour channels for dispersion, tints and highlights the result.
4. The stock material is faded out and a lightweight glass layer is kept underneath so there is never an empty hole.
5. If Metal is unavailable or the shader fails to compile, the tweak falls back to the lightweight glass look automatically.

## Performance and battery

Refraction needs a live copy of the screen, so it costs more than a plain blur. To keep it smooth on old hardware (tested target: iPhone 6 Plus):

- Keep **Lite Glass** on.
- Use a **Background resolution** of 0.25 to 0.5 and **Refresh rate** of 8 to 12.
- **Icon refraction** is heavy (one glass layer per icon). Try **Icon glass base** first.

## Debug log

If a surface does not change, turn on **Write debug log (lock screen)**, open the passcode screen and attach `/var/mobile/Documents/LittleGlass12-debug.txt` to your report. It lists the lock screen view classes so the right one can be targeted. Turn it off afterwards.

## Known limitations

- Portrait orientation only.
- Control Center support is experimental and disabled by default.
- Uses private APIs and view class names from iOS 12 SpringBoard, so it is meant for iOS 12.x only.
- Heavy settings can drop frames on older devices. This is a trade-off of real-time refraction.

## Compatibility

Built for iOS 12 on arm64 devices (iPhone 6 Plus class and newer). Other iOS versions are not supported.

## Installation

1. Install **PreferenceLoader** if your jailbreak does not already include it.
2. Install the `.deb`, then respring.
3. Open **Settings → LittleGlass 12**.

If SpringBoard ever crash-loops, enter **Safe Mode** and remove the tweak, then report the crash log.

## Building from source

Requires [Theos](https://theos.dev).

```
make package FINALPACKAGE=1
```

A GitHub Actions workflow (`.github/workflows/build.yml`) builds the `.deb` automatically on every push.

## Credits and license

- **Developer:** 4nn0y3dd
- **Code and descriptions:** Claude (AI assistant by Anthropic), directed by the developer
- **Refraction technique:** based on **Mochy iOS** (Mochy Music iOS port), licensed GPL-3.0. See `NOTICE`.
- **License:** GPL-3.0, see `LICENSE`. If you redistribute this tweak, you must also share the source code under GPL-3.0 and keep the credits.

## Disclaimer

Provided as is, without warranty. Tweaks hook into SpringBoard and can cause respring loops or visual glitches. Use at your own risk and keep a way to boot into Safe Mode.
