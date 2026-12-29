# Data Safety Form — Exact Answers (Play Console)

> Play Console → **App content** → **Data safety** → Start questionnaire.
> These answers are accurate **only** while the app ships with no INTERNET permission,
> no analytics/ads SDKs, and no accounts. If you ever add any of those, redo this form.

## Section: Data collection and security

**Does your app collect or share any of the required user data types?**
→ **No**

That single answer completes the questionnaire. The resulting store listing badge will read
**"No data collected"** and **"No data shared with third parties."**

## Why "No" is the correct, policy-safe answer

| Concern | Why it does not count as collection |
|---|---|
| Subscriptions the user types in | Stored on-device only (drift/SQLite). Data that never leaves the device is **not** "collected" per Google's definition. |
| JSON backup and CSV/PDF reports | Shared by the user through the Android share sheet. The file picker handles JSON import. User-initiated export is not collection. |
| Local notifications | Scheduled and shown entirely on-device. |
| Premium purchase | Processed by **Google Play Billing**. Per Google's guidance, data collected by Google Play's billing system is Google's responsibility and is **not** declared by the app developer. |
| Crash data | The app includes no crash-reporting SDK. (Google Play's own "Android vitals" are collected by Play itself, not the app — not declared.) |
| Advertising ID | The app removes `com.google.android.gms.permission.AD_ID` via a manifest merge rule and contains no ads SDK. |
| **Android Auto Backup** | **Disabled.** `android:allowBackup="false"` plus a `data_extraction_rules.xml` that excludes every domain from cloud backup *and* device-to-device transfer. Without this, Android would silently copy the subscriptions database to the user's Google Drive — which would make the "no data leaves the device" claim false. Verify in the merged release manifest (see `release-checklist.md` step 7). |

## Supporting sub-answers (if the form asks)

- **Is all of the user data collected by your app encrypted in transit?** → Not applicable (no data is collected or transmitted).
- **Do you provide a way for users to request that their data is deleted?** → Not applicable under "No collection", but note for reviewers: uninstalling the app deletes all local data; the in-app "Import/Export" gives users full control of backups.

## Account deletion requirement (separate declaration)

**App content → Account deletion:** The app does **not** allow users to create accounts → select
**"My app doesn't allow users to create an account."**

## Advertising ID declaration (separate declaration)

**App content → Advertising ID:** → **No**, the app does not use advertising ID.
(Verify the merged manifest contains the AD_ID removal rule — see `release-checklist.md` step 7.)
