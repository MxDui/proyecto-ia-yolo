import SwiftUI

struct DetectionOverlayView: View {
    let detections: [Detection]

    var body: some View {
        GeometryReader { proxy in
            Canvas { context, size in
                for detection in detections {
                    let rect = detection.scaled(to: size)
                    let roundedRect = RoundedRectangle(cornerRadius: 12)
                        .path(in: rect)
                    context.stroke(roundedRect, with: .color(detection.status.color), lineWidth: 3)

                    let label = Text("\(detection.label) \(detection.confidenceText)")
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(.thinMaterial, in: Capsule())

                    context.draw(label, at: CGPoint(x: rect.midX, y: rect.minY - 16))
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .allowsHitTesting(false)
    }
}

#Preview {
    DetectionOverlayView(detections: [
        Detection(label: "hard_hat", confidence: 0.92, boundingBox: CGRect(x: 0.2, y: 0.2, width: 0.2, height: 0.2), status: .compliant),
        Detection(label: "gloves", confidence: 0.31, boundingBox: CGRect(x: 0.6, y: 0.4, width: 0.15, height: 0.25), status: .missing)
    ])
}

