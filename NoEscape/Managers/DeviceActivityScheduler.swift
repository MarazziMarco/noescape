import Foundation
import DeviceActivity

struct DeviceActivityScheduler: DeviceActivityScheduling {
    nonisolated(unsafe) static let dailyActivity = DeviceActivityName("noescape.daily")

    private let center = DeviceActivityCenter()

    func startDailyMonitoring() throws {
        let schedule = DeviceActivitySchedule(
            intervalStart: DateComponents(hour: 0, minute: 0),
            intervalEnd: DateComponents(hour: 23, minute: 59),
            repeats: true
        )
        try center.startMonitoring(Self.dailyActivity, during: schedule)
    }

    func stopMonitoring() {
        center.stopMonitoring([Self.dailyActivity])
    }
}
