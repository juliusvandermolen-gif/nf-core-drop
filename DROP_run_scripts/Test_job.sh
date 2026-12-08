#!/bin/bash
#SBATCH --job-name=nf-core_testrun_PCA1
#SBATCH --partition=short
#SBATCH --cpus-per-task=8
#SBATCH --mem=32G
#SBATCH --time=01:00:00
#SBATCH --mail-user="j.m.van_der_molen@lumc.nl"
#SBATCH --mail-type="ALL"
#SBATCH --output=%x_%j.out
#SBATCH --error=%x_%j.err

#Params
BASE=/exports/sascstudent/jmvandermolen1    #Starting point of personal directory SASC
PIPELINE=$BASE/Developer/nf-core-drop   #nf-core Drop pipeline directory
TMP_RUN=$BASE/drop_tmp  #Temporary files where some are deleted after run
CONTAINERS=$BASE/containers #Container stores software image(.img). Sort of mini Linux system where R and FRASER is stored
SINGULARITY_MODULE="container/singularity/3.11.4/gcc.8.5.0" #Module path singularity
CONDA_ENV="$BASE/conda_envs/nf-core-25-10"  #Conda env path
METHOD="PCA"

#Load software and environment
module load "$SINGULARITY_MODULE"
source "$(conda info --base)/etc/profile.d/conda.sh"
conda activate "$CONDA_ENV"

#Create directory's 
mkdir -p "$TMP_RUN" "$CONTAINERS"
cd "$TMP_RUN" || exit 1
export NXF_SINGULARITY_CACHEDIR="$CONTAINERS"
export SINGULARITY_CACHEDIR="$CONTAINERS/cache"

#Testrun SPLICING
nextflow run "$PIPELINE" \
    -profile test,singularity \
    -qs 4 \
    --ae_skip --mae_skip \
    --as_implementation $METHOD \
    --as_use_grid_search_to_obtain_q \
    --as_max_tested_dimension_proportion 4 \
    --outdir "$BASE/output/FRASER2/testdata_$METHOD" \
    -resume