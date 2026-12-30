# Subtrack

A private, offline-first subscription manager for Android. Track what you pay
for, see normalized monthly/yearly totals, and get local reminders before
every renewal — with **no internet permission at all**.

Built with Flutter + Material 3.

| Dashboard | Price history | Insights | Arabic, dark |
|---|---|---|---|
| ![Dashboard](store/screenshots/phone/01-dashboard-en.png) | ![Subscription details](store/screenshots/phone/03-details-en.png) | ![Insights in dark mode](store/screenshots/phone/08-insights-dark-en.png) | ![Arabic dashboard in dark mode](store/screenshots/phone/12-dashboard-dark-ar.png) |

More in [store/screenshots/phone](store/screenshots/phone).

## Highlights

- **Local-first**: drift (SQLite) on-device storage. No accounts, no cloud,
  no analytics — the release manifest strips `INTERNET` entirely.
- **Any billing cycle**: weekly / monthly / quarterly / yearly / every N days,
  normalized with calendar-aware math (Jan 31 → Feb 28 → Mar 31 anchoring).
- **Reminders that survive reboots**: re-planned on every launch + a
  `BOOT_COMPLETED` receiver; inexact alarms (no exact-alarm policy friction).
- **150+ currencies** with user-entered manual FX rates (no network calls).
- **Insights**: 12-month trend, 30-day forecast, category analysis, savings
  opportunities.
- **Renewal calendar**, monthly budget alerts and a paid/skipped renewal history.
- **Cost splitting** with partners, including who still owes you.
- **Backup**: JSON export/import via the system file picker (SAF); CSV export
  and a PDF report.
- **English + Arabic** with full RTL, light and dark themes.
- **Free-trial tracking**: trials cost nothing until they end, with a loud
  warning before the first real charge.
- **Savings counter**: see exactly what pausing/cancelling has saved you.
- **Price-increase alerts**: edit a price upward and see the yearly impact.
- **App lock**: fingerprint/PIN gate (local_auth, offline).
- **Home-screen widget**: monthly total + next renewal at a glance.
- **Premium** (`premium_lifetime`, one-time IAP): unlimited subscriptions
  (free: 5), full chart history, CSV export, custom icons (emoji + photos).

## Project layout

```
lib/
  main.dart                 bootstrap (prefs, notifications, DI overrides)
  l10n/                     ARB files + generated localizations
  src/
    app.dart                MaterialApp, theme wiring, reminder re-planner
    core/                   theme (Stitch tokens), money/format utils, haptics
    domain/                 pure Dart: models + billing/reminder/insights logic
    data/                   drift schema, repositories, service catalog, backup codec
    services/               notifications, Play Billing (PremiumService), export
    presentation/           screens (dashboard, insights, subscriptions, settings…)
store/                      Google Play compliance documents
```

## Build & run

Prereqs: Flutter ≥ 3.44 (stable), JDK 17, Android SDK 36.

```powershell
flutter pub get
flutter gen-l10n                                  # localizations
dart run build_runner build --delete-conflicting-outputs   # drift codegen
flutter run                                       # debug on a device/emulator
flutter run --release --dart-define=DEMO_DATA=true # demo data for screenshots
```

## Quality gates

```powershell
flutter analyze   # clean
flutter test      # 382 tests: cycle math, renewals, reminders, migrations,
                  # backup safety, app lock, Arabic layout, large text
```

## Release

See [store/release-checklist.md](store/release-checklist.md) for the full
Play Store pipeline (keystore, signing, testing track, Data Safety…).
Short version:

```powershell
flutter build appbundle --release
# → build/app/outputs/bundle/release/app-release.aab
```

Signing uses `android/key.properties` (gitignored); without it the build
falls back to debug signing so local release builds still work.

## Privacy posture (enforced, not promised)

- `INTERNET` and `AD_ID` permissions are removed at manifest-merge time
  (`tools:node="remove"`), so no dependency can sneak them in. Debug builds
  re-add `INTERNET` only for hot reload. (`ACCESS_NETWORK_STATE` remains —
  Play Billing requires it, but it can only read connectivity state, not
  transmit anything.)
- Play Billing works without the app holding `INTERNET` — all billing network
  traffic happens inside the Play Store app over IPC.
- Data Safety form answers: [store/data-safety-answers.md](store/data-safety-answers.md).
