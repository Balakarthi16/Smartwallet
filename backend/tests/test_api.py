from fastapi.testclient import TestClient
from app.main import app

client = TestClient(app)


def test_health_endpoint():
    res = client.get("/health")
    assert res.status_code == 200
    assert res.json()["status"] == "ok"


def test_dashboard_requires_auth():
    res = client.get("/api/v1/dashboard")
    assert res.status_code in (401, 403)
