import SwiftUI

@main
struct PPEInspectorApp: App {
    @StateObject private var cameraViewModel = CameraViewModel()
    @StateObject private var inspectionStore = InspectionLogStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(cameraViewModel)
                .environmentObject(inspectionStore)
        }
    }
}

