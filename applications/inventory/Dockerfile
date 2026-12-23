FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app.py .
ENV OTEL_SERVICE_NAME=inventory
ENV OTEL_EXPORTER_OTLP_ENDPOINT=http://otel-agent.observability.svc.cluster.local:4318
ENV OTEL_EXPORTER_OTLP_PROTOCOL=http/protobuf
EXPOSE 8000
CMD ["sh","-c","opentelemetry-bootstrap -a install && opentelemetry-instrument uvicorn app:app --host 0.0.0.0 --port 8000"]
