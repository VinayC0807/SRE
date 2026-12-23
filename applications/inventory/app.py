import time
from fastapi import FastAPI
from prometheus_client import Counter, Histogram, Gauge, make_asgi_app

app=FastAPI(title="inventory")
requests=Counter("http_server_requests_total","HTTP requests",["service","method","route","status_class"])
duration=Histogram("http_server_request_duration_seconds","Request duration",["service","route"])
inflight=Gauge("http_server_requests_in_flight","In-flight requests",["service"])
app.mount("/metrics",make_asgi_app())

@app.middleware("http")
async def metrics(request, call_next):
    route=request.url.path if request.url.path in ("/stock","/healthz","/readyz") else "/other"
    start=time.time(); inflight.labels("inventory").inc()
    try:
        response=await call_next(request)
        requests.labels("inventory",request.method,route,f"{response.status_code//100}xx").inc()
        return response
    finally:
        duration.labels("inventory",route).observe(time.time()-start)
        inflight.labels("inventory").dec()

@app.get("/healthz")
def healthz(): return {"status":"ok"}
@app.get("/readyz")
def readyz(): return {"status":"ready"}
@app.get("/stock")
def stock(): return {"sku":"LAB-001","available":17}
