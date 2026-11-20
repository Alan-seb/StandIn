# StandIn — Product Requirements (PRD)

> Working name: **StandIn** — a stand-in for iOS StandBy that works **without charging**.
> Reference: iOS StandBy (iOS 17 → iOS 26, plus the redesigned faces coming in iOS 27.3).

## 1. One-line goal
A landscape, always-glanceable desk/nightstand display app: **clock + widgets + photos**, tuned to run **unplugged** with minimal battery drain.

## 2. Why an app (and the core trick)

```
iOS StandBy                       StandIn
-----------------------------     -----------------------------------
needs: locked + landscape         needs: app open + landscape
       + CHARGING                        (no charger needed)
system-level, Always-On           app-level, keeps screen awake itself
                                  + "Unplugged Mode" power engine
```

Core mechanism: `isIdleTimerDisabled = true` (screen never auto-locks) + landscape lock + near-black OLED UI + dimming + auto-off rules.

## 3. StandBy feature inventory -> StandIn mapping

Legend: ✅ doable · ⚠️ partial / workaround · ❌ not possible for a 3rd-party app

### 3.1 Activation & system behavior
| StandBy feature | StandIn equivalent | |
|---|---|---|
| Auto-starts when locked + landscape + charging | Manual launch / App Intent / Shortcut automation ("Charger disconnected" → open StandIn) | ⚠️ |
| Works on Lock Screen | App must stay in foreground | ❌ |
| Always-On display behavior | Keep-awake + dim + black UI | ⚠️ |
| Night Mode (red tint in dark room) | Red-tint theme, triggered by sunrise/sunset (computed offline) or manual | ✅ |
| Ambient-light-sensor driven dimming | No public API → time-of-day brightness schedule | ⚠️ |
| Motion to Wake | CoreMotion bump/pick-up wake (optional, low-rate) + tap to wake | ⚠️ |
| Face ID gate for private content | Optional in-app lock (LocalAuthentication) | ✅ |
| Remembers last view | Persist last face + page | ✅ |

### 3.2 Three swipeable screens (swipe left/right)
| Screen | StandBy | StandIn | |
|---|---|---|---|
| **Widgets** | Two side-by-side widget slots; each is a **Smart Stack** (swipe up/down) | Two in-app slots, each a Smart Stack | ✅ |
| **Photos** | Full-bleed photo slideshow (Featured, Nature, Pets, Cities, People, albums; Shared Albums in 27.3) | Slideshow from user-picked albums via PhotoKit | ✅ (auto "Featured/People" curation ❌ → use albums) |
| **Clock** | Digital, Analog, World, Solar, Float + color options | Same 5 faces, built in SwiftUI | ✅ |

### 3.3 Widgets / Smart Stack details
| Feature | StandIn | |
|---|---|---|
| Smart Stack auto-rotation by relevance | Own rules: time of day, event within 60 min, active timer | ✅ |
| Manual swipe through stack | ✅ | ✅ |
| Add / remove / reorder widgets (long-press, +) | Edit mode in app | ✅ |
| Interactive widgets (tap a control) | Native SwiftUI buttons | ✅ |
| Use *system* WidgetKit widgets inside the app | Not embeddable | ❌ → rebuild own widgets |
| Widget set to ship | Weather, Calendar/Next event, Battery, Now Playing, Timer/Stopwatch, Date, Reminders (optional) | ✅ |

### 3.4 Clock screen details
| Feature | Notes |
|---|---|
| Digital | Big numerals, color picker, optional seconds |
| Analog | Classic hands, color picker, optional date complication |
| World | Multiple time zones in a row (3–4) |
| Solar | Day/night arc driven by sunrise/sunset |
| Float | Large digits drifting/floating, color picker |
| Next alarm shown | ✅ via AlarmKit (iOS 26+) / local notifications |
| Timers on screen | Full-screen timer card ✅ |
| **New (iOS 27.3)** | Redesigned Analog/Digital faces, new Calendar + Weather faces, **multiple versions of the same face** with own settings, swipe between them → design for this from day 1 |

### 3.5 Full-screen takeovers
| StandBy | StandIn | |
|---|---|---|
| Timers (Live Activity) | In-app full-screen timer card | ✅ |
| Now Playing | Apple Music via system player ✅; Spotify etc. ❌ | ⚠️ |
| Alarms ring + Snooze/Stop | AlarmKit (iOS 26+) | ✅ |
| Incoming calls full-screen | — | ❌ |
| Siri full-screen results | — | ❌ |
| Other apps' notifications (large, tap to preview) | iOS gives no access | ❌ |
| 3rd-party Live Activities | Can't mirror | ❌ |

## 4. StandIn-only features (the "not charging" value)
| Feature | Purpose |
|---|---|
| **Battery Guard** | Auto-sleep screen at X% (default 20%) |
| **Auto-Off Timer** | Black out after N hours (e.g. night) |
| **Schedule** | Auto Night Mode + brightness curve by clock |
| **Tap-to-wake from black** | Zero-draw sleep, instant wake |
| **Battery indicator** | Always visible, tiny |
| **Low Power Mode aware** | Reduce updates/animations automatically |
| **Burn-in protection** | Subtle pixel shift every few minutes |

## 5. Non-goals
No backend/accounts · no ads · no analytics · no third-party SDKs · no Android · no iPad layout in v1.

## 6. Success metrics (targets to measure, not guarantees)
- Clock face, min brightness, black UI: **≤ 5% battery/hour** (benchmark in Phase 2)
- Cold start to clock: **< 1.5 s**
- Memory in Photos slideshow: **< 150 MB**
- Zero crashes over an 8-hour overnight run

## 7. Platform & constraints
- iOS 17+ (target iOS 26 SDK), iPhone only, SwiftUI, Xcode (needs a Mac)
- Free Apple ID sideload works but **expires every 7 days**; paid dev program ($99/yr) removes that and enables WeatherKit
- Weather via **Open-Meteo** (free, no key) → no paid account needed
- Everything runs on-device; location is coarse and used only for weather + sunrise/sunset
