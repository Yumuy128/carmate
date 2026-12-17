import SwiftUI

struct ControlView: View {
    @EnvironmentObject private var store: AppStore
    private let columns = [GridItem(.adaptive(minimum: 100), spacing: 12)]

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(VehicleCommand.allCases, id: \.self) { command in
                        Button {
                            store.send(command)
                        } label: {
                            VStack(spacing: 8) {
                                Image(systemName: command.systemImage)
                                    .font(.title2)
                                Text(command.title)
                                    .font(.footnote)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(.background, in: RoundedRectangle(cornerRadius: 14))
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("车辆控制")
        }
    }
}
