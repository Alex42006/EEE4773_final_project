#!/bin/bash
#SBATCH --job-name=campus-cnn
#SBATCH --partition=gpu
#SBATCH --gpus=1
#SBATCH --cpus-per-task=8
#SBATCH --mem=24gb
#SBATCH --time=01:00:00
#SBATCH --array=0-4
#SBATCH --output=logs/%x_%A_%a.out
# One final-model CNN per array task (ensemble member = array index).
source hpc/common.sh
python -u train.py --cnn-seed "$SLURM_ARRAY_TASK_ID"
