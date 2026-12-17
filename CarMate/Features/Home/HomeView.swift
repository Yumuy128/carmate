import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    vehicleCard
                    statusGrid
                    quickActions
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("我的座驾")
        }
    }

    private var vehicleCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(store.selectedVehicle?.name ?? "未绑定车辆")
                .font(.title2.bold())
            Text(store.selectedVehicle?.model ?? "—")
                .foregroundStyle(.secondary)
            HStack {
                Label(store.state.isLocked ? "已锁车" : "已解锁",
                      systemImage: store.state.isLocked ? "lock.fill" : "lock.open.fill")
                Spacer()
                Label("\(store.state.batteryPercent)%", systemImage: "battery.75")
                Spacer()
                Label("\(store.state.rangeKm) km", systemImage: "road.lanes")
            }
            .font(.subheadline)
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.background, in: RoundedRectangle(cornerRadius: 16))
    }

    private var statusGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            statusTile("车内温度", "\(Int(store.state.interiorTemp))°C", "thermometer")
            statusTile("充电状态", store.state.isCharging ? "充电中" : "未充电", "bolt.car")
            statusTile("车窗", store.state.windowsOpen ? "已开启" : "已关闭", "window.vertical.closed")
            statusTile("尾门", store.state.trunkOpen ? "已开启" : "已关闭", "door.garage.closed")
        }
    }

    private func statusTile(_ title: String, _ value: String, _ icon: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Label(title, systemImage: icon)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(value)
                .font(.headline)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(.background, in: RoundedRectangle(cornerRadius: 14))
    }

    private var quickActions: some View {
        HStack(spacing: 12) {
            actionButton(store.state.isLocked ? "解锁" : "锁车",
                         store.state.isLocked ? "lock.open.fill" : "lock.fill") {
                store.send(store.state.isLocked ? .unlock : .lock)
            }
            actionButton("闪灯", "light.beacon.max.fill") { store.send(.flashLights) }
            actionButton("鸣笛", "speaker.wave.3.fill") { store.send(.honk) }
        }
    }

    private func actionButton(_ title: String, _ icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon).font(.title3)
                Text(title).font(.caption)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(.background, in: RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }
}
