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

## 7. Phase status (update me)
| Phase | Status | Notes |
|---|---|---|
| 0 Setup | ✅ | Builds & tests clean; landscape, black launch, theme + settings model |
| 1 Keep-awake Clock MVP | ⬜ | Next |
| 2 Power Engine | ⬜ | |
| 3 Widgets + Smart Stack | ⬜ | |
| 4 Photos | ⬜ | |
| 5 Alarms + Takeovers | ⬜ | |
| 6 Customization + Shortcuts | ⬜ | |
| 7 Polish + Battery benchmark | ⬜ | |

## 8. Open questions
- [ ] Paid Apple developer account? (affects 7-day expiry; WeatherKit not needed)
- [x] Minimum iOS version: **17.0** (Phase 0). Keep AlarmKit behind `#available(iOS 26)`.
- [ ] Ship Spotify-style now-playing? (default: no)

## 9. Session log (append newest on top)
```
2026-11-20 · Phase 0 · Xcode project (format 77, synced groups), App/AppDelegate landscape lock,
Theme+NightTheme+Typography+Metrics tokens, ColorToken/FaceKind/WidgetKind, AppSettings+normalization,
SettingsPersisting (file + in-memory), SettingsStore, phase-0 shell view, 16 XCTest cases green.
Next: Phase 1 keep-awake clock. Blockers: none.
```
