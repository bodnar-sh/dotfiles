#!/usr/bin/env bash
# Bootstraps the bodnar-sh workspace. Idempotent — safe to re-run.
#
# Layout it produces (relative to WORKSPACE_ROOT):
#   dotfiles/        (this repo)
#   configs/         (sibling, github:bodnar-sh/configs)
#   bodnar-sh/       (sibling, profile README)
#   .ai/             (sibling, AI assistant configs)
#   .config/         (XDG_CONFIG_HOME)
#   .local/share     (XDG_DATA_HOME)
#   .local/state     (XDG_STATE_HOME)
#   .cache/          (XDG_CACHE_HOME)
#   .cargo/          (CARGO_HOME)
#   .{tool}          (relative symlink -> dotfiles/{tool})
#   .claude          (relative symlink -> .ai/claude)
#   .opencode        (relative symlink -> .ai/opencode)
#   .devcontainer    (relative symlink -> dotfiles/.devcontainer)
#   .nspawn          (relative symlink -> dotfiles/.nspawn)

set -euo pipefail

script_dir="$(cd "$(dirname "$0")" && pwd)"
WORKSPACE_ROOT="$(cd "$script_dir/.." && pwd)"
cd "$WORKSPACE_ROOT"

echo "[setup] WORKSPACE_ROOT=$WORKSPACE_ROOT"

# 1. Clone sibling repos if missing.
for repo in configs bodnar-sh .ai; do
  if [ -d "$repo/.git" ]; then
    echo "[setup] sibling $repo: already cloned"
  else
    echo "[setup] cloning bodnar-sh/$repo"
    gh repo clone "bodnar-sh/$repo" "$repo"
  fi
done

# 2. Workspace-local XDG dirs.
mkdir -p .config .local/share .local/state .cache .cargo

# 3. dotstate-tracked tool symlinks: .config/<tool> -> ../dotfiles/<tool>
for tool in nvim vscode nushell ghostty zellij mise; do
  ln -snf "../dotfiles/$tool" ".config/$tool"
done

# 4. AI symlinks: .config/<assistant> -> ../.ai/<assistant>
ln -snf "../.ai/claude" ".config/claude"
ln -snf "../.ai/opencode" ".config/opencode"

# 5. Workspace-root convenience symlinks (for direct access from $WORKSPACE_ROOT).
for tool in nvim vscode nushell ghostty zellij mise; do
  ln -snf "dotfiles/$tool" ".$tool"
done
ln -snf ".ai/claude" ".claude"
ln -snf ".ai/opencode" ".opencode"

# 6. Surface container configs at workspace root so VSCode + nspawn find them.
ln -snf "dotfiles/.devcontainer" ".devcontainer"
ln -snf "dotfiles/.nspawn" ".nspawn"

# 7. Install bun deps so @bodnar-sh/configs lands in node_modules.
if command -v bun >/dev/null 2>&1; then
  echo "[setup] bun install in dotfiles/"
  ( cd "$script_dir" && bun install )
else
  echo "[setup] WARN bun not on PATH — skipping. Run 'mise install' then 'bun install' in dotfiles/." >&2
fi

echo "[setup] done"
echo "[setup] next: 'mise install' to fetch the toolchain; 'dotstate activate' to wire dotfiles into XDG paths"
