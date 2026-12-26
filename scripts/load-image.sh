#!/usr/bin/env bash
# Load a locally built image into a minikube profile.
# Usage: scripts/load-image.sh <minikube-profile> <image:tag>
set -euo pipefail

if [ "$#" -ne 2 ]; then
  echo "usage: $0 <minikube-profile> <image:tag>" >&2
  exit 2
fi

profile="$1"
image="$2"

minikube -p "$profile" image load --overwrite=true "$image"
