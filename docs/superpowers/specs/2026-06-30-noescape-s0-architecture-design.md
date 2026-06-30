# NoEscape — S0 Architecture Design

Date: 2026-06-30
Status: Approved (design); implementation pending
Scope: **S0 only** — project scaffold, targets, models, service interfaces, build verification. Screens/logic in later slices.

## 1. Goal

iOS app "NoEscape" (temp name): blocks distracting apps until the user completes the day's important tasks. Elegant, modern, Apple-style. SwiftUI + SwiftData + FamilyControls + ManagedSettings + DeviceActivity + Observation. iOS 18+. MVVM, clean code, zero warnings, zero TODOs, Apple frameworks only (no external runtime libs).

## 2. Decisions locked

| Topic | Decision |
|-------|----------|
| Project generation | **xcodegen** (`project.yml` → `.xcodeproj`). Build tool, not runtime dependency. |
| New-day re-block | **DeviceActivityMonitor extension** (separate target) + daily `DeviceActivitySchedule`. Re-applies restrictions even when app closed. |
| Bundle ID prefix | `com.marco.noescape` (app), `com.marco.noescape.monitor` (extension). |
| App Group | `group.com.marco.noescape`. |
| Signing | Team ID provided later. Compile verified here with `CODE_SIGNING_ALLOWED=NO`. |
| Min iOS | 18.0. Built with Xcode 26.6 / Swift 6.3. |

## 3. Hard constraints (acknowledged)

1. **Family Controls entitlement** `com.apple.developer.family-controls`. Needs paid Apple Developer account. App Store distribution requires Apple approval request. `AuthorizationCenter.requestAuthorization(.individual)` works **only on a real device** signed into an Apple ID — not in simulator.
2. **Real blocking is not testable in this environment** (no device). S0 verifies **compilation only**. Runtime blocking tested by the user on iPhone.
3. Charts use **Swift Charts** (Apple) — fits no-external-libs rule.

## 4. Targets & structure

Two targets:
- **NoEscape** — app, iOS 18+
- **NoEscapeMonitor** — DeviceActivityMonitor extension

Shared via **App Group** `group.com.marco.noescape`.

```
NoEscape/
├─ App/            NoEscapeApp.swift, AppRoot, RootRouter (onboarding vs home)
├─ Models/         SwiftData @Model + value types (enums)
├─ ViewModels/     @Observable, one per screen
├─ Views/          Onboarding, Home, TaskEditor, Focus, Stats, Settings
├─ Components/     reusable (GlassCard, ProgressRing, XPBadge, …)
├─ Services/       protocol + impl (Task, Notification, Statistics, Gamification)
├─ Managers/       RestrictionManager, FamilyControlManager
├─ Extensions/     Color+, View+, Date+
├─ Utilities/      Haptics, Theme, Constants
├─ Resources/      Assets, Info.plist, entitlements
└─ Shared/         shared with extension (SelectionStore, AppGroup keys)
NoEscapeMonitor/   DeviceActivityMonitor subclass + entitlements
project.yml        xcodegen
```

`Shared/` files have membership on **both** targets (selection + re-block flag).

## 5. SwiftData models (app-only store)

```
TaskItem      id, title, detail?, priority, category, dueDate, isDone, completedAt?, xpAwarded, createdAt
UserProfile   id, name, level, totalXP, currentStreak, longestStreak, lastActiveDay
Badge         id, key, title, detail, iconSystemName, unlockedAt?
DailySession  id, day, tasksPlanned, tasksCompleted, focusUnlockedAt?
StatEntry     id, day, completedCount, avgCompletionMinutes, success
```

Value enums:
- `Priority`: low / medium / high
- `Category`: study / work / fitness / home / errands / other — each carries color + SF Symbol

Gamification math (XP / level / badge unlock) lives in **GamificationService**, not duplicated in models.

## 6. Services & Managers (protocol-first, MVVM)

Each service = `protocol` + implementation, injected into ViewModels (testable, no hidden singletons).

```
TaskServicing          CRUD tasks, "today" query, incomplete count
RestrictionManaging    apply() / clear() via ManagedSettingsStore, sync with tasks
FamilyControlServicing auth + FamilyActivitySelection + persist to App Group
NotificationServicing  permission + schedule 08:00 / 18:00
StatisticsServicing    aggregate DailySession -> StatEntry
GamificationServicing  XP, level-up, badge, streak
```

`ManagedSettingsStore` uses a **fixed name** (`"NoEscapeStore"`) so app + extension act on the same store.

## 7. Blocking flow (system core)

```
app selection (S1) ──> SelectionStore (App Group, Codable FamilyActivitySelection)
                              │
incomplete task exists? ──yes──> RestrictionManager.apply()  -> store.shield.applications = tokens
                        ──no───> RestrictionManager.clear()  -> store.clearAllSettings()

new day (midnight):
  daily DeviceActivitySchedule -> NoEscapeMonitor.intervalDidStart()
     reads SelectionStore -> re-applies restrictions (app closed OK)
```

S0 creates the **interfaces + extension skeleton**; full logic in S4.

## 8. Capabilities / entitlements

App target:
- **Family Controls** (`com.apple.developer.family-controls`)
- **App Groups** → `group.com.marco.noescape`
- Local notifications: runtime permission only, no entitlement.

Extension target:
- **Family Controls** + **App Groups** (same group)
- Info.plist: `NSExtensionPointIdentifier = com.apple.deviceactivity.monitor-extension`

README will document that Family Controls works in Development with a dev account; App Store requires Apple's approval request.

## 9. Build verification

```
xcodebuild -project NoEscape.xcodeproj -scheme NoEscape \
  -destination 'generic/platform=iOS Simulator' build CODE_SIGNING_ALLOWED=NO
```

Compile-only here. Real blocking tested by user on iPhone.

## 10. Slice roadmap

| Slice | Content |
|-------|---------|
| **S0** | Scaffold: targets, entitlements, App Group, folders, SwiftData models, service protocols, extension skeleton. (this spec) |
| S1 | Onboarding + permissions + FamilyActivityPicker + save |
| S2 | Home (task list + progress) |
| S3 | Task creation |
| S4 | RestrictionManager + blocking + DeviceActivity extension logic |
| S5 | Focus screen |
| S6 | Gamification |
| S7 | Statistics (Swift Charts) |
| S8 | Settings + notifications + polish (glass, haptics, animations) |

Each slice: own spec → plan → build, compile-verified before next.
