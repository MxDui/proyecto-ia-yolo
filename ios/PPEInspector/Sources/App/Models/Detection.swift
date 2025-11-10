import CoreGraphics
import SwiftUI

struct Detection: Identifiable, Hashable {
    enum Status {
        case compliant
        case uncertain
        case missing
    }

    let id = UUID()
    let label: String
    let confidence: Float
    let boundingBox: CGRect
    let status: Status

    var confidenceText: String {
        String(format: "%.0f%%", confidence * 100)
    }

    func scaled(to size: CGSize) -> CGRect {
        CGRect(
            x: boundingBox.origin.x * size.width,
            y: (1 - boundingBox.origin.y - boundingBox.height) * size.height,
            width: boundingBox.width * size.width,
            height: boundingBox.height * size.height
        )
    }
}

extension Detection.Status {
    var color: Color {
        switch self {
        case .compliant: return .green
        case .uncertain: return .orange
        case .missing: return .red
        }
    }
}

