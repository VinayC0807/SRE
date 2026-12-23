#!/usr/bin/env bash
set -euo pipefail
kubectl get nodes
kubectl get pods -n observability -o wide
kubectl get pods -n demo -o wide
kubectl get svc -n observability
