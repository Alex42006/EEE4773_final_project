# Sourced by the sbatch scripts. GROUP defaults to your primary group.
GROUP=${GROUP:-$(id -gn)}
module load conda
eval "$(conda shell.bash hook)"   # make `conda activate` work in batch shells
conda activate /blue/$GROUP/$USER/envs/campus-scenes
cd "$SLURM_SUBMIT_DIR"
export TF_CPP_MIN_LOG_LEVEL=2
mkdir -p logs
