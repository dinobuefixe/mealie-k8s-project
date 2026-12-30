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

# nginx configuration, inlined because the build context (src/) cannot reach frontend/.
COPY <<'EOT' /etc/nginx/templates/default.conf.template
server {
    listen 8080;
    server_name _;

    root /usr/share/nginx/html;
    index index.html;

    client_max_body_size 64m;

    location /_nuxt/ {
        add_header Cache-Control "public, max-age=31536000, immutable";
        try_files $uri =404;
    }

    location /api/ {
        proxy_pass ${API_UPSTREAM};
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_read_timeout 300s;
    }

    location / {
        add_header Cache-Control "no-cache";
        try_files $uri $uri/ /index.html;
    }
}
EOT

ENV API_UPSTREAM=http://api:9000

USER 101
EXPOSE 8080