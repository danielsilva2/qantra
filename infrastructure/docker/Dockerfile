# syntax=docker/dockerfile:1
FROM node:22-bookworm-slim AS base
RUN corepack enable
WORKDIR /app
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
COPY apps/api/package.json apps/api/
COPY apps/worker/package.json apps/worker/
COPY apps/runner/package.json apps/runner/
COPY apps/web/package.json apps/web/
COPY packages/shared/package.json packages/shared/
COPY packages/core/package.json packages/core/
COPY packages/ai/package.json packages/ai/
COPY packages/test-engine/package.json packages/test-engine/
COPY packages/platform/package.json packages/platform/
COPY packages/services/package.json packages/services/
COPY packages/db/package.json packages/db/

FROM base AS build
RUN pnpm install --frozen-lockfile
COPY . .
RUN pnpm db:generate && pnpm build

FROM base AS deps
RUN pnpm install --frozen-lockfile --prod

# The runner has browsers and nothing else: no database driver, no platform code, no secrets.
FROM mcr.microsoft.com/playwright:v1.63.0-noble AS runner
ENV NODE_ENV=production
WORKDIR /runner
COPY --from=build /app/dist/runner/package.json ./
RUN npm install --omit=dev --no-audit --no-fund
COPY --from=build /app/dist/runner/runner.js ./
USER pwuser
CMD ["node", "runner.js"]

# API, worker and migrations share one image; the command decides the role.
FROM node:22-bookworm-slim AS app
ENV NODE_ENV=production WEB_DIST=/app/web STORAGE_DIR=/data/evidence MIGRATIONS_DIR=/app/migrations
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY --from=build /app/dist/api.js /app/dist/worker.js /app/dist/set-plan.js ./dist/
COPY --from=build /app/apps/web/dist ./web
COPY --from=build /app/packages/db/prisma/migrations ./migrations
COPY --from=build /app/packages/db/scripts/migrate.mjs ./dist/migrate.mjs
COPY package.json ./
COPY infrastructure/docker/start-free.sh ./start-free.sh
RUN mkdir -p /data/evidence && chown -R node:node /data
USER node
EXPOSE 4000
CMD ["node", "dist/api.js"]

