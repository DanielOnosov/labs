# catshop — from a commit to two running environments

A small Flask shop ("catshop"). It is built once into an image, deployed by **digest** to two
environments on a shared course server, and observed by a pull-based metrics platform. It was built
over six labs of the KSE CI/CD course. The original course handout is kept
[below](#course-handout).

```
push to main
   │
   ▼
build ──► resolve ──► edge ──► integration ──► prod
(GHCR)    (one        (front   (auto)          (waits for a human:
           sha256)     door)                    Environment protection rule)
                                   │               │
                                   ▼               ▼
              https://grizik.tech/DanielOnosov/integration/   …/prod/
                                   │
                                   ▼
   course VictoriaMetrics scrapes /<env>/metrics/<copy> every 30 s, over loopback
```

## What runs today

Everything live comes from **`lab-05/`** and its workflow **`.github/workflows/lab-05.yml`**. Lab 6
changed the application and the nginx templates in place and added no new stack.

| piece | where | what it is |
|---|---|---|
| application | `lab-05/app/` | Flask, one process. `/health` `/ready` `/whoami` `/version` `/visits` `/cats` `/metrics` |
| front door | `lab-05/edge/` | one nginx owning the space's single published port. Routes `/integration/*` and `/prod/*`. Serves `/<env>/metrics…` only to requests **without** `X-Forwarded-For` (the scraper) and refuses (403) anything that came through Caddy |
| one environment | `lab-05/modules/stack/` | private network, Postgres + volume, `replicas` app copies (default 2), nginx proxy with one `/metrics/<n>` route **per copy** |
| two environments | `lab-05/envs/integration/`, `lab-05/envs/prod/` | the same module twice. They differ only in what each GitHub Environment supplies |
| the pipeline | `.github/workflows/lab-05.yml` | build → resolve digest → edge → integration → prod |
| checks (grading) | `.github/workflows/lab-0*-check.yml`, `lab-0[1-4].yml`, `pr-complete.yml` | the course's graders; not part of the delivery path |
| observability docs | `lab-06/QUERIES.md`, `lab-06/obs/` | PromQL I wrote with its answers; a local VictoriaMetrics + Grafana |

## The pipeline, step by step

1. **build** builds `lab-05/app` and pushes `ghcr.io/danielonosov/catshop:<git sha>`, with the sha
   baked in as `GIT_SHA`.
2. **resolve** turns that tag into a `sha256:` digest **once**. Every later job deploys
   `image@digest`, so integration and prod run the same bytes. A manual run can pass an old digest
   instead, and that is the rollback.
3. **edge**, **integration**, **prod**: three Terraform roots and three remote, locked states
   (`lab-05-edge`, `lab-05-integration`, `lab-05-prod`). Each job mints its own short-lived
   credentials:
   - `catshop-cert`: GitHub OIDC token → a one-hour client certificate for the space's Docker
     engine (it also supplies the port and the engine address).
   - `catshop-state`: OIDC → the address and lock of the HTTP state backend on the course server.
4. After each apply, the job curls `/version` and `/ready` until the expected digest answers.
5. **prod** runs only on `main`, and only after a reviewer approves the `prod` Environment.

Pull requests build and **plan** edge and integration; they apply nothing.

## Configuration and secrets

| | integration | prod | where it lives |
|---|---|---|---|
| `DB_PASSWORD`, `APP_SECRET` | own value | own value | GitHub **Environment secrets** → `TF_VAR_*` |
| `CAT_GREETING` | own value | own value | GitHub Environment variable |
| `log_level`, `cats_per_page` | `debug`, 2 | `info`, 3 | `lab-05/envs/<env>/main.tf` |

No credential is stored in the repository or in its history. Docker and state access come from
tokens minted per run. Terraform state is never committed (see `lab-05/.gitignore`). `/ready`
shows a hash of each environment's configuration, with secrets entering only as fingerprints, so
anyone can see that the two environments differ without seeing the values.

## Observability (lab 6)

- `/metrics` (Prometheus text): `app_requests_total{route,method,status}`,
  `app_errors_total{route}` (5xx only), `app_request_seconds` histogram `{route}`. Labels are
  bounded: the matched route, or `unmatched`. Never the raw path, never the request id.
- Logs: every stdout line is one JSON object with `level`, `message` and `request_id`. The id is
  taken from `X-Request-ID`, or generated, and returned in the response.
- The course platform **pulls**. It labels data with `student`/`env`/`copy` from its own roster,
  so the app sends nothing and holds no credential for it.

## Run it locally

```bash
# the app alone (Python 3.12, the same as the image)
cd lab-05/app
python3.12 -m venv .venv && .venv/bin/pip install -r requirements.txt
PORT=8000 .venv/bin/python app.py          # then: curl localhost:8000/metrics

# the metrics platform + Grafana, scraping that app
cd ../../lab-06/obs && docker compose up   # http://localhost:3000  http://localhost:8428/vmui/
```

## Labs 1–6

| lab | topic | where the work is |
|---|---|---|
| 1 | containers, the image, compose, WireMock | PR #1, branch `lab-01` (`lab-01/Dockerfile`, `compose.yaml`) |
| 2 | test, build, publish to GHCR | PR #2, branch `lab-02` (`publish-lab-02.yml`, `lab-02/tests/`) |
| 3 | a reusable pipeline, caching, QA | PR #3, branch `lab-03` (`_build-and-test.yml`, `.github/actions/python-deps`) |
| 4 | infrastructure as code on the course server | PR #4, branch `lab-04` (`lab-04/terraform/`) |
| 5 | one image, two environments | `main`: `lab-05/`, `lab-05.yml` (PRs #5, #6) |
| 6 | metrics, logs, a scraper that cannot be lied to | `main`: `lab-05/app`, the two nginx templates, `lab-06/` (PR #8) |

---

# Course handout

## catshop-labs — your repository for the whole course

One repository. One folder per lab. Every lab lands here, so by December this repo *is* your
portfolio: a commit history that shows an application going from a laptop to production.

A folder appears when its lab is announced. Each one arrives with the application and its fixtures
already in it — what is **missing** from a lab folder is the work, and that is what you write.

| Folder | What it is | Due | Points |
|---|---|---|---|
| `lab-01/` | containers and the image | **Thu 12 Nov** | 10 |
| `lab-02/` | test, build, publish | **Wed 25 Nov** | 10 |
| `lab-03/` | a pipeline that does not repeat itself | **Wed 2 Dec** | 10 |
| `lab-04/` | infrastructure as code, on the course server | **Fri 12 Dec** | 10 |
| `lab-05/` | two environments, one artifact | **Wed 16 Dec** | 10 |
| `lab-06/` | make it say how it is doing | **Fri 18 Dec** | 10 |
| `lab-06/` **· the milestone** | the six labs, read as one thing | **Fri 18 Dec** | **40** |
| | | | **100** |

All deadlines 23:59 Kyiv. Titles and dates can both move while the course is running; this
table is the one that is right, and each lab's own `ASSIGNMENT.md` repeats it.

**There is no separate final.** Lab 6 is the milestone project: 10 points as a lab, and 40 more for
what the other five already built — one pipeline that goes from a commit to two running
environments, the answers you wrote in six pull requests, and the setup judged as a whole. It asks
for no new work. `lab-06/ASSIGNMENT.md` section 3 is the whole rubric, and it is worth reading in
week one rather than in the last week, because almost everything it scores is something you either
did or did not do along the way.

**Bonuses are on top.** Every lab carries them, none of them can cost you marks, and across six labs
they are the cheapest points available.

**Labs overlap.** An earlier one is still open when the next appears — that is slack for a bad week,
not extra work. The content is serial, so putting one off blocks the next.

---

## Setting your repository up — once

**1 · Make your own copy.** Click **Use this template → Create a new repository** on
[catshop-labs](https://github.com/kse-ci-cd-basics-course/catshop-labs). Name it whatever you like.
Keep it public, or add me as a collaborator if you make it private.

**2 · Send me the URL.** Once, at the start. Every lab after this is a pull request in that same repo.

**3 · Add this repository as `upstream`**, so you can pull each new lab folder when it opens:

```bash
git remote add upstream https://github.com/kse-ci-cd-basics-course/catshop-labs.git
git pull upstream main --allow-unrelated-histories    # first time only
git pull upstream main                                # every lab after that
```

---

## How a lab is passed

**1 · A lab opens at the lecture.** The folder appears, and its `ASSIGNMENT.md` tells you the
sections, what each one is checked on, and what has to go in the pull request.

**2 · Work on a branch named after the lab.**

```bash
git switch -c lab-01
```

**3 · Push. The pipeline grades you.** Every lab has its own workflow, which runs only when that
lab's folder changes. You get one named check per section:

```
✓ section · dockerfile          17 checks
✓ section · hardening           15 checks
✓ section · compose             18 checks
– section · wiremock (bonus)    never fails the build
```

Click any check to see the table: every check that passed, every one that failed, and why. **That
table is the whole rubric — there is nothing hidden behind it.** Push early and push often; the
pipeline is how you find out where you stand, and it costs you nothing to run.

**4 · Open a pull request when you are ready** — from your `lab-01` branch into **`main` of your own
repository**. Not into the course repository; check the base before you click. The template asks you
for three things, and each is worth marks:

- the **alternatives** you considered, and the price of the one you chose
- the **measurements** the assignment asked for — build times, image sizes, the error text
- your **AI-tool disclosure**: which tool, what you asked, how you changed the output

**Keep each answer to one or two lines.** These are read as evidence, not as an essay — the numbers
and the one-line reason are what earn the marks, and padding does not. A pull request with an empty
template section is sent back automatically, before anyone reads it.

**5 · Hand it in.** Open a submission issue in
[catshop-submissions](https://github.com/kse-ci-cd-basics-course/catshop-submissions/issues/new/choose)
with the pull request URL. **Opening that issue is what submits the lab, and its timestamp is your
submission time** — I do not watch your repository, so a pull request nobody told me about is not a
submission.

**6 · I review the diff**, not a grade in a spreadsheet. Reply to the comments. One resubmission is
allowed within a week of the review.

**7 · Merge it.** The folder is then frozen. A later lab never edits an earlier lab's folder, which
is why its checks keep passing for the rest of the course.

---

## How it is marked

| | Decided by |
|---|---|
| **Correctness** | the required sections are green |
| **Engineering quality and reasoning** | the pull request: alternatives, price, readable configuration, no secrets where they do not belong |
| **Automation and reproducibility** | it works from code, on a clean machine, not from steps you performed by hand |

Half the mark is the automated checks. A **red required section** costs correctness marks; a **bonus
section** runs with `continue-on-error`, so it can only ever add.

Two things score zero regardless of how green the checks are:

- **a committed `.env`** — the checks read your git *history*, not just your working tree. A secret
  that was ever committed is a leaked secret. Remove it and rotate the value.
- **configuration you cannot explain.** Copying from documentation, a blog post or a classmate is
  fine and is part of the real job — *when you name the source in the pull request and can explain
  every line*. Submitting configuration whose behaviour you cannot explain is not.

After the deadline, the maximum for that lab is 80% of its points.

---

## Where to look things up

**[catshop-examples](https://github.com/kse-ci-cd-basics-course/catshop-examples)** has the same
application built one step at a time: a Dockerfile, then the build cache measured across eight
scenarios, then multi-stage, then Compose, then Postgres, then a stubbed partner API, then closed
networks. Each step has its own README with the commands and the expected output.

**Read it, run it, diff the steps against each other.** The folder layout differs from yours and the
measurements come from a different machine, but every mechanism you need is demonstrated there with
its output shown.

```bash
diff -ru -x README.md -x .env 2-compose-postgres-no-volume 3-compose-postgres-volume
```

That diff is persistence, entire: one mount and one `volumes:` key.

---

## Before you push

```bash
cp lab-01/.env.example lab-01/.env     # never commit .env
git check-ignore lab-01/.env           # must print the path. If it prints nothing, stop
```
