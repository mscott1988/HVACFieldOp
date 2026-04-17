# CI Setup: GitHub Actions → TestFlight

One-time setup so every push to `main` builds the iOS app and uploads to TestFlight automatically. Everything below is doable from **Chrome** + a terminal. ~30 min.

## Prerequisites

- Paid Apple Developer account ($99/yr) — [developer.apple.com/enroll](https://developer.apple.com/account)
- App Store Connect access — [appstoreconnect.apple.com](https://appstoreconnect.apple.com)
- The repo pushed to GitHub (anywhere, public or private)

---

## Step 1 — Register the app bundle ID

1. Go to https://developer.apple.com/account/resources/identifiers/list
2. Click **+** → **App IDs** → **App** → Continue
3. Description: `HVACFieldOps`, Bundle ID (Explicit): `com.cowboysac.hvacfieldops`
4. Capabilities: check **Apple Pay Payment Processing**, **Push Notifications** (for later)
5. Save

## Step 2 — Create the app in App Store Connect

1. https://appstoreconnect.apple.com/apps → click **+** → **New App**
2. Platform: iOS · Name: `HVACFieldOps` · Primary Language: English (U.S.)
3. Bundle ID: pick `com.cowboysac.hvacfieldops - HVACFieldOps` from the dropdown
4. SKU: `hvacfieldops-ios-001` (any unique string)
5. Create

## Step 3 — Get your Apple Team ID

1. https://developer.apple.com/account → **Membership details**
2. Copy the **Team ID** (10 characters, e.g. `7X8ABCDE3F`)
3. Open `HVACFieldOpsiOS/ExportOptions.plist` — replace `REPLACE_WITH_TEAM_ID` with this value, commit, push

## Step 4 — Generate the distribution certificate

On your Mac (needs Xcode installed):

1. Open **Xcode** → Settings → Accounts → sign in with your Apple ID → click your team → **Manage Certificates**
2. Click **+** → **Apple Distribution** → OK
3. Right-click the new cert → **Export Certificate** → save as `AppleDist.p12` with a password (remember it — you'll paste it into GitHub)

## Step 5 — Create an App Store provisioning profile

1. https://developer.apple.com/account/resources/profiles/list → **+**
2. Distribution → **App Store** → Continue
3. App ID: `com.cowboysac.hvacfieldops` → Continue
4. Certificate: pick the Apple Distribution cert you just exported → Continue
5. Name: **`HVACFieldOps App Store`** *(must match `ExportOptions.plist` provisioningProfiles value)*
6. Generate → **Download** the `.mobileprovision` file

## Step 6 — Generate an App Store Connect API key

1. https://appstoreconnect.apple.com/access/integrations/api
2. **Team Keys** tab → **Generate API Key**
3. Name: `hvacfieldops-ci`, Access: **App Manager**
4. Generate → **Download API Key** (you can only download this ONCE — save `AuthKey_XXXXX.p8` somewhere safe)
5. Note the **Key ID** (10 chars) and **Issuer ID** (UUID) on that page

## Step 7 — Prep the base64 blobs

In your terminal, run the helper script:

```bash
cd HVACFieldOpsiOS
./scripts/prep-signing-bundle.sh ~/Downloads/AppleDist.p12 ~/Downloads/HVACFieldOps_App_Store.mobileprovision
```

It prints two big base64 blobs. Keep the terminal open — you'll paste from here.

## Step 8 — Add secrets to GitHub (in Chrome)

1. In GitHub, open your repo → **Settings** (top-right tab)
2. Left sidebar → **Secrets and variables** → **Actions**
3. Click **New repository secret** for each of the following:

| Secret name | Value |
|---|---|
| `DEVELOPMENT_TEAM` | Your 10-char Apple Team ID (Step 3) |
| `IOS_DIST_CERT_P12_BASE64` | First blob printed by the script |
| `IOS_DIST_CERT_PASSWORD` | The password you set in Step 4 |
| `IOS_PROVISIONING_PROFILE_BASE64` | Second blob printed by the script |
| `KEYCHAIN_PASSWORD` | Any random string — `openssl rand -hex 16` in terminal |
| `APP_STORE_CONNECT_KEY_ID` | Key ID from Step 6 |
| `APP_STORE_CONNECT_ISSUER_ID` | Issuer ID from Step 6 |
| `APP_STORE_CONNECT_KEY_P8` | Open `AuthKey_XXXXX.p8` in a text editor — paste the FULL contents including `-----BEGIN PRIVATE KEY-----` lines |

## Step 9 — Trigger the first build

Option A — push to main:
```bash
git add .
git commit -m "ci: wire TestFlight uploads"
git push origin main
```

Option B — manual trigger from Chrome:
1. GitHub repo → **Actions** tab → **iOS — build & TestFlight** (left sidebar)
2. **Run workflow** button (top right) → pick branch → **Run workflow**

Build takes ~10–15 min on the first run. Watch it at repo → Actions. When it finishes, the .ipa appears in TestFlight under App Store Connect → My Apps → HVACFieldOps → TestFlight tab. Apple runs a quick processing pass (~5 min) before it's installable.

## Step 10 — Invite Cowboys to TestFlight

1. App Store Connect → HVACFieldOps → **TestFlight** tab
2. **External Testing** → **+** to create a group called `Cowboys AC`
3. Add tester emails (the Cowboys team's Apple IDs)
4. Add the build → Submit for review (Apple approves external testing builds, ~24hr first time)
5. Cowboys testers get an email with a TestFlight invite. They install the TestFlight app and open the link.

After the first approval, subsequent builds from this workflow go to Cowboys **without** Apple review — usually live within 15 min of `git push`.

---

## Troubleshooting

**"No signing certificate found"** during archive → The `.p12` password is wrong, or the cert was revoked. Re-export from Xcode (Step 4), re-run the prep script, update `IOS_DIST_CERT_P12_BASE64` + `IOS_DIST_CERT_PASSWORD`.

**"Provisioning profile doesn't match bundle ID"** → The profile was generated for the wrong bundle ID. Go back to Step 5, make sure App ID is `com.cowboysac.hvacfieldops`, re-download, re-encode.

**"No profiles for 'com.cowboysac.hvacfieldops' were found"** → The profile name in `ExportOptions.plist` (`HVACFieldOps App Store`) must match what you named it in Step 5 exactly.

**Upload to TestFlight fails with 401** → API key ID / issuer ID typo, or the `.p8` secret is missing the `-----BEGIN PRIVATE KEY-----` header/footer. Re-check Step 8.

**Build hangs on "Preparing packages"** → flaky runner, re-run the job.
