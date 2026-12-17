import Foundation

/// 车辆基础信息。字段可按你自己的后端返回结构增删。
struct Vehicle: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var model: String
    var plateNumber: String
    var vin: String
    var isBound: Bool
}

extension Vehicle {
    static let sample = Vehicle(
        id: UUID(uuidString: "11111111-1111-1111-1111-111111111111")!,
        name: "我的车",
        model: "示例车型",
        plateNumber: "沪A·00000",
        vin: "LSV00000000000000",
        isBound: true
    )
}
