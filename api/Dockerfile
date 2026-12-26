# syntax=docker/dockerfile:1
# Build context: src/ (run from the repository root with: docker build -f api/Dockerfile src)

###############################################
# Build: locked Python dependencies and NLTK data
###############################################
FROM python:3.14-slim@sha256:a2b82f3c48559aa0a8446d9af49826b6e2b2016f4cd2afabfe6013ec53729170 AS build

# renovate: datasource=pypi depName=uv
COPY --from=ghcr.io/astral-sh/uv:0.13.13 /uv /usr/local/bin/uv

# python-ldap compiles against the LDAP and SASL headers
RUN apt-get update \
    && apt-get install --no-install-recommends -y build-essential libldap2-dev libsasl2-dev libssl-dev \
    && rm -rf /var/lib/apt/lists/*

ENV UV_LINK_MODE=copy \
    UV_COMPILE_BYTECODE=1 \
    UV_PYTHON_DOWNLOADS=never \
    UV_PROJECT_ENVIRONMENT=/opt/venv \
    PATH="/opt/venv/bin:$PATH"

WORKDIR /app

# Dependencies first: this layer is reused while uv.lock does not change
COPY pyproject.toml uv.lock README.md ./
RUN uv sync --frozen --no-dev --no-install-project --extra pgsql

# Application source, then install the project itself (non-editable, as upstream's wheel)
COPY mealie ./mealie
RUN uv sync --frozen --no-dev --no-editable --extra pgsql

# Ingredient parser data; downloaded at build time, as upstream does
ENV NLTK_DATA=/opt/nltk_data
RUN python -m nltk.downloader -d /opt/nltk_data averaged_perceptron_tagger_eng

###############################################
# Runtime: venv and application only, no build tools
###############################################
FROM python:3.14-slim@sha256:a2b82f3c48559aa0a8446d9af49826b6e2b2016f4cd2afabfe6013ec53729170 AS runtime

ENV PATH="/opt/venv/bin:$PATH" \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PRODUCTION=true \
    TESTING=false \
    NLTK_DATA=/opt/nltk_data \
    DATA_DIR=/app/data \
    API_PORT=9000

# curl: used by the healthcheck in compose. LDAP runtime libraries for python-ldap.
RUN apt-get update \
    && apt-get install --no-install-recommends -y curl libldap-common libldap2 \
    && rm -rf /var/lib/apt/lists/*

# Fixed numeric UID/GID, not root
RUN groupadd --system --gid 10001 mealie \
    && useradd --system --uid 10001 --gid mealie --no-create-home --home-dir /app mealie \
    && mkdir -p /app/data \
    && chown -R 10001:10001 /app

COPY --from=build /opt/venv /opt/venv
COPY --from=build /opt/nltk_data /opt/nltk_data

WORKDIR /app
USER 10001:10001
EXPOSE 9000

# PRODUCTION=true with no frontend files: the API serves no SPA and no CORS middleware,
# which is what we want, because the frontend container serves the browser's origin.
CMD ["mealie"]
