# Release Checklist — Subtrack → Google Play

Follow in order. Steps 1–8 happen on your machine, 9–16 in Play Console.

---

## A. One-time machine setup

### 1. Create the upload keystore (ONCE — back it up!)
```powershell
keytool -genkeypair -v `
  -keystore D:\keys\subtrack-upload.jks `
  -alias upload `
  -keyalg RSA -keysize 2048 -validity 10000 `
  -storetype JKS
```
- Choose a strong password; you will be asked for name/org — any values are fine.
- **Back up `subtrack-upload.jks` + password somewhere safe (password manager + offline copy).**
  With Play App Signing enabled, a lost *upload* key can be reset via support,
  but treat it as precious anyway.
- Never commit the keystore or passwords to git (`.gitignore` already excludes them).

### 2. Create `android/key.properties` (not committed)
```properties
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=upload
storeFile=D:\\keys\\subtrack-upload.jks
```

### 3. Verify signing config
`android/app/build.gradle.kts` already reads `key.properties` and signs the
release build with it (falls back to debug signing when the file is absent,
so CI/dev builds still work). Nothing to edit if you used the paths above.

---

## B. Build & verify

### 4. Full quality gate
```powershell
flutter analyze          # must be clean
flutter test             # all tests green
```

### 5. Build the App Bundle
```powershell
flutter build appbundle --release
```
Output: `build/app/outputs/bundle/release/app-release.aab`

### 6. Verify the version
`pubspec.yaml` → `version: 1.0.0+1` (name+code). Bump `+N` on every upload;
Play rejects reused version codes.

### 7. Verify privacy claims in the merged manifest (IMPORTANT)
```powershell
# From the project root after a release build:
cd android; .\gradlew :app:processReleaseManifest; cd ..
# Inspect: android/app/build/intermediates/merged_manifests/release/AndroidManifest.xml
```
Confirm (re-verified 2026-07-20 after adding `share_plus` — it merges a
FileProvider but **no new permission**; the list below is unchanged):
- **No** `android.permission.INTERNET` (the manifest removes it with `tools:node="remove"`
  because the Play Billing library would otherwise merge it in — billing itself
  works through the Play Store app over IPC and does not need your app to hold it).
- **No** `com.google.android.gms.permission.AD_ID` (removed the same way).
- Present: `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `WAKE_LOCK`, `VIBRATE`,
  `USE_BIOMETRIC`/`USE_FINGERPRINT` (app lock), `com.android.vending.BILLING`,
  and `ACCESS_NETWORK_STATE` (required by the Play Billing library; it only
  *reads* connectivity state and cannot transmit data — the "no data leaves
  the device" claim still holds).
- **No** `FOREGROUND_SERVICE` (stripped — home_widget merges it for a feature
  we don't use).
- **`android:allowBackup="false"`** on `<application>`, and
  `android:dataExtractionRules="@xml/data_extraction_rules"` present. This is
  the line that makes the privacy claim true: without it, Android's Auto Backup
  copies the subscriptions database to Google Drive. Check with:
  ```powershell
  Select-String -Path <merged manifest> -Pattern "allowBackup|dataExtractionRules"
  ```

### 8. Smoke-test the release build on a device/emulator
```powershell
flutter install --release
```
Walk through: onboarding → add subscription → reminder permission flow →
export/import → dark mode → Arabic language switch.

---

## C. Play Console

### 9. Developer account & app creation
- Create the app: **All apps → Create app** → name "Subtrack: Subscriptions",
  default language English (US), **App** (not game), **Free**.
- ⚠️ **Personal accounts created after Nov 13, 2023** must run a **closed test
  with at least 12 testers opted-in continuously for 14 days** before they can
  apply for production access. Plan this into your launch timeline. Testers must
  be real people on real devices who actually open and use the app during the
  window ("insufficient testing engagement" is the most common rejection reason).

### 10. Play App Signing
Accept the default (Google manages the app signing key; your keystore from
step 1 is the *upload* key). This is automatic on first AAB upload.

### 11. App content declarations (all under **App content**)
- **Privacy policy URL** — host `store/privacy-policy.html` publicly
  (GitHub Pages / Netlify / any static host) and paste the URL.
- **Data safety** — answers in `data-safety-answers.md`.
- **Content rating** — answers in `content-rating-answers.md`.
- **Target audience** — 18+, not designed for children.
- **Account deletion** — "doesn't allow account creation" (no accounts exist).
- **Advertising ID** — No (and the permission is stripped — step 7).
- **Government / News / Health / Financial features** — No / No / No / none.

### 12. In-app product
**Monetize → Products → In-app products → Create product**
- Product ID: `premium_lifetime` (must match `PremiumService.productId` in code)
- Type: one-time (non-consumable is implicit; the app never consumes it)
- Name: "Subtrack Premium" · Description: "Unlimited subscriptions, full chart history, CSV export, custom icons — forever."
- Set prices per region; activate the product.
- Note: billing testing requires the app uploaded to a testing track and the
  tester account added under **Settings → License testing**.

### 13. Store listing
Texts + assets from `store-listing.md`, screenshots from `screenshots-plan.md`.

### 14. Closed testing track
- **Testing → Closed testing → Create track**, upload `app-release.aab`.
- Add ≥12 testers (email list), share the opt-in link, keep them active 14 days.
- Fix anything they find; each new upload = bump version code (step 6).

### 15. Apply for production
After the 14-day window, the **Apply for production** button unlocks.
Answer the questions about your testing honestly (what you tested, feedback,
changes made).

### 16. Production rollout
- **Production → Create release** → same AAB (or latest).
- Start at a **20% staged rollout**, watch Android vitals for 48h (crashes/ANRs),
  then roll to 100%.

---

## D. Post-launch quick list
- [ ] Keystore + passwords backed up in two places
- [ ] Privacy policy URL still live
- [ ] Respond to Play review within deadline if the app gets flagged
- [ ] Target API level: this build targets **API 36**, satisfying the
      Aug 31, 2026 requirement for new apps — re-check every year
      (Google raises the bar annually).
