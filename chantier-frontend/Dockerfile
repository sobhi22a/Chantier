# syntax=docker/dockerfile:1
# Image du back-office web (pre-production puis production, ADR 0022). Jamais utilisee en developpement local.
# Contexte : chantier-frontend/.

FROM node:22-bookworm-slim AS build
WORKDIR /src
ENV NX_DAEMON=false
COPY package.json package-lock.json ./
COPY apps/chantier-back-office/package.json apps/chantier-back-office/
COPY apps/chantier-back-office-e2e/package.json apps/chantier-back-office-e2e/
COPY libs/api-core/package.json libs/api-core/
COPY libs/authentication/package.json libs/authentication/
COPY libs/i18n/package.json libs/i18n/
COPY libs/state-store/package.json libs/state-store/
COPY libs/testing/package.json libs/testing/
COPY libs/user-interface/package.json libs/user-interface/
# Les navigateurs Playwright ne servent pas a la construction.
RUN PLAYWRIGHT_SKIP_BROWSER_DOWNLOAD=1 npm ci
COPY . .
# "/" : l'API est appelee sur le meme domaine (proxy /api/). La meme image sert en pre-production et en production.
ARG VITE_BACKEND_API_BASE_URL=/
RUN VITE_BACKEND_API_BASE_URL="$VITE_BACKEND_API_BASE_URL" npx nx build chantier-back-office

FROM nginx:stable-alpine AS web
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /src/apps/chantier-back-office/build /usr/share/nginx/html
EXPOSE 80
