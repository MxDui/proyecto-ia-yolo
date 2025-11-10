import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var inspectionStore: InspectionLogStore
    @EnvironmentObject private var cameraViewModel: CameraViewModel

    @State private var selectedProfile: DetectionProfile = .fieldDefault

    var body: some View {
        NavigationStack {
            Form {
                Section("Detection Profile") {
                    Picker("Profile", selection: $selectedProfile) {
                        ForEach(DetectionProfile.allCases) { profile in
                            Text(profile.displayName)
                                .tag(profile)
                        }
                    }
                    Toggle(
                        "Persist detections across frames",
                        isOn: $cameraViewModel.settings.persistAcrossFrames
                    )
                    Stepper(
                        "Missing after \(cameraViewModel.settings.persistFrameCount) frames",
                        value: $cameraViewModel.settings.persistFrameCount,
                        in: 3...18
                    )
                }

                Section("Data") {
                    Toggle("Offline Cache Enabled", isOn: $inspectionStore.preferences.offlineModeEnabled)
                    Toggle("Background Sync", isOn: $inspectionStore.preferences.backgroundSyncEnabled)
                    Button("Export Logs") {
                        inspectionStore.requestExport()
                    }
                }

                Section("About") {
                    Text("Model Version: \(cameraViewModel.modelVersion)")
                    Text("Build: \(Bundle.main.buildVersion)")
                }
            }
            .navigationTitle("Settings")
            .onChange(of: selectedProfile) { newValue in
                cameraViewModel.apply(profile: newValue)
            }
            .task {
                selectedProfile = cameraViewModel.activeProfile
            }
        }
    }
}

#Preview {
    SettingsView()
        .environmentObject(CameraViewModel.preview)
        .environmentObject(InspectionLogStore.preview)
}

