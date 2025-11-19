#!/bin/bash
#SBATCH -c 16

apptainer push \
    /home/surfadvisors-tkok/container_build_tests/images/linc_amd_bergamo.sif \
    oras://cr.surf.nl/mcc-mcc/ocd4h/x86_64/amd/zen4/linc:1.0.0

apptainer push \
    /home/surfadvisors-tkok/container_build_tests/images/linc_amd_rome.sif \
    oras://cr.surf.nl/mcc-mcc/ocd4h/x86_64/amd/zen2/linc:1.0.0

apptainer push \
    /home/surfadvisors-tkok/container_build_tests/images/linc_intel_icelake.sif \
    oras://cr.surf.nl/mcc-mcc/ocd4h/x86_64/intel/icelake/linc:1.0.0
