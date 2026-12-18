# tmux-config

[Leer en español](README.es.md)

A tmux configuration and its helper scripts, versioned and installed through symlinks. Status bar with system metrics (CPU, RAM, disk), git branch and status, an fzf session picker, and session persistence across reboots.

## Contents

| Path | What it is |
| --- | --- |
| `tmux.conf` | The full configuration (linked as `~/.tmux.conf`). |
| `bin/tmux-sysstat` | Status bar segment: CPU, RAM and disk, colored by load. |
| `bin/tmux-git` | Status bar segment: branch and git status of the pane's path (`✓` clean, `+` staged, `~` modified, `?` untracked, `!` conflicts, `⇡`/`⇣` ahead/behind). |
| `bin/tmux-switch` | fzf session picker in a popup (`prefix s` / `prefix f`). A pink `●` marks the sessions with an agent working. |
| `bin/tmux-windows` | fzf picker for every window of every session, in a popup (`prefix w`). A pink `●` marks the windows with an agent working. |
| `bin/tmux-working` | Status bar segment: pink `●` on a window whose agent is working (Claude Code, Codex, opencode, pi or freebuff) in any of its panes, or a Claude Code with background shells or monitors. With `--targets` it lists the `session:window` of every working pane, which the two pickers use. |
| `install.sh` | Creates the links, clones the persistence plugins and enables the systemd user service. |
| `systemd/tmux.service` | User service that starts the tmux server at boot and restores the saved sessions. |
| `bin/tmux-persist` | Restores the last save on start (used by the service) and saves the sessions every 15 minutes (started by `tmux.conf`). |
| `tests/test.sh` | Tests that do not touch your real configuration. |

## Requirements

- tmux 3.4 or newer (tested on 3.6).
- A Nerd Font in your terminal emulator (the status bar icons).
- `fzf` for the session picker.
- `git` for the status bar and to clone the plugins.

## Installation

```bash
./install.sh
```

Links `~/.tmux.conf` and the scripts in `bin/` into `~/.local/bin/` (which must be in your `PATH`). If a real file was already there, it is kept as `<target>.bak-<date>`. With `--no-plugins` the plugins are not cloned. Inside tmux, reload with `prefix r`.

## Usage

Custom keys (the prefix is the default one, `Ctrl-b`):

| Key | Action |
| --- | --- |
| `prefix s` / `prefix f` | fzf session picker with preview. |
| `prefix w` | fzf window picker (all sessions) with preview. |
| `prefix S` | Classic session tree. |
| `prefix r` | Reload the configuration. |

Clicking the session name pill (left of the status bar) opens a menu to drive tmux with the mouse: switch, create, rename or close sessions and windows, move windows, split, zoom, sync or close panes, reload the configuration and detach. Closing asks for confirmation; the confirmation and the names are typed. If the terminal is too short for the whole menu, tmux does not show it. Menu entries are in Spanish.

`prefix c`, `prefix %` and `prefix "` keep their meaning, but now open the window or pane in the current pane's path.

The terminal emulator's title shows `session:window`.

## Persistence

The tmux server saves your sessions every 15 minutes with `tmux-resurrect` (version pinned in `install.sh`), and the service restores them when the tmux server starts. Sessions, windows, panes and paths come back. **Processes do not come back**, except the agents: `claude`, `freebuff`, `opencode` and `pi` are relaunched with `--continue`, and `codex` with `resume --last`, in the pane's path, so they pick up the last conversation of that folder. Anything else that was running has to be started again.

`install.sh` enables a systemd user service (`tmux.service`) and turns on lingering (`loginctl enable-linger`), so the server starts at boot, without any login, and restores the sessions; you never have to start tmux by hand first. Nothing is saved when the service stops: on shutdown the agents die at the same time as the server, and that half-dead state would overwrite the last good save. A reboot therefore brings back the last periodic save, so changes made since then are lost. `tmux.conf` starts the periodic save (`tmux-persist autosave`): it does not depend on the status bar, on attached clients or on systemd, and it survives config reloads. Only the server on the `default` socket saves, so a side server (`tmux -L`) cannot overwrite your sessions. Where there is no user systemd the install skips this step and prints a notice; enable the service by hand then.

## Versioning

Releases are cut with `make release`: the version in `VERSION` and the `CHANGELOG.md` come from the commit types (Conventional Commits).

## Tests

```bash
tests/test.sh
```

It checks the scripts' syntax, that the configuration loads without errors and sets the expected options, that `install.sh` links, backs up and is idempotent, and that the status bar segments print what they should. It also runs `shellcheck` if it is installed.

## Architecture

It is all configuration and bash. The status bar segments print tmux `#[...]` styles and are called with `#()` every `status-interval`; `tmux-sysstat` keeps the previous `/proc/stat` reading in `XDG_RUNTIME_DIR` to compute CPU as a delta. The plugins are loaded with `run-shell` from `~/.tmux/plugins`.

## License

[MIT](LICENSE)
