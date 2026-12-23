#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
helm repo add jetstack https://charts.jetstack.io
helm repo add open-telemetry https://open-telemetry.github.io/opentelemetry-helm-charts
helm repo update
helm upgrade --install cert-manager jetstack/cert-manager -n cert-manager --create-namespace \
  --version "$CERT_MANAGER_VERSION" --set crds.enabled=true \
  --set replicaCount=1 --set webhook.replicaCount=1 --set cainjector.replicaCount=1
kubectl -n cert-manager rollout status deploy/cert-manager --timeout=240s
helm upgrade --install opentelemetry-operator open-telemetry/opentelemetry-operator \
  -n observability --version "$OTEL_OPERATOR_VERSION"
kubectl -n observability get pods
