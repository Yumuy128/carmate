import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        NavigationStack {
            Form {
                Section("车辆") {
                    TextField("车辆名称", text: Binding(
                        get: { store.selectedVehicle?.name ?? "" },
                        set: { store.updateVehicleName($0) }
                    ))
                    LabeledContent("车型", value: store.selectedVehicle?.model ?? "—")
                    LabeledContent("VIN", value: store.selectedVehicle?.vin ?? "—")
                }

                Section("后端服务") {
                    TextField("API 地址", text: $store.serverURL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .keyboardType(.URL)
                }
            }
            .navigationTitle("设置")
        }
    }
}
