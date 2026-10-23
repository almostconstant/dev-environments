#!/usr/bin/env bash
set -euo pipefail

# Run via environments/monarch#check-monarch-tls to select candidate packages.
: "${SSL_CERT_FILE:?Select the Monarch CA bundle first}"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

for prefix in dv-g3b dv-g3c ov-g3b ov-g3c ev-g3b ev-g3c; do
  printf '%s\n' "$prefix-emudhra.we-have-a-problem.com" "$prefix-aaa-emudhra.we-have-a-problem.com"
done > "$tmp/hosts"
printf '%s\n' dv-g3b-noct-emudhra.we-have-a-problem.com dv-g3b-aaa-noct-emudhra.we-have-a-problem.com >> "$tmp/hosts"
export MONARCH_TLS_TEST_HOSTS="$tmp/hosts"

node --version
uv --version
pi --version
curl --connect-timeout 5 --max-time 15 --fail --silent --show-error --output /dev/null https://exe.dev/
while read -r host; do
  status=0
  curl --connect-timeout 5 --max-time 15 --silent --show-error "https://$host/" > "$tmp/curl" 2>&1 || status=$?
  if [ "$status" -ne 60 ]; then
    printf 'FAIL curl %s: expected certificate error 60, got %s\n' "$host" "$status" >&2
    exit 1
  fi
done < "$tmp/hosts"
echo 'PASS curl: all 14 compromised chains rejected'

cat > "$tmp/probe.mjs" <<'JS'
import { readFileSync } from 'node:fs';
const hosts = readFileSync(process.env.MONARCH_TLS_TEST_HOSTS, 'utf8').trim().split('\n');
const good = await fetch('https://exe.dev/', { signal: AbortSignal.timeout(15000) });
if (!good.ok) throw new Error(`Control HTTPS returned ${good.status}`);
for (const host of hosts) {
  try {
    await fetch(`https://${host}/`, { signal: AbortSignal.timeout(15000) });
  } catch (error) {
    const code = error.cause?.code;
    if (['CERT_REVOKED', 'CERT_REJECTED', 'INVALID_PURPOSE', 'UNABLE_TO_GET_ISSUER_CERT_LOCALLY', 'UNABLE_TO_VERIFY_LEAF_SIGNATURE'].includes(code)) continue;
    throw error;
  }
  throw new Error(`Compromised chain accepted: ${host}`);
}
console.log('PASS Node runtime: all 14 compromised chains rejected');
process.exit(0);
JS
node "$tmp/probe.mjs"
# Preload tests Pi's actual runtime before the agent reads config or makes API calls.
NODE_OPTIONS="--import=file://$tmp/probe.mjs" pi --version

uv run --no-project --no-config --offline --python "$(command -v python3.14)" python - <<'PY'
import os
import ssl
import urllib.error
import urllib.request

with urllib.request.urlopen('https://exe.dev/', timeout=15) as response:
    assert response.status == 200
with open(os.environ['MONARCH_TLS_TEST_HOSTS']) as hosts:
    for host in hosts:
        try:
            urllib.request.urlopen(f'https://{host.strip()}/', timeout=15)
        except urllib.error.URLError as error:
            if isinstance(error.reason, ssl.SSLCertVerificationError):
                continue
            raise
        raise AssertionError(f'Compromised chain accepted: {host.strip()}')
print('PASS Python: all 14 compromised chains rejected')
PY

printf 'idna==3.11\n' > "$tmp/requirements.in"
uv pip compile --no-config --no-cache --no-deps --index-url https://pypi.org/simple "$tmp/requirements.in" > /dev/null
while read -r host; do
  if uv pip compile --no-config --no-cache --no-deps --index-url "https://$host/" "$tmp/requirements.in" > "$tmp/uv" 2>&1; then
    printf 'FAIL uv: compromised chain accepted: %s\n' "$host" >&2
    exit 1
  fi
  if ! grep -q 'invalid peer certificate:' "$tmp/uv"; then
    printf 'FAIL uv: inconclusive result for %s\n' "$host" >&2
    exit 1
  fi
done < "$tmp/hosts"
echo 'PASS uv: all 14 compromised chains rejected'
