# AGENTS.md

tmux configuration (`tmux.conf`), its scripts (`bin/`) and the symlink installer (`install.sh`). Public repo. Docs are bilingual: `README.md` (English) and `README.es.md` (Spanish) must stay equivalent. The code carries no comments at all: whatever needs explaining goes in a name, a test, `AGENTS.md` or the README.

## Commands

- Install: `./install.sh` (or `./install.sh --no-plugins`).
- Test: `tests/test.sh`. It uses a temporary `HOME` and an isolated tmux server (`-L`); it never touches the real configuration.
- Release: `make release` (needs a clean tree). The version lives in `VERSION` and is computed from the commit types by `commit-and-tag-version` (`!` major, `feat` minor, `fix` patch, anything else nothing); never edit it by hand.
- Reload in a live session: `tmux source-file ~/.tmux.conf` (or `prefix r`).

## Conventions

- Scripts are bash with `set -u`/`pipefail`, with no hardcoded paths or user names (no `/home/<user>`).
- `~/.tmux.conf` and `~/.local/bin/tmux-*` are **links** to this repo. Edit here, never the target.
- Plugins are pinned to a version in `install.sh` (`RESURRECT_REF`). To update, change the version and rerun the install on a clean machine.
- A behavior change comes with its case in `tests/test.sh` and updates both READMEs in the same change.
- Nothing private in the repo: no real paths, user names, hosts, IPs or secrets. Run `gitleaks dir . --redact --no-banner` before pushing.

## Gotchas

- The bar uses `#rrggbb` colors: they depend on `terminal-features ",xterm-256color:RGB"`. If the emulator's `TERM` changes, adjust that pattern.
- Each window's icon is chosen by **name** (`claude*`, `*vim*`, `ssh*`): if something renames windows, the icon is lost.
- The bar's pink `●` dot is `bin/tmux-working`, fed `#{window_id}` and checking every pane of the window, not just the active one: it greps the last lines of each pane for what each agent shows only while working (`esc to interrupt` in Claude Code and Codex, `esc interrupt` in opencode, `Working` between rules in pi, `working...` and the `Add to the current task` prompt in freebuff). A Claude Code with background shells or monitors also counts (`N shells, N monitors · ↓ to manage` in its footer), even if it is a long-running server. Countdowns and clocks of an idle agent do not count, and neither does prose quoting a marker: `esc (to) interrupt` only counts at the start of a line or right after a `· `, `• `, `■ ` or `⬝ ` separator, as the status lines draw it. A new agent needs its marker added there and a fixture in `tests/test.sh`. `monitor-activity` and `monitor-silence` stay off on purpose. The bell style is set to the normal tab color; tmux's default is reverse video. `tmux-working --targets` runs the same check over every pane and prints the `session:window` of the working ones; `tmux-switch` and `tmux-windows` read it to put the pink dot next to the sessions and windows with a working agent.
- Persistence restores layout and paths, plus only the processes listed in `@resurrect-processes` (the agents: `claude`, `freebuff`, `opencode` and `pi` with `--continue`, `codex` with `resume --last`); the panes' `sudo su` is deliberately not restored. Resurrect only relaunches a pane if its index exists, so the `base-index`/`pane-base-index` settings must match the saved layout. Restore is done by `systemd/tmux.service` (user unit, enabled by `install.sh`, which also runs `loginctl enable-linger` so it starts at boot) through `bin/tmux-persist restore` in `ExecStartPost`. Periodic saves come from `bin/tmux-persist autosave`, a loop that `tmux.conf` starts with `run-shell -b`: one per server (`flock`), only on the `default` socket. tmux-continuum is not used: it saves from `status-right`, so it stops without attached clients and a config reload can drop its hook. There is deliberately no `ExecStop`: on shutdown systemd kills the pane scopes while the unit is stopping, so a save at that point records a half-dead server and becomes `last`.
- Copy from inside goes through OSC 52 wrapped in a passthrough, so `allow-passthrough` must stay `on`: with the default `off` tmux dropped it and the app still said «Copied». `set-clipboard on` makes tmux take the request itself instead of forwarding it out. To revert: `allow-passthrough off` plus `set-clipboard external`.
- The resurrect scripts read the socket from `$TMUX`, which systemd does not define (`tmux -S ''` fails silently), so `bin/tmux-persist` always calls them through `tmux run-shell`.
- `extended-keys on` is required by pi; `escape-time 50` avoids the default 500 ms lag when leaving vi modes.
- `bind c`, `%` and `"` are redefined with `-c "#{pane_current_path}"`; any other `split-window` or `new-window` binding must carry it too.
- `VERSION` has no trailing newline on purpose: `commit-and-tag-version` reads it raw and a newline ends up in the tag name, which git rejects. Don't let an editor add one.
