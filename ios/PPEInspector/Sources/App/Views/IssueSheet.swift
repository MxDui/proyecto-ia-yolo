import SwiftUI

struct IssueSheet: View {
    let currentIssues: [String]
    var onSave: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var note: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Missing PPE") {
                    if currentIssues.isEmpty {
                        Text("No missing items detected.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(currentIssues, id: \.self) { item in
                            Label(item.capitalized, systemImage: "xmark.circle")
                                .foregroundStyle(.red)
                        }
                    }
                }
                Section("Notes") {
                    TextField("Add detail", text: $note, axis: .vertical)
                        .lineLimit(3, reservesSpace: true)
                }
            }
            .navigationTitle("Log Issue")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(note)
                        dismiss()
                    }
                    .disabled(note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && currentIssues.isEmpty)
                }
            }
        }
    }
}

#Preview {
    IssueSheet(currentIssues: ["gloves", "harness"]) { _ in }
}

