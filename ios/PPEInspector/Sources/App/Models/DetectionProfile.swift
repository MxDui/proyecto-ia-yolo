import Foundation
import CoreGraphics

struct DetectionProfile: Identifiable, CaseIterable, Hashable {
    let id: UUID
    let displayName: String
    let confidenceThresholds: [String: Float]
    let persistFrames: Int
    let minBoxAreas: [String: CGFloat]

    init(id: UUID = UUID(),
         displayName: String,
         confidenceThresholds: [String: Float],
         persistFrames: Int,
         minBoxAreas: [String: CGFloat]) {
        self.id = id
        self.displayName = displayName
        self.confidenceThresholds = confidenceThresholds
        self.persistFrames = persistFrames
        self.minBoxAreas = minBoxAreas
    }
}

extension DetectionProfile {
    static let fieldDefault = DetectionProfile(
        displayName: "Field Default",
        confidenceThresholds: [
            "hard_hat": 0.45,
            "safety_vest": 0.40,
            "gloves": 0.35,
            "goggles": 0.45,
            "boots": 0.40,
            "harness": 0.50
        ],
        persistFrames: 8,
        minBoxAreas: [
            "hard_hat": 2400,
            "safety_vest": 4200,
            "gloves": 800,
            "goggles": 1200,
            "boots": 1600,
            "harness": 2600
        ]
    )

    static let lowLight = DetectionProfile(
        displayName: "Low Light",
        confidenceThresholds: fieldDefault.confidenceThresholds.mapValues { max($0 - 0.1, 0.25) },
        persistFrames: 10,
        minBoxAreas: fieldDefault.minBoxAreas
    )

    static let strict = DetectionProfile(
        displayName: "Strict Compliance",
        confidenceThresholds: fieldDefault.confidenceThresholds.mapValues { min($0 + 0.1, 0.85) },
        persistFrames: 6,
        minBoxAreas: fieldDefault.minBoxAreas
    )

    static var allCases: [DetectionProfile] {
        [.fieldDefault, .lowLight, .strict]
    }
}

