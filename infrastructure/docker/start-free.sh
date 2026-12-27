#!/bin/sh
# Single free-tier service v5: migrations (timeout), worker, runner, API+web.
set -e
export API_PORT="${PORT:-4000}"
export STORAGE_DIR="${STORAGE_DIR:-/tmp/evidence}"
mkdir -p "$STORAGE_DIR"
derive() { node -e "const{createHash}=require('crypto');process.stdout.write(createHash('sha256').update(process.argv[1]+':'+process.env.DATABASE_URL).digest(process.argv[2]))" "$1" "$2"; }
[ -z "$ENCRYPTION_KEY" ] && ENCRYPTION_KEY=$(derive qantra-enc base64) && export ENCRYPTION_KEY
[ -z "$FILE_SIGNING_KEY" ] && FILE_SIGNING_KEY=$(derive qantra-sign base64) && export FILE_SIGNING_KEY
[ -z "$CLOUD_RUNNER_TOKEN" ] && CLOUD_RUNNER_TOKEN=$(derive qantra-runner hex) && export CLOUD_RUNNER_TOKEN
timeout 15 env NODE_OPTIONS=--max-old-space-size=64 node dist/migrate.mjs || echo "migrate timeout/skip"
( while true; do NODE_OPTIONS="--max-old-space-size=128 --max-semi-space-size=4" node dist/worker.js; echo "worker saiu, reiniciando"; sleep 3; done ) &
( sleep 5; while true; do RUNNER_API_URL="http://127.0.0.1:$API_PORT" RUNNER_TOKEN="$CLOUD_RUNNER_TOKEN" NODE_OPTIONS="--max-old-space-size=128 --max-semi-space-size=4" node dist/runner.js; echo "runner saiu, reiniciando"; sleep 3; done ) &
exec env NODE_OPTIONS="--max-old-space-size=96 --max-semi-space-size=4" node dist/api.js
