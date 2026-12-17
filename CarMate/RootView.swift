import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("首页", systemImage: "car.fill") }

            ControlView()
                .tabItem { Label("控制", systemImage: "slider.horizontal.3") }

            StudioView()
                .tabItem { Label("3D", systemImage: "cube.transparent") }

            SettingsView()
                .tabItem { Label("设置", systemImage: "gearshape.fill") }
        }
    }
}
