# Kubernetes SRE Observability Lab

A staged metrics-and-tracing lab for a small, single-node Killercoda cluster.

## Included
- FastAPI checkout and inventory demo services
- OpenTelemetry Operator and Python auto-instrumentation
- OTel Agent DaemonSet and OTel Gateway Deployment
- Prometheus, Node Exporter and kube-state-metrics
- Grafana Mimir, Tempo and Grafana
- PromQL examples, alert rules, SLO exercises and install scripts

Loki and Alloy are intentionally deferred. No S3/GCS is used. Storage is disposable.

## Important resource note
Your lab node has about 1 vCPU and 3.7 GiB allocatable memory. Install stages one at a
time and inspect `kubectl get pods -A` and `kubectl describe node` between stages.
Mimir's distributed Helm chart may be too heavy for this node; its inclusion does not
guarantee it will fit. If it destabilizes the lab, uninstall Mimir and continue with
Prometheus and Tempo while keeping the Mimir stage for later or a larger cluster.

## Setup
1. Clone this repository.
2. Copy `.env.example` to `.env` and set `IMAGE_REGISTRY` to a registry your cluster can pull from.
3. Build and push the demo images:
   ```bash
   set -a; source .env; set +a
   ./scripts/build-push.sh
   ```
   A local Docker image is not automatically visible to the Kubernetes node runtime.
4. Install in order:
   ```bash
   ./scripts/00-prerequisites.sh
   ./scripts/01-operator.sh
   ./scripts/02-apps.sh
   ./scripts/03-otel-collectors.sh
   ./scripts/04-prometheus.sh
   ./scripts/05-mimir.sh
   ./scripts/06-tempo.sh
   ./scripts/07-grafana.sh
   ```

## Generate traffic
```bash
kubectl -n demo port-forward svc/checkout 8000:8000
curl http://localhost:8000/checkout
curl http://localhost:8000/simulate/slow
curl http://localhost:8000/simulate/error
```
App metrics are exposed at `/metrics`; health checks are `/healthz` and `/readyz`.

## Grafana
```bash
kubectl -n observability port-forward svc/grafana 3000:80
```
Username: `admin`. Get the generated password:
```bash
kubectl -n observability get secret grafana-admin \
  -o jsonpath='{.data.admin-password}' | base64 -d; echo
```

## Signal paths
- Traces: Python auto-instrumentation -> OTLP -> OTel Agent -> OTel Gateway -> Tempo.
- App metrics: Prometheus scrapes FastAPI `/metrics`.
- Node metrics: Node Exporter -> Prometheus.
- Kubernetes state metrics: kube-state-metrics -> Prometheus.
- Both collectors accept OTLP metrics and traces. The gateway's OTLP metrics pipeline is
  configured with a debug exporter until the Mimir remote-write endpoint is verified
  against the actual installed chart services.
- Grafana has Prometheus and Tempo data sources provisioned. Add Mimir after confirming
  its service endpoint and remote-write path.

## Useful PromQL
Request rate:
```promql
sum by (service) (rate(http_server_requests_total[5m]))
```
5xx ratio:
```promql
sum(rate(http_server_requests_total{status_class="5xx"}[5m]))
/ clamp_min(sum(rate(http_server_requests_total[5m])), 0.001)
```
p95 latency:
```promql
histogram_quantile(0.95,
  sum by (le, service) (rate(http_server_request_duration_seconds_bucket[5m])))
```
In-flight requests:
```promql
sum by (service) (http_server_requests_in_flight)
```

This is a learning lab, not a production deployment. Chart versions and values can change.
