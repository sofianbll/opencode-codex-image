#!/bin/sh
# Isolated check, no real token and no quota: throwaway OpenCode server, fake Codex login.
# Usage: sh test/verify.sh            -> with the plugin, expects gpt-image-2 listed
#        CONTROL=1 sh test/verify.sh  -> without it, expects gpt-image-2 missing (the bug)
set -e
# Re-run in an empty environment so no OPENCODE_* / OpenChamber variable leaks into the throwaway server.
if [ -z "$CLEAN" ]; then
  exec env -i CLEAN=1 CONTROL="$CONTROL" OC="$OC" PORT="$PORT" SPEC="$SPEC" PATH=/usr/bin:/bin:/usr/sbin:/sbin:/opt/homebrew/bin HOME="$HOME" sh "$0"
fi
HERE=$(cd "$(dirname "$0")/.." && pwd)
OC=${OC:-opencode}
PORT=${PORT:-47199}
export OPENCODE_PASSWORD=verify-pass
AUTH="-u opencode:verify-pass"
ROOT=$(mktemp -d)
export HOME=$ROOT/home XDG_DATA_HOME=$ROOT/data XDG_CONFIG_HOME=$ROOT/config XDG_CACHE_HOME=$ROOT/cache XDG_STATE_HOME=$ROOT/state
mkdir -p "$HOME" "$XDG_CONFIG_HOME/opencode" "$ROOT/project" && cd "$ROOT/project" && git init -q
if [ "$CONTROL" = 1 ]; then echo '{}' > "$XDG_CONFIG_HOME/opencode/opencode.jsonc"
else echo "{\"plugins\":[\"${SPEC:-$HERE}\"]}" > "$XDG_CONFIG_HOME/opencode/opencode.jsonc"; fi # SPEC=github:owner/repo tests an install from the link

start() {
  $OC serve --hostname 127.0.0.1 --port $PORT > "$ROOT/serve.log" 2>&1 &
  PID=$!
  for i in $(seq 1 60); do curl -sf $AUTH http://127.0.0.1:$PORT/api/model >/dev/null 2>&1 && break; sleep 1; done
}
trap 'kill $PID 2>/dev/null' EXIT

start
curl -s $AUTH -X POST http://127.0.0.1:$PORT/api/credential -H 'content-type: application/json' \
  -d '{"integrationID":"openai","label":"fake","value":{"type":"oauth","methodID":"chatgpt-browser","refresh":"r","access":"a","expires":4102444800000,"metadata":{"accountID":"acct"}}}' >/dev/null
kill $PID; wait $PID 2>/dev/null || true
start # the plugin reads the login at load, so restart once it exists
sleep 5 # let the catalog finish loading

curl -s $AUTH "http://127.0.0.1:$PORT/api/model?types=image" | python3 -c "
import json,sys
d=json.load(sys.stdin); d=d.get('data',d)
from collections import Counter
print('models per provider:', dict(Counter(m.get('providerID') for m in d)))
oa=[m for m in d if m.get('providerID')=='openai']
print('openai image models:', [(m.get('id'),m.get('enabled'),m.get('modelID')) for m in oa])
ok=any(m.get('id')=='gpt-image-2' and m.get('enabled') is not False for m in oa)
print('gpt-image-2 listed:', ok)
sys.exit(0 if ok == (not $([ "$CONTROL" = 1 ] && echo True || echo False)) else 1)
"
echo "serve log: $ROOT/serve.log"
