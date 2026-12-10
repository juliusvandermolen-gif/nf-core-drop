#!/bin/bash
#SBATCH --job-name=drop_fraser2_1
#SBATCH --partition=all
#SBATCH --cpus-per-task=2
#SBATCH --mem=8G
#SBATCH --time=48:00:00
#SBATCH --mail-user="j.m.van_der_molen@lumc.nl"
#SBATCH --mail-type="ALL"
#SBATCH --output=/exports/sascstudent/jmvandermolen1/Logs/FRASER_logs/FRASER2_patient_logs/%x_%j.out
#SBATCH --error=/exports/sascstudent/jmvandermolen1/Logs/FRASER_logs/FRASER2_patient_logs/%x_%j.err

# Variables
BASE=/exports/sascstudent/jmvandermolen1    #Starting point of personal directory SASC

PIPELINE=$BASE/Developer/nf-core-drop 
PARAMS=$PIPELINE/Params/FRASER2_params.yaml
CONFIG=$PIPELINE/conf/FRASER2.config
TMP=$BASE/drop_tmp
WORKDIR=$TMP/work
CONTAINERS=$BASE/containers #Singularity images (.img) with packages
SINGULARITY_MODULE="container/singularity/3.11.4/gcc.8.5.0"
CONDA_ENV="$BASE/conda_envs/nf-core-25-10"


# Loading singularity
module load "$SINGULARITY_MODULE"

# Conda environment for nextflow
source "$(conda info --base)/etc/profile.d/conda.sh"
conda activate "$CONDA_ENV"

# Will stop script if code fails
set -euo pipefail

mkdir -p "$TMP" "$CONTAINERS/cache"
cd "$TMP"
export NXF_SINGULARITY_CACHEDIR="$CONTAINERS"
export SINGULARITY_CACHEDIR="$CONTAINERS/cache"
export TMPDIR="$TMP/tmp"
mkdir -p "$TMPDIR"

nextflow run "$PIPELINE" \
    -profile singularity,shark \
    -c "$CONFIG" \
    -params-file "$PARAMS" \
    -work-dir "$WORKDIR" \
    -resume