import SwiftUI

struct RootView: View {
    @EnvironmentObject private var cameraViewModel: CameraViewModel

    var body: some View {
        TabView {
            InspectionView()
                .tabItem {
                    Label("Inspect", systemImage: "camera.viewfinder")
                }

            LogsListView()
                .tabItem {
                    Label("Logs", systemImage: "doc.text.magnifyingglass")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape")
                }
        }
        .task {
            await cameraViewModel.configure()
        }
    }
}

#Preview {
    RootView()
        .environmentObject(CameraViewModel.preview)
        .environmentObject(InspectionLogStore.preview)
}

