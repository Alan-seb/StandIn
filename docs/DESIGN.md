# StandIn — Design Spec

> **Status: complete for v1.** Sections 1–10 = foundations · 11–19 = screens, flows, metrics · 20–21 = phase map + done-checklist.
> Companion docs: PRD.md (what) · ARCHITECTURE.md (how) · PHASES.md (when) · MEMORY.md (decisions).

## 1. Principles
1. **Black first.** True black background; content glows on it.
2. **Glanceable.** Readable from 1–2 m; one idea per screen.
3. **Quiet.** No chrome, no nav bars, no labels unless needed.
4. **Calm motion.** Crossfades only; nothing bounces.

## 2. Screen map

```
        swipe ←                      swipe →
 ┌────────────┐   ┌────────────┐   ┌────────────┐
 │  WIDGETS   │ ⇄ │   PHOTOS   │ ⇄ │   CLOCK    │
 │ [A] | [B]  │   │ full-bleed │   │  1 face    │
 │ stacks ↕   │   │ slideshow  │   │  swipe ↕   │
 └────────────┘   └────────────┘   │  = other   │
                                   │  versions  │
                                   └────────────┘
 Long-press anywhere = Edit mode · Tap = wake / toggle dim
 Page dots: tiny, bottom center, fade out after 3 s
```

## 3. Gesture map
| Gesture | Action |
|---|---|
| Swipe left / right | Change page |
| Swipe up / down on Widgets | Move within that Smart Stack (pins for 10 min) |
| Swipe up / down on Clock | Switch saved face version |
| Tap | Wake from Dimmed/Sleeping; on Photos toggles time overlay |
| Double tap | Toggle Night theme manually |
| Long press | Edit mode (add / remove / reorder / customize) |
| Pull down from top edge | Settings sheet |

## 4. Layout (landscape, 16:9-ish, safe areas respected)
```
WIDGETS PAGE
┌──────────────────────────────────────────┐
│ ┌──────────────┐    ┌──────────────┐     │
│ │   Stack A    │    │   Stack B    │     │
│ │  (square)    │    │  (square)    │     │
│ └──────────────┘    └──────────────┘     │
│                  ● ○ ○          🔋 63%   │
└──────────────────────────────────────────┘

CLOCK PAGE (Digital)
┌──────────────────────────────────────────┐
│                                          │
│              10 : 42                     │
│          Thu 19 Nov · ⏰ 6:30            │
│                                  🔋 63%  │
└──────────────────────────────────────────┘
```

## 5. Clock face catalog
| Face | Look | Options |
|---|---|---|
| **Digital** | Huge rounded numerals, centered | color, seconds, date, 24h/12h |
| **Analog** | Thin hands, minimal ticks, optional date window | color, ticks style, date |
| **World** | 3–4 cities in a row, local time + day/night dot | cities, color |
| **Solar** | Sun/moon arc across the screen, time on arc | day/night palette |
| **Float** | Large digits slowly drifting (also acts as burn-in protection) | color, drift speed (off in Low Power) |

New iOS 27.3-style extras: complications row (date, weather, next alarm), Calendar face, Weather face (stretch goals after Phase 6).

## 6. Widget catalog (square, black card, one accent color)
| Widget | Content | Tap |
|---|---|---|
| Date | Big day number + weekday | — |
| Weather | Temp, icon, hi/lo, next hours | Cycle hourly / daily |
| Calendar | Next 2 events, time-until | — |
| Battery | % + ring + charging state | — |
| Now Playing | Art, title, ▶︎/⏸ ⏭ | Controls |
| Timer | Ring countdown, start/stop | Start / pause |
| Stopwatch | Digits + lap | Start / lap |

## 7. Design tokens

**Colors**
| Token | Normal | Night |
|---|---|---|
| `bg` | `#000000` | `#000000` |
| `primary` | user accent (default `#FFFFFF`), with lighter pink and purple text variants | red `#FF0000` |
| `secondary` | white 60% | red 94% |
| `accent options` | white, orange `#FF9F0A`, green `#30D158`, cyan `#64D2FF`, pink `#FF375F`, purple `#BF5AF2` | red only |
| `warning` | `#FF9F0A` | `#FF0000` |

Night rule: **no blue or green light at all** — everything is tinted red, including photos (multiply overlay).

**Typography** — SF Pro Rounded
| Use | Size | Weight |
|---|---|---|
| Clock digits | 40% of screen height | Semibold |
| Date line | 22 pt | Medium |
| Widget primary | 56 pt | Semibold |
| Widget secondary | 18 pt | Regular |
| Battery text | 14 pt | Medium |

**Spacing:** 8-pt grid · widget corner radius 28 · widget padding 20 · min touch target 44 pt.

## 8. Brightness & motion rules
| Power state | Brightness | Motion |
|---|---|---|
| Active | user slider | crossfade 0.4 s |
| Dimmed | ~10% | crossfade only |
| Night | ~3–5% | none |
| Sleeping | minimum, all black | none |

- Burn-in shifter: ±2–4 pt every ~3 min, animated over 2 s
- Reduce Motion / Low Power → disable Float drift and seconds

## 9. Empty & error states
| Case | Show |
|---|---|
| Location denied | Weather widget: "Enable location" + small gear |
| Calendar denied | "Calendar access off" |
| No photos selected | "Choose albums in Settings" |
| No network | Last cached weather + small "offline" mark |
| Battery ≤ guard | Dim banner "Sleeping soon" 30 s, then Sleeping |

## 10. Accessibility
VoiceOver labels on all widgets · contrast ≥ 7:1 on normal theme · Night theme verified for legibility at 3% brightness · haptics off by default.

---

## 11. Face details (wireframes)

```
ANALOG                         WORLD                              SOLAR
┌───────────────────┐   ┌──────────────────────────────┐   ┌──────────────────────────────┐
│        12         │   │  BLR      LON      NYC      │   │         ·  ☀  ·              │
│    ·   |   ·      │   │ 10:42    05:12    00:12     │   │      ·          ·            │
│  9 ─── ● ─── 3    │   │  ☀ Thu   ☀ Thu    ☾ Thu     │   │   ·     10:42     ·          │
│    ·   |   ·      │   │  +0h     -5.5h    -10.5h    │   │ ──────── horizon ────────    │
│        6     [19] │   └──────────────────────────────┘   └──────────────────────────────┘
└───────────────────┘
FLOAT
┌──────────────────────────────┐
│     10                       │   digits drift slowly (≈1 pt/s),
│          42                  │   bounce softly off safe margins,
│                              │   paused in Low Power / Reduce Motion
└──────────────────────────────┘
```

| Face | Key rules |
|---|---|
| Digital | Colon blinks once per second only if "seconds" on, otherwise static |
| Analog | Hands update once per second (smooth sweep off by default → saves power); date window bottom-right |
| World | Day/night dot per city; "+/-h" offset vs. local; max 4 cities |
| Solar | Sun/moon position from the offline solar calculator; arc colors follow the Night theme |
| Float | Doubles as burn-in protection; disables pixel shifter while active |

## 12. Face versions (multiple per face)

```mermaid
flowchart TB
    C[Clock page] -->|swipe ↑ / ↓| V[Next saved version]
    C -->|long-press| E[Edit mode]
    E --> A[Add face → pick of 5 types]
    E --> D[Duplicate version]
    E --> X[Delete version]
    E --> O[Options: color · seconds · date · 24h]
```

- Vertical dots on the **right edge**, fade out after 3 s
- Each version stores its own options (e.g. "Digital – orange – seconds" and "Digital – white – no seconds")
- Minimum 1 version always remains; last-used version restored on launch
- New-install default stack: Digital (white) · Analog · World · Solar · Float

## 13. Widgets — layout detail

```
Date           Weather          Calendar          Battery
┌────────┐     ┌────────┐       ┌────────┐        ┌────────┐
│  THU   │     │ ☀ 28°  │       │ Next   │        │  ◜63%◝ │
│   19   │     │ H31 L22│       │ 11:00  │        │ ring   │
│  NOV   │     │ ▁▂▃▅▆  │       │ CS Lab │        │ ⚡/—   │
└────────┘     └────────┘       │ in 18m │        └────────┘
                                └────────┘
Now Playing     Timer            Stopwatch
┌────────┐     ┌────────┐       ┌────────┐
│ [art]  │     │  ◜ring◝│       │ 01:23.4│
│ Title  │     │  04:32 │       │ [Lap]  │
│ ⏮ ▶︎ ⏭ │     │ [Pause]│       │ [Stop] │
└────────┘     └────────┘       └────────┘
```

| Rule | Value |
|---|---|
| Card | `#000` bg, 1-pt border white 12%, radius 28, padding 20 |
| One accent color per card | taken from the stack's accent setting |
| Max text per card | 1 primary + 2 secondary lines |
| Stale data | Weather older than 3 h → show "updated 3h ago" in secondary |
| Auto-rotate | Relevance engine moves the stack; manual swipe pins it 10 min |
| Rotation animation | Crossfade 0.4 s (no sliding when Dimmed/Night) |

## 14. Photos page

| Item | Spec |
|---|---|
| Source | User-picked albums (PhotoKit) |
| Order | Shuffle, no repeat until album exhausted |
| Interval | Default 30 s (options: 10 s · 30 s · 1 min · 5 min) |
| Transition | Crossfade 1.0 s (none in Night/Sleeping) |
| Fit | Fill, face-aware crop not required in v1; blurred-edge fit for portrait photos |
| Overlay | Tap toggles a small time (bottom-right, 60% white) |
| Night theme | Convert to grayscale → multiply with red `#FF0000` at 30% brightness |
| Memory | Downsample to screen size; keep max 2 images in memory |
| Battery guard hit | Auto-switch to Clock page, then Sleeping |

## 15. Takeover cards (full-screen)

```
TIMER                       ALARM                       NOW PLAYING
┌──────────────────┐   ┌──────────────────┐   ┌──────────────────────┐
│     ◜  ring ◝    │   │     6:30         │   │ [ album art ]  Title │
│      04:32       │   │   "Wake up"      │   │                Artist│
│ [Pause] [Cancel] │   │ [Snooze]  [Stop] │   │   ⏮    ▶︎/⏸    ⏭   │
└──────────────────┘   └──────────────────┘   └──────────────────────┘
```

| Card | Appears when | Leaves when |
|---|---|---|
| Timer | Timer starts from widget or is running with < 60 s left | Finished/cancelled; or tap ✕ (timer keeps running) |
| Alarm | Alarm fires | Stop pressed (Snooze = 9 min, configurable) |
| Now Playing | Playback starts (optional setting) | 10 s after pause, or swipe down |

- Alarm **Stop** button is the largest target (≥ 88 pt) and has no confirmation
- Night theme: red only, no flashing; ringing is shown with a slow pulse (0.5 Hz) unless Reduce Motion is on
- Takeovers wake the screen from Dimmed/Sleeping to the dimmed level, not full brightness

## 16. Edit mode (long-press)

```
┌──────────────────────────────────────────┐
│ [Done]                         Edit      │
│ ┌──────────────┐    ┌──────────────┐     │
│ │ ⊖        ⠿   │    │ ⊖        ⠿   │     │
│ │   Weather    │    │   Calendar   │     │
│ │   ▸ 4 items  │    │   ▸ 3 items  │     │
│ └──────────────┘    └──────────────┘     │
│   [ ＋ Add widget ]   [ Accent: ● ]       │
└──────────────────────────────────────────┘
```

| Action | How |
|---|---|
| Remove widget | ⊖ on a stack item (opens list, tap ⊖) |
| Reorder | Drag ⠿ handle in the stack list |
| Add | ＋ → sheet with the 7 widgets, tap to add |
| Accent color | Row of 6 swatches |
| Exit | Done, or 30 s of no touch |

Edit mode uses a faint 2-pt outline pulse (no jiggle, in line with "calm motion").

## 17. Settings sheet (pull down from top edge)

```mermaid
flowchart LR
    S[Settings] --> D[Display]
    S --> P[Power]
    S --> N[Night]
    S --> PH[Photos]
    S --> AL[Alarms & Timers]
    S --> PR[Privacy]
    S --> AB[About]
    D --> D1[Brightness · 24h/12h · seconds · pixel shift]
    P --> P1[Dim after · Battery Guard · Auto-off]
    N --> N1[Auto sunset→sunrise · manual · intensity]
    PH --> PH1[Albums · interval · overlay]
    AL --> AL1[Snooze length · now-playing takeover]
    PR --> PR1[Face ID gate · motion wake · location]
```

| Setting | Default |
|---|---|
| Dim after | 2 min (to ~10%) |
| Battery Guard | 20% |
| Auto-off timer | Off (options 1 · 2 · 4 · 8 h) |
| Night mode | Auto, sunset → sunrise |
| Pixel shift | On |
| Seconds | Off |
| Clock 12/24 h | Follow system |
| Photo interval | 30 s |
| Snooze | 9 min |
| Motion wake | Off |
| Face ID gate | Off |
| Haptics | Off |

Settings sheet is the **only** place with standard iOS list styling; it respects system Dark Mode and is excluded from burn-in shifting.

## 18. First-run & permissions

```mermaid
flowchart LR
    W[1 Welcome<br/>what StandIn does] --> H[2 How to use<br/>keep app open · landscape · prop phone]
    H --> T[3 Optional tip<br/>Shortcut: Charger off → open StandIn]
    T --> C[Clock page]
    C -. first use of widget .-> L[Ask Location / Calendar / Music<br/>just-in-time]
```

- Max **3 onboarding screens**, skippable, black background, one sentence each
- Permissions are requested **only when a widget needs them**, with a one-line reason; denial shows the empty states from §9
- Battery tip shown once: "Lower battery use: keep brightness low and use the Clock page."

## 19. Layout metrics (landscape)

| Item | Rule |
|---|---|
| Reference size | iPhone 15, 852 × 393 pt |
| Orientations | Landscape left **and** right; UI mirrors safe areas |
| Safe area | Respect notch / Dynamic Island side; extra 24 pt outer margin |
| Widget side | `min(height − 72, (width − safeLR − 24) / 2)` → ≈ 300 pt on reference |
| Widget gap | 24 pt |
| Page dots | 6 pt, bottom center (pages) · right edge (face versions) |
| Battery label | Bottom-right, 24 pt inset, 14 pt text |
| Clock numerals | `clamp(40% of height, 120, 190 pt)` |
| Pixel shifter | Applies to every page except Settings |

**App icon:** black rounded square, thin white clock-hand "L" pair (hour + minute) with a small dot; no gradient. **Launch screen:** pure black (no logo) so the app opens instantly into the clock.

**SF Symbols:** `battery.100`, `bolt.fill`, `cloud.sun.fill`, `calendar`, `timer`, `stopwatch`, `music.note`, `alarm`, `minus.circle.fill`, `plus.circle.fill`, `line.3.horizontal`.

## 20. Design → phase map

| Phase | Design sections to implement |
|---|---|
| 0 Setup | §7 tokens, §19 metrics |
| 1 Clock MVP | §1–4, §5 (Digital), §8 |
| 2 Power Engine | §8, §9 (battery), Night theme in §7 |
| 3 Widgets | §6, §13, §9 |
| 4 Photos | §14 |
| 5 Alarms + Takeovers | §15 |
| 6 Customization | §5, §11, §12, §16, §17, §18 |
| 7 Polish | §10, §19 icon/launch, final verification below |

## 21. Design done-checklist
- [ ] Every page readable at 3% brightness in Night theme (no blue/green light)
- [ ] All taps reachable with one thumb; targets ≥ 44 pt (Stop alarm ≥ 88 pt)
- [ ] No animation other than crossfade, dim fade, pixel shift, ring/pulse
- [ ] All empty/denied states from §9 implemented
- [ ] Both landscape orientations tested on notch and Dynamic Island devices
- [ ] VoiceOver reads every widget as a single sentence ("Weather, 28 degrees, sunny")
