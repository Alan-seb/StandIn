# StandIn — MEMORY.md (project memory for the AI)

> Read this **first** every session. Update it at the **end of every phase**.
> Keep it short. If a fact is not here, it is not decided.

## 1. Identity
- **App:** StandIn — iOS StandBy-style display that works while unplugged
- **Owner:** Alox (student) · solo developer · spec-first workflow
- **Platform:** iPhone only · SwiftUI · iOS 17+ (iOS 26/27 SDK) · Xcode
- **Repo:** `/Users/alox/Developer/IOS Standby` · specs in `docs/` · sources in `StandIn/` · tests in `StandInTests/`
- **Toolchain verified:** Xcode 27.0 (27A266a) · Swift 6.4 · Swift 5 language mode · bundle id `com.alox.standin`

## 2. Locked decisions (do not re-open without asking)
| # | Decision | Reason |
|---|---|---|
| D1 | Native SwiftUI, no third-party packages | Free, fewer failure points, smaller battery cost |
| D2 | No backend, no accounts, no analytics | Privacy + zero hosting cost |
| D3 | Weather = Open-Meteo | Free, no API key, no paid Apple account needed |
| D4 | Sunrise/sunset computed **offline** | Works with no network, saves battery |
| D5 | True-black background everywhere | OLED power saving |
| D6 | 3 pages: Widgets · Photos · Clock (swipe horizontally) | Mirrors StandBy |
| D7 | 2 Smart Stacks on Widgets page | Mirrors StandBy |
| D8 | 5 clock faces: Digital, Analog, World, Solar, Float | Mirrors StandBy |
| D9 | Multiple saved versions of each face allowed | Matches iOS 27.3 StandBy |
| D10 | Own widgets inside the app (system widgets can't be embedded) | Platform limit |
| D11 | State = `@Observable` classes; services behind protocols | Testable, simple |

### 2b. Phase 0 decisions (revisitable)
| # | Decision | Reason |
|---|---|---|
| P0-1 | Specs moved `standin/` → `docs/` | APFS is case-insensitive: `standin/` and `StandIn/` are the same folder |
| P0-2 | Project format 77 + file-system-synchronized groups | New source files are picked up with **no** pbxproj edits (needs Xcode 16+) |
| P0-3 | `Info.plist` lives at `Config/Info.plist`, outside the synchronized source group | Prevents it from being bundled as a resource |
| P0-4 | Force dark appearance + hide status bar in Info.plist | True-black launch, zero chrome; `.statusBarHidden()` alone did not hide the bar in landscape |
| P0-5 | `Theme` is a struct injected via `\.theme`; all colors from `Theme.Palette` / tokens | Night mode + future palettes without touching views |
| P0-6 | Settings = JSON at `Application Support/StandIn/settings.json` behind `SettingsPersisting` | Mockable, forgiving decode, no AppStorage bloat |
| P0-7 | Dim-after default **120 s** (DESIGN §17 beats the 60 s in ARCHITECTURE §3 diagram) | DESIGN owns defaults; user-configurable |
| P0-8 | Default stacks: A = Date/Weather/Calendar · B = Battery/Timer/Stopwatch | Now Playing excluded until Media Library is asked just-in-time |
| P0-9 | Unit tests use XCTest, not Swift Testing | Zero risk on the iOS 17 deployment target |
| P0-10 | App icon deferred to Phase 7 (no `ASSETCATALOG_COMPILER_APPICON_NAME` yet) | Keeps the build free of asset warnings |

### 2c. Phase 1–2 decisions (revisitable)
| # | Decision | Reason |
|---|---|---|
| P1-1 | Pager = horizontal `ScrollView` + `.scrollTargetBehavior(.paging)` + `.scrollPosition(id:)` | Native feel, no gesture math; pages need `.id()` inside `scrollTargetLayout` |
| P1-2 | No `@MainActor` calls in default arguments; use `AppState.live()` / `AppState.preview()` factories | Default args are nonisolated and cannot construct services |
| P1-3 | Brightness through the active window scene's screen, captured once per foreground session | `UIScreen.main` is deprecated; restore on every `.inactive`/`.background` |
| P1-4 | Tap: Active → Dimmed; Dimmed/Sleeping → wake (Night if in the window); Night taps stay Night | Matches PRD Phase 1 tap table; Night always wins |
| P1-5 | Page dots fade via a one-shot 3 s `Task`, never a repeating timer | No timers while Sleeping; task cancelled on sleep |
| P2-1 | `PowerEngine` owns state + idle timer + brightness; `NightResolver` is pure and takes an injected `SolarDayProvider` | Deterministic tests; one owner for restore guarantees |
| P2-2 | Battery Guard warns for 30 s then sleeps; suspended while charging; re-arms after wake | DESIGN §9; charging should not black out the display |
| P2-3 | Low Power Mode caps Active brightness at the Dimmed level and hides seconds; state unchanged | Battery-first without surprising auto-sleep |
| P2-4 | Auto-Off counts from session start; waking resets session start | Predictable for a bedside display |
| P2-5 | `AppSettings.preferredBrightness` added (`nil` = follow system) | DESIGN brightness slider; forgiving decode keeps old files valid |
| P2-6 | Solar night falls back to fixed 22:00–07:00 when location/solar data is missing; polar days return `nil` | Graceful permission denial (constraint 4) |
| P2-7 | Pixel shift = deterministic offsets from `TimelineView(.periodic(by: 180))` | No own timer, survives restarts, ±3 pt |

### 2d. Phase 3 decisions (revisitable)
| # | Decision | Reason |
|---|---|---|
| P3-1 | Weather and Calendar have inline permission actions and open Settings after denial. Solar Night can request location from the Night settings row. | Launch uses the fixed Night window until location is available. |
| P3-2 | Weather attempts are spaced by at least 30 min. Weather and Calendar work stops off the Widgets page, on backgrounding, and during Sleeping. | Keep the clock lightweight and preserve cached weather for offline use. |
| P3-3 | At baseline the stacks show Date and Battery. Morning weather gets a boost for a forecast swing of at least 3 °C (5.4 °F). Manual movement pins only that stack for 10 min. | Keeps the default cards useful and makes rotation respond to changing conditions. |
| P3-4 | Timer starts at 5 min. Both time widgets derive elapsed time from timestamps, with minute updates outside Active or in Low Power Mode. | Avoids background ticking while preserving elapsed time across page and power changes. |

### 2e. Phase 4 decisions (revisitable)
| # | Decision | Reason |
|---|---|---|
| P4-1 | Request Photos access in the album picker. Under limited access, "Allowed Photos" contains only the photos shared with StandIn. | PhotoKit limits user album discovery under limited authorization. |
| P4-2 | Load one screen-sized image at a time. Cancel requests and clear the displayed image off-page, under Settings, in the background, and during Sleeping. | Limits decoded images to the current and outgoing slides during animation. |
| P4-3 | Photo time defaults to off and is persisted. A tap on a dimmed slideshow wakes it. Taps on an awake slide toggle the time. | Keeps tap-to-wake consistent with the other pages. |
| P4-4 | Switch Photos to Clock when Battery Guard starts its warning. | The guard keeps its existing 30-second warning before sleep. |

### 2f. Phase 5 decisions (revisitable)
| # | Decision | Reason |
|---|---|---|
| P5-1 | Persist labeled, one-time alarms. Use AlarmKit alert-only schedules on iOS 26+, and actionable local notifications on iOS 17–25. | AlarmKit owns system delivery without a countdown widget extension. Older alerts follow notification, Focus and silent-mode settings. |
| P5-2 | The native alarm's Open action reaches the in-app Snooze and Stop controls. Snooze schedules a replacement using the current snooze setting before removing the original. | The original remains available if scheduling the replacement fails. |
| P5-3 | The existing 5-minute timer stays session-scoped. Its card can be dismissed, returns once in the final minute, and finishes independently of widget visibility. Completion sound uses a system notification when authorized. | App countdown work stops during Sleeping and foreground reentry reconciles from the end timestamp. |
| P5-4 | The Now Playing widget and takeover are separate opt-in controls. Takeover priority is Alarm, Timer, then Now Playing. | Preserve the default stacks and avoid interrupting alarms with playback. |

### 2g. Phase 6 decisions (revisitable)
| # | Decision | Reason |
|---|---|---|
| P6-1 | Face versions share the existing JSON store. World city choices, Analog numerals, Float speed and complications are per version. Keep at least one face and one widget in each stack. | Old settings decode without migration, while each saved version keeps its own appearance. |
| P6-2 | Long-press Clock or Widgets for editing. These sheets close after 30 seconds of inactivity. The settings sheet also links to both editors. | Makes editing discoverable with gestures and standard controls. |
| P6-3 | Double-tap overrides Night mode for the app session. The schedule, an Always on setting and Night brightness remain separately configurable. | The override can be cleared without changing the saved schedule. |
| P6-4 | The privacy gate covers Widgets, Photos, Settings and private playback/weather readouts. Device authentication falls back to passcode, and the app relocks on backgrounding. Clock and alarm controls remain usable. | Protects private content while keeping the basic display and active alarms accessible. |
| P6-5 | Motion wake listens at 5 Hz only in foreground Dimmed or Sleeping states when enabled. The Start StandIn shortcut brings the app forward and resumes a sleeping display. | Motion and charger automation stay subject to device hardware and iOS rules. |

### 2h. Phase 7 decisions (revisitable)
| # | Decision | Reason |
|---|---|---|
| P7-1 | Use page-style tabs for horizontal navigation and keep the selected tab across viewport changes. | Resizing the previous scroll pager during a rotation could reset the selected page. |
| P7-2 | Keep the original color swatches. Use brighter text variants for pink and purple, 60% white for normal secondary text, and a red-only Night palette. | Normal text reaches 7:1 against black and Night content has no green or blue color channels. |
| P7-3 | Resolve fixed Night mode from calendar transition dates. Use the first occurrence on a repeated hour and the next valid local time for a skipped hour. | Night mode stays consistent through DST and recalculates on system time changes. |
| P7-4 | Use an opaque monochrome 1024 px icon and let iOS apply its rounded mask. Keep SwiftUI previews in Debug builds. | The black launch asset remains the launch appearance and the optimized app compiles without preview fixtures. |

## 3. Hard constraints (never violate)
1. App must run **unplugged** and stay awake via `isIdleTimerDisabled`.
2. Never leave idle-timer disabled or brightness changed after the app leaves foreground — **restore both**.
3. No network or timers while in `Sleeping` power state.
4. Every permission denial must degrade gracefully, never crash.
5. Don't claim features iOS doesn't allow (see PRD §3 ❌ list): no system notifications, no incoming-call takeover, no Siri takeover, no 3rd-party Live Activities.
6. No secrets, keys or personal data hard-coded.

## 4. Conventions
- Swift 5.9+ syntax, Swift 5 language mode; `@MainActor` on `@Observable` state; async/await for services
- One view per file, ≤ 200 lines; extract subviews early
- Naming: `XxxFace`, `XxxWidget`, `XxxService`; protocol = `XxxServicing`
- Colors/fonts/sizes only from `Theme`, `Typography`, `Metrics`; no magic numbers in views
- Every feature: mock service + SwiftUI Preview + test if it has logic
- Commit style: `phase-N: short description`
- Verified commands:
  ```
  xcodebuild -project StandIn.xcodeproj -scheme StandIn -destination 'platform=iOS Simulator,name=iPhone 17' build
  xcodebuild -project StandIn.xcodeproj -scheme StandIn -destination 'platform=iOS Simulator,name=iPhone 17' test
  ```

## 5. Glossary
| Term | Meaning |
|---|---|
| Page | One of the 3 swipe screens |
| Face | A clock design + its config |
| Stack | A Smart Stack of widgets in one slot |
| Takeover | Full-screen card (timer, alarm, now playing) |
| Power state | Active / Dimmed / Night / Sleeping |

## 6. Known gotchas
- `UIScreen.main` is deprecated → use the window scene's screen
- Idle-timer flag can be reset by the system on scene changes → re-assert on `.active`
- AlarmKit needs iOS 26+; provide `UNUserNotificationCenter` fallback for older iOS
- Now Playing works for Apple Music only (system music player)
- Free Apple ID builds expire every 7 days
- **Case-insensitive APFS:** never create a top-level folder that differs from another only by case (`docs/` vs `StandIn/`)
- Inside `extension Int`, bare `min(…)`/`max(…)` resolve to `Int.min`/`Int.max` → use comparisons or `Swift.min`
- Keep `Config/Info.plist` outside `StandIn/`; a synchronized group would otherwise copy it as a resource
- Status bar in landscape needed `UIStatusBarHidden` + `UIViewControllerBasedStatusBarAppearance=false`; `.statusBarHidden()` alone was ignored
- Launch screen must use `UILaunchScreen.UIColorName = LaunchBackground` (asset = #000); generated launch screens flash white in light mode
- `appintentsmetadataprocessor … no AppIntents.framework dependency found` is a benign note; disappears once Phase 6 adds the intent
- Forgiving decode: `AppSettings.init(from:)` falls back per key, so adding fields later won't break saved files
- Solar events can land on the neighbouring UTC day for far-east/west sites → pin each event to the location's local calendar day (`SolarCalculator.pinnedToLocalDay`); test far-east sites with their real timezone
- A `@MainActor` class cannot touch isolated stored properties in `deinit` → tie observer lifetime to the app root instead of removing the observer
- Boot the simulator with `simctl boot` + `bootstatus` before the first `xcodebuild test`; a cold first test run can otherwise look hung
- `TimelineView(.periodic:)` does not run while Sleeping because the content is not rendered; still gate seconds on `power.showsSeconds`
- Negative padding on a swatch ring is the cleanest way to draw a selection halo without changing layout

## 7. Phase status (update me)
| Phase | Status | Notes |
|---|---|---|
| 0 Setup | ✅ | Builds & tests clean; landscape, black launch, theme + settings model |
| 1 Keep-awake Clock MVP | ✅ | Rebuilt after the source wipe; pager, dots, grabber, Digital face, display sheet, 43 tests |
| 2 Power Engine | ✅ | Full state machine, guard, auto-off, solar night, pixel shift, battery + LPM, 27 new tests |
| 3 Widgets + Smart Stack | ✅ | Two stacks, six widgets, relevance and manual pins, 53 tests passed. Interactive gesture and permission checks pending. |
| 4 Photos | ✅ | Implemented. 60 simulator tests passed, including 240 accelerated slide intervals. Two-hour device memory and leaks check pending. |
| 5 Alarms + Takeovers | ✅ | Implemented. 67 simulator tests passed. Physical-device alarm delivery, fallback notifications and Apple Music playback pending. |
| 6 Customization + Shortcuts | ✅ | Implemented. 77 simulator tests passed. Device Hub verified face switching through accessibility, both editors, and widget reordering. Physical gestures, device authentication, motion, and Charger automation checks pending. |
| 7 Polish + Battery benchmark | 🟨 | Polish implemented, README complete, 83 tests passed. The paired iPhone was unavailable. Per-face drain, eight-hour reliability, and on-device Photos memory are pending. |

## 7a. Physical iPhone benchmark

Follow the [measurement procedure](../README.md#measure-battery-and-reliability-on-an-iphone). Record the device, iOS version, run configuration and settings with the measurements.

| Clock face | Duration (h) | Start battery % | End battery % | Percentage points/hour |
|---|---:|---:|---:|---:|
| Digital | Pending | — | — | — |
| Analog | Pending | — | — | — |
| World | Pending | — | — | — |
| Solar | Pending | — | — | — |
| Float | Pending | — | — | — |

- Eight-hour unplugged run and crash check pending.
- Two-hour Photos memory and leaks check pending.
- On-device Night readability at 3% brightness and audible VoiceOver checks pending.

## 8. Open questions
- [ ] Paid Apple developer account? (affects 7-day expiry; WeatherKit not needed)
- [x] Minimum iOS version: **17.0** (Phase 0). Keep AlarmKit behind `#available(iOS 26)`.
- [ ] Ship Spotify-style now-playing? (default: no)

## 9. Session log (append newest on top)
```
2026-11-29 · Phase 7 · Added AppIcon and README, improved display contrast, Dynamic Type and accessibility
actions, and fixed DST, offline permissions, and page retention during rotation. 83 simulator tests passed.
Release built for iPhone Simulator and unsigned for physical iPhone. Device Hub verified the icon, clock
rotation on iPhone 17 and iPhone 16e, and accessibility page navigation at large text size on iPhone 16e.
Physical iPhone unavailable. No battery or overnight results recorded.

2026-11-29 · Phase 6 · Analog, World, Solar and Float, saved face versions and complications; stack editors;
Night controls, motion wake, private content lock, onboarding and Start StandIn shortcut. 77 XCTest cases passed
on iPhone 17 (iOS 26.2). Device Hub showed the welcome screen, but its simulator input bridge timed out during
the interaction check. Next: Phase 7 after approval.

2026-11-29 · Phase 5 · AlarmKit and local notification alarms, next alarm on Clock, timer and alarm cards,
Apple Music widget and optional takeover. Alarm and music usage strings in Config/Info.plist. AlarmKit Open
action uses an intent to display StandIn. All 67 XCTest cases passed on iPhone 17 (iOS 26.2). Physical alarm
delivery and Apple Music playback remain unverified. Next: Phase 6 after approval.

2026-11-29 · Phase 4 · PhotoKit album selection and bounded slideshow, shuffle, timing and overlay settings,
portrait blur, Night tint, and Battery Guard return to Clock. 60 XCTest cases passed on iPhone 17 (iOS 26.2),
including an accelerated screen-sized frame retention test. The two-hour device run against the <150 MB
target is pending. Next: Phase 5 after approval.

2026-11-29 · Phase 3 · Completed the partially built widgets phase. Two Smart Stacks with Date, Weather,
Calendar, Battery, Timer and Stopwatch. Weather is cached and refresh work is cancelled off-page and on sleep.
Calendar updates on EventKit changes and event expiry. All 53 XCTest cases passed on iPhone 17 (iOS 26.2).
Next: Phase 4 Photos after approval.

2026-11-28 · Phase 2 · PowerEngine (active/dimmed/night/sleeping), NightResolver + SolarCalculator (NOAA, polar-safe),
BatteryGuard 30 s warning, auto-off from session start, LPM caps brightness + seconds, pixel shift via TimelineView,
battery indicator, guard banner, Display/Power settings. 43 XCTest cases green; build warning-free. Next: Phase 3 widgets.

2026-11-28 · Phase 1 rebuild · Working tree had lost every Phase 1 source file (only Phase 0 was committed).
Rebuilt: ScreenAwakeService, BrightnessService (scene screen), BatteryService, LocationService (one-shot, silent denial),
AppState composition root, RootPager + PageDots, SettingsGrabber, DigitalFace, ClockPage, DisplaySheet,
Widgets/Photos placeholders, Info.plist location string. No pbxproj edits (synced groups). Blockers: none.

2026-11-20 · Phase 0 · Xcode project (format 77, synced groups), App/AppDelegate landscape lock,
Theme+NightTheme+Typography+Metrics tokens, ColorToken/FaceKind/WidgetKind, AppSettings+normalization,
SettingsPersisting (file + in-memory), SettingsStore, phase-0 shell view, 16 XCTest cases green.
Next: Phase 1 keep-awake clock. Blockers: none.
```
