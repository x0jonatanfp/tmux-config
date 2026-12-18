#!/usr/bin/env bash
set -uo pipefail

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
tmp=$(mktemp -d)
sock=tmux-config-test-$$
fails=0
trap 'tmux -L "$sock" kill-server 2>/dev/null; rm -rf "$tmp"' EXIT

check() {
  local desc=$1
  shift
  if "$@" >/dev/null 2>&1; then echo "ok    $desc"; else echo "FALLO $desc"; fails=$((fails + 1)); fi
}

for f in "$repo"/bin/* "$repo"/install.sh "$repo"/tests/test.sh; do
  check "bash -n $(basename "$f")" bash -n "$f"
done
if command -v shellcheck >/dev/null; then
  check "shellcheck" shellcheck "$repo"/bin/* "$repo"/install.sh
else
  echo "omit  shellcheck no está instalado"
fi

mkdir -p "$tmp/home"
export HOME=$tmp/home XDG_RUNTIME_DIR=$tmp
errors=$(tmux -L "$sock" -f "$repo/tmux.conf" new-session -d 2>&1)
check "tmux.conf carga sin errores" test -z "$errors"
check "detach-on-destroy off" test "$(tmux -L "$sock" show -gv detach-on-destroy)" = off
check "el terminal toma el título sesión:ventana" test "$(tmux -L "$sock" show -gv set-titles):$(tmux -L "$sock" show -gv set-titles-string)" = "on:#S:#W"
check "history-limit 50000" test "$(tmux -L "$sock" show -gv history-limit)" = 50000
check "monitor-activity off" test "$(tmux -L "$sock" show -wgv monitor-activity)" = off
check "monitor-silence 0" test "$(tmux -L "$sock" show -wgv monitor-silence)" = 0
check "terminal-features con RGB" grep -q 'RGB' <<<"$(tmux -L "$sock" show -s terminal-features)"
check "paleta fucsia sin restos del rosa antiguo" bash -c '! grep -qiE "#ff6fb5|#ffa6d2|#ff79c6|#9d2c6b" "$0" "$1" "$2"' "$repo/tmux.conf" "$repo/bin/tmux-git" "$repo/bin/tmux-switch" "$repo/bin/tmux-windows"
check "barra: iconos de sesión, prefijo y reloj" bash -c 'for g in "\xef\x92\x89" "\xef\x84\x9c" "\xef\x80\x97"; do grep -q "$(printf "$g")" "$0" || exit 1; done' "$repo/tmux.conf"
check "barra: marca de paneles sincronizados" grep -q "pane_synchronized" "$repo/tmux.conf"
check "claude se restaura con --continue" grep -q 'claude->claude --continue' <<<"$(tmux -L "$sock" show -gv @resurrect-processes)"
check "freebuff se restaura con --continue" grep -q 'freebuff->freebuff --continue' <<<"$(tmux -L "$sock" show -gv @resurrect-processes)"
relaunch() {
  local entry match
  eval "set -- $(tmux -L "$sock" show -gv @resurrect-processes)"
  for entry in "$@"; do
    match=${entry%%->*}
    [[ $command =~ (${match#\~}) ]] && { echo "${entry#*->}"; return; }
  done
}
relaunches() {
  command=$1
  test "$(relaunch)" = "$2"
}
check "codex se restaura con resume --last" relaunches "/opt/bin/codex -m some-model" "codex resume --last"
check "opencode se restaura con --continue" relaunches "opencode" "opencode --continue"
check "pi se restaura con --continue" relaunches "pi" "pi --continue"
check "un proceso que solo nombra un agente no se relanza" relaunches "vim /tmp/fix-codex/pi.md" ""
check "prefix w abre el selector de ventanas" grep -q 'tmux-windows' <<<"$(tmux -L "$sock" list-keys -T prefix w)"
menu=$(tmux -L "$sock" list-keys -T root MouseDown1StatusLeft)
check "clic en la píldora de la sesión abre el menú" grep -q 'display-menu' <<<"$menu"
check "el menú confirma antes de cerrar sesión, ventana y panel" test "$(grep -o 'confirm-before' <<<"$menu" | wc -l)" = 3
check "ruta actual en bind c" grep -q 'pane_current_path' <<<"$(tmux -L "$sock" list-keys -T prefix c)"
tmux -L "$sock" kill-server 2>/dev/null

echo "fichero real" >"$HOME/.tmux.conf"
check "install.sh --no-plugins" "$repo/install.sh" --no-plugins
check "~/.tmux.conf es un enlace al repo" test "$(readlink "$HOME/.tmux.conf")" = "$repo/tmux.conf"
check "copia de seguridad del fichero previo" bash -c 'grep -q "fichero real" "$HOME"/.tmux.conf.bak-*'
check "scripts enlazados" test "$(readlink "$HOME/.local/bin/tmux-git")" = "$repo/bin/tmux-git"
check "unidad de systemd enlazada" test "$(readlink "$HOME/.config/systemd/user/tmux.service")" = "$repo/systemd/tmux.service"
check "segunda ejecución sin cambios" bash -c '! "$0" --no-plugins | grep -qE "^(enlazado|copia)"' "$repo/install.sh"

if command -v systemd-analyze >/dev/null; then
  check "systemd-analyze verify tmux.service" systemd-analyze --user verify "$repo/systemd/tmux.service"
else
  echo "omit  systemd-analyze no está instalado"
fi

check "tmux.service no guarda al parar" bash -c '! grep -q "^ExecStop" "$0"' "$repo/systemd/tmux.service"

scripts=$HOME/.tmux/plugins/tmux-resurrect/scripts
mkdir -p "$scripts"
printf '#!/bin/sh\necho "$PPID" >>"$HOME/saves"\n' >"$scripts/save.sh"
printf '#!/bin/sh\ntouch "$HOME/restored"\n' >"$scripts/restore.sh"
chmod +x "$scripts"/*.sh
tp() { TMUX="$(tmux -L "$sock" display -p '#{socket_path},0,0')" "$repo/bin/tmux-persist" "$@"; }
export -f tp
export sock repo
tmux -L "$sock" -f /dev/null start-server \; set -g exit-empty off
tmux -L "$sock" new-session -d -s persist
check "tmux-persist restore con sesiones no restaura" bash -c 'rm -f "$HOME/restored"; tp restore; test ! -e "$HOME/restored"'
tmux -L "$sock" kill-session -t persist
check "tmux-persist restore con servidor vacío restaura" bash -c 'rm -f "$HOME/restored"; tp restore; test -e "$HOME/restored"'
check "tmux-persist sin argumento falla" bash -c '! "$0"' "$repo/bin/tmux-persist"
tmux -L "$sock" kill-server 2>/dev/null

auto() { env -u TMUX TMUX_TMPDIR="$tmp" tmux -L default "$@"; }
saves_again() {
  rm -f "$HOME/saves"
  sleep 0.7
  test -s "$HOME/saves"
}
TMUX_PERSIST_INTERVAL=0.2 auto -f "$HOME/.tmux.conf" new-session -d -s auto "sleep 30" >/dev/null 2>&1
check "autoguardado sin ningún cliente conectado" saves_again
auto source-file "$HOME/.tmux.conf" >/dev/null 2>&1
check "autoguardado sigue tras recargar la configuración" saves_again
check "recargar no duplica el autoguardado" test "$(sort -u "$HOME/saves" | wc -l)" = 1
auto kill-session -t auto
auto set -g exit-empty off 2>/dev/null
auto kill-server 2>/dev/null
rm -f "$HOME/saves"
sleep 0.5
check "autoguardado para con el servidor" test ! -e "$HOME/saves"
TMUX_PERSIST_INTERVAL=0.2 auto -f /dev/null start-server \; set -g exit-empty off
auto run-shell -b "$repo/bin/tmux-persist autosave"
sleep 0.5
check "sin sesiones no se guarda" test ! -e "$HOME/saves"
auto kill-server 2>/dev/null
rm -f "$HOME/saves"
TMUX_PERSIST_INTERVAL=0.2 tmux -L "$sock" -f "$HOME/.tmux.conf" new-session -d -s other "sleep 30" >/dev/null 2>&1
sleep 0.5
check "un servidor en otro socket no pisa el guardado" test ! -e "$HOME/saves"
tmux -L "$sock" kill-server 2>/dev/null

tw_check() {
  local out
  tmux -L "$sock" new-session -d -s "tw$$" "printf '%b' '$3'; sleep 30"
  sleep 0.4
  out=$(TMUX="$(tmux -L "$sock" display -p '#{socket_path},0,0')" "$repo/bin/tmux-working" "$(tmux -L "$sock" display -p -t "tw$$" '#{window_id}')")
  tmux -L "$sock" kill-session -t "tw$$" 2>/dev/null
  if [[ $2 = si ]]; then check "tmux-working: $1" test -n "$out"; else check "tmux-working: $1" test -z "$out"; fi
}
tw_check "claude trabajando" si '* Actualizing... (4s)\n  esc to interrupt\n'
tw_check "claude parado" no '  ? for shortcuts\n'
tw_check "codex trabajando" si '• Assessing trigger lock overhead (5m 19s • esc to interrupt)\n'
tw_check "texto que cita esc to interrupt" no 'Detectaba (`esc to interrupt`) y tambien esc to interrupt, en prosa.\n'
tw_check "claude trabajando con pie de permisos" si '  ⏵⏵ bypass permissions on (shift+tab to cycle) · esc to interrupt\n'
tw_check "claude parado con shell y monitor en segundo plano" si '  ⏵⏵ bypass permissions on · 1 shell, 1 monitor · ↓ to manage    /rc\n'
tw_check "claude parado con varios shells" si '  ⏵⏵ bypass permissions on · 2 shells · ↓ to manage\n'
tw_check "claude trabajando con aviso de actualización en el pie" si '  ⏵⏵ bypass permissions on (shift+tab to cycle) · esc to interrupt  ✔ Update installed · Restart to update\n'
tw_check "codex esperando aprobación" no '  Press enter to confirm or esc to cancel\n'
tw_check "opencode trabajando" si '   ■■■⬝⬝⬝⬝⬝ esc interrupt\n'
tw_check "opencode parado" no '  Build · Big Pickle OpenCode\n'
tw_check "pi trabajando" si '── ⠧ Working ───────\n'
tw_check "pi parado" no '🧠 probe · ready\n'
tw_check "freebuff trabajando" si ' working...\n│  ▍Add to the current task (/ for commands)\n'
tw_check "freebuff parado con cuenta atrás" no ' 3:24 left · 42.9K (4%)\n│  Enter a coding task or / for commands\n'
tw_check "panel sin agente" no 'cultofskaro@void:~$ \n'
check "tmux-working ignora una ventana inválida" bash -c 'test -z "$("$0" x)"' "$repo/bin/tmux-working"
tmux -L "$sock" new-session -d -s twin "sleep 30"
tmux -L "$sock" split-window -d -t twin "printf '%b' ' working...\n│  ▍Add to the current task\n'; sleep 30"
sleep 0.4
out=$(TMUX="$(tmux -L "$sock" display -p '#{socket_path},0,0')" "$repo/bin/tmux-working" "$(tmux -L "$sock" display -p -t twin '#{window_id}')")
check "tmux-working detecta un agente en un panel no activo de la ventana" test -n "$out"
tmux -L "$sock" kill-session -t twin
tmux -L "$sock" new-session -d -s busy "printf '%b' ' working...\n│  ▍Add to the current task\n'; sleep 30"
tmux -L "$sock" new-session -d -s idle "printf '%b' 'cultofskaro@void:~$ \n'; sleep 30"
sleep 0.4
targets=$(TMUX="$(tmux -L "$sock" display -p '#{socket_path},0,0')" "$repo/bin/tmux-working" --targets)
check "tmux-working --targets lista la ventana con agente trabajando" test "$targets" = "busy:1"
tmux -L "$sock" kill-server 2>/dev/null
check "tmux-sysstat imprime CPU, RAM y disco" bash -c '"$0" >/dev/null; test "$("$0" | grep -o "│" | wc -l)" = 2' "$repo/bin/tmux-sysstat"
git init -q "$tmp/repo" && git -C "$tmp/repo" -c user.name=t -c user.email=t@t commit -q --allow-empty -m init
check "tmux-git en repo limpio muestra ✓" bash -c '"$0" "$1" | grep -q "✓"' "$repo/bin/tmux-git" "$tmp/repo"
touch "$tmp/repo/nuevo"
check "tmux-git marca ficheros sin seguimiento" bash -c '"$0" "$1" | grep -q "?1"' "$repo/bin/tmux-git" "$tmp/repo"
check "tmux-git fuera de repo no imprime nada" test -z "$("$repo/bin/tmux-git" "$tmp")"

echo
if ((fails)); then echo "$fails fallo(s)"; exit 1; fi
echo "Todo correcto"
