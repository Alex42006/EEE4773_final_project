#!/bin/bash
# One-time setup on HiPerGator: GPU-enabled conda env under /blue.
# Usage (on a login node):  bash hpc/setup_env.sh [group]
set -euo pipefail
GROUP=${1:-$(id -gn)}   # default: your primary group
ENV_DIR=/blue/$GROUP/$USER/envs/campus-scenes
module load conda
conda env create -p "$ENV_DIR" -f environment.yml
conda run -p "$ENV_DIR" pip install "tensorflow[and-cuda]==2.21.0"
echo "Env ready: conda activate $ENV_DIR"
