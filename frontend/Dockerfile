# syntax=docker/dockerfile:1
# Build context: src/ (run from the repository root with: docker build -f frontend/Dockerfile src)

###############################################
# Build: generate the static single-page app
###############################################
FROM node:26@sha256:f8e5d4bb28fa55c74f1345166a082a10b7c68f22304350c1ce0d18358ae94996 AS build

# renovate: datasource=npm depName=pnpm
RUN npm install --global pnpm@12.27.0

WORKDIR /frontend
COPY frontend .

# app/lang/locales/*.ts import the seeded unit names from mealie/ by relative path.
# Keep the same layout as the repository so the import resolves.
COPY mealie/repos/seed/resources/units/locales /mealie/repos/seed/resources/units/locales

RUN pnpm install --frozen-lockfile
RUN pnpm generate

###############################################
# Runtime: unprivileged nginx serving the static files
###############################################
FROM nginxinc/nginx-unprivileged:1.27-alpine AS runtime

COPY --from=build /frontend/dist /usr/share/nginx/html
COPY frontend/nginx.conf.template /etc/nginx/templates/default.conf.template

# Where /api requests go when no Gateway is in front (compose). In Kubernetes the
# Gateway routes /api to the API Service directly, so this proxy is not used there.
ENV API_UPSTREAM=http://api:9000

# Numeric UID of the nginx user in this image; the process never runs as root
USER 101
EXPOSE 8080
