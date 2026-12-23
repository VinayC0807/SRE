apiVersion: apps/v1
kind: Deployment
metadata:
  name: inventory
  namespace: demo
spec:
  replicas: 1
  selector:
    matchLabels: {app: inventory}
  template:
    metadata:
      labels: {app: inventory}
      annotations:
        instrumentation.opentelemetry.io/inject-python: "observability/python-auto-instrumentation"
    spec:
      containers:
      - name: inventory
        image: IMAGE_REGISTRY/sre-inventory:IMAGE_TAG
        imagePullPolicy: Always
        ports:
        - {name: http, containerPort: 8000}
        readinessProbe:
          httpGet: {path: /readyz, port: 8000}
          initialDelaySeconds: 5
        livenessProbe:
          httpGet: {path: /healthz, port: 8000}
          initialDelaySeconds: 10
        resources:
          requests: {cpu: 25m, memory: 96Mi}
          limits: {cpu: 250m, memory: 256Mi}
---
apiVersion: v1
kind: Service
metadata:
  name: inventory
  namespace: demo
  annotations:
    prometheus.io/scrape: "true"
    prometheus.io/path: "/metrics"
    prometheus.io/port: "8000"
spec:
  selector: {app: inventory}
  ports:
  - {name: http, port: 8000, targetPort: 8000}
