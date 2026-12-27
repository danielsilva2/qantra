#!/bin/sh
# Single free-tier service v3: migrations (timeout anti-lock), worker, API+web.
set -e
export API_PORT="${PORT:-4000}"
export STORAGE_DIR="${STORAGE_DIR:-/tmp/evidence}"
mkdir -p "$STORAGE_DIR"
derive() { node -e "const{createHash}=require('crypto');process.stdout.write(createHash('sha256').update(process.argv[1]+':'+process.env.DATABASE_URL).digest(process.argv[2]))" "$1" "$2"; }
[ -z "$ENCRYPTION_KEY" ] && ENCRYPTION_KEY=$(derive qantra-enc base64) && export ENCRYPTION_KEY
[ -z "$FILE_SIGNING_KEY" ] && FILE_SIGNING_KEY=$(derive qantra-sign base64) && export FILE_SIGNING_KEY
[ -z "$CLOUD_RUNNER_TOKEN" ] && CLOUD_RUNNER_TOKEN=$(derive qantra-runner hex) && export CLOUD_RUNNER_TOKEN
timeout 15 env NODE_OPTIONS=--max-old-space-size=64 node dist/migrate.mjs || echo "migrate timeout/skip (lock da instancia anterior)"
( while true; do NODE_OPTIONS="--max-old-space-size=160 --max-semi-space-size=4" node dist/worker.js; echo "worker saiu, reiniciando em 3s"; sleep 3; done ) &
exec env NODE_OPTIONS="--max-old-space-size=96 --max-semi-space-size=4" node dist/api.js
