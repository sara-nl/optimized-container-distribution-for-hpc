# Optimized Container Distribution for HPC (OCD4H)

This repository contains scripts and recipes for creating a distribution pipeline for optimized Apptainer/Singularity containers. The pipeline builds containers on the different nodes of Spider, pushes the containers to a container registry using ORAS, then publishes the containers on CVMFS.

Note: in its current state, the individual pipeline steps need to be run manually.

## Repo structure

* recipes: This directory contains recipes for building different software projects.
* scripts: This directory contains scripts for building, pushing, and publishing containers.

## Recipes

The recipes directory contains files for the different software packages that need to be distributed.

Each software subdirectory has the folowing files:

* metadata.yml: This file contains metadata.
* recipe.def: This file contains the Apptainer/Singularity recipe definition for building the container image.
* test.py: This file contains ReFrame tests for validating the container after building it.

## Scripts

The scripts directory contains the following subdirectories:

* build: contains scripts for building containers for the following microarchitectures on Spider:
  * AMD Bergamo
  * AMD Rome
  * Intel Ice Lake
* init: contains scripts for initializing the environment.
  * bash: This file contains a script for initializing the bash environment, which uses the other scripts in this directory to detect the system's microarchitecture. These scripts are adapted from the EESSI initialization scripts.
* push: contains scripts for pushing containers to a container registry.
* publish: contains scripts for publishing containers.
  * publication_list: This file contains a list of publications.
  * publish.sh: This file contains a script for publishing containers to CVMFS on softdrive.nl.
