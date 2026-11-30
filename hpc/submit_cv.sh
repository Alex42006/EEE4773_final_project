#!/bin/bash
# Submit a 5-fold CNN CV run (parallel) + merge step.
# Usage:  bash hpc/submit_cv.sh <tag> [cnn_cv flags]
#   e.g.  bash hpc/submit_cv.sh noaug --no-aug
set -euo pipefail
GROUP=${GROUP:-$(id -gn)}   # default: your primary group (same as Slurm's default account)
export GROUP
TAG=${1:?tag required}; shift
A=()   # default account/QOS; to use another: A=(--account=X --qos=X)
folds=$(sbatch --parsable "${A[@]}" hpc/cnn_cv.sbatch "$TAG" "$@")
merge=$(sbatch --parsable "${A[@]}" --dependency=afterok:$folds --job-name=campus-merge \
        --cpus-per-task=2 --mem=8gb --time=00:15:00 --output="logs/merge_${TAG}_%j.out" \
        --wrap="source hpc/common.sh && python -u -m src.experiments.cnn_cv --tag $TAG --merge $*")
echo "submitted: folds $folds, merge $merge -> results/cnn_${TAG}/metrics.json"
