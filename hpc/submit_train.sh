#!/bin/bash
# Submit the whole final training: 5 CNNs (parallel GPU array) + SVM, then finalize.
# Usage:  bash hpc/submit_train.sh
set -euo pipefail
GROUP=${GROUP:-$(id -gn)}   # default: your primary group (same as Slurm's default account)
export GROUP
A=()   # default account/QOS; to use another: A=(--account=X --qos=X)
cnn=$(sbatch --parsable "${A[@]}" hpc/train_cnn.sbatch)
svm=$(sbatch --parsable "${A[@]}" hpc/train_svm.sbatch)
fin=$(sbatch --parsable "${A[@]}" --dependency=afterok:$cnn:$svm hpc/finalize.sbatch)
echo "submitted: cnn array $cnn, svm $svm, finalize $fin (runs after both)"
