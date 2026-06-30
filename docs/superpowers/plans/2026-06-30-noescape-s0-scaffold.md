# NoEscape S0 — Scaffold Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Produce a real, compilable Xcode project for NoEscape with two targets (app + DeviceActivityMonitor extension), an App Group, SwiftData models, value enums, App-Group selection storage, and protocol-first service/manager skeletons — verified by `xcodebuild`.

**Architecture:** xcodegen generates `NoEscape.xcodeproj` from `project.yml`. App target (SwiftUI, iOS 18+) embeds the `NoEscapeMonitor` app-extension. Shared code (App Group keys, `SelectionStore`) compiles into both targets. SwiftData store is app-only; the extension reads only the `FamilyActivitySelection` from App-Group `UserDefaults`. `ManagedSettingsStore` uses a fixed name so app and extension act on the same store. Services are `protocol` + skeleton impl, injected via an `AppEnvironment`.

**Tech Stack:** SwiftUI, SwiftData, Observation, FamilyControls, ManagedSettings, DeviceActivity, Swift Charts (later), XCTest, xcodegen, Xcode 26.6 / Swift 6.

---

## Conventions

- Bundle IDs: app `com.marco.noescape`, extension `com.marco.noescape.monitor`, tests `com.marco.noescape.tests`.
- App Group: `group.com.marco.noescape`.
- ManagedSettingsStore name: `"NoEscapeStore"`.
- Deployment target: iOS 18.0. Swift language version: 6.0.
- Build verify (compile-only, no signing):
  ```bash
  cd "/Users/marcomarazzi/Desktop/App blocca app" && \
  xcodebuild -project NoEscape.xcodeproj -scheme NoEscape \
    -destination 'generic/platform=iOS Simulator' \
    build CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO | tail -5
  ```
- Test run (needs a booted simulator; pick any available iPhone):
  ```bash
  cd "/Users/marcomarazzi/Desktop/App blocca app" && \
  xcodebuild -project NoEscape.xcodeproj -scheme NoEscape \
    -destination 'platform=iOS Simulator,name=iPhone 16' \
    test CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO | tail -15
  ```
  If `iPhone 16` is missing, run `xcrun simctl list devices available` and substitute a real name.

---

## File Structure (created in this slice)

```
project.yml
NoEscape/
├─ App/NoEscapeApp.swift
├─ App/RootView.swift
├─ Models/Priority.swift
├─ Models/Category.swift
├─ Models/TaskItem.swift
├─ Models/UserProfile.swift
├─ Models/Badge.swift
├─ Models/DailySession.swift
├─ Models/StatEntry.swift
├─ Models/ModelContainer+NoEscape.swift
├─ Services/TaskServicing.swift
├─ Services/NotificationServicing.swift
├─ Services/StatisticsServicing.swift
├─ Services/GamificationServicing.swift
├─ Services/AppEnvironment.swift
├─ Managers/RestrictionManaging.swift
├─ Managers/RestrictionManager.swift
├─ Managers/FamilyControlServicing.swift
├─ Managers/FamilyControlManager.swift
├─ Shared/AppGroup.swift
├─ Shared/SelectionStore.swift
├─ Resources/Info.plist
├─ Resources/NoEscape.entitlements
└─ Resources/Assets.xcassets/ (AccentColor, AppIcon placeholders)
NoEscapeMonitor/
├─ DeviceActivityMonitorExtension.swift
├─ Info.plist
└─ NoEscapeMonitor.entitlements
NoEscapeTests/
├─ SelectionStoreTests.swift
├─ CategoryTests.swift
└─ ModelContainerTests.swift
README.md
```

---

### Task 1: xcodegen + buildable app skeleton

**Files:**
- Create: `project.yml`
- Create: `NoEscape/App/NoEscapeApp.swift`
- Create: `NoEscape/App/RootView.swift`
- Create: `NoEscape/Resources/Info.plist`
- Create: `NoEscape/Resources/NoEscape.entitlements`
- Create: `NoEscape/Resources/Assets.xcassets/Contents.json` (+ AccentColor/AppIcon sets)
- Create placeholder dirs so xcodegen source paths resolve: `NoEscapeMonitor/`, `NoEscapeTests/`

- [ ] **Step 1: Install xcodegen**

```bash
brew install xcodegen && xcodegen --version
```
Expected: prints a version (e.g. `Version: 2.x`).

- [ ] **Step 2: Write `project.yml`**

```yaml
name: NoEscape
options:
  bundleIdPrefix: com.marco
  deploymentTarget:
    iOS: "18.0"
  createIntermediateGroups: true
settings:
  base:
    SWIFT_VERSION: "6.0"
    TARGETED_DEVICE_FAMILY: "1"
    SWIFT_STRICT_CONCURRENCY: complete
    MARKETING_VERSION: "0.1.0"
    CURRENT_PROJECT_VERSION: "1"
targets:
  NoEscape:
    type: application
    platform: iOS
    sources:
      - path: NoEscape
    settings:
      base:
        PRODUCT_BUNDLE_IDENTIFIER: com.marco.noescape
        INFOPLIST_FILE: NoEscape/Resources/Info.plist
        CODE_SIGN_ENTITLEMENTS: NoEscape/Resources/NoEscape.entitlements
        ASSETCATALOG_COMPILER_APPICON_NAME: AppIcon
        ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME: AccentColor
    dependencies:
      - target: NoEscapeMonitor
  NoEscapeMonitor:
    type: app-extension
    platform: iOS
    sources:
      - path: NoEscapeMonitor
      - path: NoEscape/Shared
    settings:
      base:
        PRODUCT_BUNDLE_IDENTIFIER: com.marco.noescape.monitor
        INFOPLIST_FILE: NoEscapeMonitor/Info.plist
        CODE_SIGN_ENTITLEMENTS: NoEscapeMonitor/NoEscapeMonitor.entitlements
  NoEscapeTests:
    type: bundle.unit-test
    platform: iOS
    sources:
      - path: NoEscapeTests
    settings:
      base:
        PRODUCT_BUNDLE_IDENTIFIER: com.marco.noescape.tests
    dependencies:
      - target: NoEscape
schemes:
  NoEscape:
    build:
      targets:
        NoEscape: all
        NoEscapeMonitor: all
    test:
      targets:
        - NoEscapeTests
```

- [ ] **Step 3: Write `NoEscape/App/NoEscapeApp.swift`**

```swift
import SwiftUI
import SwiftData

@main
struct NoEscapeApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(.noEscape)
    }
}
```

- [ ] **Step 4: Write `NoEscape/App/RootView.swift`**

```swift
import SwiftUI

/// Temporary root. S1 replaces this with onboarding/home routing.
struct RootView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "lock.shield")
                .font(.system(size: 56))
                .foregroundStyle(.tint)
            Text("NoEscape")
                .font(.largeTitle.bold())
            Text("Scaffold ready")
                .foregroundStyle(.secondary)
        }
        .padding()
    }
}

#Preview {
    RootView()
}
```

- [ ] **Step 5: Write `NoEscape/Resources/Info.plist`**

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDisplayName</key>
    <string>NoEscape</string>
    <key>UILaunchScreen</key>
    <dict/>
    <key>UISupportedInterfaceOrientations</key>
    <array>
        <string>UIInterfaceOrientationPortrait</string>
    </array>
    <key>UIApplicationSceneManifest</key>
    <dict>
        <key>UIApplicationSupportsMultipleScenes</key>
        <false/>
    </dict>
</dict>
</plist>
```

- [ ] **Step 6: Write `NoEscape/Resources/NoEscape.entitlements`**

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>com.apple.developer.family-controls</key>
    <true/>
    <key>com.apple.security.application-groups</key>
    <array>
        <string>group.com.marco.noescape</string>
    </array>
</dict>
</plist>
```

- [ ] **Step 7: Create asset catalog**

`NoEscape/Resources/Assets.xcassets/Contents.json`:
```json
{ "info" : { "author" : "xcode", "version" : 1 } }
```
`NoEscape/Resources/Assets.xcassets/AccentColor.colorset/Contents.json`:
```json
{
  "colors" : [ { "idiom" : "universal" } ],
  "info" : { "author" : "xcode", "version" : 1 }
}
```
`NoEscape/Resources/Assets.xcassets/AppIcon.appiconset/Contents.json`:
```json
{
  "images" : [ { "idiom" : "universal", "platform" : "ios", "size" : "1024x1024" } ],
  "info" : { "author" : "xcode", "version" : 1 }
}
```

- [ ] **Step 8: Create placeholder dirs/files so xcodegen resolves source paths**

```bash
cd "/Users/marcomarazzi/Desktop/App blocca app" && \
mkdir -p NoEscape/Shared NoEscapeMonitor NoEscapeTests && \
touch NoEscapeTests/.gitkeep
```
(Task 8 fills `NoEscapeMonitor/`; Task 3 fills `NoEscapeTests/`. `project.yml` references `NoEscape/Shared`, which Task 2 fills — create one stub now so the extension target has a source.)
`NoEscape/Shared/AppGroup.swift` stub (replaced fully in Task 2):
```swift
import Foundation

enum AppGroup {
    static let identifier = "group.com.marco.noescape"
}
```

- [ ] **Step 9: Generate the project**

```bash
cd "/Users/marcomarazzi/Desktop/App blocca app" && xcodegen generate
```
Expected: `Created project at .../NoEscape.xcodeproj`.

- [ ] **Step 10: Build (app + embedded extension will fail until Task 8 — build app target only here is not possible because the app depends on the extension). Build verification deferred:** instead confirm the project parses:

```bash
cd "/Users/marcomarazzi/Desktop/App blocca app" && \
xcodebuild -project NoEscape.xcodeproj -list
```
Expected: lists targets `NoEscape`, `NoEscapeMonitor`, `NoEscapeTests` and scheme `NoEscape`.

> Note: a full build is run in Task 8 once the extension's principal class exists. Building before then fails to link the extension. This is expected.

- [ ] **Step 11: Commit**

```bash
cd "/Users/marcomarazzi/Desktop/App blocca app" && \
git add project.yml NoEscape NoEscapeMonitor NoEscapeTests && \
git commit -m "feat(s0): xcodegen project + app skeleton + entitlements"
```

---

### Task 2: App Group keys + Shared module

**Files:**
- Modify: `NoEscape/Shared/AppGroup.swift`

- [ ] **Step 1: Write the final `AppGroup.swift`**

```swift
import Foundation

/// Constants shared between the app and the DeviceActivityMonitor extension.
enum AppGroup {
    static let identifier = "group.com.marco.noescape"

    /// UserDefaults suite backed by the App Group container.
    static var defaults: UserDefaults {
        guard let suite = UserDefaults(suiteName: identifier) else {
            fatalError("Missing App Group entitlement for \(identifier)")
        }
        return suite
    }

    enum Keys {
        /// Codable FamilyActivitySelection chosen by the user.
        static let selection = "selection.familyActivity"
        /// Whether restrictions should currently be applied.
        static let shouldBlock = "restriction.shouldBlock"
    }

    /// Fixed ManagedSettingsStore name used by both app and extension.
    static let managedStoreName = "NoEscapeStore"
}
```

- [ ] **Step 2: Verify it compiles within the test build (deferred to Task 3 first test run).** For now, type-check via the app project list (no build yet):

```bash
cd "/Users/marcomarazzi/Desktop/App blocca app" && xcodegen generate && xcodebuild -project NoEscape.xcodeproj -list | head -3
```
Expected: project regenerates, lists targets.

- [ ] **Step 3: Commit**

```bash
cd "/Users/marcomarazzi/Desktop/App blocca app" && \
git add NoEscape/Shared/AppGroup.swift && \
git commit -m "feat(s0): App Group keys and shared constants"
```

---

### Task 3: SelectionStore (TDD)

`SelectionStore` persists a `FamilyActivitySelection` (Codable) to the App-Group defaults and exposes the block flag. This is the first task that builds + runs tests, which also validates Tasks 1–2 compile.

**Files:**
- Create: `NoEscape/Shared/SelectionStore.swift`
- Create: `NoEscapeTests/SelectionStoreTests.swift`

- [ ] **Step 1: Write the failing test**

`NoEscapeTests/SelectionStoreTests.swift`:
```swift
import XCTest
import FamilyControls
@testable import NoEscape

final class SelectionStoreTests: XCTestCase {
    private var defaults: UserDefaults!
    private var store: SelectionStore!

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: "test.\(UUID().uuidString)")
        store = SelectionStore(defaults: defaults)
    }

    func test_emptySelection_byDefault() {
        XCTAssertTrue(store.selection.applicationTokens.isEmpty)
        XCTAssertFalse(store.shouldBlock)
    }

    func test_savingSelection_roundTrips() {
        var selection = FamilyActivitySelection()
        // Tokens cannot be synthesized in tests; verify an empty selection
        // survives an encode/decode round trip and the flag persists.
        store.selection = selection
        store.shouldBlock = true

        let reloaded = SelectionStore(defaults: defaults)
        XCTAssertEqual(reloaded.selection.applicationTokens, selection.applicationTokens)
        XCTAssertTrue(reloaded.shouldBlock)
        selection = reloaded.selection
        XCTAssertNotNil(selection)
    }
}
```

- [ ] **Step 2: Run the test to verify it fails**

```bash
cd "/Users/marcomarazzi/Desktop/App blocca app" && xcodegen generate && \
xcodebuild -project NoEscape.xcodeproj -scheme NoEscape \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  test CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO | tail -15
```
Expected: FAIL — `cannot find 'SelectionStore' in scope`.

- [ ] **Step 3: Write minimal implementation**

`NoEscape/Shared/SelectionStore.swift`:
```swift
import Foundation
import FamilyControls

/// Reads/writes the user's app selection and block flag to App-Group storage.
/// Shared by the app and the DeviceActivityMonitor extension.
struct SelectionStore {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = AppGroup.defaults) {
        self.defaults = defaults
    }

    var selection: FamilyActivitySelection {
        get {
            guard let data = defaults.data(forKey: AppGroup.Keys.selection),
                  let decoded = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data)
            else { return FamilyActivitySelection() }
            return decoded
        }
        nonmutating set {
            let data = try? JSONEncoder().encode(newValue)
            defaults.set(data, forKey: AppGroup.Keys.selection)
        }
    }

    var shouldBlock: Bool {
        get { defaults.bool(forKey: AppGroup.Keys.shouldBlock) }
        nonmutating set { defaults.set(newValue, forKey: AppGroup.Keys.shouldBlock) }
    }
}
```

- [ ] **Step 4: Run the test to verify it passes**

```bash
cd "/Users/marcomarazzi/Desktop/App blocca app" && xcodegen generate && \
xcodebuild -project NoEscape.xcodeproj -scheme NoEscape \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  test CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO | tail -15
```
Expected: `** TEST SUCCEEDED **` (Note: Task 8 not done yet — if the extension target blocks the app build, temporarily the test scheme builds the app + tests, not the extension. If linking the extension is required by the scheme and fails, complete Task 8 first, then return here. The scheme builds `NoEscapeMonitor: all`, so if this step fails to build the extension, jump to Task 8, then re-run.)

- [ ] **Step 5: Commit**

```bash
cd "/Users/marcomarazzi/Desktop/App blocca app" && \
git add NoEscape/Shared/SelectionStore.swift NoEscapeTests/SelectionStoreTests.swift && \
git commit -m "feat(s0): SelectionStore with App-Group persistence (TDD)"
```

---

### Task 4: Priority & Category enums (TDD)

**Files:**
- Create: `NoEscape/Models/Priority.swift`
- Create: `NoEscape/Models/Category.swift`
- Create: `NoEscapeTests/CategoryTests.swift`

- [ ] **Step 1: Write the failing test**

`NoEscapeTests/CategoryTests.swift`:
```swift
import XCTest
import SwiftUI
@testable import NoEscape

final class CategoryTests: XCTestCase {
    func test_allCategories_haveDistinctSymbols() {
        let symbols = TaskCategory.allCases.map(\.symbolName)
        XCTAssertEqual(Set(symbols).count, TaskCategory.allCases.count)
    }

    func test_priority_isComparableByRank() {
        XCTAssertTrue(Priority.low.rank < Priority.high.rank)
        XCTAssertEqual(Priority.allCases.count, 3)
    }

    func test_everyCategory_hasNonEmptyTitle() {
        for category in TaskCategory.allCases {
            XCTAssertFalse(category.title.isEmpty)
        }
    }
}
```

- [ ] **Step 2: Run the test to verify it fails**

```bash
cd "/Users/marcomarazzi/Desktop/App blocca app" && xcodegen generate && \
xcodebuild -project NoEscape.xcodeproj -scheme NoEscape \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  test CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO | tail -15
```
Expected: FAIL — `cannot find type 'TaskCategory'` / `'Priority'`.

- [ ] **Step 3: Write minimal implementation**

`NoEscape/Models/Priority.swift`:
```swift
import SwiftUI

enum Priority: String, Codable, CaseIterable, Identifiable {
    case low, medium, high

    var id: String { rawValue }

    var rank: Int {
        switch self {
        case .low: 0
        case .medium: 1
        case .high: 2
        }
    }

    var title: String {
        switch self {
        case .low: "Low"
        case .medium: "Medium"
        case .high: "High"
        }
    }

    var tint: Color {
        switch self {
        case .low: .green
        case .medium: .orange
        case .high: .red
        }
    }
}
```

`NoEscape/Models/Category.swift`:
```swift
import SwiftUI

/// Named `TaskCategory` to avoid colliding with the system `Category` typealias contexts.
enum TaskCategory: String, Codable, CaseIterable, Identifiable {
    case study, work, fitness, home, errands, other

    var id: String { rawValue }

    var title: String {
        switch self {
        case .study: "Study"
        case .work: "Work"
        case .fitness: "Fitness"
        case .home: "Home"
        case .errands: "Errands"
        case .other: "Other"
        }
    }

    var symbolName: String {
        switch self {
        case .study: "book.fill"
        case .work: "briefcase.fill"
        case .fitness: "figure.run"
        case .home: "house.fill"
        case .errands: "cart.fill"
        case .other: "square.grid.2x2.fill"
        }
    }

    var tint: Color {
        switch self {
        case .study: .blue
        case .work: .indigo
        case .fitness: .green
        case .home: .orange
        case .errands: .pink
        case .other: .gray
        }
    }
}
```

- [ ] **Step 4: Run the test to verify it passes**

```bash
cd "/Users/marcomarazzi/Desktop/App blocca app" && xcodegen generate && \
xcodebuild -project NoEscape.xcodeproj -scheme NoEscape \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  test CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO | tail -15
```
Expected: `** TEST SUCCEEDED **`.

- [ ] **Step 5: Commit**

```bash
cd "/Users/marcomarazzi/Desktop/App blocca app" && \
git add NoEscape/Models/Priority.swift NoEscape/Models/Category.swift NoEscapeTests/CategoryTests.swift && \
git commit -m "feat(s0): Priority and TaskCategory value enums (TDD)"
```

---

### Task 5: SwiftData models + container (TDD)

**Files:**
- Create: `NoEscape/Models/TaskItem.swift`
- Create: `NoEscape/Models/UserProfile.swift`
- Create: `NoEscape/Models/Badge.swift`
- Create: `NoEscape/Models/DailySession.swift`
- Create: `NoEscape/Models/StatEntry.swift`
- Create: `NoEscape/Models/ModelContainer+NoEscape.swift`
- Create: `NoEscapeTests/ModelContainerTests.swift`

- [ ] **Step 1: Write the failing test**

`NoEscapeTests/ModelContainerTests.swift`:
```swift
import XCTest
import SwiftData
@testable import NoEscape

@MainActor
final class ModelContainerTests: XCTestCase {
    private func makeInMemoryContext() throws -> ModelContext {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: ModelContainer.noEscapeSchema, configurations: config)
        return container.mainContext
    }

    func test_insertAndFetch_taskItem() throws {
        let context = try makeInMemoryContext()
        let task = TaskItem(title: "Write report", priority: .high, category: .work, dueDate: .now)
        context.insert(task)
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<TaskItem>())
        XCTAssertEqual(fetched.count, 1)
        XCTAssertEqual(fetched.first?.title, "Write report")
        XCTAssertFalse(fetched.first?.isDone ?? true)
    }

    func test_userProfile_defaults() throws {
        let context = try makeInMemoryContext()
        let profile = UserProfile(name: "Marco")
        context.insert(profile)
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<UserProfile>()).first
        XCTAssertEqual(fetched?.level, 1)
        XCTAssertEqual(fetched?.totalXP, 0)
    }
}
```

- [ ] **Step 2: Run the test to verify it fails**

```bash
cd "/Users/marcomarazzi/Desktop/App blocca app" && xcodegen generate && \
xcodebuild -project NoEscape.xcodeproj -scheme NoEscape \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  test CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO | tail -15
```
Expected: FAIL — `cannot find type 'TaskItem'` / `noEscapeSchema`.

- [ ] **Step 3: Write minimal implementation**

`NoEscape/Models/TaskItem.swift`:
```swift
import Foundation
import SwiftData

@Model
final class TaskItem {
    @Attribute(.unique) var id: UUID
    var title: String
    var detail: String?
    var priorityRaw: String
    var categoryRaw: String
    var dueDate: Date
    var isDone: Bool
    var completedAt: Date?
    var xpAwarded: Int
    var createdAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        detail: String? = nil,
        priority: Priority = .medium,
        category: TaskCategory = .other,
        dueDate: Date,
        isDone: Bool = false,
        completedAt: Date? = nil,
        xpAwarded: Int = 0,
        createdAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.detail = detail
        self.priorityRaw = priority.rawValue
        self.categoryRaw = category.rawValue
        self.dueDate = dueDate
        self.isDone = isDone
        self.completedAt = completedAt
        self.xpAwarded = xpAwarded
        self.createdAt = createdAt
    }

    var priority: Priority {
        get { Priority(rawValue: priorityRaw) ?? .medium }
        set { priorityRaw = newValue.rawValue }
    }

    var category: TaskCategory {
        get { TaskCategory(rawValue: categoryRaw) ?? .other }
        set { categoryRaw = newValue.rawValue }
    }
}
```

`NoEscape/Models/UserProfile.swift`:
```swift
import Foundation
import SwiftData

@Model
final class UserProfile {
    @Attribute(.unique) var id: UUID
    var name: String
    var level: Int
    var totalXP: Int
    var currentStreak: Int
    var longestStreak: Int
    var lastActiveDay: Date?

    init(
        id: UUID = UUID(),
        name: String,
        level: Int = 1,
        totalXP: Int = 0,
        currentStreak: Int = 0,
        longestStreak: Int = 0,
        lastActiveDay: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.level = level
        self.totalXP = totalXP
        self.currentStreak = currentStreak
        self.longestStreak = longestStreak
        self.lastActiveDay = lastActiveDay
    }
}
```

`NoEscape/Models/Badge.swift`:
```swift
import Foundation
import SwiftData

@Model
final class Badge {
    @Attribute(.unique) var key: String
    var title: String
    var detail: String
    var iconSystemName: String
    var unlockedAt: Date?

    init(
        key: String,
        title: String,
        detail: String,
        iconSystemName: String,
        unlockedAt: Date? = nil
    ) {
        self.key = key
        self.title = title
        self.detail = detail
        self.iconSystemName = iconSystemName
        self.unlockedAt = unlockedAt
    }

    var isUnlocked: Bool { unlockedAt != nil }
}
```

`NoEscape/Models/DailySession.swift`:
```swift
import Foundation
import SwiftData

@Model
final class DailySession {
    @Attribute(.unique) var day: Date          // start-of-day
    var tasksPlanned: Int
    var tasksCompleted: Int
    var focusUnlockedAt: Date?

    init(
        day: Date,
        tasksPlanned: Int = 0,
        tasksCompleted: Int = 0,
        focusUnlockedAt: Date? = nil
    ) {
        self.day = day
        self.tasksPlanned = tasksPlanned
        self.tasksCompleted = tasksCompleted
        self.focusUnlockedAt = focusUnlockedAt
    }
}
```

`NoEscape/Models/StatEntry.swift`:
```swift
import Foundation
import SwiftData

@Model
final class StatEntry {
    @Attribute(.unique) var day: Date          // start-of-day
    var completedCount: Int
    var avgCompletionMinutes: Double
    var success: Bool

    init(
        day: Date,
        completedCount: Int = 0,
        avgCompletionMinutes: Double = 0,
        success: Bool = false
    ) {
        self.day = day
        self.completedCount = completedCount
        self.avgCompletionMinutes = avgCompletionMinutes
        self.success = success
    }
}
```

`NoEscape/Models/ModelContainer+NoEscape.swift`:
```swift
import SwiftData

extension ModelContainer {
    /// Single source of truth for the app's persisted types.
    static let noEscapeSchema = Schema([
        TaskItem.self,
        UserProfile.self,
        Badge.self,
        DailySession.self,
        StatEntry.self
    ])

    /// App-wide persistent container.
    static let noEscape: ModelContainer = {
        do {
            return try ModelContainer(for: noEscapeSchema)
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }()
}
```

- [ ] **Step 4: Run the test to verify it passes**

```bash
cd "/Users/marcomarazzi/Desktop/App blocca app" && xcodegen generate && \
xcodebuild -project NoEscape.xcodeproj -scheme NoEscape \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  test CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO | tail -15
```
Expected: `** TEST SUCCEEDED **`.

- [ ] **Step 5: Commit**

```bash
cd "/Users/marcomarazzi/Desktop/App blocca app" && \
git add NoEscape/Models NoEscapeTests/ModelContainerTests.swift && \
git commit -m "feat(s0): SwiftData models + schema/container (TDD)"
```

---

### Task 6: Service protocols + skeletons + AppEnvironment

Skeletons define the contracts S1–S8 fill. Each impl compiles and is harmless (no-op / minimal). No tests here beyond compilation — behavior is added in later slices with their own tests.

**Files:**
- Create: `NoEscape/Services/TaskServicing.swift`
- Create: `NoEscape/Services/NotificationServicing.swift`
- Create: `NoEscape/Services/StatisticsServicing.swift`
- Create: `NoEscape/Services/GamificationServicing.swift`
- Create: `NoEscape/Services/AppEnvironment.swift`

- [ ] **Step 1: Write `TaskServicing.swift`**

```swift
import Foundation
import SwiftData

@MainActor
protocol TaskServicing {
    func todaysTasks() throws -> [TaskItem]
    func incompleteCount() throws -> Int
    func add(_ task: TaskItem) throws
    func delete(_ task: TaskItem) throws
    func setDone(_ task: TaskItem, done: Bool) throws
}

@MainActor
struct TaskService: TaskServicing {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func todaysTasks() throws -> [TaskItem] {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: .now)
        guard let end = calendar.date(byAdding: .day, value: 1, to: start) else { return [] }
        let predicate = #Predicate<TaskItem> { $0.dueDate >= start && $0.dueDate < end }
        let descriptor = FetchDescriptor<TaskItem>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.priorityRaw, order: .reverse), SortDescriptor(\.createdAt)]
        )
        return try context.fetch(descriptor)
    }

    func incompleteCount() throws -> Int {
        try todaysTasks().filter { !$0.isDone }.count
    }

    func add(_ task: TaskItem) throws {
        context.insert(task)
        try context.save()
    }

    func delete(_ task: TaskItem) throws {
        context.delete(task)
        try context.save()
    }

    func setDone(_ task: TaskItem, done: Bool) throws {
        task.isDone = done
        task.completedAt = done ? .now : nil
        try context.save()
    }
}
```

- [ ] **Step 2: Write `NotificationServicing.swift`**

```swift
import Foundation
import UserNotifications

protocol NotificationServicing: Sendable {
    func requestAuthorization() async -> Bool
    func scheduleDailyReminders() async
    func cancelAll() async
}

struct NotificationService: NotificationServicing {
    private let center = UNUserNotificationCenter.current()

    func requestAuthorization() async -> Bool {
        (try? await center.requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    func scheduleDailyReminders() async {
        // Full schedule (08:00 / 18:00) implemented in S8.
    }

    func cancelAll() async {
        center.removeAllPendingNotificationRequests()
    }
}
```

- [ ] **Step 3: Write `StatisticsServicing.swift`**

```swift
import Foundation
import SwiftData

@MainActor
protocol StatisticsServicing {
    func recordDailyRollup(for day: Date) throws
    func weeklyEntries(endingOn day: Date) throws -> [StatEntry]
}

@MainActor
struct StatisticsService: StatisticsServicing {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func recordDailyRollup(for day: Date) throws {
        // Aggregation implemented in S7.
    }

    func weeklyEntries(endingOn day: Date) throws -> [StatEntry] {
        let descriptor = FetchDescriptor<StatEntry>(sortBy: [SortDescriptor(\.day)])
        return try context.fetch(descriptor)
    }
}
```

- [ ] **Step 4: Write `GamificationServicing.swift`**

```swift
import Foundation
import SwiftData

@MainActor
protocol GamificationServicing {
    /// XP granted for completing a task of the given priority.
    func xp(for priority: Priority) -> Int
    /// Level derived from total XP.
    func level(forTotalXP xp: Int) -> Int
}

@MainActor
struct GamificationService: GamificationServicing {
    func xp(for priority: Priority) -> Int {
        switch priority {
        case .low: 10
        case .medium: 20
        case .high: 30
        }
    }

    func level(forTotalXP xp: Int) -> Int {
        max(1, xp / 100 + 1)
    }
}
```

- [ ] **Step 5: Write `AppEnvironment.swift`**

```swift
import SwiftData

/// Dependency container injected into the SwiftUI environment.
/// ViewModels receive their services from here (no hidden singletons).
@MainActor
@Observable
final class AppEnvironment {
    let tasks: TaskServicing
    let notifications: NotificationServicing
    let statistics: StatisticsServicing
    let gamification: GamificationServicing
    let restrictions: RestrictionManaging
    let familyControls: FamilyControlServicing

    init(context: ModelContext) {
        self.tasks = TaskService(context: context)
        self.notifications = NotificationService()
        self.statistics = StatisticsService(context: context)
        self.gamification = GamificationService()
        self.restrictions = RestrictionManager()
        self.familyControls = FamilyControlManager()
    }
}
```

> Note: `RestrictionManaging`/`FamilyControlServicing` are defined in Task 7. Implement Task 7 before building. AppEnvironment is wired here but the project won't compile until Task 7 adds those types — that's fine; the next build/verify step is in Task 7.

- [ ] **Step 6: Commit**

```bash
cd "/Users/marcomarazzi/Desktop/App blocca app" && \
git add NoEscape/Services && \
git commit -m "feat(s0): service protocols, skeleton impls, AppEnvironment DI"
```

---

### Task 7: RestrictionManager + FamilyControlManager skeletons

**Files:**
- Create: `NoEscape/Managers/RestrictionManaging.swift`
- Create: `NoEscape/Managers/RestrictionManager.swift`
- Create: `NoEscape/Managers/FamilyControlServicing.swift`
- Create: `NoEscape/Managers/FamilyControlManager.swift`

- [ ] **Step 1: Write `RestrictionManaging.swift`**

```swift
import Foundation

@MainActor
protocol RestrictionManaging {
    /// Apply shields for the currently saved selection.
    func apply()
    /// Remove all shields.
    func clear()
    /// Apply or clear based on whether incomplete tasks remain.
    func sync(hasIncompleteTasks: Bool)
}
```

- [ ] **Step 2: Write `RestrictionManager.swift`**

```swift
import Foundation
import ManagedSettings
import FamilyControls

@MainActor
struct RestrictionManager: RestrictionManaging {
    private let store: ManagedSettingsStore
    private let selectionStore: SelectionStore

    init(selectionStore: SelectionStore = SelectionStore()) {
        self.store = ManagedSettingsStore(named: .init(rawValue: AppGroup.managedStoreName))
        self.selectionStore = selectionStore
    }

    func apply() {
        let selection = selectionStore.selection
        store.shield.applications = selection.applicationTokens.isEmpty ? nil : selection.applicationTokens
        store.shield.applicationCategories = selection.categoryTokens.isEmpty
            ? nil
            : .specific(selection.categoryTokens)
        selectionStore.shouldBlock = true
    }

    func clear() {
        store.clearAllSettings()
        selectionStore.shouldBlock = false
    }

    func sync(hasIncompleteTasks: Bool) {
        hasIncompleteTasks ? apply() : clear()
    }
}
```

- [ ] **Step 3: Write `FamilyControlServicing.swift`**

```swift
import Foundation
import FamilyControls

@MainActor
protocol FamilyControlServicing {
    var isAuthorized: Bool { get }
    func requestAuthorization() async throws
    func save(_ selection: FamilyActivitySelection)
    func currentSelection() -> FamilyActivitySelection
}
```

- [ ] **Step 4: Write `FamilyControlManager.swift`**

```swift
import Foundation
import FamilyControls

@MainActor
struct FamilyControlManager: FamilyControlServicing {
    private let center = AuthorizationCenter.shared
    private let selectionStore: SelectionStore

    init(selectionStore: SelectionStore = SelectionStore()) {
        self.selectionStore = selectionStore
    }

    var isAuthorized: Bool {
        center.authorizationStatus == .approved
    }

    func requestAuthorization() async throws {
        try await center.requestAuthorization(for: .individual)
    }

    func save(_ selection: FamilyActivitySelection) {
        selectionStore.selection = selection
    }

    func currentSelection() -> FamilyActivitySelection {
        selectionStore.selection
    }
}
```

- [ ] **Step 5: Commit**

```bash
cd "/Users/marcomarazzi/Desktop/App blocca app" && \
git add NoEscape/Managers && \
git commit -m "feat(s0): RestrictionManager + FamilyControlManager skeletons"
```

---

### Task 8: DeviceActivityMonitor extension target

**Files:**
- Create: `NoEscapeMonitor/DeviceActivityMonitorExtension.swift`
- Create: `NoEscapeMonitor/Info.plist`
- Create: `NoEscapeMonitor/NoEscapeMonitor.entitlements`

- [ ] **Step 1: Write `DeviceActivityMonitorExtension.swift`**

```swift
import DeviceActivity
import ManagedSettings
import FamilyControls

/// Principal class for the DeviceActivityMonitor extension.
/// Full re-block logic lands in S4; S0 provides a compiling skeleton.
final class DeviceActivityMonitorExtension: DeviceActivityMonitor {
    private let store = ManagedSettingsStore(named: .init(rawValue: AppGroup.managedStoreName))

    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        // S4: re-apply restrictions from SelectionStore at the start of a new day.
        let selection = SelectionStore().selection
        store.shield.applications = selection.applicationTokens.isEmpty
            ? nil
            : selection.applicationTokens
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
    }
}
```

- [ ] **Step 2: Write `NoEscapeMonitor/Info.plist`**

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>NSExtension</key>
    <dict>
        <key>NSExtensionPointIdentifier</key>
        <string>com.apple.deviceactivity.monitor-extension</string>
        <key>NSExtensionPrincipalClass</key>
        <string>$(PRODUCT_MODULE_NAME).DeviceActivityMonitorExtension</string>
    </dict>
</dict>
</plist>
```

- [ ] **Step 3: Write `NoEscapeMonitor/NoEscapeMonitor.entitlements`**

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>com.apple.developer.family-controls</key>
    <true/>
    <key>com.apple.security.application-groups</key>
    <array>
        <string>group.com.marco.noescape</string>
    </array>
</dict>
</plist>
```

- [ ] **Step 4: Regenerate + full build (app + extension)**

```bash
cd "/Users/marcomarazzi/Desktop/App blocca app" && xcodegen generate && \
xcodebuild -project NoEscape.xcodeproj -scheme NoEscape \
  -destination 'generic/platform=iOS Simulator' \
  build CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO | tail -5
```
Expected: `** BUILD SUCCEEDED **`.

- [ ] **Step 5: Run the full test suite**

```bash
cd "/Users/marcomarazzi/Desktop/App blocca app" && \
xcodebuild -project NoEscape.xcodeproj -scheme NoEscape \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  test CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO | tail -15
```
Expected: `** TEST SUCCEEDED **`.

- [ ] **Step 6: Commit**

```bash
cd "/Users/marcomarazzi/Desktop/App blocca app" && \
git add NoEscapeMonitor && \
git commit -m "feat(s0): DeviceActivityMonitor extension skeleton; full build green"
```

---

### Task 9: README — capabilities & build docs

**Files:**
- Create: `README.md`

- [ ] **Step 1: Write `README.md`**

````markdown
# NoEscape

Blocks distracting apps until the day's important tasks are done.
SwiftUI · SwiftData · FamilyControls · ManagedSettings · DeviceActivity · iOS 18+.

## Generate the project

```bash
brew install xcodegen   # once
xcodegen generate
open NoEscape.xcodeproj
```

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
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  test CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO
```

## Slice roadmap

S0 scaffold (done) → S1 onboarding/picker → S2 home → S3 task editor →
S4 blocking + monitor logic → S5 focus → S6 gamification → S7 stats → S8 settings/polish.
````

- [ ] **Step 2: Commit**

```bash
cd "/Users/marcomarazzi/Desktop/App blocca app" && \
git add README.md && \
git commit -m "docs(s0): README with capabilities and build instructions"
```

---

## Self-Review

**Spec coverage (S0 scope only):**
- Targets app + extension → Task 1, 8 ✓
- App Group → Task 1 (entitlements), 2 (keys) ✓
- Folder structure → all tasks place files per spec §4 ✓
- 5 SwiftData models → Task 5 ✓ (TaskItem, UserProfile, Badge, DailySession, StatEntry)
- Value enums Priority/Category → Task 4 ✓
- Protocol-first services (Task, Notification, Statistics, Gamification) → Task 6 ✓
- Managers (Restriction, FamilyControl) + fixed store name → Task 7 ✓
- Extension skeleton + Info.plist NSExtensionPointIdentifier → Task 8 ✓
- Entitlements (family-controls + app-groups, both targets) → Task 1, 8 ✓
- Build verification → Task 8 ✓; README → Task 9 ✓
- Screens/blocking logic/notifications/charts → intentionally deferred to S1–S8 (out of S0 scope) ✓

**Placeholder scan:** No "TBD"/"implement later" left as code. Skeleton method bodies are intentional, compile, and are documented with the slice that fills them.

**Type consistency:** `TaskCategory` (not `Category`) used in `TaskItem`, tests, enums. `RestrictionManaging`/`FamilyControlServicing` referenced in `AppEnvironment` (Task 6) are defined in Task 7 — build deferred to Task 7/8 accordingly. `ModelContainer.noEscapeSchema` / `.noEscape` names match between Task 5 impl, tests, and `NoEscapeApp`. `AppGroup.managedStoreName` used identically in `RestrictionManager` and the extension. `SelectionStore` API (`selection`, `shouldBlock`) consistent across Tasks 3, 7, 8.

**Build-order caveat (documented in-plan):** the project won't fully build until Task 8 because the app target depends on the embedded extension. Tasks 3–5 run tests via the scheme, which builds all targets — so if a test step fails to build the extension before Task 8, complete Task 8 first. This is called out in Tasks 1, 3, and 6.
