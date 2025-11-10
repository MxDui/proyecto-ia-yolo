import SwiftUI

struct LogsListView: View {
    @EnvironmentObject private var inspectionStore: InspectionLogStore

    var body: some View {
        NavigationStack {
            List {
                ForEach(inspectionStore.logs) { log in
                    NavigationLink(value: log.id) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(log.siteName)
                                .font(.headline)
                            Text(log.summaryText)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                            Text(log.date, style: .date)
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }
                    }
                }
            }
            .navigationTitle("Inspection Logs")
            .navigationDestination(for: InspectionLog.ID.self) { id in
                if let log = inspectionStore.log(with: id) {
                    InspectionDetailView(log: log)
                } else {
                    Text("Log not found")
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}

#Preview {
    LogsListView()
        .environmentObject(InspectionLogStore.preview)
}

