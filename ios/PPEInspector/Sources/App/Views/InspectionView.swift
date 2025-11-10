import SwiftUI

struct InspectionView: View {
    @EnvironmentObject private var cameraViewModel: CameraViewModel
    @EnvironmentObject private var inspectionStore: InspectionLogStore
    @State private var showingIssueSheet = false

    var body: some View {
        ZStack {
            CameraPreview(session: cameraViewModel.session)
                .ignoresSafeArea()

            DetectionOverlayView(detections: cameraViewModel.visibleDetections)

            VStack {
                StatusBanner(summary: cameraViewModel.stateSummary)
                    .padding(.top, 12)

                Spacer()

                ControlBar(
                    onCapture: { cameraViewModel.captureSnapshot() },
                    onIssue: { showingIssueSheet = true }
                )
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
        }
        .sheet(isPresented: $showingIssueSheet) {
            IssueSheet(
                currentIssues: cameraViewModel.missingClasses,
                onSave: { note in
                    inspectionStore.addIssue(note: note,
                                             detections: cameraViewModel.visibleDetections)
                    showingIssueSheet = false
                }
            )
            .presentationDetents([.medium, .large])
        }
    }
}

#Preview {
    InspectionView()
        .environmentObject(CameraViewModel.preview)
        .environmentObject(InspectionLogStore.preview)
}

