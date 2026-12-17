import Foundation

/// 你自己的后端客户端（占位实现）。
/// 请把 baseURL 换成你自己的服务地址，不要复用第三方 App 的后端。
struct APIClient {
    var baseURL: URL
    var token: String?

    struct CommandBody: Encodable {
        let vehicleId: UUID
        let command: String
    }

    func fetchState(vehicleId: UUID) async throws -> VehicleState {
        var request = URLRequest(
            url: baseURL.appendingPathComponent("v1/vehicles/\(vehicleId.uuidString)/state")
        )
        request.httpMethod = "GET"
        if let token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        let (data, response) = try await URLSession.shared.data(for: request)
        try Self.validate(response)
        return try JSONDecoder().decode(VehicleState.self, from: data)
    }

    func send(command: VehicleCommand, vehicleId: UUID) async throws {
        var request = URLRequest(
            url: baseURL.appendingPathComponent("v1/vehicles/\(vehicleId.uuidString)/commands")
        )
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        request.httpBody = try JSONEncoder().encode(
            CommandBody(vehicleId: vehicleId, command: command.rawValue)
        )
        let (_, response) = try await URLSession.shared.data(for: request)
        try Self.validate(response)
    }

    private static func validate(_ response: URLResponse) throws {
        guard let http = response as? HTTPURLResponse else { return }
        guard (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }
    }
}
