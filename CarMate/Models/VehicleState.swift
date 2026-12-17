import Foundation

/// 车辆实时状态。真实数据来源应为你自己的后端 / 车辆回报，
/// 这里给的是本地展示用模型。
struct VehicleState: Codable, Equatable {
    var isLocked: Bool = true
    var isEngineOn: Bool = false
    var batteryPercent: Int = 0
    var rangeKm: Int = 0
    var isCharging: Bool = false
    var trunkOpen: Bool = false
    var windowsOpen: Bool = false
    var climateOn: Bool = false
    var interiorTemp: Double = 0
    var updatedAt: Date = .distantPast
}
