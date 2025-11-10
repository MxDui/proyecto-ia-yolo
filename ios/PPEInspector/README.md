# PPEInspector iOS App

This directory contains the SwiftUI application that consumes the on-device PPE detection model. The project is defined via [XcodeGen](https://github.com/yonaskolb/XcodeGen); generate the Xcode project before opening in Xcode.

## Requirements

- Xcode 16+
- iOS 17 deployment target
- XcodeGen (install via `brew install xcodegen`)
- Swift 5.9 toolchain

## Generate the Project

```bash
cd ios/PPEInspector
xcodegen generate
open PPEInspector.xcodeproj
```

If you change `project.yml`, rerun `xcodegen generate`.

## Running on Device

1. Ensure camera usage description is set in `project.yml` (already configured).
2. Provide a signing team ID in `project.yml` or via Xcode project settings.
3. Build & run on an iPhone 14 Plus (recommended) or newer.

## Directory Layout

```
Sources/
  App/             ← SwiftUI entry point and feature views
  Support/         ← Info.plist, extensions, utilities
Resources/
  Config/          ← Detection thresholds and metadata JSON
  Models/          ← Place `ppe-detector.mlmodel`
Tests/
  AppTests/        ← XCTest targets
```

## Integrating the Model

Copy the exported `ppe-detector.mlmodel` (or compiled `.mlmodelc`) into `Resources/Models`. Xcode will bundle it with the app automatically.

