# Isolation: nspawn + capsule

Two ways to run the workspace in isolation outside a devcontainer.

## systemd-nspawn

Preferred for full-OS isolation (own root fs, network namespace).

```sh
# 1. Provision a root filesystem (one-time).
sudo debootstrap stable /var/lib/machines/bodnar-sh

# 2. Drop the unit in place.
sudo cp bodnar-sh.nspawn /etc/systemd/nspawn/bodnar-sh.nspawn

# 3. Start it.
sudo machinectl start bodnar-sh
sudo machinectl shell bodnar-sh

# 4. From inside: bootstrap.
cd ~ && ./dotfiles/setup.sh
mise install
dotstate activate
```

`Bind=/workspaces/code/github.com/bodnar-sh:/home/bodnar` exposes the workspace as the container's `$HOME`. All XDG paths in the unit resolve under there, so the container's environment is identical to the host directory's contents.

## systemd-capsule (systemd ≥ 256)

Lighter-weight per-user sandboxing. No separate root fs — runs under your UID with a sandboxed home.

```sh
mkdir -p ~/.config/systemd/capsule
cp capsule.conf ~/.config/systemd/capsule/bodnar-sh.capsule
systemctl --user daemon-reload
systemctl --user start capsule@bodnar-sh.service
```

Both configs set `HOME` to the workspace directory, so dotstate, mise, cargo, and the XDG-respecting tools all read/write inside the workspace tree — nothing leaks to `/home/<host-user>/.config`.

## Sanity check

From inside either isolation environment:

```sh
echo "$HOME"                       # → /workspaces/code/github.com/bodnar-sh (or /home/bodnar in nspawn)
echo "$XDG_CONFIG_HOME"            # → $HOME/.config
ls "$XDG_CONFIG_HOME" | head       # tool dirs symlinked from dotfiles/
```
