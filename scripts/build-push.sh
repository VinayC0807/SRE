#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
: "${IMAGE_REGISTRY:?Set IMAGE_REGISTRY}"
: "${IMAGE_TAG:=lab}"
for app in checkout inventory; do
  docker build -t "$IMAGE_REGISTRY/sre-$app:$IMAGE_TAG" "$ROOT/applications/$app"
  docker push "$IMAGE_REGISTRY/sre-$app:$IMAGE_TAG"
done
