# Mariner's Draft & Trim (v4.0)

Offline bulk carrier operational suite for **Draft Survey**, **Cargo Trimming (Even-Keel Hydrostatics)**, and **Voyage Loadable Quantity** — engineered for bridge, deck, and port operations on **Web/PWA**, **Android (`.apk`)**, and **iOS/iPadOS (`.ipa`)**.

---

## Key Features

- **Draft Survey (Initial / Intermediate / Final):**
  - Perpendicular draft corrections (AP/MP/FP) with A/B draft mark sets and geometric LBM validation
  - Quarter Mean (QM), Hog/Sag deflection, Keel thickness deduction
  - Even-Keel Hydrostatic interpolation (CSV/TXT column mapper + 2-block Manual entry), Nemoto 1st & 2nd Trim Corrections, Density correction, Deductibles, DWT, Constant, and Saved Survey Archive
  - One-page A4 maritime PDF report & text export (100% offline)
- **Cargo Trimming (2-Hold & 3-Hold):**
  - Full-resolution Even-Keel Trimming Table & live QM lookup
  - Auto (from Draft Survey), Manual, and Max Midship Draft (Loadline) solvers with nonlinear Newton trim refinement and order-invariant 16-step pouring sequence simulator
- **Voyage Loadable Quantity & Multi-Port ROB:**
  - Multi-port POL / Load Fixed / Pass / Multi-POD partial discharge modeling
  - Fuel (HSFO / VLSFO / LSMGO) & Fresh Water ROB tracking with ECA-only reserve, max FW tank capacity, inline ROB overrides, and Sea Loadline + DWA / Sag allowance
  - Hold cubic capacity & stowage factor (m³/mt ↔ ft³/LT) constraints
- **Multi-Vessel Fleet & Offline Backup:**
  - Supports 2–12 holds per vessel with full JSON fleet/vessel backup and restore
  - Liquid Glass UI with Day Maritime & Night Bridge dark mode

---

## Install & Use

1. **Web / Offline PWA (GitHub Pages):**
   - Open `https://minhthuc10.github.io/Cargo-Trimming/` on Safari, Chrome, or Edge and choose **Add to Home Screen / Install App**.
2. **Android APK & iOS IPA (GitHub Releases):**
   - Download `DraftSurvey-CargoTrimming-release.apk`, `DraftSurvey-CargoTrimming-debug.apk`, or `DraftTrim-iOS-unsigned.ipa` from the [Releases](https://github.com/minhthuc10/Cargo-Trimming/releases) page.
   - For iOS/iPadOS installation options (PWA vs sideloading `.ipa`), see [IOS_IPADOS_GUIDE.md](IOS_IPADOS_GUIDE.md).
3. **Standalone HTML:**
   - Open `draft-survey-cargo-trimming.html` directly in any modern browser.

---

## Architecture & Local Build Pipeline

The single upstream source of truth is `web/src/app-template.html` together with the Liquid Glass bridge in `web/src/`.

```bash
# 1. Typecheck & build the Liquid Glass UI bundle
npm --prefix web ci
npm --prefix web run typecheck
npm --prefix web run build

# 2. Inject bundle and sync Android, PWA, iOS & standalone HTML targets
python3 scripts/build_liquid_glass.py
```

Synced HTML outputs:
- `app/src/main/assets/index.html` (Android `WebView`)
- `docs/index.html` (Offline PWA + `docs/sw.js`)
- `ios/DraftTrim/Web/index.html` (iOS `WKWebView`)
- `draft-survey-cargo-trimming.html` (Standalone single-file HTML)

### Android Build & Tests
```bash
./gradlew test assembleDebug assembleRelease
```

### CI / Release Signing Secrets
The `Build & Release (Android APK + iOS IPA)` workflow (`.github/workflows/build-release.yml`) triggers automatically on pushing version tags (`v*`) or via manual `workflow_dispatch`.

To sign the release APK with a production Android keystore, configure these 4 repository secrets:
- `RELEASE_KEYSTORE_BASE64` — Base64-encoded `.keystore`/`.jks` file
- `RELEASE_STORE_PASSWORD` — Keystore password
- `RELEASE_KEY_ALIAS` — Signing key alias
- `RELEASE_KEY_PASSWORD` — Key password

When `RELEASE_KEYSTORE_BASE64` is provided, CI enforces `REQUIRE_RELEASE_SIGNING=true` so any missing credential fails the build instead of silently falling back to debug signing.

---

## Formula Reference

See [DRAFT_SURVEY_AND_TRIMMING_FORMULAS.md](DRAFT_SURVEY_AND_TRIMMING_FORMULAS.md) for the complete mathematical specification of Draft Survey, Cargo Trimming, and Voyage Loadable calculations.
