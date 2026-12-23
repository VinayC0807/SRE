#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
helm repo add grafana https://grafana.github.io/helm-charts
helm repo update
helm upgrade --install tempo grafana/tempo -n observability \
  --version "$TEMPO_VERSION" -f "$ROOT/charts/tempo/values.yaml"
kubectl -n observability get pods
