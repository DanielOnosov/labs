# Lab 6 — queries

All run against https://grizik.tech/obs/vmui/ for `student="DanielOnosov"`. Each environment runs
two copies, and every query aggregates over `copy`: `sum by (env)` adds the two copies together.
Without it, a query returns one series per copy, and neither of them is the environment's number.

## 1 · Error rate by environment

The share of requests answered with a 5xx, per environment.

```promql
sum by (env) (rate(app_errors_total{student="DanielOnosov"}[15m]))
  /
sum by (env) (rate(app_requests_total{student="DanielOnosov"}[15m]))
```

**Answer** (run at _<time>_):

| env | error ratio |
|---|---|
| integration | _pending: filled after the deploy_ |
| prod | _pending: filled after the deploy_ |

## 2 · p95 latency, from my histogram

```promql
histogram_quantile(0.95,
  sum by (le, env) (rate(app_request_seconds_bucket{student="DanielOnosov"}[15m])))
```

**Answer** (run at _<time>_):

| env | p95 (s) |
|---|---|
| integration | _pending_ |
| prod | _pending_ |

## 3 · A question my two environments answer differently

How long ago was each environment last deployed? Prod waits for a human approval, so its copies
start later than integration's from the same run.

```promql
min by (env) (time() - process_start_time_seconds{student="DanielOnosov"})
```

**Answer** (run at _<time>_):

| env | seconds since the newest copy started |
|---|---|
| integration | _pending_ |
| prod | _pending_ |
