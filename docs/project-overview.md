# Project Overview

## Goal

Deliver an iOS PPE inspection assistant that runs object detection locally on iPhone 14 Plus (A15) hardware, highlighting missing protection equipment in real time for field workers without sending camera data off-device.

## Core Deliverables

- YOLOv5 training pipeline tuned for PPE detection (hard hat, safety vest, gloves, goggles, boots, harness, optional ear protection).
- Core ML model (`ppe-detector.mlmodel`) packaged for on-device inference with quantized INT8 weights.
- SwiftUI app (`PPEInspector`) featuring camera preview, live compliance overlays, inspection logging, and offline-first syncing.
- Documentation covering dataset curation, retraining steps, UX guidelines, and deployment best practices.

## Milestones

1. **Dataset Preparation**
   - Source and label at least 6k images with balanced PPE scenarios.
   - Produce split manifests (`train.txt`, `val.txt`, `test.txt`) and verify annotation quality.
2. **Model Training**
   - Configure YOLOv5 small model (`yolov5s`) with custom `ppe.yaml`.
   - Train with augmentations reflecting job-site conditions; export Core ML INT8 model.
3. **App Foundation**
   - Scaffold SwiftUI app with MVVM architecture, camera pipeline, and detection overlay placeholders.
   - Implement persistence (CoreData + CloudKit), inspection workflows, and reporting views.
4. **Device Validation**
   - Profile on iPhone 14 Plus for latency (<85 ms/inference) and thermal stability.
   - Conduct field tests with pilot users; gather feedback for UX adjustments.

## Non-Goals (for now)

- Remote inference or live streaming to the cloud.
- Android or cross-platform support.
- Centralized dashboard; will be addressed in a future phase.

## References

- [YOLOv5 Docs](https://docs.ultralytics.com)
- [Core ML Tools Conversion Guide](https://coremltools.readme.io/docs/pytorch-conversion)
- [Apple Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/)

