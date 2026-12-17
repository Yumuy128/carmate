import Foundation
import Combine

/// 全局状态容器：车辆列表、当前选中车辆、车辆状态、后端地址。
@MainActor
final class AppStore: ObservableObject {
    @Published var vehicles: [Vehicle] = [.sample]
    @Published var selectedVehicleID: UUID?
    @Published var state: VehicleState = VehicleState()
    @Published var serverURL: String = "https://your-backend.example.com"

    init() {
        selectedVehicleID = vehicles.first?.id
    }

    var selectedVehicle: Vehicle? {
        vehicles.first { $0.id == selectedVehicleID }
    }

    func updateVehicleName(_ name: String) {
        guard let id = selectedVehicleID,
              let idx = vehicles.firstIndex(where: { $0.id == id }) else { return }
        vehicles[idx].name = name
    }

    /// 发送指令并乐观更新本地 UI 状态。
    /// 真实状态应以车辆/后端回报为准（后续接入 APIClient.fetchState 轮询或推送）。
    func send(_ command: VehicleCommand) {
        switch command {
        case .lock: state.isLocked = true
        case .unlock: state.isLocked = false
        case .openTrunk: state.trunkOpen = true
        case .closeTrunk: state.trunkOpen = false
        case .startEngine: state.isEngineOn = true
        case .stopEngine: state.isEngineOn = false
        case .climateOn: state.climateOn = true
        case .climateOff: state.climateOn = false
        case .openWindows: state.windowsOpen = true
        case .closeWindows: state.windowsOpen = false
        case .flashLights, .honk: break
        }
    }
}
