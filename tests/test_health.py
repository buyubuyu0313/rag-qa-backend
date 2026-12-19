def test_health(client):
    resp = client.get("/health")
    assert resp.status_code == 200
    assert resp.json() == {"status": "ok", "service": "rag-qa-backend"}


def test_openapi_meta(client):
    body = client.get("/openapi.json").json()
    assert body["info"]["title"] == "rag-qa-backend"
    assert body["info"]["version"] == "0.1.0"
