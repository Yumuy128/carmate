import SwiftUI

struct StudioView: View {
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Car3DView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(
                        LinearGradient(
                            colors: [Color(.systemGray6), Color(.systemGray4)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                Text("拖动旋转 · 双指缩放")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 10)
            }
            .navigationTitle("3D 车模")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
