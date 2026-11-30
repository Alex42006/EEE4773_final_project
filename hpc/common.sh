# Sourced by the sbatch scripts. GROUP defaults to your primary group.
GROUP=${GROUP:-$(id -gn)}
module load conda
eval "$(conda shell.bash hook)"   # make `conda activate` work in batch shells
if [ -z "${ENV_DIR:-}" ]; then
  ENV_DIR=/blue/$GROUP/$USER/envs/campus-scenes
  [ -d "$ENV_DIR" ] || ENV_DIR=$HOME/envs/campus-scenes    # setup_env.sh fallback location
fi
conda activate "$ENV_DIR"
# Put the pip-installed CUDA/cuDNN libraries (tensorflow[and-cuda]) first on the library path,
# so TensorFlow loads them instead of failing to find them / picking up system CUDA.
NV_DIR=$(python -c "import nvidia; print(list(nvidia.__path__)[0])" 2>/dev/null || true)
if [ -n "$NV_DIR" ]; then
  NV_LIBS=$(ls -d "$NV_DIR"/*/lib 2>/dev/null | tr '\n' ':')
  export NV_LIBS
  export LD_LIBRARY_PATH="${NV_LIBS}${LD_LIBRARY_PATH:-}"
fi
cd "$SLURM_SUBMIT_DIR"
export TF_CPP_MIN_LOG_LEVEL=2
mkdir -p logs
