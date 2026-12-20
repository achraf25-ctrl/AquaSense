import json
from unittest.mock import AsyncMock, MagicMock
import httpx
import groq
import pytest
from fastapi.testclient import TestClient
from app import main

client = TestClient(main.app)
payload = dict(message="Analyse", context=dict(temperature=28, air_humidity=39,
    soil_humidity=25, soil_threshold=35, pump_on=False, measurement_id="M2",
    is_soil_dry=False, data_source="simulation"))


@pytest.fixture(autouse=True)
def setup(monkeypatch):
    main.hits.clear()
    monkeypatch.setattr(main, "KEY", "")


def post(data=payload):
    return client.post("/api/chat", json=data)


def test_missing():
    assert client.get("/health").json() == {"status":"ok", "configured":False}
    assert post().status_code == 503


def test_sdk(monkeypatch):
    monkeypatch.setattr(main, "KEY", "mock")
    factory = MagicMock()
    monkeypatch.setattr(groq, "AsyncGroq", factory)
    create = factory.return_value.__aenter__.return_value.chat.completions.create
    result = MagicMock()
    result.choices[0].message.content = "Test"
    create.return_value = result
    assert post().json()["reply"] == "Test"
    ctx = json.loads(create.call_args.kwargs["messages"][-1]["content"])["context"]
    assert ctx["is_soil_dry"] and ctx["deficit_points"] == 10


def test_limits(monkeypatch):
    monkeypatch.setattr(main, "KEY", "mock")
    monkeypatch.setattr(main, "LIMIT", 2)
    monkeypatch.setattr(main, "complete", AsyncMock(side_effect=[
        groq.APITimeoutError(request=httpx.Request("POST","https://example.org")),
        groq.RateLimitError("private", response=httpx.Response(429,request=httpx.Request("POST","https://example.org")), body=None)]))
    assert post().status_code == 504
    assert post().status_code == 429
    assert "minute" in post().text


def test_invalid():
    for change in [dict(message=" "), dict(message="x"*2001),
                   dict(context=dict(payload["context"], soil_threshold=101)),
                   dict(history=[dict(role="user",content="x")]*9)]:
        assert post(payload | change).status_code == 422
    assert client.post("/api/chat",content="{",headers={"Content-Type":"application/json"}).status_code == 422
