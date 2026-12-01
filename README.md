# StandIn

StandIn is a landscape desk and nightstand display for iPhone. It stays awake while the app is foregrounded, including while the phone is unplugged. Swipe horizontally between Clock, Photos, and Widgets.

## Screenshots

<p align="center">
  <img src="Out_Images/IMG_8485.PNG" alt="StandIn clock display" width="48%" />
  <img src="Out_Images/IMG_8484.PNG" alt="StandIn widget display" width="48%" />
</p>
<p align="center">
  <img src="Out_Images/IMG_8483.PNG" alt="StandIn music player" width="48%" />
  <img src="Out_Images/IMG_8482.PNG" alt="StandIn settings screen" width="48%" />
</p>

## Run in Xcode

1. Open [StandIn.xcodeproj](StandIn.xcodeproj) in Xcode. The project targets iOS 17 and later and was verified with Xcode 27.
2. Select the **StandIn** scheme and an iPhone Simulator, then press **⌘R**. Xcode 27 displays the simulator in Device Hub.
3. For an iPhone, connect and trust it, set a team under **StandIn → Signing & Capabilities**, select the device, and press **⌘R**. Enable Developer Mode if Xcode prompts you. [Apple’s device setup guide](https://developer.apple.com/documentation/xcode/running-your-app-on-simulated-or-physical-devices)

Run the tests with **⌘U** or use the booted iPhone 17 simulator from Terminal.

```sh
xcodebuild -project StandIn.xcodeproj -scheme StandIn \
  -destination 'platform=iOS Simulator,name=iPhone 17,OS=26.2' test
```

## Use the display

| Control | Action |
|---|---|
| Swipe up or down on Clock | Switch between saved versions of Digital, Analog, World, Solar, and Float |
| Swipe up or down on a widget stack | Change the card and pin that choice for 10 minutes |
| Long-press Clock or Widgets | Edit faces or stacks |
| Tap or pull down the top handle | Open Settings |
| Tap an awake display | Dim or wake it. On an active slideshow, toggle the time overlay |
| Double-tap an awake display | Override Night mode for this app session |
| Tap the black Sleeping screen | Wake the display |

Use **Settings → Alarms & timers** to schedule alarms or turn on the Apple Music widget and takeover. AlarmKit is used on iOS 26 and later. Earlier releases deliver alarms as local notifications, subject to Focus, notification permissions, and silent mode. Photos, Calendar, Location, and Music access are requested through their relevant features. Sunrise and sunset are calculated on-device. Weather uses [Open-Meteo](https://open-meteo.com/en/docs) with rounded coordinates. The app has no accounts, backend, or analytics.

To launch on unplug, create a personal automation in Shortcuts with **Charger → Is Disconnected**, select **Run Immediately**, and add **Start StandIn**. Foregrounding still follows iOS lock-screen rules. [Apple’s Charger trigger guide](https://support.apple.com/guide/shortcuts/setting-triggers-apde31e9638b/ios)

## Measure battery and reliability on an iPhone

A simulator can check layout and state transitions. Measure battery drain, low-brightness readability, and overnight stability on the phone itself. [Apple’s battery diagnostics guide](https://developer.apple.com/documentation/xcode/analyzing-your-app-s-battery-use)

1. In Xcode, edit the scheme and set the Run build configuration to **Release**. Install it on the iPhone, stop the debug session, then open StandIn from the Home Screen. Set display brightness to the minimum in StandIn, turn off Auto-Off, and keep Low Power Mode, Night mode, and ambient conditions consistent across runs. Start above the configured Battery Guard threshold.
2. For each face, select it before the run, unplug the phone, and record the start time and battery percentage. Leave the phone in landscape for a fixed interval, preferably two hours or longer with no interaction. Record the end time, end percentage, OS, settings, and any interruption. Use the same interval and settings for all five faces.
3. Compute battery drain as `(start percentage − end percentage) / elapsed hours`. Record the results in [project memory](docs/MEMORY.md). The clock target is at most **5 percentage points per hour** at minimum brightness.
4. Run an **eight-hour unplugged** Clock session starting with sufficient charge above Battery Guard. Record whether the display stayed awake and whether the session ended normally, slept through Battery Guard, or crashed. Check device reports in Device Hub for crashes.
5. Run Photos separately for two hours and monitor memory and leaks in Instruments. The target is **under 150 MB**. Check both landscape orientations on notch and Dynamic Island devices, and read the main display in Night mode at minimum brightness.

The current results and outstanding device checks are tracked in [MEMORY.md](docs/MEMORY.md).
