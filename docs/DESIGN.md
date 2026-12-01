# StandIn — UI design brief

## Assignment

Design **StandIn**, a landscape iPhone app that turns the phone into an ambient desk or bedside display, even when it is unplugged. Deliver high-fidelity mobile screens, a reusable visual system, and a clickable prototype of the main flows. Use realistic sample content. Treat this brief as the complete product context for the design task.

StandIn stays visible while the app is open in the foreground. Its three surfaces are **Widgets, Photos, and Clock**. Music opens from Widgets as a dedicated page and closes back to the same stacks. The user may be reading the display from across a desk, catching the time in the dark, or reaching over to stop an alarm without sitting up.

### Visual direction

Make it feel like a well-made desk clock. Give each screen one clear focal point, use generous black space, and let typography do most of the work. Build StandIn’s own identity around **a distinctive, highly legible numeral style and a restrained dial motif**. Carry that motif through the analog markers, Solar arc, battery gauge, and timer ring. Use iOS conventions for controls and sheets, and create original clock faces, layouts, and component details.

Explore two treatments on just the Digital face first, then choose one and use it throughout. The preferred direction is **soft precision** with rounded, clearly differentiated digits, a medium-to-semibold weight, and compact supporting text. Compare it with a more geometric instrument style. Judge both at actual iPhone size and at a glance from one to two meters away. Keep gradients, glass effects, shadows, decorative labels, and persistent navigation out of ambient screens. Photography gets the full canvas on the Photos page.

## Canvas and design tokens

| Element | Direction |
|---|---|
| Reference frame | **852 × 393 pt**, landscape iPhone. Show the recommended design at this size, then check a smaller landscape frame, e.g. **780 × 360 pt**, with the cutout on either side. Keep controls within the mirrored safe areas. Only the photo and black backgrounds extend to the edges. |
| Layout | 8 pt spacing grid with 4 pt for fine alignment. Start with 24 pt clearance inside safe areas. Use equal square widget cards with a 44 pt Music hit target in the middle, 24 pt spacing on either side, a 20 pt internal inset, and roughly 28 pt corners. Let squares shrink with the available height. |
| Normal theme | `#000000` ambient canvas, `#FFFFFF` primary, `#999999` secondary on black, and `#1F1F1F` for subtle decorative lines. Use one chosen accent per face or card. Keep bright pixels concentrated on content. |
| Accent choices | White `#FFFFFF`, orange `#FF9F0A`, green `#30D158`, cyan `#64D2FF`, pink `#FF375F`, and purple `#BF5AF2`. Use lighter text variants for pink `#FF5F7F` and purple `#C973F4`. Show a check or ring on the selected swatch. |
| Night theme | True black with **red only**. Use `#FF0000` for primary content and `#F00000` for secondary text on black. Red-tint photos and cover art after removing their original color. Controls, warning states, and any app-owned sheets also use red on black. Use weight, shape, and hierarchy to differentiate controls. |
| Typography | SF Pro Rounded or an equivalent for display numerals, SF Pro or an equivalent for controls. Use tabular numerals for changing values and keep digits and punctuation distinct. Start near **156 pt** for the hero time (roughly 40% of frame height), **20–22 pt** for the date, **52–56 pt** for card values, and **14–18 pt** for supporting text. Preserve room for `12:59`, AM/PM, and localized strings. |
| Icons and targets | Use a consistent family of simple, monochrome symbols. Touch targets are at least **44 × 44 pt**. The alarm Stop control is at least **88 × 88 pt**. Use text where a symbol alone would be ambiguous. |

Use at least **7:1 contrast for normal-theme text** against its actual background, including overlays. Keep decorative lines separate from text and interactive boundaries. Support larger text in sheets and preserve the primary readout when supporting text must wrap. Provide accessible names and a logical reading order. Give gestures equivalent actions for VoiceOver. Annotate physical low-brightness and distance checks for later validation on an iPhone.

## Navigation and controls

| Context | Interaction |
|---|---|
| Ambient display | Page order is **Widgets ↔ Photos ↔ Clock** with horizontal swipes. Start on Digital Clock on first launch and restore the last page and face on return. Show page dots briefly at bottom center after navigation. Keep a small battery indicator at bottom trailing and a subtle top-center settings grabber, each clear of the content and safe areas. |
| Clock | Swipe vertically between saved face versions. Briefly show position along the trailing edge. Long-press to open the face editor. |
| Widgets | Swipe vertically on either card to browse that stack only. The manually selected card stays pinned for 10 minutes. With Smart rotation enabled, a stack can otherwise surface relevant cards, such as a running timer. Long-press to open the stack editor. The five-bar symbol opens Music. |
| Music | Close returns to the same two tiles. Up Next opens a selectable sample queue, and Back returns to the current playback view. |
| Photos | A tap while awake shows or hides the time overlay. A tap while dimmed wakes first. |
| Power and settings | Tap to wake from dim or sleep. Double-tap while awake to override Night mode for the session. Tap or pull down the top grabber to open Settings. Keep control taps distinct from page gestures. |

## Core screens

### Clock

Use **10:42**, **Thu, Nov 19**, and **63%** as the starting composition. The time should dominate. Place date, weather, and next alarm as optional supporting readouts, e.g. `28°` and `Alarm 6:30 AM`. Preserve the composition when any of those are hidden. Show the five faces as separate screens in a single visual family.

| Face | Composition |
|---|---|
| **Digital** | Center oversized numerals with a stable baseline and deliberate colon spacing. Place optional seconds and AM/PM at lower emphasis. Keep the clock clear with every combination of optional readouts. |
| **Analog** | One generous dial, a readable difference between hour and minute hands, crisp hour markers, and optional numerals and date window. Detail the center pin and hand ends with the same restraint as the Digital face. |
| **World** | Aligned columns for Bengaluru `10:42`, London `05:12`, and New York `00:12`. Support up to four cities with long names. Use a sun or moon symbol and a signed offset relative to local time so daylight and time differences can be read without color. |
| **Solar** | A fine arc, a sun or moon marker, and a large time anchored below the arc’s crown. Place sunrise and sunset at opposite ends as a balanced pair. When location is unavailable, keep the time visible and show a compact location action or unavailable state. |
| **Float** | One large reading in open black space. Show two positions on the design board to convey a slow drift within safe margins. Hold the time still in Low Power, Night, or Reduce Motion. |

### Widgets

Show **two independent Smart Stacks**, side by side. The baseline pairing is **Date + Battery**. Show alternate pairings with **Clock + Month calendar** and **Weather + Calendar** (upcoming events). Show Timer, Stopwatch, and Now Playing as component variants. The default left stack includes Clock, Timer, and Stopwatch alongside Date, Weather, and Upcoming events. The default right stack includes Battery and Month calendar. Give each square one prominent value or action and use a small stack position indicator. Layout secondary information so it stays clear of edge controls.

| Card | Sample content and hierarchy |
|---|---|
| Clock | Large `10:42:16 AM`, then `Thu, Nov 19` and `Alarm 6:30 AM`. Seconds drop away in the reduced power and Night states. |
| Month calendar | `November 2026` over seven localized weekday headings and the full date grid. Circle the 19th, dim earlier dates, and mark event days with dots, e.g. the 7th, 19th, and 24th. The grid remains usable before calendar access is granted. |
| Date | Large `19`, with `Thursday` and `November` secondary. |
| Battery | `63%` centered in a clear ring. Use a bolt and charging label when charging. |
| Weather | `28°`, a condition symbol, `H 31° · L 22°`, and a compact hourly chart. Tap to switch between hourly and daily summaries. |
| Calendar (upcoming events) | Show the next two events with title and time. Use synthetic events such as `11:00 · Studio review` and `14:30 · Reading group`. |
| Timer | A countdown in a progress ring, e.g. `04:32`, with Start or Pause and Reset when paused. The default countdown is five minutes. |
| Stopwatch | Tabular elapsed time, e.g. `01:23.4`, with Start/Stop and Lap as appropriate. |
| Now Playing | Small album artwork, sample track and artist, and previous, play/pause, and next. Show a clear no-playback state. Apple Music controls are opt-in. |

### Music

Use a compact five-bar mark between the widget cards. Let the bars change height gently when Apple Music is playing in the Active state. Show fixed bars when paused, in Night, or with Reduce Motion enabled. Open and close with a short fade in Normal, and switch instantly in Night or with Reduce Motion.

Inside Music, put circular artwork on the left within a ring of fine progress ticks. Put elapsed and remaining time below the dial. On the right, show the track title, artist, album, and a row of five controls. Order the controls **Shuffle, Previous, Play/Pause, Next, Repeat Track**. Use distinct selected states for Shuffle and Repeat, then place the volume control below. Keep Close visible in playing, queue, and opt-in states.

The Music page uses the current playback from Apple’s Music app when authorized. Up Next is a separate, clearly labeled sample queue with five playable local clips. Selecting a row opens Sample Music for that track. Use **Daybreak**, **Still Water**, **Blue Hour**, **Quiet Orbit**, and **Afterglow** from the sample album **Desk Sessions**. Include the **Music controls are off** screen with **Enable Music controls** and **Try sample queue**, along with access denied and nothing playing. Night uses red-tinted artwork and monochrome red controls.

### Photos

Show a full-bleed landscape photo, a crop-safe treatment for portrait images using soft edge fill or black, and the same page in red-only Night mode. Use a quiet photographic subject with room for the clock. The optional time sits just above the bottom-trailing battery indicator with a dark local backing for contrast. It starts hidden. Use a one-second crossfade between slides in normal use. Albums are chosen in Settings and play in shuffled order. Include a black empty state with one action, **Choose albums**, and distinguish empty albums, photo access denied, and limited access via **Allowed Photos**.

## Interruptions and controls

| Screen | Design requirement |
|---|---|
| **Alarm ringing** | Full-screen view with `6:30 AM` and `Wake up`. Make **Stop** the largest and clearest target with one-tap activation. Show **Snooze 9 min** as a separate control. The snooze value is configurable. Keep Night red only and avoid flashing. |
| **Timer takeover** | Put the countdown in a large progress ring with Pause/Resume and Cancel. A separate close action hides the view while the timer continues. Show running and paused variants. |
| **Now Playing takeover** | Artwork beside title and artist, with spaced playback controls and Dismiss. This view is opt-in. Takeover priority is Alarm, Timer, then Now Playing. |
| **Settings** | Native-style dark sheet with grouped sections. Display covers brightness, face options, and pixel shift. Power and Night cover dim delay, Battery Guard, auto-off, Night schedule, and Night brightness. Photos covers albums, interval, and time overlay. Alarms & Timers covers one-time alarms, snooze, Music controls, and the independent Now Playing widget and takeover options. Privacy and Accessibility covers device authentication, motion wake, and haptics. Include links to the face and stack editors and to Shortcuts setup help. |
| **Face editor** | List saved versions with the active face clearly marked. Show add, duplicate, delete, and per-face options such as accent, time format, seconds, complications, and city selection where relevant. Keep at least one saved face. |
| **Stack editor** | Enter the left or right stack, then add, remove, reorder, choose an accent, or toggle Smart rotation. Keep at least one card per stack. Both editors have a visible Done action and close after 30 seconds of inactivity. |
| **First run** | At most three skippable steps. Introduce StandIn, show how to prop the phone in landscape and use low brightness, and optionally explain the Charger Is Disconnected shortcut. Ask for access when the related feature is used. Keep iOS permission and authentication dialogs system-owned. |

## States to design

| State | What the user sees |
|---|---|
| Active, Dimmed, Night, Sleeping | Active is the normal presentation. Dimmed keeps the existing layout at reduced brightness. Night uses the red-only theme at very low brightness. Sleeping is a completely black canvas with an accessible tap-to-wake action. Keep transitions short and still by default in Night or with Reduce Motion enabled. |
| Battery Guard | Show one calm warning during the 30-second grace period, e.g. `Battery low. Display sleeps in 30 seconds unless you plug in.` If on Photos, return to Clock before sleep. The guard is suspended while charging. |
| Weather and Calendar access | Show a concise permission reason and one action to enable access. Separate a denied state from no upcoming events or no forecast. Weather may show cached readings tagged Offline or with their age if location access is still granted. |
| Private content locked | Replace private content with a black **Private display** state and one **Unlock** action. Device authentication can use Face ID or the device passcode. Photos, widgets, Settings, and private readouts or playback are gated. Clock and alarm controls stay available. |

The experience runs inside the foreground app. Any system alarm or notification UI belongs to iOS. Use in-app widgets, local albums, and sample data in the prototype. Shortcuts can request to open StandIn on unplug, subject to the phone’s lock state.

## Deliverables and review

1. **Design board.** Start with Digital in Normal and Night, Widgets in its baseline pairing, Photos, and Alarm ringing. Carry the chosen direction through the remaining faces, widget variants, sheets, editors, and state variants. Present the app screens at landscape size with compact notes alongside them.
2. **Reusable components.** Include theme variables, type and spacing styles, clock readout, widget shell, ring gauge, overlay chrome, buttons, settings rows, and permission or empty states. Use responsive constraints or Auto Layout, if available. Identify the typography and color styles needed for native SwiftUI implementation.
3. **Prototype.** Connect first launch to Clock, Clock ↔ Photos ↔ Widgets, vertical face and stack browsing, Settings and its editors, Music open/close, sample track selection, and an Alarm takeover with Stop and Snooze. Show entry points for Night mode and sleep/wake. Where the tool cannot model a gesture, provide an equivalent prototype action or annotate the interaction outside the device frame.
4. **Review at actual size.** Check the hierarchy at a glance, a smaller phone in both landscape orientations, long city/track names, larger text in Settings, and red-only Night variants. Confirm that optional readouts can disappear cleanly, controls remain reachable, and the alarm can be stopped with one clear tap.


### Design board examples for the new screens

| Frame | Example composition |
|---|---|
| Widgets · Clock + month · Normal | Left: `10:42:16 AM`, `Thu, Nov 19`, and `Alarm 6:30 AM`. Center: five-bar Music button. Right: November 2026 with Sun through Sat headings, today on the 19th, and dots on the 7th, 19th, and 24th. |
| Widgets · Clock + month · Night | Same layout on black in red only. Time shows `10:42 AM` and the five bars hold still. |
| Music · Playing and paused | Circular album image, marked dial, elapsed `1:18`, remaining `−2:42`, `Morning Light` by `River House` from `First Light`, transport row, volume, Up Next, and Close. Pause changes the primary control to Play. |
| Music · Night and Reduce Motion | Render the player and queue in red on black for Night. Show the same layout in Normal with Reduce Motion and instant navigation. |
| Music · Up Next | Five labeled rows from Desk Sessions with the current sample marked and each row selectable. |
| Music · Controls off | Explain what enabling the controls does, offer the sample queue, and keep Close available. |
| Stack editors | Left list: Date, Weather, Calendar, Clock, Timer, Stopwatch. Right list: Battery, Month calendar. Show the corresponding choices in the Add widget menu when absent. |
