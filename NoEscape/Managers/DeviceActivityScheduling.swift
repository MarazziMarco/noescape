import Foundation

protocol DeviceActivityScheduling {
    func startDailyMonitoring() throws
    func stopMonitoring()
}
