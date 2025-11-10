import XCTest
@testable import PPEInspector

final class CameraViewModelTests: XCTestCase {
    func testApplyProfileUpdatesSettings() {
        let viewModel = CameraViewModel()
        let strict = DetectionProfile.strict
        viewModel.apply(profile: strict)
        XCTAssertEqual(viewModel.settings.persistFrameCount, strict.persistFrames)
        XCTAssertEqual(viewModel.settings.confidenceThresholds["hard_hat"], strict.confidenceThresholds["hard_hat"])
    }
}

