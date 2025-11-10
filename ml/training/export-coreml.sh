#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 /path/to/best.pt [output-dir]"
  exit 1
fi

WEIGHTS="$(python -c 'import os,sys; print(os.path.abspath(sys.argv[1]))' "$1")"
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../" && pwd)"
YOLO_ROOT="${YOLO_ROOT:-$PROJECT_ROOT/yolov5}"
OUTPUT_ROOT="${2:-$PROJECT_ROOT/ios/PPEInspector/Resources/Models}"
REP_DATA_DIR="${REP_DATA_DIR:-$PROJECT_ROOT/ml/datasets/representative}"
METADATA_JSON="${METADATA_JSON:-$PROJECT_ROOT/ml/training/thresholds.json}"

if [[ ! -d "$YOLO_ROOT" ]]; then
  echo "Expected yolov5 repo at $YOLO_ROOT"
  exit 1
fi

mkdir -p "$OUTPUT_ROOT"
mkdir -p "$REP_DATA_DIR"

pushd "$YOLO_ROOT" >/dev/null
python export.py \
  --weights "$WEIGHTS" \
  --img 640 \
  --include coreml \
  --int8 \
  --optimize \
  --half False \
  --topk-all 100 \
  --iou-thres 0.45 \
  --nms \
  --agnostic-nms \
  --scale 0.5 \
  --max-wh 640 \
  --dynamic \
  --batch 1 \
  --device cpu \
  --simplify \
  --data data/ppe.yaml \
  --max-det 50 \
  --metadata "$METADATA_JSON" \
  --calib-path "$REP_DATA_DIR"

MODEL_PATH="$(ls -1 runs/train/*/weights/best.mlmodel 2>/dev/null | tail -n 1)"
if [[ -z "$MODEL_PATH" ]]; then
  echo "Core ML export not found."
  exit 1
fi

TARGET="$OUTPUT_ROOT/ppe-detector.mlmodel"
cp "$MODEL_PATH" "$TARGET"
echo "Copied model to $TARGET"
popd >/dev/null

