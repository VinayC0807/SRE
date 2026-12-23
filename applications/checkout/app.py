import os, time, asyncio
from fastapi import FastAPI, HTTPException
import httpx
from prometheus_client import Counter, Histogram, Gauge, make_asgi_app

app=FastAPI(title="checkout")
requests=Counter("http_server_requests_total","HTTP requests",["service","method","route","status_class"])
duration=Histogram("http_server_request_duration_seconds","Request duration",["service","route"])
inflight=Gauge("http_server_requests_in_flight","In-flight requests",["service"])
business_errors=Counter("checkout_business_errors_total","Checkout business errors",["reason"])
app.mount("/metrics",make_asgi_app())

@app.middleware("http")
async def metrics(request, call_next):
    allowed={"/checkout","/healthz","/readyz","/simulate/slow","/simulate/error"}
    route=request.url.path if request.url.path in allowed else "/other"
    start=time.time(); inflight.labels("checkout").inc()
    try:
        response=await call_next(request)
        requests.labels("checkout",request.method,route,f"{response.status_code//100}xx").inc()
        return response
    except Exception:
        requests.labels("checkout",request.method,route,"5xx").inc()
        raise
    finally:
        duration.labels("checkout",route).observe(time.time()-start)
        inflight.labels("checkout").dec()

@app.get("/healthz")
def healthz(): return {"status":"ok"}
@app.get("/readyz")
def readyz(): return {"status":"ready"}
@app.get("/checkout")
async def checkout():
    try:
        async with httpx.AsyncClient(timeout=2) as client:
            response=await client.get(os.getenv("INVENTORY_URL","http://inventory:8000")+"/stock")
            response.raise_for_status()
        return {"checkout":"accepted","inventory":response.json()}
    except Exception:
        business_errors.labels("inventory_unavailable").inc()
        raise HTTPException(status_code=503,detail="inventory unavailable")
@app.get("/simulate/slow")
async def slow():
    await asyncio.sleep(1.2)
    return {"result":"slow"}
@app.get("/simulate/error")
def error():
    business_errors.labels("simulated_failure").inc()
    raise HTTPException(status_code=500,detail="simulated failure")
