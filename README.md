# gh-zs

Official **GitHub CLI (`gh`) extension** for [Zero Shot](https://zeroshot.now) — turn raw `git diff`s, blunt review drafts, and commit logs into clear PR descriptions, diplomatic code reviews, and release notes directly from your terminal.

Powered by the 996-lens [Zero Shot CLI](https://zeroshot.now/setup) (`zs.mjs`) with automatic zero-config bootstrapping and **$0 local Ollama mode** (`--local`).

## Install

```bash
gh extension install MikeClintonAI/gh-zs
```

Upgrade anytime:

```bash
gh extension upgrade zs
```

> **Zero external dependencies beyond `gh` and Node.js 18+:** If `zs` is not already installed, `gh-zs` automatically bootstraps `https://zeroshot.now/download/zs.mjs` on first run (or install globally via `curl -fsSL https://zeroshot.now/install.sh | ZEROSHOT_CLI_ONLY=1 sh`).

## Commands

### 1. PR Descriptions from `git diff` (`gh zs pr`)

Rewrites your branch commits and diff through the `pr-description` lens:

```bash
# Print a polished PR description for the current branch
gh zs pr

# Diff only staged changes
gh zs pr --staged

# Create a PR directly with the generated description
gh zs pr --base main --create

# Update an existing PR description
gh zs pr --edit 42

# Run 100% offline with local Ollama ($0)
gh zs pr --local --model qwen2.5:7b
```

### 2. Diplomatic Code Reviews (`gh zs review`)

Softens blunt review feedback with the `diplomat` lens or tightens technical critiques with `code-reviewer`:

```bash
gh zs review "this retry loop is brittle and leaks sockets on timeout"

# Switch to technical code-reviewer lens
echo "no error handling on JSON.parse" | gh zs review --mode code-reviewer

# Post directly to PR #128
gh zs review --pr 128 "please split this 400-line helper into smaller units"
```

### 3. Release Notes (`gh zs release`)

Converts `git log` since your last tag into crisp changelog notes via `changelog-entry`:

```bash
# Auto-detects latest git tag..HEAD
gh zs release

# Explicit range + copy to clipboard
gh zs release v1.4.0..HEAD --copy
```

### 4. Browse 996 Lenses & Authenticate

```bash
gh zs login              # 50 free transforms + synced Voice DNA
gh zs lenses github      # Browse catalog
gh zs doctor             # Verify Node, auth, API latency & Ollama
```

## Global Flags

| Flag | Description |
|---|---|
| `-l, --lens <id>` | Override the Zero Shot lens ID |
| `--local` | Use local Ollama (`http://127.0.0.1:11434/v1`) for $0 offline rewrites |
| `--model <name>` | Ollama model name (e.g. `llama3.2`, `qwen2.5:7b`) |
| `-v, --voice <style>` | Personal Voice DNA style hint |
| `--copy` | Copy output to system clipboard |

## License

MIT — see [LICENSE](./LICENSE).
