import pytest

from app import app


@pytest.fixture
def client():
    return app.test_client()


def test_index_shows_image(client):
    res = client.get("/")
    assert res.status_code == 200
    assert "/static/cat.svg" in res.text


def test_image_is_cached_by_browser(client):
    res = client.get("/static/cat.svg")
    assert res.status_code == 200
    assert res.cache_control.public
    assert res.cache_control.max_age == 86400
    assert not res.cache_control.no_cache


def test_health(client):
    res = client.get("/health")
    assert res.status_code == 200
    assert res.json == {"status": "ok"}
