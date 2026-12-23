#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/common.sh"
need kubectl; need helm
kubectl cluster-info
kubectl get nodes -o wide
kubectl get storageclass
kubectl create namespace observability --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace demo --dry-run=client -o yaml | kubectl apply -f -
echo "Check free node memory before continuing."
