# StandIn — Architecture

## 1. Layers

```mermaid
flowchart TB
  subgraph UI[UI layer - SwiftUI]
    Root[RootPager: Widgets | Photos | Clock]
    Faces[ClockFaces: Digital Analog World Solar Float]
    Stack[SmartStack x2]
    Cards[TakeoverCards: Timer Alarm NowPlaying]
    Settings[SettingsView]
  end
  subgraph VM[State layer - @Observable]
    App[AppState]
    Power[PowerEngine]
    Config[FaceConfigStore]
    Rel[RelevanceEngine]
  end
  subgraph SVC[Service layer - protocols]
    Wx[WeatherService - Open-Meteo]
    Cal[CalendarService - EventKit]
    Ph[PhotoService - PhotoKit]
    Mus[NowPlayingService - MediaPlayer]
    Alm[AlarmService - AlarmKit]
    Bat[BatteryService - UIDevice]
    Loc[LocationService - CoreLocation]
    Sun[SolarCalculator - offline math]
  end
  UI --> VM --> SVC
  Power -. controls .-> UI
```

Rule: **UI never talks to a service directly** — only through an `@Observable` state object. Services are protocols so they can be mocked.

## 2. Folder structure

```
StandIn/
├─ App/            StandInApp.swift, AppDelegate (orientation lock)
├─ Core/
│  ├─ Power/       PowerEngine, PowerState, BurnInShifter
│  ├─ Theme/       Theme, NightTheme, Typography
│  └─ Storage/     FaceConfigStore (Codable -> JSON in AppStorage/file)
├─ Features/
│  ├─ Pager/       RootPager
│  ├─ Clock/       DigitalFace, AnalogFace, WorldFace, SolarFace, FloatFace
│  ├─ Widgets/     SmartStack, WeatherWidget, CalendarWidget, BatteryWidget,
│  │               NowPlayingWidget, TimerWidget, DateWidget
│  ├─ Photos/      PhotoSlideshow, AlbumPicker
│  ├─ Takeover/    TimerCard, AlarmCard
│  └─ Settings/    SettingsView, ScheduleView, PermissionsView
├─ Services/       (one file per service + protocol)
├─ Intents/        StartStandInIntent (App Intents -> Shortcuts / Action Button)
└─ Tests/          PowerEngineTests, SolarCalculatorTests, RelevanceTests
```

## 3. Power state machine (the heart of "works unplugged")

```mermaid
stateDiagram-v2
  [*] --> Active
  Active --> Dimmed: no touch 60s
  Dimmed --> Active: tap / motion
  Dimmed --> Sleeping: auto-off timer OR battery <= guard%
  Sleeping --> Active: tap / bump
  Active --> Night: sunset / schedule
  Night --> Active: sunrise / schedule
  Night --> Sleeping: auto-off timer
  note right of Sleeping: pure black, 0 animation,\nidle timer still disabled,\nbrightness min
```

| State | Brightness | Theme | Update rate | Animations |
|---|---|---|---|---|
| Active | user value | normal | per-widget | on |
| Dimmed | ~10% | normal, muted | minute tick | minimal |
| Night | ~3–5% | red-only | minute tick | none |
| Sleeping | min | black | none (timer only) | none |

**Power rules (non-negotiable)**
1. Background is `Color.black` everywhere (OLED pixels off).
2. Clock uses `TimelineView(.everyMinute)`; seconds only if user enables it (then 1 Hz, Active state only).
3. No timers/network when `Sleeping`; only the wake listeners stay.
4. Respect `ProcessInfo.isLowPowerModeEnabled` → force Dimmed behavior, disable seconds/float animation.
5. Weather refresh ≤ every 30 min; calendar via `EKEventStoreChanged` notification, not polling.
6. Burn-in shifter moves content ±2–4 pt every ~3 min.

## 4. Key platform APIs

| Need | API |
|---|---|
| Keep screen on | `UIApplication.shared.isIdleTimerDisabled = true` (set on appear, reset on disappear) |
| Lock landscape | `supportedInterfaceOrientations` via AppDelegate; `.landscapeLeft/.landscapeRight` |
| Brightness | scene screen's `brightness` (save original, restore on exit) |
| Battery | `UIDevice.isBatteryMonitoringEnabled`, `batteryLevel`, `batteryState` + notifications |
| Low Power Mode | `ProcessInfo.isLowPowerModeEnabled` + `NSProcessInfoPowerStateDidChange` |
| Weather | Open-Meteo REST (`URLSession`), cache last result |
| Sunrise/sunset | Offline NOAA solar formula in `SolarCalculator` (works with no network) |
| Calendar | EventKit (`requestFullAccessToEvents`) |
| Photos | PhotoKit (`PHPhotoLibrary`, album fetch) — downsample with `PHImageManager` to screen size |
| Now Playing | `MPMusicPlayerController.systemMusicPlayer` (Apple Music only) |
| Alarms / timers | AlarmKit (iOS 26+); fallback `UNUserNotificationCenter` |
| Wake on bump | CoreMotion accelerometer @ ~5 Hz, only in Dimmed/Sleeping, opt-in |
| Face ID gate | LocalAuthentication |
| Launch automation | App Intents + Shortcuts "Charger disconnected" automation |

## 5. Data model (Codable, stored locally)

```mermaid
classDiagram
  class FaceConfig {
    UUID id
    FaceKind kind  // digital analog world solar float
    String name
    ColorToken color
    Bool showSeconds
    Bool showDate
    [Complication] complications
  }
  class StackConfig {
    UUID id
    [WidgetKind] widgets
    Bool autoRotate
  }
  class AppSettings {
    [FaceConfig] clockFaces   // multiple versions of the same kind allowed
    [StackConfig] stacks      // exactly 2
    [String] photoAlbumIds
    Int batteryGuardPercent
    Int autoOffMinutes
    NightSchedule schedule
    Bool motionWake
    Bool requireFaceID
    Int lastPage
    UUID lastFaceId
  }
  AppSettings --> FaceConfig
  AppSettings --> StackConfig
```

## 6. Relevance engine (Smart Stack auto-rotate)

```
score(widget, now) =
    base
  + 50 if active timer / alarm within 15 min   (Timer)
  + 40 if calendar event starts within 60 min   (Calendar)
  + 30 if music is playing                      (NowPlaying)
  + 20 if morning 6-10 and weather changing     (Weather)
  + 10 if battery <= 30%                        (Battery)
Highest score shows; user swipe pins it for 10 min.
```

## 7. Permissions map
| Permission | Used by | When asked |
|---|---|---|
| Location (When In Use, approximate) | Weather, Solar | First weather/solar use |
| Calendars (full access) | Calendar widget | First calendar widget add |
| Photos | Photos screen | First album pick |
| Media Library | Now Playing | First Now Playing add |
| Motion | Motion wake | When toggled on |
| Notifications / Alarms | Timer/Alarm | First timer/alarm |
Every denial must degrade gracefully (widget shows "Enable in Settings").

## 8. Risks
| Risk | Mitigation |
|---|---|
| iOS may still dim/lock after long idle in rare cases | Re-assert idle-timer flag on scene `.active`; health-check every 5 min |
| Battery drain on Photos screen | Warn in UI; auto-switch to Clock below guard% |
| Screen burn-in | Pixel shifter + auto-dim |
| 7-day free-signing expiry | Documented; paid account or re-install weekly |
| System limits (no notifications/Live Activities mirror) | Declared non-goals in PRD |
