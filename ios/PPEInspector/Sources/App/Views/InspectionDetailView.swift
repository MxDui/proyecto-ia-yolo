import SwiftUI

struct InspectionDetailView: View {
    let log: InspectionLog

    var body: some View {
        List {
            Section("Summary") {
                LabeledContent("Site", value: log.siteName)
                LabeledContent("Date", value: log.date.formatted(date: .abbreviated, time: .shortened))
                if let ambient = log.metadata["ambientLight"] {
                    LabeledContent("Ambient Light", value: ambient)
                }
                if let deviceState = log.metadata["thermalState"] {
                    LabeledContent("Thermal", value: deviceState)
                }
            }

            if !log.issues.isEmpty {
                Section("Issues") {
                    ForEach(log.issues) { issue in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(issue.message)
                                .font(.body.weight(.semibold))
                            Text(issue.createdAt, style: .time)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            if !issue.detections.isEmpty {
                                Text("\(issue.detections.count) related detections")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Inspection Detail")
    }
}

#Preview {
    InspectionDetailView(
        log: InspectionLog(
            siteName: "North Site",
            summaryText: "All compliant except gloves.",
            issues: [
                .init(
                    id: .init(),
                    createdAt: .now,
                    message: "Gloves missing for worker 2.",
                    detections: []
                )
            ],
            metadata: ["thermalState": "nominal"]
        )
    )
}

