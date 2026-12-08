#!/usr/bin/env bash

set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
TEST_DIR="$(mktemp -d)"

trap 'rm -rf "$TEST_DIR"' EXIT

mkdir -p "$TEST_DIR/bin" "$TEST_DIR/output"

# Mock DNS resolver
cat > "$TEST_DIR/bin/dig" <<'MOCK'
#!/usr/bin/env bash

host=""
for arg in "$@"; do
    [[ "$arg" == *.* ]] && host="$arg"
done

record="${!#}"

case "$host:$record" in
    www.example.test:A)
        echo "192.0.2.10"
        ;;
    api.example.test:A)
        echo "192.0.2.20"
        ;;
    api.example.test:AAAA)
        echo "2001:db8::20"
        ;;
esac
MOCK

# Mock HTTP client
cat > "$TEST_DIR/bin/curl" <<'MOCK'
#!/usr/bin/env bash

url="${!#}"

printf '200|%s|192.0.2.10|text/html' "$url"
MOCK

chmod +x "$TEST_DIR/bin/dig" "$TEST_DIR/bin/curl"

# Test wordlist
cat > "$TEST_DIR/wordlist.txt" <<'EOF_WORDS'
www
api
missing
EOF_WORDS

echo "========== SUBENUM SMOKE TEST =========="

PATH="$TEST_DIR/bin:$PATH" \
    "$ROOT_DIR/subenum.sh" \
    -d example.test \
    -w "$TEST_DIR/wordlist.txt" \
    -o "$TEST_DIR/output"

echo
echo "========== VALIDATING RESULTS =========="

RESULTS="$TEST_DIR/output"

for file in subdomains.txt dns_results.txt http_results.txt report.json report.csv report.txt; do
    if [[ -s "$RESULTS/$file" ]]; then
        echo "[OK] $file"
    else
        echo "[FAIL] $file"
        exit 1
    fi
done

grep -Fxq "www.example.test" "$RESULTS/subdomains.txt"
grep -Fxq "api.example.test" "$RESULTS/subdomains.txt"

if grep -Fxq "missing.example.test" "$RESULTS/subdomains.txt"; then
    echo "[FAIL] False subdomain detected"
    exit 1
fi

echo "[OK] Subdomain discovery"

jq -e '
    .target == "example.test"
    and .statistics.discovered_subdomains == 2
    and (.subdomains | length == 2)
' "$RESULTS/report.json" >/dev/null

echo "[OK] JSON validation"

[[ "$(wc -l < "$RESULTS/report.csv")" -eq 3 ]]
echo "[OK] CSV validation"

grep -q "DNS RESULTS" "$RESULTS/report.txt"
grep -q "HTTP RESULTS" "$RESULTS/report.txt"

echo "[OK] TXT report validation"

echo
echo "[+] ALL TESTS PASSED"
