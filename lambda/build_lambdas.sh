#!/bin/bash
set -e
cd "$(dirname "$0")"

declare -A LAMBDAS=(
    ["ingest"]="ingest.zip"
    ["worker"]="worker.zip"
    ["alert_logger"]="alert_logger.zip"
)

# Clean old zips
rm -f "${LAMBDAS[@]}"

# Package each Lambda
for lambda_dir in "${!LAMBDAS[@]}"; do
    zip_file="${LAMBDAS[$lambda_dir]}"
    echo "Packaging $lambda_dir → $zip_file"
    (cd "$lambda_dir" && zip -r "../$zip_file" .)
done

echo "SUCCESS: Created archives:"
ls -lh "${LAMBDAS[@]}"