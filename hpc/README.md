# Running on HiPerGator

Jobs and storage use your **primary group**, which is Slurm's default account. `id -gn` prints it, and
the scripts use it automatically. Below, `<group>` means that name. The partition names, `module load conda` and `/blue` paths follow
the usual HiPerGator layout. If a job is rejected, check them with `sinfo -s` and `module spider conda`.

## 1. Get the code and data there (once)

```bash
ssh <gatorlink>@hpg.rc.ufl.edu
cd /blue/$(id -gn)/$USER    # if this fails (missing / permission denied): cd ~
git clone https://github.com/ethankrol/EEE4773_final_project.git && cd EEE4773_final_project
git checkout improved-classifier
```

The data files are about 94 MB. If they aren't in git, copy them from your laptop:

```bash
scp data/*.npy <gatorlink>@hpg.rc.ufl.edu:/blue/<group>/<gatorlink>/EEE4773_final_project/data/
```

## 2. Create the GPU environment (once, ~10 min)

```bash
bash hpc/setup_env.sh
```

Check that TensorFlow sees a GPU, using a short interactive GPU session:

```bash
srun --partition=gpu --gpus=1 --mem=8gb --time=00:10:00 --pty bash
module load conda && conda activate /blue/$(id -gn)/$USER/envs/campus-scenes   # or ~/envs/campus-scenes
python -c "import tensorflow as tf; print(tf.config.list_physical_devices('GPU'))"
exit
```

## 3. Train the final models

```bash
bash hpc/submit_train.sh
```

This submits:
- 5 GPU jobs in parallel, one CNN each (`models/cnn_0..4.keras`)
- 1 CPU job for the SVM (`models/svm.joblib`)
- a finalize job that starts after both. It writes `models/fusion.json` and runs `test.py` as a check.

Monitor with `squeue -u $USER` and read the output in `logs/`.

## 4. Cross-validation / ablations (for the report)

Each run takes about 5–10 minutes once the jobs start, and all 5 folds run in parallel:

```bash
bash hpc/submit_cv.sh base                          # reproduce the baseline
bash hpc/submit_cv.sh noaug --no-aug                # no augmentation
bash hpc/submit_cv.sh nomix --mix-prob 0            # no MixUp/CutMix
bash hpc/submit_cv.sh nols --label-smoothing 0      # no label smoothing
bash hpc/submit_cv.sh res160 --image-size 160       # higher resolution
bash hpc/submit_cv.sh notta --no-tta                # no flip TTA
```

Results land in `results/cnn_<tag>/metrics.json`. Then run `python -m src.experiments.fusion --cnn <tag>`
to get the fused numbers.

## 5. Bring results back

```bash
scp -r <gatorlink>@hpg.rc.ufl.edu:/blue/<group>/<gatorlink>/EEE4773_final_project/{models,results} .
```
