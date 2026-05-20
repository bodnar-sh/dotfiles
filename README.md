# bodnar-sh/dotfiles

dotstate-managed dotfiles + container orchestration for the `bodnar-sh` workspace.

## What's here

| Path | Purpose |
| --- | --- |
| `mise.toml` | Toolchain + workspace-local XDG env (cargo, mise, dotstate, oxlint, oxfmt, trufflehog, nyx-scanner, socket) |
| `package.json` | Pulls `github:bodnar-sh/configs` so `oxlint.config.ts` / `oxfmt.config.ts` resolve |
| `setup.sh` | Idempotent bootstrap: clones sibling repos, creates XDG dirs + symlinks, runs `bun install` |
| `.devcontainer/` | VSCode dev container (Debian + nushell + bun + mise) |
| `.nspawn/` | systemd-nspawn unit + systemd-capsule config (alt isolation) |
| `nvim/` `vscode/` `nushell/` `ghostty/` `zellij/` `mise/` | Per-tool config, dotstate-tracked |

## Bootstrap a new machine

```sh
gh repo clone bodnar-sh/dotfiles
./dotfiles/setup.sh
```

That's it. The script clones `configs`, `bodnar-sh`, and `.ai` as siblings, creates workspace-local XDG dirs (`.config`, `.local/share`, `.cache`, `.cargo`), wires up symlinks, and runs `bun install`.

## Isolation

The entire workspace is independent of `~/.config/`. All paths resolve inside `/workspaces/code/github.com/bodnar-sh/` via XDG env overrides in `mise.toml`. Launch isolated via:

- **devcontainer**: open the workspace in VSCode → "Reopen in Container"
- **systemd-nspawn**: `sudo systemd-nspawn --settings=true -M bodnar-sh` (see `.nspawn/README.md`)
- **systemd-capsule** (systemd ≥ 256): see `.nspawn/README.md`

## Toolchain

```sh
mise install
```

Installs dotstate, nyx-scanner, trufflehog, oxlint, oxfmt, bun, and the Socket CLI into workspace-local paths.

## Dotfile sync

After `mise install`:

```sh
dotstate activate
```

Creates the live symlinks from `.config/<tool>` → `dotfiles/<tool>`. See [dotstate docs](https://github.com/serkanyersen/dotstate).
