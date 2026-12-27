#!/usr/bin/env bash
# Checks the core API operations against a running container.
set -euo pipefail
BASE="${1:-http://localhost:8080}"

curl -fsS --retry 10 --retry-delay 1 --retry-all-errors "$BASE/healthcheck"
curl -fsS "$BASE/readyz"
curl -fsS "$BASE/api/tasks" | jq -e '.tasks | type == "array"'
curl -fsS "$BASE/" > /dev/null

id=$(curl -fsS -X POST "$BASE/api/tasks" -d '{"title":"ci task"}' | jq -r .id)
curl -fsS -X PATCH "$BASE/api/tasks/$id" -d '{"done":true}' | jq -e '.done'
curl -fsS -X DELETE "$BASE/api/tasks/$id"

expect() {
  want=$1; shift
  got=$(curl -s -o /dev/null -w '%{http_code}' "$@")
  [ "$got" = "$want" ] || { echo "expected $want, got $got: $*"; exit 1; }
}
expect 400 -X POST "$BASE/api/tasks" -d '{"title":""}'
expect 404 -X DELETE "$BASE/api/tasks/$id"
echo "Integration tests passed"
