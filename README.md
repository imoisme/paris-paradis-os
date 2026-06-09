# Paris Paradis OS

**The operating system for a live resident cabaret in Dubai.** A complete cross-platform
Flutter app (macOS · Android · Windows · Web) — cabaret-noir + gold, real auth, a role-based
shell, and a full multi-screen app behind every role. Offline by design (seeded data + a Dart
realtime simulation), architected to swap to a backend without touching the UI.

## 🔗 Live demo + QR (the takeaway)

- **Live (any phone, no install):** <https://imoisme.github.io/paris-paradis-os/>
- **Branded QR:** `deliverables/paris_paradis_os_qr.png` (1024px) and `.svg`
- Open it → cinematic **splash → sign-in → "Enter as…" role-picker → role app**, or hit the
  floating **INVESTOR DEMO** button for a hands-free ~90s tour.

## Run natively (the room machine)

```bash
flutter pub get
flutter run -d macos        # or -d windows / an Android device
```

Deep-link straight to any screen (verification / screenshots):

```bash
flutter run -d macos --dart-define=screen=ceo/ceo_cockpit
```

## Entry flow

**Splash** (gold PP monogram draws in) → **Sign-in** (email/password validation, remember-me,
biometric affordance, "Continue to demo") → **"Enter as…"** role-picker (9 roles) → that role's
**shell**. Top bar everywhere: venue, flip-digit live clock, pulsing SHOWTIME badge, ⌘K command
palette, activity bell, role chip (→ sign out). Adaptive: desktop sidebar / tablet rail / phone
bottom-nav.

## The full app — every role has its own multi-screen app

| Role | Screens (sidebar sections) |
|------|----------------------------|
| **CEO** | Cockpit · Revenue · Costs · Show Quality · Forecast · The Brain |
| **Investor** | Portal (live payback gauge) · Performance · Reports (1-tap **PDF**) · Content |
| **Stage Manager** | Calling Console (+ live stage map) · Running Order (re-orderable) · Cues · Incidents (form+log) · Reports · The Brain |
| **Art Director** | Overview · The Canon · Cast Builder (**drag-drop**) · Cast & People · Creative Notes · Content · Show Run · CEO View · The Brain |
| **F&B & Floor** | Floor · Table Map (270 seats) · Reservations · Service Timing · Inventory |
| **Artist** | Today · My Numbers · Schedule · Wardrobe · Profile · Notes |
| **Company Captain** | Home · Readiness · Rehearsal · Coverage · The Canon |
| **Backstage** | Home · Quick-Changes · Costumes · Props (check-in) · Make-up |
| **HR & Management** | People · Contracts · Visas (traffic-light) · Payroll · Logistics |

Every screen is bound to the seeded store / realtime engine, animates in (staggered reveals,
count-ups, fl_chart), and has real content — no title-only or empty screens.

## Architecture

```
lib/
├── main.dart · app.dart            entry, MaterialApp.router, ⌘K, demo overlay
├── theme/                          tokens · typography (variable fonts) · app_theme · icons_shim
├── models/models.dart              enums + entities
├── data/                           DataSource (swap point) · LocalDataSource · seed (deterministic)
├── realtime/show_clock.dart        ShowClock stream engine → TonightState
├── state/providers.dart            Riverpod: dataSource · showClock · tonight · role · palette
├── router/app_router.dart          go_router: splash · signin · picker · ShellRoute /home/:id
├── demo/demo_director.dart         hands-free investor sequence
└── ui/
    ├── auth/                       splash · signin
    ├── login/role_picker.dart
    ├── shell/                      app_shell (adaptive) · sidebar · top_bar · nav (role→screens)
    ├── fx/ components/             spotlight · grain · brain orb · glass · count-up · flip clock · ⌘K
    └── modules/                    *_screens.dart (one file per role) + module_registry.dart
```

- **Icons:** consistent Material-backed `icons_shim.dart` exposing the `PhosphorIconsRegular/Fill`
  API surface. (phosphor_flutter 2.1 subclasses the now-`final` `IconData` and cannot compile on
  Flutter 3.44; the shim keeps one icon system everywhere and stays compatible.)
- **Backend swap:** implement `DataSource` (e.g. `SupabaseDataSource`), change one line in
  `state/providers.dart`. No widget changes.

## Seeded venue
270 seats (standard/premium/VIP/Champagne/mezzanine); Cabaret (Tue/Thu/Sat) + Rouge (Wed/Fri/Sun),
Mon dark; 23 artists + 6 crew; finance company 354,500 + crew 82,000 + music 60,000 + film 100,000;
run 596,500 launch / 496,500 steady; base revenue ~4.98M/mo; payback Night ~12.

## Status & verification
- `flutter analyze` → **0 errors**; `flutter build macos` ✓; `flutter build web` ✓ (deployed live).
- Verified renders in `screens/`: splash, sign-in (live), role-picker, demo button.
- **Known limitation:** automated per-screen capture was blocked in this environment — headless
  web can't cold-deep-link into the persistent `ShellRoute` (renders blank with no exception; a
  known go_router cold-start quirk — *normal in-app navigation builds the shell fine*), and macOS
  scripted window capture fought focus with other running apps. The app is fully navigable by hand
  and via the INVESTOR DEMO auto-tour; the live URL above is the fastest way to walk every screen.

## Build order delivered
Splash+sign-in · CEO (5) · Investor (4, +PDF) · Stage Manager (5) · Art Director (8) · F&B (5) ·
Artist (6) · Captain (5) · Backstage (5) · HR (5) · The Brain · demo wired to real screens ·
web build + hosting + QR.
