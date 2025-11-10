import Foundation
import Combine

@MainActor
final class InspectionLogStore: ObservableObject {
    struct Preferences {
        var offlineModeEnabled: Bool = true
        var backgroundSyncEnabled: Bool = false
    }

    @Published private(set) var logs: [InspectionLog] = []
    @Published var preferences = Preferences()

    private var cancellables = Set<AnyCancellable>()

    init() {}

    func log(with id: InspectionLog.ID) -> InspectionLog? {
        logs.first(where: { $0.id == id })
    }

    func addIssue(note: String, detections: [Detection]) {
        var current = logs.first ?? InspectionLog(siteName: "Default Site", summaryText: "Draft inspection")
        let issue = InspectionLog.Issue(
            id: .init(),
            createdAt: .now,
            message: note.isEmpty ? "PPE issue logged" : note,
            detections: detections
        )
        current = InspectionLog(
            id: current.id,
            date: current.date,
            siteName: current.siteName,
            summaryText: current.summaryText,
            issues: current.issues + [issue],
            metadata: current.metadata
        )
        if let index = logs.firstIndex(where: { $0.id == current.id }) {
            logs[index] = current
        } else {
            logs.insert(current, at: 0)
        }
    }

    func appendLog(_ log: InspectionLog) {
        logs.insert(log, at: 0)
    }

    func requestExport() {
        // Placeholder for share/export pipeline
    }
}

extension InspectionLogStore {
    static let preview: InspectionLogStore = {
        let store = InspectionLogStore()
        store.logs = [
            InspectionLog(
                siteName: "Site Alpha",
                summaryText: "1 PPE issue",
                issues: [
                    InspectionLog.Issue(
                        id: .init(),
                        createdAt: .now,
                        message: "Gloves missing",
                        detections: []
                    )
                ],
                metadata: ["thermalState": "nominal"]
            )
        ]
        return store
    }()
}

