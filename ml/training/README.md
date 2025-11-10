# YOLOv5 PPE Training Pipeline

This folder hosts the configuration, scripts, and conversion utilities for training a PPE detection model based on YOLOv5 and producing a Core ML artifact for on-device inference.

## Prerequisites

- Python 3.10
- PyTorch 2.2+ with CUDA for GPU training
- `ultralytics/yolov5` repo (submodule or cloned alongside this project)
- `coremltools` 7+
- Optional: `roboflow` + `fiftyone` for dataset ingestion and QA

## Setup

```bash
git clone https://github.com/ultralytics/yolov5.git
python -m venv .venv
source .venv/bin/activate
pip install -r yolov5/requirements.txt
pip install coremltools==7.0 onnx==1.15.0 onnxruntime
```

Symlink or copy the files in this directory into the YOLOv5 repo:

```
ln -s ../../ml/training/ppe.yaml yolov5/data/ppe.yaml
ln -s ../../ml/training/ppe-loss.yaml yolov5/data/hyp/ppe-loss.yaml
ln -s ../../ml/training/export-coreml.sh yolov5/export-coreml.sh
```

## Dataset Structure

```
datalake/
  images/
    train/*.jpg
    val/*.jpg
    test/*.jpg
  labels/
    train/*.txt
    val/*.txt
    test/*.txt
ml/datasets/
  train_manifest.txt  # absolute image paths for training
  val_manifest.txt
  test_manifest.txt
```

Update the `path` value in `ppe.yaml` to point at your dataset root (absolute path recommended).

## Training Command

```bash
python train.py --img 640 --batch 32 --epochs 200 \
  --data data/ppe.yaml --cfg models/yolov5s.yaml \
  --hyp data/hyp/ppe-loss.yaml --weights yolov5s.pt \
  --project runs/train --name ppe --exist-ok
```

Key settings:

- Enable mixed precision (`--device 0 --half`) when supported.
- Use class-specific confidence thresholds defined in `thresholds.json`.
- Consider freezing the first backbone layers for the initial epochs (`--freeze 10`).

## Evaluation

```bash
python val.py --data data/ppe.yaml --weights runs/train/ppe/weights/best.pt --img 640
```

Store confusion matrices, per-class precision/recall, and sample failure cases in `ml/datasets/reports/`.

## Core ML Conversion

Run the helper script to export the best weights, quantize, and package metadata:

```bash
bash export-coreml.sh runs/train/ppe/weights/best.pt
```

The resulting model is copied to `ios/PPEInspector/Resources/Models/ppe-detector.mlmodel`.

## Troubleshooting

- Divergent training? Re-check label quality and augmentations in `ppe-loss.yaml`.
- Slow inference on device? Try `yolov5n` or reduce input resolution to 512.
- Missing detections with small bounding boxes? Lower the per-class `minBoxArea` in `thresholds.json`.

