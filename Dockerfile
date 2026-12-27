FROM node:22-bookworm-slim AS build
RUN corepack enable && apt-get update && apt-get install -y --no-install-recommends unzip && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY qantra-deploy.zip ./
RUN unzip -q qantra-deploy.zip && rm qantra-deploy.zip
RUN pnpm install --frozen-lockfile && pnpm db:generate && pnpm build
FROM node:22-bookworm-slim AS app
ENV NODE_ENV=production WEB_DIST=/app/web STORAGE_DIR=/tmp/evidence MIGRATIONS_DIR=/app/migrations PLAYWRIGHT_BROWSERS_PATH=/ms-playwright NODE_OPTIONS="--max-old-space-size=64 --max-semi-space-size=4" UV_THREADPOOL_SIZE=1 MALLOC_ARENA_MAX=1
WORKDIR /app
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/dist ./dist
COPY --from=build /app/dist/runner/runner.js ./dist/runner.js
COPY --from=build /app/apps/web/dist ./web
COPY --from=build /app/packages/db/prisma/migrations ./migrations
COPY --from=build /app/packages/db/scripts/migrate.mjs ./dist/migrate.mjs
COPY --from=build /app/package.json ./
COPY infrastructure/docker/start-free.sh ./start-free.sh
RUN ./node_modules/.bin/playwright install --with-deps chromium && rm -rf /var/lib/apt/lists/* && for BIN in $(find /ms-playwright -type f \( -name chrome -o -name headless_shell \) ); do mv "$BIN" "$BIN.real"; printf '#!/bin/sh\nexec "%s.real" --single-process --no-zygote --disable-gpu --disable-dev-shm-usage --disable-extensions --disable-background-networking --disable-sync --disable-translate --renderer-process-limit=1 --disable-features=Translate,MediaRouter,OptimizationHints --js-flags=--max-old-space-size=64 "$@"\n' "$BIN" > "$BIN"; chmod +x "$BIN"; done && chmod -R a+rX /ms-playwright
USER node
EXPOSE 4000
CMD ["sh","./start-free.sh"]
