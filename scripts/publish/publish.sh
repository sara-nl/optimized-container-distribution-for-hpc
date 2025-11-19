#!/bin/bash

# Apptainer Image Pull and Publish to CVMFS Script
# Usage: ./pull_images.sh <image_list_file> <registry_address> <download_directory> <cvmfs_directory>

set -e  # Exit on error

# Check if required arguments are provided
if [ $# -lt 4 ]; then
    echo "Usage: $0 <image_list_file> <registry_address> <download_directory> <cvmfs_directory>"
    echo "Example: $0 images.txt cr.surf.nl/mcc-mcc/ocd4h /home/example/ocd4h /cvmfs/softdrive.nl/example"
    exit 1
fi

IMAGE_LIST="$1"
REGISTRY_ADDR="$2"
DOWNLOAD_DIR="$3"
CVMFS_DIR="$4"

# List with architectures assumed to be hosted in the registry
ARCHITECTURES=(
    "x86_64/amd/zen2"
    "x86_64/amd/zen4"
    "x86_64/intel/icelake"
)

# Check if image list file exists
if [ ! -f "$IMAGE_LIST" ]; then
    echo "Error: Image list file '$IMAGE_LIST' not found"
    exit 1
fi

# Create destination directory if it doesn't exist
mkdir -p "$DOWNLOAD_DIR"

# Check if apptainer is installed
if ! command -v apptainer &> /dev/null; then
    echo "Error: Apptainer is not installed or not in PATH"
    exit 1
fi

echo "----------------------------------------"
echo "Starting image pull process..."
echo "Reading from: $IMAGE_LIST"
echo "Pulling from: $REGISTRY_ADDR"
echo "Saving to: $DOWNLOAD_DIR"
echo "Publishing to: $CVMFS_DIR"
echo "----------------------------------------"
echo ""
# Counter for tracking progress
image_count=$(cat "$IMAGE_LIST" | sed '/^\s*#/d;/^\s*$/d' | wc -l)
arch_count=${#ARCHITECTURES[@]}
total_lines=$((image_count * arch_count))
current=0
failed=0

echo "----------------------------------------"
# Read file line by line
while IFS= read -r image || [ -n "$image" ]; do
    # Skip empty lines and comments
    if [ -z "$image" ] || [[ "$image" =~ ^[[:space:]]*# ]]; then
        continue
    fi

    for architecture in "${ARCHITECTURES[@]}"; do

        current=$((current + 1))
        echo "[$current/$total_lines] Processing: [$image] x [$architecture]"

        # Pull using oras
        # safe_name=$(echo "$image_clean" | tr '/:' '_')
        image_address="oras://${REGISTRY_ADDR}/${architecture}/${image}"
        output_dir="${DOWNLOAD_DIR}/${architecture}"
        output_file="${output_dir}/${full_image_name}"

        echo "  Pulling image: $image_address"
        echo "  Output file: ${output_file}"

        # Create output dir
        mkdir -p $output_dir

        # TODO: switch to --sandbox after Apptainer on Softdrive has been updated
        # if apptainer pull --sandbox --dir $output_dir $image $image_address then
        if apptainer pull --dir $output_dir $image $image_address; then
            echo "  ✓ Saved to: $output_file"
        else
            echo "  ✗ Failed to pull image $image_address ot $output_file"
            failed=$((failed + 1))
        fi
    done
    echo ""
done < "$IMAGE_LIST"
echo "----------------------------------------"
echo ""

echo "----------------------------------------"
echo "Image pulling complete!"
echo "Total images processed: $current"
echo "Failed: $failed"
echo "Successful: $((current - failed))"
echo "----------------------------------------"
echo ""

echo "----------------------------------------"
echo "Syncing files from $DOWNLOAD_DIR to $CVMFS_DIR"
if rsync -av --delete --force $DOWNLOAD_DIR $CVMFS_DIR; then
    echo "  ✓ Finished synchronization between $DOWNLOAD_DIR and $CVMFS_DIR"
else
    echo "  ✗ Failed to synchronize $DOWNLOAD_DIR and $CVMFS_DIR"
fi
echo "----------------------------------------"
echo ""
echo "----------------------------------------"
echo "Trigger softdrive publication command"
if /usr/local/bin/publish-my-softdrive; then
    echo "  ✓ Triggered softdrive publication command"
else
    echo "  ✗ Failed to trigger softdrive publication command"
fi
echo "Process complete!"
echo "----------------------------------------"
