# NoEscape

Blocks distracting apps until the day's important tasks are done.
SwiftUI · SwiftData · FamilyControls · ManagedSettings · DeviceActivity · iOS 18+.

## Generate the project

```bash
brew install xcodegen   # once
xcodegen generate
open NoEscape.xcodeproj
```

`NoEscape.xcodeproj` is generated from `project.yml` and is git-ignored — always
regenerate with `xcodegen generate` after pulling.

## Required capabilities (Xcode → Signing & Capabilities)

Both the **NoEscape** app target and the **NoEscapeMonitor** extension target need:

- **Family Controls** — entitlement `com.apple.developer.family-controls`.
- **App Groups** — `group.com.marco.noescape`.

Set your **Team** on both targets before running on a device.

### Family Controls notes

- Authorization (`AuthorizationCenter.requestAuthorization(for: .individual)`) works
  **only on a real device** signed into an Apple ID. The simulator cannot authorize.
- Development builds work with a normal paid developer account.
- **App Store distribution** requires requesting the Family Controls
  (Distribution) entitlement approval from Apple.

## Build & test (CI / no signing)

```bash
xcodebuild -project NoEscape.xcodeproj -scheme NoEscape \
  -destination 'generic/platform=iOS Simulator' \
  build CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO

xcodebuild -project NoEscape.xcodeproj -scheme NoEscape \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  test CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO
```

## Slice roadmap

S0 scaffold (done) → S1 onboarding/picker → S2 home → S3 task editor →
S4 blocking + monitor logic → S5 focus → S6 gamification → S7 stats → S8 settings/polish.
