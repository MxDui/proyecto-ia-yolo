import Foundation

struct InspectionLog: Identifiable, Hashable {
    typealias ID = UUID

    struct Issue: Identifiable, Hashable {
        let id: UUID
        let createdAt: Date
        let message: String
        let detections: [Detection]
    }

    let id: ID
    let date: Date
    let siteName: String
    let summaryText: String
    let issues: [Issue]
    let metadata: [String: String]

    init(id: ID = .init(),
         date: Date = .now,
         siteName: String,
         summaryText: String,
         issues: [Issue] = [],
         metadata: [String: String] = [:]) {
        self.id = id
        self.date = date
        self.siteName = siteName
        self.summaryText = summaryText
        self.issues = issues
        self.metadata = metadata
    }
}

