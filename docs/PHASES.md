# StandIn — Build Phases

## Roadmap

```mermaid
flowchart LR
  P0[0 Setup] --> P1[1 Clock MVP<br/>keep-awake]
  P1 --> P2[2 Power Engine]
  P2 --> P3[3 Widgets +<br/>Smart Stack]
  P3 --> P4[4 Photos]
  P4 --> P5[5 Alarms +<br/>Takeovers]
  P5 --> P6[6 Customize +<br/>Shortcuts]
  P6 --> P7[7 Polish +<br/>Benchmark]
  style P1 fill:#1f6f43,color:#fff
  style P2 fill:#1f6f43,color:#fff
```
Green = **usable daily after this**. Phases 1 + 2 already give you a working unplugged bedside clock.

---

## Phase 0 — Setup
**Rationale:** lock the foundation so later phases don't need rework.
- Xcode project `StandIn`, iOS 17+, iPhone only, landscape only
- Folder structure from ARCHITECTURE §2, `Theme` tokens, `AppSettings` model
- AppDelegate orientation lock
- **Exit:** app launches in landscape with a black screen + "StandIn" text

## Phase 1 — Keep-awake Clock MVP ⭐
**Rationale:** the whole product is "screen stays on, unplugged." Prove it first.
- `isIdleTimerDisabled` on appear / restore on disappear
- Digital clock face (big, color picker, date optional)
- Root pager with 3 pages (Widgets / Photos placeholders + Clock)
- Tap to dim/undim, basic brightness control (restore on exit)
- **Exit:** leave it running 1 hour unplugged — never locks, brightness restored after quitting

## Phase 2 — Power Engine ⭐
**Rationale:** unplugged use lives or dies on battery. Build it before adding features that drain.
- `PowerEngine` state machine (Active/Dimmed/Night/Sleeping)
- Battery Guard %, Auto-Off timer, tap-to-wake from black
- Offline `SolarCalculator` → auto Night Mode (red-only theme)
- Low Power Mode awareness, burn-in pixel shifter
- Battery indicator (tiny, always visible)
- Unit tests: state transitions, solar math
- **Exit:** overnight run (8 h) drops battery less than target in PRD §6; guard triggers at set %

## Phase 3 — Widgets + Smart Stack
**Rationale:** second pillar of StandBy; reuses Power Engine for refresh rules.
- `SmartStack` view (vertical swipe, page dots), two slots
- Widgets: Date, Battery, Weather (Open-Meteo + cache), Calendar (EventKit), Timer/Stopwatch
- `RelevanceEngine` auto-rotation + 10-min pin on manual swipe
- Permission screens with graceful denial
- **Exit:** both stacks work, auto-rotate correctly with mocked events

## Phase 4 — Photos
**Rationale:** heaviest on battery/memory, so it comes after the power rules exist.
- PhotoKit album picker, shuffle slideshow, crossfade, downsampled images
- Optional time overlay on tap
- Auto-switch to Clock when battery < guard
- **Exit:** 2-hour slideshow stays under memory target, no leaks

## Phase 5 — Alarms + Takeovers
**Rationale:** makes it a real bedside device.
- AlarmKit alarms (iOS 26+), notification fallback
- Full-screen Timer card and Alarm card (snooze / stop)
- Now Playing widget (Apple Music) + takeover
- Next-alarm shown on Clock page
- **Exit:** alarm rings with app foregrounded and backgrounded; timers complete correctly

## Phase 6 — Customization + Shortcuts
**Rationale:** polish that matches iOS 27.3 StandBy and removes manual launching.
- Remaining faces: Analog, World, Solar, Float
- Multiple saved versions per face, swipe between them
- Edit mode for stacks (add / remove / reorder), color + complication options
- Settings: schedule, guard %, auto-off, motion wake, Face ID gate
- App Intent `StartStandIn` + Shortcuts automation ("Charger disconnected" → open app)
- **Exit:** all PRD §3 ✅ features present

## Phase 7 — Polish + Benchmark
**Rationale:** verify the promise ("works unplugged") with numbers.
- Battery benchmark per face (record % / hour in MEMORY.md)
- Accessibility (Dynamic Type where sensible, VoiceOver labels, contrast in Night theme)
- Edge cases: permission revoked, no network, Low Power Mode, timezone/DST change
- App icon, launch screen, README
- **Exit:** 8 h overnight test passes, zero crashes, README complete

---

## Per-phase workflow (for every phase)
```
1. Read MEMORY.md + the phase section
2. Build -> list files created/changed
3. Give a 5-line test checklist
4. Update MEMORY.md (phase status, decisions, gotchas)
5. Stop and wait for "next phase"
```
