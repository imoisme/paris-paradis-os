# Paris Paradis OS

**The operating system for a live resident cabaret in Dubai.** A cross-platform Flutter
app (Android · macOS · Windows · Web) built to feel *alive and cinematic* — cabaret-noir
+ gold, frosted glass, a cursor spotlight, animated stats, a flip-digit live clock, and a
realtime "showtime" engine that makes the whole app come alive at once.

> Offline by design. All data is locally seeded and driven by a Dart realtime simulation.
> A clean `DataSource` interface means swapping in `supabase_flutter` later touches **zero** UI.

---

## Run

```bash
# from repo root
flutter pub get
flutter run -d macos      # or: -d windows, -d chrome, or an Android device
```

**Demo flow:** the app opens on the cinematic **role-picker** ("Enter as…"). Pick a role →
the shell reshapes to that role's modules. Hit **SHOWTIME** (top bar) and set speed to
**60×** to watch a whole night unfold — Show Run, CEO, F&B and Investor all animate together.
Press **⌘K / Ctrl+K** for the command palette (jump module · switch role · showtime · speed).

Fonts are **bundled** (no network): Playfair Display, Cinzel, Jost, Cormorant Garamond Italic.

---

## Architecture

```
lib/
├── main.dart                  # entry + window_manager (desktop)
├── app.dart                   # MaterialApp.router + global ⌘K shortcut
│
├── theme/
│   ├── tokens.dart            # PP.* colours, panel gradient, bg mesh, radii
│   ├── typography.dart        # T.* text styles (variable-font weights via FontVariation)
│   └── app_theme.dart         # ThemeData
│
├── models/models.dart         # enums + entities (Artist, ShowNumber, Reservation, …)
│
├── data/
│   ├── data_source.dart       # ← the swap point (abstract interface)
│   ├── local_data_source.dart # in-memory impl + indexes
│   └── seed.dart              # deterministic rich seed (LCG → identical every launch)
│
├── realtime/show_clock.dart   # ShowClock stream engine + TonightState snapshot
│
├── state/providers.dart       # Riverpod: dataSource, showClock, tonight, role, palette
│
├── router/app_router.dart     # go_router: '/' picker + ShellRoute '/home/:id' (fade-through)
│
└── ui/
    ├── fx/                     # spotlight · grain · brain orb (custom painters)
    ├── components/             # glass · count-up · flip clock · showtime · nav item · ⌘K · logo
    ├── login/role_picker.dart  # cinematic "Enter as…"
    ├── shell/                  # app_shell (adaptive) · sidebar · top_bar · nav (module map)
    └── modules/                # one file per module + module_registry.dart (id → screen)
```

### State & realtime
- **`dataSourceProvider`** → `DataSource` (currently `LocalDataSource`).
- **`showClockProvider`** → the `ShowClock` engine (`toggleShowtime()`, `setSpeed()`, `runningOrder`).
- **`tonightProvider`** → `StreamProvider<TonightState>` — every module watches this and reacts
  live (revenue ticks, cue states, formations move, occupancy nudges, variance, incidents).
- **`currentRoleProvider`** → session role; drives nav filtering and `go_router` redirects.

`TonightState` carries: `simTime, isShowtime, speed, show, phase, currentNumber, nextNumber,
elapsedSec, varianceSec, liveRevenue, occupancy, mtdRevenue, showHealth, runNight, cues,
activeIncident, feed`.

---

## Modules ↔ data ↔ roles

| id | Module | Reads | Visible to |
|----|--------|-------|------------|
| `tonight` | **Show Run** — calling console + live stage map | `showClock.runningOrder`, `tonight` | artist, captain, SM, backstage, AD, F&B, ceo |
| `canon` | **The Canon** — show bible, compare takes | `numbersForShow`, `artistById` | artist, captain, SM, AD, ceo |
| `cast` | **Cast & People** — readiness rings, visa/contract chips | `artists`, `numbers` | captain, SM, AD, HR, ceo |
| `rehearsal` | **Rehearsal & Schedule** — week, teach→clean→polish, heatmap | `numbersForShow` | artist, captain, SM, AD |
| `wardrobe` | **Wardrobe & Props** — quick-change timeline, prop check-in | `numbersForShow` | backstage, SM, AD |
| `fnb` | **F&B & Floor** — 270-seat table map + course timing | `tables`, `reservations`, `tonight` | F&B, SM, ceo |
| `business` | **CEO Cockpit** — live revenue, fl_chart suite, cost model | `finance`, `tonight` | ceo, AD |
| `hr` | **HR & Management** — visa board, payroll, renewals | `artists`, `crew`, `finance` | HR, ceo, AD |
| `investor` | **Investor Portal** — live payback gauge, digest | `finance`, `tonight` | investor, ceo |
| `content` | **Content & Film** — asset library, campaign, attribution | (seeded in-module) | AD, ceo |
| `brain` | **The Brain** — pulsing orb + live rule-based insights | everything | all roles |

Role → modules is defined in `lib/ui/shell/nav.dart` (`modulesForRole`, `homeModuleForRole`).

---

## Seeded venue (the model)

- **Venue:** 270 seats — standard 120 / premium 80 / VIP 30 / Champagne Room 16 / mezzanine 24.
  Min spend AED 800 standard / 1,000 premium.
- **Shows:** Cabaret (Tue/Thu/Sat) + Rouge (Wed/Fri/Sun), Monday dark. Each = 3 blocks ×
  ~9 numbers, 7 acrobatic acts/night, two 15-min intervals, ~2.5h show.
- **Company:** 23 artists (14 dancers 7M/7F incl. captain, 2 showgirls, 4 acrobats, 2 singers,
  1 sax) + 6 crew. 3-month renewable contracts; a few visas seeded into amber/red.
- **Finance:** company 354,500 + crew 82,000 + music 60,000 + film 100,000;
  monthly run 596,500 launch / 496,500 steady; launch capital ~1.1M; base revenue ~4.98M/mo;
  payback target Night ~12.

---

## Swapping in a backend (Part 3)

Implement `DataSource` with a `SupabaseDataSource`, change the **one line** in
`state/providers.dart`, and feed `ShowClock` from realtime channels instead of the timer.
No widget changes required.

## Status

- **Part 1 (foundation):** ✅ theme/tokens, fonts, models, seed, realtime engine, Riverpod,
  go_router, role-picker, adaptive animated shell, ⌘K.
- **Part 2 (modules):** ✅ all 11 modules wired to the live store with staggered reveals,
  count-ups and fl_chart. Demo-critical (Show Run · CEO · Investor · Canon · F&B) prioritised.
- **Part 3 (next):** PDF report export (`pdf`/`printing`), drag cast-builder, deeper Brain,
  Supabase data source.

> Verified: `flutter analyze` 0 errors · `flutter build macos` ✓ · launches to the animated
> role-picker with bundled fonts, cursor spotlight, and live showtime engine.
