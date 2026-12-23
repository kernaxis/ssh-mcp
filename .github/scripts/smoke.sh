#!/usr/bin/env bash
set -euo pipefail
image=$1
name="ssh-mcp-smoke-${GITHUB_RUN_ID:-local}"
token="test-token-for-ci-only-0123456789abcdef"
trap 'docker logs "$name" 2>/dev/null || true; docker rm -f "$name" >/dev/null 2>&1 || true' EXIT
[[ "$(docker image inspect --format '{{.Config.User}}' "$image")" == "65532:65532" ]]
docker run -d --name "$name" -p 127.0.0.1::3000 "$image" \
  --transport=http --httpHost=0.0.0.0 --httpPort=3000 \
  --bearerToken="$token" --host=127.0.0.1 --user=ci >/dev/null
port=$(docker port "$name" 3000/tcp | sed 's/.*://')
for _ in {1..30}; do
  if curl --silent --fail -H 'Host: localhost:3000' "http://127.0.0.1:$port/health" > /tmp/ssh-mcp-health.json; then break; fi
  sleep 1
done
python3 -c 'import json; d=json.load(open("/tmp/ssh-mcp-health.json")); assert d["healthy"] and d["configured"]'
curl --silent --show-error --fail -D /tmp/ssh-mcp-headers -o /tmp/ssh-mcp-init \
  -H "Authorization: Bearer $token" -H 'Host: localhost:3000' -H 'Content-Type: application/json' \
  -H 'Accept: application/json, text/event-stream' \
  --data '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"ci","version":"1"}}}' \
  "http://127.0.0.1:$port/"
grep -q '"protocolVersion"' /tmp/ssh-mcp-init
session=$(awk 'BEGIN {IGNORECASE=1} /^mcp-session-id:/ {gsub("\r", "", $2); print $2}' /tmp/ssh-mcp-headers)
[[ -n "$session" ]]
curl --silent --show-error --fail -o /dev/null \
  -H "Authorization: Bearer $token" -H 'Host: localhost:3000' -H "Mcp-Session-Id: $session" \
  -H 'Content-Type: application/json' -H 'Accept: application/json, text/event-stream' \
  --data '{"jsonrpc":"2.0","method":"notifications/initialized"}' "http://127.0.0.1:$port/"
curl --silent --show-error --fail -o /tmp/ssh-mcp-tools \
  -H "Authorization: Bearer $token" -H 'Host: localhost:3000' -H "Mcp-Session-Id: $session" \
  -H 'Content-Type: application/json' -H 'Accept: application/json, text/event-stream' \
  --data '{"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}' \
  "http://127.0.0.1:$port/"
grep -q '"list-connections"' /tmp/ssh-mcp-tools
