#!/usr/bin/env bash
# Remove this workflow's superseded master push artifacts after both builds pass.
set -euo pipefail

workflow_runs="repos/$GITHUB_REPOSITORY/actions/workflows/build-openwrt-packages.yml/runs"
run_ids=$(gh api --paginate \
    "$workflow_runs?branch=master&event=push&status=completed&per_page=100" \
    --jq ".workflow_runs[] | select(.run_number < $GITHUB_RUN_NUMBER) | .id")

# Run numbers stay unchanged on reruns. An older rerun must not delete newer packages.
for run_id in $run_ids; do
    artifact_ids=$(gh api --paginate \
        "repos/$GITHUB_REPOSITORY/actions/runs/$run_id/artifacts?per_page=100" \
        --jq '.artifacts[] | select(.name | startswith("uspot-openwrt-")) | .id')
    for artifact_id in $artifact_ids; do
        gh api --method DELETE "repos/$GITHUB_REPOSITORY/actions/artifacts/$artifact_id"
    done
done
