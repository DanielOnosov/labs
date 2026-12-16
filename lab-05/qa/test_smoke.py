"""Smoke suite, run against a DEPLOYED environment (integration) before prod.

Lab 3's suite tested a container on the runner. This one is pointed at a URL:
QA_BASE_URL=https://grizik.tech/<owner>/integration. What is new is that the
thing under test is a deployment, reached the way a user reaches it, through
Caddy, the front door and the environment's proxy.
"""
import os

import pytest
import requests

BASE = os.environ.get("QA_BASE_URL", "http://localhost:8080").rstrip("/")
EXPECT_DIGEST = os.environ.get("QA_EXPECT_DIGEST", "")
TIMEOUT = 10


def get(path):
    return requests.get(f"{BASE}{path}", timeout=TIMEOUT)


def test_health():
    r = get("/health")
    assert r.status_code == 200
    assert r.text.strip() == "ok"


def test_ready_with_a_database():
    body = get("/ready").json()
    assert body["ready"] is True
    assert body["store"] == "postgres"
    assert body["secret"] != "unset", "APP_SECRET did not reach the environment"


@pytest.mark.skipif(not EXPECT_DIGEST, reason="no digest to compare against")
def test_runs_the_promoted_digest():
    assert get("/version").json()["digest"] == EXPECT_DIGEST


def test_two_copies_answer():
    seen = {get("/whoami").json()["instance"] for _ in range(12)}
    assert len(seen) >= 2, f"only {seen} answered"


def test_visits_count_up():
    first = get("/visits").json()["visits"]
    second = get("/visits").json()["visits"]
    # > rather than == first + 1: the grader or a person may visit at the same time
    assert second > first


def test_cats_are_paged_by_the_environment():
    body = get("/cats").json()
    assert len(body["cats"]) == min(body["per_page"], body["total"])


def test_unknown_route_is_404():
    assert get("/nope").status_code == 404
