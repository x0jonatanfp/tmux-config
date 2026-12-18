# tmux-config

[Read in English](README.md)

Configuración de tmux y sus scripts auxiliares, versionada y desplegada con enlaces simbólicos. Barra de estado con métricas (CPU, RAM, disco), rama y estado de git, selector de sesiones con fzf y persistencia de sesiones tras reiniciar.

## Contenido

| Ruta | Qué es |
| --- | --- |
| `tmux.conf` | Configuración completa (se enlaza como `~/.tmux.conf`). |
| `bin/tmux-sysstat` | Segmento de la barra: CPU, RAM y disco con color por carga. |
| `bin/tmux-git` | Segmento de la barra: rama y estado git de la ruta del panel (`✓` limpio, `+` preparados, `~` modificados, `?` sin seguimiento, `!` conflictos, `⇡`/`⇣` por delante/detrás). |
| `bin/tmux-switch` | Selector de sesiones con fzf en popup (`prefix s` / `prefix f`). Un `●` rosa marca las sesiones con un agente trabajando. |
| `bin/tmux-windows` | Selector fzf de todas las ventanas de todas las sesiones, en popup (`prefix w`). Un `●` rosa marca las ventanas con un agente trabajando. |
| `bin/tmux-working` | Segmento de la barra: `●` rosa en la ventana cuyo agente está trabajando (Claude Code, Codex, opencode, pi o freebuff) en cualquiera de sus paneles, o un Claude Code con shells o monitores en segundo plano. Con `--targets` lista el `sesión:ventana` de cada panel que trabaja, que usan los dos selectores. |
| `install.sh` | Crea los enlaces, clona los plugins de persistencia y habilita el servicio de systemd de usuario. |
| `systemd/tmux.service` | Servicio de usuario que arranca el servidor de tmux en el boot y restaura las sesiones guardadas. |
| `bin/tmux-persist` | Restaura el último guardado al arrancar (lo usa el servicio) y guarda las sesiones cada 15 minutos (lo arranca `tmux.conf`). |
| `tests/test.sh` | Pruebas sin tocar la configuración real. |

## Requisitos

- tmux 3.4 o superior (probado en 3.6).
- Una fuente Nerd Font en el emulador de terminal (los iconos de la barra).
- `fzf` para el selector de sesiones.
- `git` para la barra y para clonar los plugins.

## Instalación

```bash
./install.sh
```

Enlaza `~/.tmux.conf` y los scripts de `bin/` en `~/.local/bin/` (que debe estar en el `PATH`). Si ya había un fichero real, lo guarda como `<destino>.bak-<fecha>`. Con `--no-plugins` no clona los plugins. Dentro de tmux, recarga con `prefix r`.

## Uso

Teclas propias (el prefijo es el de siempre, `Ctrl-b`):

| Tecla | Acción |
| --- | --- |
| `prefix s` / `prefix f` | Selector de sesiones con fzf y vista previa. |
| `prefix w` | Selector de ventanas con fzf (todas las sesiones) y vista previa. |
| `prefix S` | Árbol clásico de sesiones. |
| `prefix r` | Recarga la configuración. |

Un clic en la píldora con el nombre de la sesión (a la izquierda de la barra) abre un menú para manejar tmux con el ratón: cambiar, crear, renombrar o cerrar sesiones y ventanas, mover ventanas, dividir, ampliar, sincronizar o cerrar paneles, recargar la configuración y desconectar. Cerrar pide confirmación; la confirmación y los nombres se teclean. Si el terminal es demasiado bajo para el menú entero, tmux no lo muestra.

`prefix c`, `prefix %` y `prefix "` no cambian, pero ahora abren la ventana o el panel en la ruta del panel actual.

El título del emulador de terminal muestra `sesión:ventana`.

## Persistencia

El servidor de tmux guarda las sesiones cada 15 minutos con `tmux-resurrect` (versión fijada en `install.sh`), y el servicio las restaura cuando arranca el servidor de tmux. Se recuperan sesiones, ventanas, paneles y rutas. **Los procesos no vuelven**, salvo los agentes: `claude`, `freebuff`, `opencode` y `pi` se relanzan con `--continue`, y `codex` con `resume --last`, en la ruta del panel, y retoman la última conversación de esa carpeta. Cualquier otra cosa que estuviera corriendo hay que relanzarla.

`install.sh` habilita un servicio de systemd de usuario (`tmux.service`) y activa el lingering (`loginctl enable-linger`), así que el servidor arranca en el boot, sin login, y restaura las sesiones; no hace falta abrir tmux a mano antes. Al parar el servicio no se guarda nada: en un apagado los agentes mueren a la vez que el servidor, y ese estado a medias pisaría el último guardado bueno. Por tanto, un reinicio recupera el último guardado periódico y se pierde lo cambiado después. El guardado periódico lo arranca `tmux.conf` (`tmux-persist autosave`): no depende de la barra de estado, de que haya clientes conectados ni de systemd, y sobrevive a las recargas. Solo guarda el servidor del socket `default`, para que un servidor aparte (`tmux -L`) no pise tus sesiones. Donde no haya systemd de usuario, la instalación omite este paso y avisa; entonces se habilita el servicio a mano.

## Versiones

Las releases se sacan con `make release`: la versión de `VERSION` y el `CHANGELOG.md` salen de los tipos de commit (Conventional Commits).

## Pruebas

```bash
tests/test.sh
```

Comprueba la sintaxis de los scripts, que la configuración carga sin errores y fija las opciones esperadas, que `install.sh` enlaza, hace copia y es idempotente, y que los segmentos de la barra imprimen lo esperado. Ejecuta además `shellcheck` si está instalado.

## Arquitectura

Todo es configuración y bash. Los segmentos de la barra imprimen estilos `#[...]` de tmux y se invocan con `#()` cada `status-interval`; `tmux-sysstat` guarda la lectura previa de `/proc/stat` en `XDG_RUNTIME_DIR` para calcular la CPU como delta. Los plugins se cargan con `run-shell` desde `~/.tmux/plugins`.

## Licencia

[MIT](LICENSE)
