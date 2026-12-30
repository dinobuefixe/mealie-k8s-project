# Mealie on Kubernetes

Mealie v3.33.0, built from source, run with Docker Compose and deployed to minikube with Terraform.

> Status: base only. Sections marked TODO are filled in as the project advances.

## 1. Application

TODO: what it is, component diagram with ports and dependencies.

- Upstream: https://github.com/mealie-recipes/mealie
- Commit: `43922816a2b8a06c232a7c290e3f9bf58caa831b` (tag `v3.33.0`)
- Licence: AGPL-3.0-only (`src/LICENSE`)

## 2. Prerequisites

TODO: tools and versions (Docker, Compose, Trivy, Terraform, minikube, kubectl, Helm if used).

## 3. Build

```bash
docker build -f api/Dockerfile -t mealie-api:dev src
docker build -f frontend/Dockerfile -t mealie-frontend:dev src
```

Or in one step, with the Trivy reports: `bash scripts/scan-images.sh`

- Trivy 0.77.0 (run as `aquasec/trivy:0.77.0`), scanned on 2026-12-27.
- Reports: [`trivy-api.txt`](trivy-api.txt) and [`trivy-frontend.txt`](trivy-frontend.txt).

## 4. Run locally

```bash
cp .env.example .env    # then edit it
docker compose up --build
```

Open http://localhost:8080.

## 5. Deploy

TODO: exact commands for `dev` and `prod`, including creating the uncommitted `.env` and `.tfvars` files.

## 6. Verify

TODO: the "It works when" checks, with evidence.

## 7. Clean up

TODO: commands, in order.

## 8. Design decisions

TODO. Points already decided:

- Two images, not upstream's single image: the frontend is a static nginx container, and the API runs with `PRODUCTION=true` but no frontend files, so it serves no SPA and no CORS middleware.
- Non-root by numeric UID (10001 for the API, 101 for nginx).
- The frontend proxies `/api` to the API so Compose has a single origin. In Kubernetes the Gateway routes `/api` directly.
- NLTK data is downloaded at build time, as upstream does.
- `ffmpeg` and the other optional OS packages of upstream's image are left out of the first build; add them only if a feature needs them.
- `.dockerignore` extended in its own commit (see git log).
- **Upstream change: two test fixtures removed from `src/tests/data/html/`.** `detroit-style-pepperoni-pizza.html` and `nutty-umami-noodles-with-scallion-brown-butter-and-snow-peas-recipe.html` contain Amazon affiliate IDs (`SubscriptionId=AKIA…`) and random strings that GitHub push protection reports as AWS keys. They are not credentials. They were removed from the import commit by rewriting history, because the remote rejected the push and the detector could not be bypassed. The import commit therefore differs from upstream `43922816` by these two files only.

## 9. AI usage

TODO: which tool, for what, and what was changed from its output.
