# NoEscape 🔒

**Block your distracting apps until the day's important tasks are done.**

NoEscape is a fully native iOS focus app. Pick the apps that distract you, add your
tasks for the day, and those apps stay shielded until every task is checked off.
When you finish, they unlock automatically. A new day re-arms the shield on its own.

> Name is temporary. Built with SwiftUI + SwiftData + the Screen Time API
> (FamilyControls / ManagedSettings / DeviceActivity). 100% Apple frameworks, no
> third-party dependencies.

---

## Screens

| Onboarding | Home | Focus | New Task | Settings |
|:---:|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/onboarding.png" width="170"> | <img src="docs/screenshots/home.png" width="170"> | <img src="docs/screenshots/focus.png" width="170"> | <img src="docs/screenshots/editor.png" width="170"> | <img src="docs/screenshots/settings.png" width="170"> |

*(Captured on the iPhone 17 simulator.)*

---

## Features

- **Onboarding** — explains the app, requests Family Controls + Notifications, and opens
  the system `FamilyActivityPicker` to choose which apps to block.
- **Home** — time-aware greeting, animated daily progress, and today's task list with
  category, priority and a tap-to-complete checkbox (with haptics).
- **Task editor** — title, notes, priority, category (Study / Work / Fitness / Home /
  Errands / Other), date and time.
- **Focus screen** — "Stay Focused", completion percentage, remaining tasks, and a
  "Continue Working" call to action.
- **Real blocking** — while any task is incomplete, the selected apps are shielded via
  `ManagedSettingsStore`. Finish the last task → the shield clears automatically. A
  `DeviceActivityMonitor` extension re-applies the shield at the start of each new day,
  even while the app is closed.
- **Settings** — user name, app theme (System / Light / Dark), manage blocked apps,
  daily reminders (08:00 / 18:00), data export (JSON) and a confirmed data reset.
- Full Dark Mode, Dynamic Type, glass cards, SF Symbols and Apple-style animations.

---

## ⚠️ The Apple account requirement (read this first)

The core "block apps" feature depends on Apple's **Family Controls** capability, and
Apple gates it behind a **paid Apple Developer Program** membership (99 €/$99 per year).
This is an Apple platform restriction, not a limitation of the code.

| Apple account | App runs | Real app blocking |
|---|:---:|:---:|
| **Free Apple ID** (Personal Team) | ✅ Yes (7-day build) | ❌ **No** |
| **Paid Developer Program** | ✅ Yes | ✅ Yes (on your device) |
| Paid + distribution approval | ✅ Yes | ✅ Yes (public App Store) |

**Why:** `com.apple.developer.family-controls` is a *restricted entitlement*. Free
(Personal Team) provisioning profiles cannot include it, so
`AuthorizationCenter.requestAuthorization` is refused by the system and
`ManagedSettingsStore` shields have no effect.

**What still works on a free account:** everything else — onboarding, tasks, Home,
Focus, notifications, settings. The blocking calls fail gracefully (`try?`), so the app
behaves as an "honor-system" productivity app. Move to a paid account later and blocking
turns on with **no code changes**.

**Other notes:**
- Family Controls authorization only works on a **real device** — never in the Simulator.
- Free-provisioned apps expire after **7 days**.
- Publishing to the App Store additionally requires requesting the Family Controls
  (Distribution) entitlement from Apple.

---

## Tech stack

- **SwiftUI** + **Observation** (`@Observable`) — MVVM, protocol-first services injected
  via an `AppEnvironment`.
- **SwiftData** — persistence (`TaskItem`, `UserProfile`, `Badge`, `DailySession`, `StatEntry`).
- **FamilyControls / ManagedSettings / DeviceActivity** — the Screen Time API.
- **XCTest** — 76 unit tests over view models and pure logic.
- **XcodeGen** — the `.xcodeproj` is generated from `project.yml` (not committed).
- iOS 18+, Swift 6 (strict concurrency), Xcode 26.

## Project structure

```
project.yml                 XcodeGen spec (app + extension + test targets)
NoEscape/
├─ App/                     entry point + root routing
├─ Models/                  SwiftData @Model types + enums
├─ ViewModels/              @Observable view models (Home, Focus, TaskEditor, Onboarding)
├─ Views/                   Onboarding, Home, TaskEditor, Focus, Settings
├─ Components/              reusable UI (GlassCard, ProgressCard, TaskRow, OnboardingPage)
├─ Services/                TaskService, Notifications, DataExporter/Reset, AppEnvironment
├─ Managers/                RestrictionManager, FamilyControlManager, DeviceActivityScheduler
├─ Utilities/               Haptics, AppTheme
├─ Shared/                  App-Group code shared with the extension (SelectionStore)
└─ Resources/              Info.plist, entitlements, assets
NoEscapeMonitor/            DeviceActivityMonitor extension (new-day re-block)
NoEscapeTests/              XCTest suite
```

## Build & run

**Requirements:** macOS with Xcode 26, [XcodeGen](https://github.com/yonsson/XcodeGen)
(`brew install xcodegen`).

```bash
git clone https://github.com/marcomarazzi/noescape.git
cd noescape
xcodegen generate
open NoEscape.xcodeproj
```

**Run in the Simulator** (no signing, blocking inactive):

```bash
xcodebuild -project NoEscape.xcodeproj -scheme NoEscape \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  build CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO
```

**Run on a real device (for real blocking — needs a paid account):**

1. In Xcode, select the **NoEscape** target → *Signing & Capabilities* → enable
   *Automatically manage signing* → pick your **Team**. Repeat for **NoEscapeMonitor**
   (same Team). Confirm both have *Family Controls* + *App Groups* (`group.com.marco.noescape`).
2. On the iPhone: *Settings → Privacy & Security → Developer Mode* → on (restart).
3. Select your iPhone as the run destination and press **Run (⌘R)**.
4. Trust the developer certificate: *Settings → General → VPN & Device Management*.

## Tests

```bash
xcodebuild -project NoEscape.xcodeproj -scheme NoEscape \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  test CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO
```

76 tests, all green. Blocking side effects and the picker are device-only and are not
unit-tested (they require Family Controls authorization).

## Status & roadmap

**Done:** project scaffold, onboarding + permissions, Home, task editor, blocking logic
+ daily re-block extension, Focus screen, settings.

**Planned:** gamification (XP / levels / badges / streaks) and weekly statistics
(Swift Charts) — models are already in place.

---

*Built as a personal project. Design docs and implementation plans live in
`docs/superpowers/`.*
