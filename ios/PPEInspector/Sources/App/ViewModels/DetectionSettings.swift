import Foundation
import CoreGraphics

struct DetectionSettings {
    var confidenceThresholds: [String: Float] = DetectionProfile.fieldDefault.confidenceThresholds
    var persistAcrossFrames: Bool = true
    var persistFrameCount: Int = DetectionProfile.fieldDefault.persistFrames
    var minBoxAreas: [String: CGFloat] = DetectionProfile.fieldDefault.minBoxAreas
}

