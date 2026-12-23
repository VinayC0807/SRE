#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update
helm upgrade --install prometheus prometheus-community/prometheus -n observability \
  --version "$PROMETHEUS_VERSION" -f "$ROOT/charts/prometheus/values.yaml"
kubectl -n observability get pods
