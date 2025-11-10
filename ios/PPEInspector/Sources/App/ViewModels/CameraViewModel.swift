import AVFoundation
import Combine
import CoreML
import Vision
import os.log
import SwiftUI

@MainActor
final class CameraViewModel: NSObject, ObservableObject {
    struct StateSummary {
        let title: String
        let subtitle: String?
        let status: Detection.Status
    }

    @Published private(set) var session = AVCaptureSession()
    @Published private(set) var visibleDetections: [Detection] = []
    @Published private(set) var missingClasses: [String] = []
    @Published private(set) var stateSummary: StateSummary = .init(title: "Initializing camera…", subtitle: nil, status: .uncertain)
    @Published var settings = DetectionSettings() {
        didSet {
            detectionPipeline?.update(settings: settings)
        }
    }

    let thermalStateMonitor = ProcessInfo.processInfo
    private let logger = Logger(subsystem: "com.example.PPEInspector", category: "CameraViewModel")
    private let queue = DispatchQueue(label: "CameraViewModel.SessionQueue", qos: .userInitiated)

    private var videoDeviceInput: AVCaptureDeviceInput?
    private var videoOutput = AVCaptureVideoDataOutput()
    private var detectionPipeline: DetectionPipeline?

    var modelVersion: String {
        detectionPipeline?.modelVersion ?? "Unknown"
    }

    var activeProfile: DetectionProfile = .fieldDefault

    override init() {
        super.init()
        detectionPipeline = DetectionPipeline(settings: settings, delegate: self)
    }

    func configure() async {
        do {
            try await requestCameraAccess()
            try configureSession()
            session.startRunning()
            updateSummary()
        } catch {
            stateSummary = .init(title: "Camera error", subtitle: error.localizedDescription, status: .missing)
            logger.error("Failed to configure camera: \(error.localizedDescription)")
        }
    }

    func captureSnapshot() {
        logger.log("Snapshot requested")
        // Placeholder: integrate Evidence capture once logging pipeline is ready
    }

    func apply(profile: DetectionProfile) {
        activeProfile = profile
        settings.confidenceThresholds = profile.confidenceThresholds
        settings.persistFrameCount = profile.persistFrames
        settings.minBoxAreas = profile.minBoxAreas
    }

    private func requestCameraAccess() async throws {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        switch status {
        case .authorized:
            return
        case .notDetermined:
            let granted = await AVCaptureDevice.requestAccess(for: .video)
            if !granted { throw CameraError.accessDenied }
        default:
            throw CameraError.accessDenied
        }
    }

    private func configureSession() throws {
        session.beginConfiguration()
        session.sessionPreset = .hd1280x720

        if let currentInput = videoDeviceInput {
            session.removeInput(currentInput)
        }

        guard let videoDevice = AVCaptureDevice.default(.builtInWideAngleCamera,
                                                        for: .video,
                                                        position: .back) else {
            throw CameraError.deviceUnavailable
        }
        let videoInput = try AVCaptureDeviceInput(device: videoDevice)
        guard session.canAddInput(videoInput) else {
            throw CameraError.cannotAddInput
        }
        session.addInput(videoInput)
        videoDeviceInput = videoInput

        if session.canAddOutput(videoOutput) {
            session.addOutput(videoOutput)
            videoOutput.setSampleBufferDelegate(self, queue: queue)
            videoOutput.alwaysDiscardsLateVideoFrames = true
            videoOutput.videoSettings = [
                kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
            ]
        } else {
            throw CameraError.cannotAddOutput
        }

        session.commitConfiguration()
    }

    private func updateSummary() {
        if missingClasses.isEmpty {
            stateSummary = .init(title: "All PPE detected", subtitle: nil, status: .compliant)
        } else {
            let subtitle = missingClasses.map { $0.capitalized }.joined(separator: ", ")
            stateSummary = .init(title: "Missing PPE", subtitle: subtitle, status: .missing)
        }
    }
}

extension CameraViewModel: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        detectionPipeline?.process(sampleBuffer: sampleBuffer)
    }
}

extension CameraViewModel: DetectionPipelineDelegate {
    func detectionPipeline(_ pipeline: DetectionPipeline, didUpdate detections: [Detection], missingClasses: [String]) {
        Task { @MainActor in
            self.visibleDetections = detections
            self.missingClasses = missingClasses
            self.updateSummary()
        }
    }
}

extension CameraViewModel {
    static let preview: CameraViewModel = {
        let model = CameraViewModel()
        model.visibleDetections = [
            Detection(label: "hard_hat", confidence: 0.92, boundingBox: CGRect(x: 0.15, y: 0.2, width: 0.22, height: 0.26), status: .compliant),
            Detection(label: "gloves", confidence: 0.31, boundingBox: CGRect(x: 0.58, y: 0.3, width: 0.18, height: 0.32), status: .missing)
        ]
        model.missingClasses = ["gloves"]
        model.stateSummary = .init(title: "Missing PPE", subtitle: "Gloves", status: .missing)
        return model
    }()
}

extension CameraViewModel.StateSummary {
    static let preview = CameraViewModel.StateSummary(title: "All PPE detected", subtitle: "Good job!", status: .compliant)
}

extension CameraViewModel {
    enum CameraError: LocalizedError {
        case accessDenied
        case deviceUnavailable
        case cannotAddInput
        case cannotAddOutput

        var errorDescription: String? {
            switch self {
            case .accessDenied: return "Camera permission denied."
            case .deviceUnavailable: return "Back camera unavailable."
            case .cannotAddInput: return "Cannot add camera input."
            case .cannotAddOutput: return "Cannot add video output."
            }
        }
    }
}

