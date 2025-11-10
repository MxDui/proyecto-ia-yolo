# Dataset Preparation

Use this folder to track dataset manifests, QA reports, and representative calibration frames.

## Steps

1. **Collect Sources**
   - Open Images PPE subset (`hardhat`, `vest`, `boots`, `gloves`, `person`).
   - Roboflow PPE datasets.
   - In-house captures across varied lighting and camera angles.
2. **Labeling Guidelines**
   - Draw tight bounding boxes around PPE items; include entire object even if partially occluded.
   - Use consistent class names: `hard_hat`, `safety_vest`, `gloves`, `goggles`, `boots`, `harness`, optional `ear_protection`.
   - Capture negative examples (workers without PPE) for robust detection.
3. **Splits**
   - Maintain `train_manifest.txt`, `val_manifest.txt`, and `test_manifest.txt` with absolute image paths.
   - Ensure each split has balanced PPE presence and lighting conditions.
4. **Representative Dataset**
   - Store 100–200 frames in `representative/` for Core ML INT8 calibration (varied lighting + PPE coverage).
   - Keep JPEG or PNG frames sized to training resolution (640×640 recommended).
5. **QA**
   - Generate summary reports in `reports/` (e.g., class distribution, blur scores).

## Folder Layout

```
datasets/
  representative/        # Used by Core ML calibration
  reports/               # QA outputs and metrics
  train_manifest.txt
  val_manifest.txt
  test_manifest.txt
```

