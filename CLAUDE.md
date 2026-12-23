# WhatThePhrase

SwiftUI party word-guessing game for iOS. Players guess words from clues with a countdown timer.

## Build Tooling

**Fastlane is the primary build tool.** Use fastlane lanes instead of raw `xcodebuild` commands whenever possible. Ruby managed via `rbenv` (version pinned in `.ruby-version`).

```bash
eval "$(rbenv init -)"
bundle exec fastlane <lane>
```

### Available Lanes

| Lane | Purpose |
|------|---------|
| `build_local` | Build for simulator, no signing — use for compilation checks |
| `develop` | Dev build with match signing |
| `beta` | Build + upload to TestFlight |
| `release` | Build + upload to App Store + submit for review |
| `screenshots` | Generate App Store screenshots via XCUITest |
| `upload_screenshots` | Upload screenshots only (no build) |
| `generate_appicon` | Generate app icon assets |

### Secrets / 1Password Integration

Credentials are injected via 1Password CLI using `fastlane.op`:

```bash
source <(op inject -i fastlane.op --account=3W2HMD2KKRGNBNJI3UD2NQ726A)
```

- **Account**: `my.1password.com` (bschrib@gmail.com, ID: `3W2HMD2KKRGNBNJI3UD2NQ726A`) — NOT the Foxen account
- **Vault**: `production`
- **Item**: `fastlaneAppleAppPassword`
  - `password` — Apple app-specific password (`FASTLANE_APPLE_APPLICATION_SPECIFIC_PASSWORD`)
  - `matchRepoPassword` — Match cert repo decryption key (`MATCH_PASSWORD`)
  - `p8Key` — App Store Connect API key content (`ASC_KEY_RAW`)
  - `keyId` — API key ID (`ASC_KEY_ID`)
  - `issuerId` — API issuer ID (`ASC_ISSUER_ID`)
- **Vault**: `Private` — Apple ID password at item ID `64tlrskwd3uh3a2dcdxdpkllz4` (`FASTLANE_PASSWORD`)

### Deploy Workflow

The p8 key from 1Password loses its newlines, so it must be written to a temp file before fastlane can use it:

```bash
eval "$(rbenv init -)"
source <(op inject -i fastlane.op --account=3W2HMD2KKRGNBNJI3UD2NQ726A)

# Write p8 key to temp file with proper PEM formatting
P8_TMPFILE=$(mktemp /tmp/asc_key_XXXXXX.p8)
echo "$ASC_KEY_RAW" | sed 's/-----BEGIN PRIVATE KEY----- /-----BEGIN PRIVATE KEY-----\n/' | sed 's/ -----END PRIVATE KEY-----/\n-----END PRIVATE KEY-----/' | fold -w 64 > "$P8_TMPFILE"
export ASC_KEY_PATH="$P8_TMPFILE"

# TestFlight
bundle exec fastlane beta

# App Store (includes screenshots upload + submit for review)
bundle exec fastlane release

# Cleanup
rm -f "$P8_TMPFILE"
```

1Password CLI sessions time out after ~10 minutes of inactivity. If you get `authorization timeout`, re-auth with `op signin --account=3W2HMD2KKRGNBNJI3UD2NQ726A`.

### Release Checklist

Before running `beta` or `release`:

1. **Update release notes** in `fastlane/metadata/en-US/release_notes.txt` — these are uploaded to both TestFlight (as "What to Test") and App Store (as "What's New"). Stale notes WILL ship if not updated.
2. **Generate fresh screenshots** if UI changed: `bundle exec fastlane screenshots`
3. **Bump marketing version** in Xcode project if the current one is already live on the App Store: Apple rejects new builds for a released version, TestFlight included. Use `sed` on `project.pbxproj` — `agvtool` doesn't work reliably with SwiftUI projects.

Release notes cannot be patched after a version goes live on the App Store — get them right before submitting.

### Submitting a build that is already on TestFlight

Every merge to `main` uploads a build, so a release can submit the build that was tested. `release` would build a new one. Version 2.2 was submitted this way, in two steps:

```bash
# Copy only release_notes.txt to <dir>/en-US/. key.json is fastlane's API key file: keep it outside the repo and delete it after
bundle exec fastlane run upload_to_app_store api_key_path:key.json app_version:2.2 metadata_path:<dir> \
  skip_binary_upload:true skip_screenshots:true submit_for_review:false force:true run_precheck_before_submit:false
bundle exec fastlane run upload_to_app_store api_key_path:key.json app_version:2.2 build_number:108 metadata_path:<dir> \
  skip_binary_upload:true skip_screenshots:true skip_metadata:true submit_for_review:true automatic_release:false force:true \
  precheck_include_in_app_purchases:false
```

- App Store Connect copies the text, screenshots, categories and review contact from the last version
- `subtitle.txt` and `secondary_category.txt` are empty here, but the live listing has values. Check the listing after any upload of the whole metadata folder
- Apple adds age rating questions over time, and a submission fails until each one has an answer. `socialMedia` was answered "no" for 2.2
- An approved version waits for a manual release in App Store Connect

### Screenshots

```bash
bundle exec fastlane screenshots         # generates to screenshots/
bundle exec fastlane upload_screenshots   # uploads to App Store Connect (overwrites existing)
```

- Snapfile configures device list (iPhone 17 Pro Max for 6.9" App Store size) and output directory
- Screenshot tests live in `WhatThePhraseUIScreenshotTests` target (compiles `WhatThePhraseUITests/WhatThePhraseUITests.swift`)
- The `release` lane uploads screenshots with `overwrite_screenshots: true` so fresh screenshots always replace stale ones
- Xcode 26 dropped `-testplan` flag support — don't add it back to snapshot/Fastfile

## Testing

- **Unit tests**: `WhatThePhraseTests/`, run with `xcodebuild test ... -only-testing:WhatThePhraseTests`. New files there are compiled automatically. New app source files must be added to the Xcode project
- **Firebase stays off in unit tests** (`FirebaseDelegate.swift`), so they send nothing to production analytics
- **XCUITest**: `WhatThePhraseUITests/` — UI tests including screenshot generation
- **Maestro**: `.maestro/` — smoke tests for basic flows
- **Scheme**: `WhatThePhraseScreenShots` for screenshot tests, `WhatThePhrase` for app builds
- Tests use accessibility identifiers: `kidsModeToggle`, `playAsTeamsToggle`, `kidsDifficultyPicker`, `settingsButton`, `infoButton`

Run tests via XcodeBuildMCP `test_sim` or:
```bash
bundle exec fastlane screenshots  # runs screenshot tests
```

### Playing the app in a simulator by hand

- Use the `verify-whatthephrase` skill in `.claude/skills/`. It builds, launches with Firebase off, drives the app and keeps screenshots. Update its feature map in the same pull request as a screen change
- A normal launch sends events to the production Firebase project. `FirebaseDelegate.swift` skips Firebase when a class named `XCTestCase` exists, so launch with a small dylib that defines one: `SIMCTL_CHILD_DYLD_INSERT_LIBRARIES=<dylib> xcrun simctl launch ...`
- The console logs every word drawn. Capture it with `simctl launch --console-pty`

## Game Rules in Code

- `RoundClock` in `GameView.swift` counts against a real deadline. Do not count timer ticks: they stop while the player scrolls and in the background
- Rounds last 1 to 3600 seconds. 0 or less means 60
- The duration field in Settings saves when the player leaves it, not on every keystroke: clearing "60" passes through "6"
- Kids mode removes the words in `alcoholicDrinks` (`RequestManager.swift`) from every list. Add new ones there

## Git / SSH

SSH is managed by 1Password agent. If `git push` fails with "Permission denied (publickey)", set the socket:
```bash
SSH_AUTH_SOCK="$HOME/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock" git push origin main
```

## CI/CD

`.github/workflows/testflight.yml` runs the unit tests on pull requests. On a push to `main` it also runs the `beta` lane, so a merge ships to TestFlight. Update the release notes, and the marketing version if needed, in the same pull request. Setup is in the README.

- The upload job uses the `testflight` environment, limited to `main`. Never give a `pull_request` job an environment or secrets: this repo is public
- App Store releases stay manual: run the `release` lane locally
- `DEVELOPER_DIR` in the workflow pins the Xcode version. GitHub removes old versions from its runners, so move it when you upgrade Xcode

## Project Structure

- `WhatThePhrase/` — main app source (SwiftUI)
- `WhatThePhrase/Assets/WordLists/` — bundled JSON word lists
- `WhatThePhraseTests/` — unit tests
- `WhatThePhraseUITests/` — XCUITest suite
- `.claude/skills/verify-whatthephrase/` — how an agent plays the app before a release
- `fastlane/` — Fastfile, Snapfile, SnapshotHelper
- `.maestro/` — Maestro UI test flows
- `fastlane.op` — 1Password secret references for CI/deploy
