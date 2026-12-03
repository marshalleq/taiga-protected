#!/usr/bin/env bash
# Starts the built image and checks that it lets signed attachment requests through and refuses others.
set -euo pipefail
image=$1
name=smoke-protected
trap 'docker logs "$name" 2>&1 | tail -20; docker rm -f "$name" >/dev/null' EXIT
docker run -d --name "$name" -e SECRET_KEY=smoke-test-key -p 127.0.0.1:18003:8003 "$image" >/dev/null
path=attachments/a/b/c/d/e/file.txt
base=http://127.0.0.1:18003
curl -s -o /dev/null --retry 30 --retry-delay 1 --retry-all-errors "$base/$path"

expect() {
  local want=$1 url=$2 got
  got=$(curl -s -o /dev/null -w '%{http_code}' "$url")
  [ "$got" = "$want" ] || { echo "FAILED: $url returned $got, expected $want"; exit 1; }
}

token=$(docker exec -e P="$path" "$name" python -c 'import os; from _vendor.itsdangerous import TimestampSigner as S; p=os.environ["P"]; print(S("smoke-test-key", sep=":", salt="taiga-protected").sign(p).decode().partition(":")[2])')
expect 403 "$base/$path"
expect 403 "$base/$path?token=wrong"
expect 200 "$base/$path?token=$token"
curl -s -D - -o /dev/null "$base/$path?token=$token" | grep -i "^x-accel-redirect: /_protected/$path"
echo "Smoke test passed"
