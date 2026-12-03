# syntax=docker/dockerfile:1.7

FROM node:22.23.5-bookworm-slim AS deps
RUN apt-get update && apt-get upgrade -y && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

FROM deps AS build
WORKDIR /app

COPY . .
RUN npm run build

FROM node:22.23.5-bookworm-slim AS runner
RUN rm -rf /usr/local/lib/node_modules/npm /usr/local/bin/npm /usr/local/bin/npx
RUN apt-get update && apt-get upgrade -y && rm -rf /var/lib/apt/lists/*

WORKDIR /app

ENV NODE_ENV=production
ENV PORT=3000
ENV HOST=0.0.0.0
ENV NITRO_PORT=3000
ENV NITRO_HOST=0.0.0.0
ENV DATABASE_URL=/data/gym-tracker.db

COPY drizzle ./drizzle
COPY --from=build /app/.output ./.output
COPY --from=deps /app/node_modules/drizzle-orm ./.output/server/node_modules/drizzle-orm
COPY scripts/migrate-production.mjs ./.output/server/migrate-production.mjs

RUN mkdir -p /data && chown -R node:node /app /data

VOLUME ["/data"]

USER node
EXPOSE 3000

# Safe to run on every boot; migrations are idempotent.
CMD ["sh", "-c", "node .output/server/migrate-production.mjs && node .output/server/index.mjs"]
