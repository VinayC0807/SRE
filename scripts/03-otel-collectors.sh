#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
kubectl apply -f "$ROOT/opentelemetry/instrumentation/python.yaml"
kubectl apply -f "$ROOT/charts/otel-gateway/manifests.yaml"
kubectl apply -f "$ROOT/charts/otel-agent/manifests.yaml"
kubectl -n observability get pods
