FROM node:22-bookworm-slim AS build
RUN corepack enable && apt-get update && apt-get install -y --no-install-recommends unzip && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY qantra-deploy.zip ./
RUN unzip -q qantra-deploy.zip && rm qantra-deploy.zip
RUN pnpm install --frozen-lockfile && pnpm db:generate && pnpm build
FROM node:22-bookworm-slim AS app
ENV NODE_ENV=production WEB_DIST=/app/web STORAGE_DIR=/tmp/evidence MIGRATIONS_DIR=/app/migrations PLAYWRIGHT_BROWSERS_PATH=/ms-playwright NODE_OPTIONS=--max-old-space-size=96 UV_THREADPOOL_SIZE=2 MALLOC_ARENA_MAX=2
WORKDIR /app
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/dist ./dist
COPY --from=build /app/dist/runner/runner.js ./dist/runner.js
COPY --from=build /app/apps/web/dist ./web
COPY --from=build /app/packages/db/prisma/migrations ./migrations
COPY --from=build /app/packages/db/scripts/migrate.mjs ./dist/migrate.mjs
COPY --from=build /app/package.json ./
COPY --from=build /app/infrastructure/docker/start-free.sh ./start-free.sh
RUN ./node_modules/.bin/playwright install --with-deps --only-shell chromium && rm -rf /var/lib/apt/lists/* && chmod -R a+rX /ms-playwright
USER node
EXPOSE 4000
CMD ["sh","./start-free.sh"]
