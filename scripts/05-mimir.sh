#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
helm repo add grafana https://grafana.github.io/helm-charts
helm repo update
echo "Warning: distributed Mimir may exceed the memory available in this lab."
helm upgrade --install mimir grafana/mimir-distributed -n observability \
  --version "$MIMIR_VERSION" -f "$ROOT/charts/mimir/values.yaml"
kubectl -n observability get pods
