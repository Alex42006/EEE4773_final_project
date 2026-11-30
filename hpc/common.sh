# Sourced by the sbatch scripts. GROUP defaults to your primary group.
GROUP=${GROUP:-$(id -gn)}
module load conda
eval "$(conda shell.bash hook)"   # make `conda activate` work in batch shells
if [ -z "${ENV_DIR:-}" ]; then
  ENV_DIR=/blue/$GROUP/$USER/envs/campus-scenes
  [ -d "$ENV_DIR" ] || ENV_DIR=$HOME/envs/campus-scenes    # setup_env.sh fallback location
fi
conda activate "$ENV_DIR"
cd "$SLURM_SUBMIT_DIR"
export TF_CPP_MIN_LOG_LEVEL=2
mkdir -p logs
