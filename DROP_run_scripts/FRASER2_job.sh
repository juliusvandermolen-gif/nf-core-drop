#!/bin/bash
#SBATCH --job-name=FRASER2_24samples_nf_5
#SBATCH --partition="all"
#SBATCH --dependency=singleton
#SBATCH --cpus-per-task=2
#SBATCH --mem=8G
#SBATCH --time=24:00:00
#SBATCH --mail-user="j.m.van_der_molen@lumc.nl"
#SBATCH --mail-type="ALL"
#SBATCH --output=/exports/sascstudent/jmvandermolen1/Logs/FRASER_logs/%x_%j_2.out
#SBATCH --error=/exports/sascstudent/jmvandermolen1/Logs/FRASER_logs/%x_%j_2.err

#Extracting pipeline step from argument
PHASE="${1:-}"
case "$PHASE" in
    counting|fitting|results) ;;
    *) echo "Usage: sbatch run_FRASER2.sbatch <counting|fitting|results>" >&2; exit 1 ;;
esac

# Variables
BASE=/exports/sascstudent/jmvandermolen1    #Starting point of personal directory SASC

PIPELINE=$BASE/Developer/nf-core-drop 
PARAMS=$PIPELINE/Params/FRASER2_params.yaml
CONFIG=$PIPELINE/conf/FRASER2_main_conf.config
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
export NXF_SINGULARITY_CACHEDIR="$CONTAINERS"   #Export also shows variables to packages like nextflow and singularity
export SINGULARITY_CACHEDIR="$CONTAINERS/cache"
export TMPDIR="$TMP/tmp"
mkdir -p "$TMPDIR"

#-profile = Configuration profiles in different configuration(s) files(-c and nextflow.config) with run information(steps, compute criteria, etc.) are stored in the conf folder.

nextflow run "$PIPELINE" \
    -profile singularity,shark,"$PHASE" \
    -c "$CONFIG" \
    -params-file "$PARAMS" \
    -work-dir "$WORKDIR" \
    -resume

echo "Pipeline finished with ${PHASE} step"