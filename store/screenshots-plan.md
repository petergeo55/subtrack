# Screenshots Plan — 8 Phone + 8 Tablet (7")

> Capture from the **release build** with the seed/demo dataset
> (`--dart-define=DEMO_DATA=true` launches the app pre-filled with realistic
> subscriptions so screenshots look alive).
> Phone: 1080×2340 portrait (any modern emulator, e.g. Pixel 8).
> 7" tablet: 1200×1920 portrait (e.g. Nexus 7 / small tablet AVD).
> Capture each screen in **both English and Arabic** if you localize the
> listing screenshots (recommended — upload per-language in Play Console).

| # | Screen | Setup | Caption (EN) | Caption (AR) |
|---|---|---|---|---|
| 1 | Dashboard (light) | 6+ demo subs, mixed categories | All your subscriptions. One clear total. | كل اشتراكاتك، بإجمالي واحد واضح |
| 2 | Upcoming renewals (dashboard scrolled) | Netflix due in 3 days (red urgency chip) | Never get surprised by a renewal again | لن تفاجئك أي فاتورة بعد اليوم |
| 3 | Reminder notification | Trigger a demo notification, capture shade | Reminders before every charge — even offline | تذكيرات قبل كل خصم — حتى بدون إنترنت |
| 4 | Subscriptions list | Search bar visible, 6 subs | Search, sort, pause, archive | ابحث، رتّب، أوقف مؤقتاً، أرشِف |
| 5 | Add subscription form | Category chips + billing cycle selected | Any service, any currency, any billing cycle | أي خدمة، أي عملة، أي دورة فوترة |
| 6 | Subscription details (price history chart) | Netflix with 2 price changes logged | See exactly how prices creep up | راقب كيف تتسلل زيادات الأسعار |
| 7 | Insights (dark mode) | Trends + category analysis + savings card | Insights that actually save you money | تحليلات توفر عليك المال فعلاً |
| 8 | Settings + export sheet (dark, Arabic RTL for AR set) | Export dialog open | Your data stays on your device. Always. | بياناتك تبقى على جهازك. دائماً. |

## Rules
- Status bar: clean (use demo mode `adb shell settings put global sysui_demo_allowed 1`
  or just pick an emulator with full battery + no notifications).
- Same device frame across all 8; no added marketing frames needed (Play allows
  raw screenshots; if you add caption banners keep text ≤ 20% of image height
  and never overlay the words "Google Play").
- Dark-mode shots: #7 and #8. Light-mode: the rest (shows both themes).
- Tablet set: same 8 screens — layout is responsive; verify no stretched cards.

## Capture commands
```powershell
# Start emulator with demo data
flutter run --release --dart-define=DEMO_DATA=true
# Screenshot via adb into the store assets folder
adb exec-out screencap -p > store\screenshots\phone\01-dashboard-light-en.png
```
Name files: `NN-screen-theme-lang.png` (e.g., `07-insights-dark-ar.png`).
