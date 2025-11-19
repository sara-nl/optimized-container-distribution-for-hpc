#!/bin/bash
#SBATCH -c 16 --constraint=icelake --partition gpu_a100_22c
echo "start apptainer build script"
singularity build --fakeroot --writable-tmpfs \
    /home/surfadvisors-tkok/container_build_tests/images/linc_intel_icelake.sif \
    /home/surfadvisors-tkok/container_build_tests/recipes/LINC/recipe.def
echo "end apptainer build script"
