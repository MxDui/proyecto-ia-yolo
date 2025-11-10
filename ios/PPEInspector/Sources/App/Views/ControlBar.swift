import SwiftUI

struct ControlBar: View {
    var onCapture: () -> Void
    var onIssue: () -> Void

    var body: some View {
        HStack(spacing: 24) {
            ControlButton(
                title: "Capture Evidence",
                systemImage: "camera.circle.fill",
                action: onCapture
            )
            ControlButton(
                title: "Mark Issue",
                systemImage: "exclamationmark.triangle.fill",
                tint: .orange,
                action: onIssue
            )
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

private struct ControlButton: View {
    let title: String
    let systemImage: String
    var tint: Color = .accentColor
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: systemImage)
                    .font(.system(size: 36))
                Text(title)
                    .font(.footnote)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
        }
        .buttonStyle(.plain)
        .foregroundStyle(tint)
    }
}

#Preview {
    ControlBar(onCapture: {}, onIssue: {})
        .padding()
        .background(Color.black.opacity(0.8))
}

