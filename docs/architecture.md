# Architecture

- App traces: Python auto-instrumentation -> OTLP -> OTel Agent -> OTel Gateway -> Tempo.
- App metrics: Prometheus scrapes FastAPI `/metrics`.
- Node metrics: Node Exporter -> Prometheus.
- Kubernetes state metrics: kube-state-metrics -> Prometheus.
- Agent and Gateway accept OTLP metrics and traces. In this starter, OTLP metrics are
  debug-exported until a Mimir endpoint is verified against the installed chart.
- Grafana queries Prometheus and Tempo.
- Loki and Alloy are deferred.

Mimir distributed may exceed the resources available on a 1-vCPU / 3.7-GiB node.
All storage is disposable. This is not a production setup.
