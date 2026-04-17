# Cowboys HvacPro — iOS

iOS companion to the web app at **cowboysacdashboard.com/fsmready**. First customer: **Cowboys AC** (Dallas–Fort Worth).

> **Product name:** *Cowboys HvacPro* (shown on the home screen and inside the app).
> The Xcode scheme, target name, and source folder stay `HVACFieldOps` so CI paths don't churn.

Built with **Swift + SwiftUI**, iOS 17+, iPhone + iPad universal.

---

## Why native Swift (not RN / Capacitor)

Every hero feature in the web app leans on native hardware:

- **OCR nameplate scanner** → VisionKit `DataScannerViewController`
- **Before/during/after photos** → `AVFoundation` camera + GPS + EXIF stamping
- **On-site invoicing** → Apple Pay via `PassKit`
- **Dispatch / en-route** → background `CoreLocation`
- **Offline work orders** → `SwiftData` / CoreData
- **Customer signature** → `PKCanvasView` / gesture-driven `Canvas`

Capacitor wraps the web app but would feel sluggish for drag-and-drop dispatch and would block App Store review on the permission prompts. React Native gets us Android for free but adds a JS bridge we don't need yet. Ship iOS first, use the v1 models and screens here as a spec for Android later.

---

## Project layout

```
HVACFieldOpsiOS/
├── project.yml                  # XcodeGen config — generates .xcodeproj
├── README.md
└── HVACFieldOps/
    ├── App/                     # App entry + root router
    ├── Design/                  # Theme + tokens (Cowboys AC brand)
    ├── Models/                  # Job, Customer, Technician, Equipment, Invoice, Checklist
    ├── Services/                # APIService protocol + MockAPIService + SessionStore
    ├── Features/
    │   ├── Login/               # Sign-in, Settings, account
    │   ├── Dispatch/            # Dispatch board (office view)
    │   ├── Jobs/                # Job list, detail, closeout
    │   ├── Equipment/           # Equipment profiles, OCR tag scanner
    │   ├── Invoicing/           # Invoice list, detail, Apple Pay stub
    │   └── Photos/              # Photo capture
    └── Resources/
        ├── Info.plist
        └── Assets.xcassets/     # AppIcon, brand colors
```

---

## Getting started

```bash
# 1. Install XcodeGen once (generates project.pbxproj from project.yml)
brew install xcodegen

# 2. Generate the Xcode project
cd HVACFieldOpsiOS
xcodegen generate

# 3. Open in Xcode (15+)
open HVACFieldOps.xcodeproj

# 4. Pick the HVACFieldOps scheme + an iPhone 15 Pro simulator, hit Run (⌘R)
```

Sign in with **any** email + password — it's wired to `MockAPIService` for the demo. Use an email containing `dispatch` (e.g. `dispatch@cowboysac.com`) to land as an office dispatcher; anything else opens as a field tech.

---

## What's real vs stubbed

| Area | State | Notes |
|---|---|---|
| Sign-in | Stubbed | Any creds work; `SessionStore` is already shaped for OAuth2 / JWT. |
| Jobs list + detail | Real UI, mock data | 5 jobs seeded — mirrors web demo Job #1001. |
| Dispatch board | Real UI, mock data | Status columns + counters. iPad kanban is next. |
| Closeout checklist | Real | Enforced "forced completion protocol" — can't close while required items are open. |
| Signature capture | Real | `Canvas` + drag gesture, rendered to PNG (base64) and saved onto `Invoice.customerSignatureBase64` at closeout. Maintenance Agreement screen uses the same control. |
| Photos | Real | `AVCaptureSession` live preview + still capture; writes JPEG to Documents dir and stamps GPS via `CLLocationManager`. |
| OCR tag scanner | Real | VisionKit `DataScannerViewController` streams recognized text; `NameplateParser` regex-extracts brand / model / serial / tonnage / SEER / refrigerant / charge. Simulator fallback with fixture data. |
| Apple Pay | Demo-ready | Real `PayWithApplePayButton` (PassKit) + polished authorization overlay. Real `PKPaymentAuthorizationController` sheet requires an Apple Merchant ID — add one before running a real charge. |
| iPad dispatch kanban | Real | 6-column drag-drop; drop a card in a column to update `JobStatus` via `SessionStore`. |
| Backend | Mock | Replace `MockAPIService` with `LiveAPIService` hitting `cowboysacdashboard.com/fsmready`. |

---

## Branding

Colors pulled from the Cowboys logo (royal blue + red + Texas brown) and mapped to named color assets — change the `.colorset` JSON once, rebranding follows app-wide:

- `BrandNavy` — `#1640A8` (royal blue, nav + login background)
- `AccentColor` — `#E41E22` (red, primary CTAs + accents)
- `BrandOrange` — `#8B4A1C` (Texas brown, warm accents)

The app icon at `Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png` is a programmatic placeholder built from the logo concept. Drop the real Cowboys logo PNG (1024×1024, no alpha, no rounded corners — iOS rounds them) in the same spot to replace.

---

## Demo script (for the Cowboys AC pitch)

1. **Login** → `dispatch@cowboysac.com` / anything → lands on office Dispatch Board.
2. **iPad**: drag Job #1002 from *Assigned* to *In Transit* → status flips, timeline event logged.
3. **Jobs tab** → open Job #1001 ("Repair — No Cool Call", emergency) → show the forced-completion checklist.
4. **Photos** → tap Capture → grant camera → snap a "before" shot → save (writes JPEG + GPS stamp).
5. **Equipment tab** → *Scan equipment tag* → point at any HVAC condenser → OCR extracts York YXV60B21S / 5 ton / SEER 20 / R-410A in ~2s.
6. **Invoice** → open the $485 invoice → Apple Pay button → processing overlay → **Paid**.
7. **Close out job** → sign on device → required-items check → completed.
8. Back to customer with no plan → "Offer maintenance agreement" → *Comfort Shield Pro $49.95/mo* → customer signs → Agreement Active.

## CI / TestFlight

GitHub Actions workflow at `.github/workflows/ios.yml` builds and uploads to TestFlight on every push to `main`. Manual trigger available from the repo's **Actions** tab.

First-time setup (~30 min, all in Chrome): see **[docs/CI_SETUP.md](docs/CI_SETUP.md)**. The `scripts/prep-signing-bundle.sh` helper base64-encodes your cert + profile for copy-paste into GitHub secrets.

## Next milestones (post-demo)

1. **Live API** — point `LiveAPIService` at `cowboysacdashboard.com/fsmready` endpoints, add JWT storage in Keychain.
2. **Offline first** — `SwiftData` cache of jobs + sync queue so techs can work in a basement with no signal.
3. **Apple Merchant ID** — register with Apple, enable real `PKPaymentAuthorizationController`, process cards via Stripe / Square.
4. **Push** — APNs for dispatch-to-tech alerts.
5. **EPA log capture** — dedicated flow for refrigerant-by-pound with certification gating.

---

*Tagline: "The missing layer between your CRM and the real work."*
