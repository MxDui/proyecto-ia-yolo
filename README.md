# PPE Detection iOS App

This repository seeds an end-to-end project for building an on-device PPE (Personal Protective Equipment) detection experience targeting iPhone 14 Plus and newer devices. It combines a YOLOv5-based training pipeline with a SwiftUI application that runs inference locally via Core ML.

## Repository Layout

```
/docs              ← research notes, UX flows, data collection guides
/ml
  ├─ datasets      ← dataset manifests, label maps, augmentation configs
  ├─ notebooks     ← exploratory notebooks (Jupyter)
  └─ training      ← YOLOv5 configuration, scripts, exports
/ios
  └─ PPEInspector  ← SwiftUI + Vision/CoreML iOS app
```

## Getting Started

1. Review `/docs/project-overview.md` for scope, milestones, and device targets.
2. Follow `/ml/training/README.md` to prepare the dataset and train/export the Core ML model.
3. Open the Xcode project in `/ios/PPEInspector/PPEInspector.xcodeproj`, run on an iPhone 14 Plus, and iterate on the inspection UX.

## How to Run

### 1. Generate the Xcode project

```bash
cd /Users/david/projects/yolo/ios/PPEInspector
brew install xcodegen   # if not already installed
xcodegen generate
open PPEInspector.xcodeproj
```

### 2. Configure signing

- In Xcode, select the `PPEInspector` target.
- Under *Signing & Capabilities*, supply your Apple Developer team.
- Ensure `iOS Deployment Target` remains at 17.0 or adjust to your device’s iOS version.

### 3. Deploy to the device

- Connect the iPhone 14 Plus (or newer) via USB or Wi‑Fi.
- Select the device from Xcode’s run destination menu.
- Build and run; the app launches with a placeholder detection pipeline until `ppe-detector.mlmodel` is added.

### 4. Add the Core ML model (after training)

- Export the trained model using `ml/training/export-coreml.sh`.
- Copy the resulting `ppe-detector.mlmodel` into `/Users/david/projects/yolo/ios/PPEInspector/Resources/Models/`.
- Rebuild the app; live detection and overlays will use the bundled model.

All model inference is performed on-device; no camera frames leave the handset. Cloud synchronization of inspection logs is optional and disabled by default.

