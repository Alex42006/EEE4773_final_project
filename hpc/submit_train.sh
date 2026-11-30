#!/bin/bash
# Submit the whole final training: 5 CNNs (parallel GPU array) + SVM, then finalize.
# Usage:  bash hpc/submit_train.sh
set -euo pipefail
# GROUP=eel5840 bash hpc/submit_...  -> bill to that account/QOS and use /blue/eel5840/$USER.
# Without GROUP: your primary group and Slurm's default account.
if [ -n "${GROUP:-}" ]; then A=(--account="$GROUP" --qos="$GROUP"); else A=(); GROUP=$(id -gn); fi
export GROUP
# GPU partition: PARTITION=<name> overrides the "gpu" default in the .sbatch files (see `sinfo -s`).
G=(); [ -n "${PARTITION:-}" ] && G=(--partition="$PARTITION")
cnn=$(sbatch --parsable "${A[@]}" "${G[@]}" hpc/train_cnn.sbatch)
svm=$(sbatch --parsable "${A[@]}" hpc/train_svm.sbatch)
fin=$(sbatch --parsable "${A[@]}" --dependency=afterok:$cnn:$svm hpc/finalize.sbatch)
echo "submitted: cnn array $cnn, svm $svm, finalize $fin (runs after both)"
