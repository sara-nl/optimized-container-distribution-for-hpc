#!/bin/bash
#SBATCH -c 16 --constraint=rome
echo "start apptainer build script"
singularity build --fakeroot --writable-tmpfs \
    /home/surfadvisors-tkok/container_build_tests/images/linc_amd_rome.sif \
    /home/surfadvisors-tkok/container_build_tests/recipes/LINC/recipe.def
echo "end apptainer build script"
