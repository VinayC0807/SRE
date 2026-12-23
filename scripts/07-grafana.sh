#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
helm repo add grafana https://grafana.github.io/helm-charts
helm repo update
kubectl -n observability create secret generic grafana-admin \
  --from-literal=admin-user=admin --from-literal=admin-password="$(openssl rand -hex 16)" \
  --dry-run=client -o yaml | kubectl apply -f -
helm upgrade --install grafana grafana/grafana -n observability \
  --version "$GRAFANA_VERSION" -f "$ROOT/charts/grafana/values.yaml"
kubectl -n observability get pods
