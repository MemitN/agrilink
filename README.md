# Agrilink — Flutter app

A Kenyan agriculture marketplace app: land leasing, produce trading, and
the recurring gaps in the market — weak price transparency, post-harvest
loss, pest/disease misdiagnosis, blind fertilizer use, fragmented input
buying power, climate risk, thin extension reach, and isolated farmers
with no peer network.

## Setup

```bash
flutter pub get
flutter run
```

Requires Flutter 3.22+ / Dart 3.3+ (uses Dart 3 records, pattern
matching, sealed classes, `ThemeExtension`-free brightness-aware colors,
and `CardThemeData`/`NavigationBarThemeData`).

**This was written without access to the Flutter SDK in the authoring
environment**, so it has not been run through `flutter analyze` or a
real build. Please run `flutter analyze` first. The most likely friction
points, in order of likelihood:
- `image_picker` needs platform setup for camera/photo permissions on iOS
  (`Info.plist`: `NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`)
  and Android (usually automatic on modern Android).
- `WidgetStateProperty` / `WidgetState` (used in `app_theme.dart`'s
  `NavigationBarThemeData`) were renamed from `MaterialStateProperty` /
  `MaterialState` in Flutter 3.22 — on an older SDK, rename them back.
- `CardThemeData` is the current type for `ThemeData.cardTheme` on recent
  SDKs; older SDKs may need it renamed to `CardTheme`.

## Feature map

**Browsing & roles**
- Landing page: role selection, real EN/SW language toggle, search
- Verified land listings with the 4-tier "stamped seal" system, full
  listing detail page (verification breakdown, owner card)
- Soko marketplace: buy/sell produce, verified-farmer badge, real
  in-app chat with sellers, a working "post your produce" form
- Landowner dashboard: manage listings, respond to inquiries, a working
  "add new listing" form with verification-pending messaging

**Farmer tools** (quick-action grid on the farmer dashboard)
- AI crop/pest diagnosis — camera or gallery photo in, named issue with
  confidence, severity, and treatment plan out
- Weather and climate risk alerts — 5-day forecast plus actionable alerts
- Cooperatives — join group input-buying, produce-bulking, or savings
  circles, with progress bars toward pooled targets
- Soil testing and fertilizer advice — pH and N/P/K levels, plain-language
  recommendations, request-a-test flow
- Extension officer advisory chat — browse by specialty, real conversation
- Storage finder and price tracking — nearby facilities, 7-day price
  sparklines with trend indicators
- Insurance and logistics marketplace — weather-index/crop/livestock
  cover, haulage booking
- **Community** — peer discussion groups (general, cooperative-specific,
  topic-specific), post/reply/like, addressing farmer isolation directly

**Account & app-wide**
- Login / sign-up with real validation, routed through the same service
  pattern as everything else
- Profile and settings: account card, dark mode toggle (light/dark/system,
  a real live toggle, not a static theme), notification access, logout
- Notifications inbox: mark-as-read, mark-all-read, empty state
- Skeleton loading screens (shimmer placeholders) instead of bare spinners
  on every list-based screen
- Custom slide+fade page transitions on every screen-to-screen navigation
- Haptic feedback on key actions (confirm, select, warn, tick)

## Architecture

```
lib/
  main.dart                 Entry point, providers, theming, 5-tab bottom nav
  core/
    result.dart              Result<T> sealed class for explicit success/error
    api_client.dart           ApiClient interface + MockApiClient
    service_locator.dart      Single place constructing every service
    session_state.dart        Auth/session ChangeNotifier, delegates to AuthService
    language_state.dart       EN/SW i18n ChangeNotifier with string table
    theme_controller.dart     Light/dark/system mode controller
    haptics.dart              Named haptic intents (confirm/select/warn/tick)
    app_route.dart            Custom slide+fade PageRouteBuilder
  theme/                     Palette (dark-mode-aware getters), type roles,
                              spacing, ThemeData
  models/                    Plain data classes per feature domain
  services/                  Abstract interface + Mock impl per domain
  widgets/                   Shared widgets (seal, async loader, skeleton,
                              empty state, cards)
  screens/                   21 screens, one per feature area
```

### How dark mode actually works

`AppColors.forest` (and every other color) is a **getter**, not a
constant, that reads a global `ValueNotifier<Brightness>` called
`appBrightness`. `ThemeController` (a `ChangeNotifier` exposed via
Provider) updates that notifier when the person changes the setting in
Profile, and `MaterialApp` listens for the change and rebuilds
`ThemeData` via `AppTheme.build(...)`. This was a deliberate choice over
threading a palette object through every widget: it means the ~150
existing `AppColors.x` call sites across the app didn't need to be
touched to support dark mode, at the cost of colors being globally
mutable rather than scoped per-widget-tree. For a future refactor, the
`ThemeExtension`-based approach sketched in code comments is the more
"correct" Flutter pattern if you want widget-tree-scoped theming (e.g.
different brightness in different parts of the same screen).

### Wiring a real backend

Every service depends only on `ApiClient`, not on `http` or any specific
backend. To go live:

1. Write `HttpApiClient implements ApiClient` in `core/api_client.dart`
   using your real base URL and auth headers.
2. In `core/service_locator.dart`, change one line:
   `static final ApiClient apiClient = MockApiClient();` →
   `static final ApiClient apiClient = HttpApiClient(...);`
3. Nothing else changes. Every service, screen, and widget already
   consumes `Result<T>` from the abstract interface.

`SessionState` already delegates to `AuthService` rather than stubbing
auth itself, so swapping `MockAuthService` for a real implementation is
the same one-line change in `service_locator.dart`.

## Known gaps / next steps

- **USSD** is inherently outside Flutter — a server-side integration
  (e.g. Africa's Talking) sharing the same backend as this app.
- **M-PESA / Smile ID / blockchain** integrations are stubbed pending
  real credentials and backend.
- **Push notifications** aren't wired up — would need `firebase_messaging`
  or similar, plus a backend to trigger them. The Notifications inbox UI
  is ready to receive them once that exists.
- **Offline-first caching** isn't implemented — would need a local cache
  layer (`sqflite` or `hive`) in front of `ApiClient` calls, which matters
  given the original "feature phone, patchy data" brief.
- Kiswahili translations cover the landing screen only; extending
  `language_state.dart`'s string table (or migrating to
  `flutter_localizations` + `.arb` files) would be needed to cover every
  screen.
- Dark mode uses the pragmatic global-notifier approach described above
  rather than scoped `ThemeExtension` — fine for a single coherent app,
  worth revisiting if the app grows multiple independently-themed sections.
