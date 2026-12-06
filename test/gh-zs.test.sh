#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

# Syntax check
bash -n "$ROOT_DIR/gh-zs"

# Version & help
ver="$("$ROOT_DIR/gh-zs" --version)"
[[ "$ver" == "gh-zs 1.0.0" ]] || { echo "Unexpected version: $ver"; exit 1; }
"$ROOT_DIR/gh-zs" --help | grep -q "gh zs pr"

# Create mock zs binary
MOCK_ZS="$TMP_DIR/mock-zs"
cat <<'MOCK' > "$MOCK_ZS"
#!/usr/bin/env bash
printf 'ARGS:%s\n' "$*"
printf 'STDIN:%s\n' "$(cat)"
MOCK
chmod +x "$MOCK_ZS"

# Test review with diplomat + --local
out="$(GH_ZS_BIN="$MOCK_ZS" "$ROOT_DIR/gh-zs" review --local --model llama3.2 "this code is broken")"
echo "$out" | grep -q "ARGS:-l diplomat --app github --local --model llama3.2"
echo "$out" | grep -q "STDIN:this code is broken"

# Test review with code-reviewer mode via stdin
out="$(printf 'fix null check' | GH_ZS_BIN="$MOCK_ZS" "$ROOT_DIR/gh-zs" review --mode code-reviewer)"
echo "$out" | grep -q "ARGS:-l code-reviewer --app github"
echo "$out" | grep -q "STDIN:fix null check"

# Test pr and release inside temp git repo
REPO="$TMP_DIR/repo"
mkdir -p "$REPO"
git -C "$REPO" init -q
git -C "$REPO" config user.name "Test"
git -C "$REPO" config user.email "test@example.com"
echo "v1" > "$REPO/app.txt"
git -C "$REPO" add app.txt
git -C "$REPO" commit -q -m "initial commit"
git -C "$REPO" tag v0.1.0
echo "v2" >> "$REPO/app.txt"
git -C "$REPO" add app.txt
git -C "$REPO" commit -q -m "feat: add retry logic"
echo "v3" >> "$REPO/app.txt"
git -C "$REPO" add app.txt

out="$(cd "$REPO" && GH_ZS_BIN="$MOCK_ZS" "$ROOT_DIR/gh-zs" pr --staged)"
echo "$out" | grep -q "ARGS:-l pr-description --app github"
echo "$out" | grep -q "+v3"

out="$(cd "$REPO" && GH_ZS_BIN="$MOCK_ZS" "$ROOT_DIR/gh-zs" release)"
echo "$out" | grep -q "ARGS:-l changelog-entry --app github"
echo "$out" | grep -q "feat: add retry logic"

echo "PASS: all gh-zs tests passed"
