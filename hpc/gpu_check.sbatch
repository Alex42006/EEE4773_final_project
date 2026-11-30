#!/bin/bash
#SBATCH --job-name=gpu-check
#SBATCH --account=eel5840
#SBATCH --qos=eel5840
#SBATCH --partition=hpg-turin
#SBATCH --gpus=1
#SBATCH --cpus-per-task=2
#SBATCH --mem=8gb
#SBATCH --time=00:15:00
#SBATCH --output=logs/gpu_check_%j.out
# One-shot diagnosis of "TensorFlow sees no GPU". Usage: sbatch hpc/gpu_check.sbatch
export GROUP=${GROUP:-eel5840}
source hpc/common.sh
export TF_CPP_MIN_LOG_LEVEL=0
TEST='import tensorflow as tf; print("RESULT", tf.config.list_physical_devices("GPU"))'
FILTER='RESULT|dlopen|Could not|Cannot|cannot open|\.so|undefined symbol|version'

echo "== GPU";            nvidia-smi -L
echo "== python";         which python; python -c "import tensorflow as tf; print('tf', tf.__version__, tf.sysconfig.get_build_info().get('cuda_version'), tf.sysconfig.get_build_info().get('cudnn_version'))" 2>/dev/null
echo "== LD_LIBRARY_PATH (with pip CUDA libs, set in common.sh)"; echo "$LD_LIBRARY_PATH" | tr ':' '\n'
echo; echo "== TEST A: current job setup"
python -c "$TEST" 2>&1 | grep -E "$FILTER"
echo; echo "== TEST B: only pip CUDA libs on LD_LIBRARY_PATH (conda env only)"
[ -n "${NV_LIBS:-}" ] && LD_LIBRARY_PATH=$NV_LIBS python -c "$TEST" 2>&1 | grep -E "$FILTER"
echo; echo "== TEST C: HiPerGator tensorflow modules available"
module -t spider tensorflow 2>&1 | head -20
