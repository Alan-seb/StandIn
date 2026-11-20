# StandIn — MEMORY.md (project memory for the AI)

> Read this **first** every session. Update it at the **end of every phase**.
> Keep it short. If a fact is not here, it is not decided.

## 1. Identity
- **App:** StandIn — iOS StandBy-style display that works while unplugged
- **Owner:** Alox (student) · solo developer · spec-first workflow
- **Platform:** iPhone only · SwiftUI · iOS 17+ (iOS 26 SDK) · Xcode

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

## 3. Hard constraints (never violate)
1. App must run **unplugged** and stay awake via `isIdleTimerDisabled`.
2. Never leave idle-timer disabled or brightness changed after the app leaves foreground — **restore both**.
3. No network or timers while in `Sleeping` power state.
4. Every permission denial must degrade gracefully, never crash.
5. Don't claim features iOS doesn't allow (see PRD §3 ❌ list): no system notifications, no incoming-call takeover, no Siri takeover, no 3rd-party Live Activities.
6. No secrets, keys or personal data hard-coded.

## 4. Conventions
- Swift 5.9+, strict `@MainActor` for UI state; async/await for services
- One view per file, ≤ 200 lines; extract subviews early
- Naming: `XxxFace`, `XxxWidget`, `XxxService`, `XxxService` protocol = `XxxServicing`
- Colors/fonts only from `Theme` tokens; no magic numbers in views
- Every new feature gets: a mock service, a SwiftUI Preview, and a test if it has logic
- Commit style: `phase-N: short description`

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

## 7. Phase status (update me)
| Phase | Status | Notes |
|---|---|---|
| 0 Setup | ⬜ | |
| 1 Keep-awake Clock MVP | ⬜ | |
| 2 Power Engine | ⬜ | |
| 3 Widgets + Smart Stack | ⬜ | |
| 4 Photos | ⬜ | |
| 5 Alarms + Takeovers | ⬜ | |
| 6 Customization + Shortcuts | ⬜ | |
| 7 Polish + Battery benchmark | ⬜ | |

## 8. Open questions
- [ ] Paid Apple developer account? (affects 7-day expiry; WeatherKit not needed)
- [ ] Minimum iOS version final: 17 or 18?
- [ ] Ship Spotify-style now-playing? (default: no)

## 9. Session log (append newest on top)
```
YYYY-MM-DD · Phase N · what was built · what's next · blockers
```
