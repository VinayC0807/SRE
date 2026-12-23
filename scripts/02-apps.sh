#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
: "${IMAGE_REGISTRY:?Source .env and set IMAGE_REGISTRY}"
: "${IMAGE_TAG:=lab}"
for app in inventory checkout; do
  sed "s|IMAGE_REGISTRY|$IMAGE_REGISTRY|g; s|IMAGE_TAG|$IMAGE_TAG|g" \
    "$ROOT/applications/$app/kubernetes/deployment.yaml.tpl" | kubectl apply -f -
done
kubectl -n demo rollout status deploy/inventory --timeout=240s
kubectl -n demo rollout status deploy/checkout --timeout=240s
