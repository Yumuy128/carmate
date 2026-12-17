import Foundation

/// 车控指令。`rawValue` 用作后端协议里的命令名；
/// `rawPayload` 是蓝牙直连时下发的十六进制负载（占位实现，按你自己的控制器协议替换）。
enum VehicleCommand: String, CaseIterable, Codable {
    case lock
    case unlock
    case openTrunk
    case closeTrunk
    case startEngine
    case stopEngine
    case flashLights
    case honk
    case openWindows
    case closeWindows
    case climateOn
    case climateOff

    var title: String {
        switch self {
        case .lock: return "锁车"
        case .unlock: return "解锁"
        case .openTrunk: return "开尾门"
        case .closeTrunk: return "关尾门"
        case .startEngine: return "启动"
        case .stopEngine: return "熄火"
        case .flashLights: return "闪灯"
        case .honk: return "鸣笛"
        case .openWindows: return "开车窗"
        case .closeWindows: return "关车窗"
        case .climateOn: return "开空调"
        case .climateOff: return "关空调"
        }
    }

    var systemImage: String {
        switch self {
        case .lock: return "lock.fill"
        case .unlock: return "lock.open.fill"
        case .openTrunk: return "door.garage.open"
        case .closeTrunk: return "door.garage.closed"
        case .startEngine: return "power"
        case .stopEngine: return "poweroff"
        case .flashLights: return "light.beacon.max.fill"
        case .honk: return "speaker.wave.3.fill"
        case .openWindows: return "window.vertical.open"
        case .closeWindows: return "window.vertical.closed"
        case .climateOn: return "snowflake"
        case .climateOff: return "fan.slash"
        }
    }

    /// 占位指令码，请替换成你自己硬件的真实协议。
    var rawPayload: Data {
        switch self {
        case .lock: return Data([0x01, 0x01])
        case .unlock: return Data([0x01, 0x02])
        case .openTrunk: return Data([0x02, 0x01])
        case .closeTrunk: return Data([0x02, 0x02])
        case .startEngine: return Data([0x03, 0x01])
        case .stopEngine: return Data([0x03, 0x02])
        case .flashLights: return Data([0x04, 0x01])
        case .honk: return Data([0x04, 0x02])
        case .openWindows: return Data([0x05, 0x01])
        case .closeWindows: return Data([0x05, 0x02])
        case .climateOn: return Data([0x06, 0x01])
        case .climateOff: return Data([0x06, 0x02])
        }
    }
}
