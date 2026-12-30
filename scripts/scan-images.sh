#!/usr/bin/env bash
# Build both images and write the Trivy reports required by the brief.
# Uses a local trivy if it is on PATH, otherwise the official Trivy container.
# Usage (from the repository root, in Git Bash): bash scripts/scan-images.sh
set -euo pipefail

cd "$(dirname "$0")/.."

TRIVY_IMAGE="aquasec/trivy:0.77.0"

command -v docker >/dev/null || { echo "docker not found" >&2; exit 1; }

docker build -f api/Dockerfile      -t mealie-api:dev src
docker build -f frontend/Dockerfile -t mealie-frontend:dev src

# Run trivy: local binary if available, else the official container.
# MSYS_NO_PATHCONV stops Git Bash from rewriting the docker.sock path on Windows.
run_trivy() {
  if command -v trivy >/dev/null 2>&1; then
    trivy "$@"
  else
    MSYS_NO_PATHCONV=1 docker run --rm \
      -v //var/run/docker.sock:/var/run/docker.sock \
      "${TRIVY_IMAGE}" "$@"
  fi
}

trivy_version="$(run_trivy --version | head -n 1)"
scan_date="$(date -u +%Y-%m-%d)"

scan() {  # scan <image> <report file>
  local image="$1" report="$2"
  {
    echo "# Trivy report for ${image}"
    echo "# ${trivy_version}"
    echo "# Date (UTC): ${scan_date}"
    echo
    run_trivy image --no-progress "${image}"
  } > "${report}"
  echo "written: ${report}"
}

scan mealie-api:dev       trivy-api.txt
scan mealie-frontend:dev  trivy-frontend.txt

echo
echo "Add to README (Build section):"
echo "  Trivy: ${trivy_version#Version: }"
echo "  Date:  ${scan_date}"