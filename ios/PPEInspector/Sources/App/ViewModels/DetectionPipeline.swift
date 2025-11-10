import AVFoundation
import CoreML
import Vision
import os.log

protocol DetectionPipelineDelegate: AnyObject {
    func detectionPipeline(_ pipeline: DetectionPipeline, didUpdate detections: [Detection], missingClasses: [String])
}

final class DetectionPipeline {
    private let logger = Logger(subsystem: "com.example.PPEInspector", category: "DetectionPipeline")
    private var visionModel: VNCoreMLModel?
    private var visionRequest: VNCoreMLRequest?
    private var lastDetections: [String: Int] = [:]
    private var frameCounter: Int = 0
    private let inputResolution: CGFloat = 640

    private(set) var settings: DetectionSettings
    weak var delegate: DetectionPipelineDelegate?

    private let detectionQueue = DispatchQueue(label: "DetectionPipeline.Queue", qos: .userInitiated)

    init(settings: DetectionSettings, delegate: DetectionPipelineDelegate?) {
        self.settings = settings
        self.delegate = delegate
        configureModel()
    }

    var modelVersion: String {
        (visionModel?.model.modelDescription.metadata[.versionString] as? String) ?? "dev"
    }

    func update(settings: DetectionSettings) {
        self.settings = settings
    }

    func process(sampleBuffer: CMSampleBuffer) {
        guard let visionRequest else {
            emitFallbackDetections()
            return
        }

        frameCounter += 1

        guard let pixelBuffer = sampleBuffer.imageBuffer else {
            return
        }

        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .up, options: [:])
        detectionQueue.async {
            do {
                try handler.perform([visionRequest])
            } catch {
                self.logger.error("Vision request failed: \(error.localizedDescription)")
            }
        }
    }

    private func configureModel() {
        guard let modelURL = Bundle.main.url(forResource: "ppe-detector", withExtension: "mlmodelc") else {
            logger.warning("ppe-detector.mlmodelc missing; using mock detections.")
            visionModel = nil
            visionRequest = nil
            return
        }

        do {
            let compiledModel = try MLModel(contentsOf: modelURL)
            visionModel = try VNCoreMLModel(for: compiledModel)
            visionRequest = VNCoreMLRequest(model: visionModel!) { [weak self] request, _ in
                guard let self else { return }
                self.handle(request: request)
            }
            visionRequest?.imageCropAndScaleOption = .scaleFill
        } catch {
            logger.error("Failed to load Core ML model: \(error.localizedDescription)")
        }
    }

    private func handle(request: VNRequest) {
        guard let results = request.results as? [VNRecognizedObjectObservation] else {
            DispatchQueue.main.async {
                self.delegate?.detectionPipeline(self, didUpdate: [], missingClasses: Array(self.settings.confidenceThresholds.keys))
            }
            return
        }

        let detections = results.compactMap { observation -> Detection? in
            guard let label = observation.labels.first?.identifier else { return nil }
            let confidence = observation.confidence
            let threshold = settings.confidenceThresholds[label, default: 0.4]
            let minArea = settings.minBoxAreas[label, default: 1800]
            let areaPixels = observation.boundingBox.width * observation.boundingBox.height * inputResolution * inputResolution

            let status: Detection.Status
            if confidence >= threshold && areaPixels >= CGFloat(minArea) {
                status = .compliant
            } else if confidence >= threshold * 0.8 {
                status = .uncertain
            } else {
                status = .missing
            }

            return Detection(
                label: label,
                confidence: confidence,
                boundingBox: observation.boundingBox,
                status: status
            )
        }

        let missing = computeMissingClasses(from: detections)

        DispatchQueue.main.async {
            self.delegate?.detectionPipeline(self, didUpdate: detections, missingClasses: missing)
        }
    }

    private func computeMissingClasses(from detections: [Detection]) -> [String] {
        guard settings.persistAcrossFrames else {
            return settings.confidenceThresholds.keys.filter { label in
                !detections.contains { $0.label == label && $0.status == .compliant }
            }
        }

        var counts = lastDetections
        for key in settings.confidenceThresholds.keys {
            let hasCompliant = detections.contains { $0.label == key && $0.status == .compliant }
            if hasCompliant {
                counts[key] = 0
            } else {
                counts[key, default: 0] += 1
            }
        }

        lastDetections = counts

        return counts.compactMap { label, count in
            count >= settings.persistFrameCount ? label : nil
        }
    }

    private func emitFallbackDetections() {
        let missing = Array(settings.confidenceThresholds.keys)
        DispatchQueue.main.async {
            self.delegate?.detectionPipeline(self, didUpdate: [], missingClasses: missing)
        }
    }
}

