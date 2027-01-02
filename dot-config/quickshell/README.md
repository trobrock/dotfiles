# Quickshell bar

A Quickshell 0.3 bar for Hyprland using Catppuccin Mocha colors and
CaskaydiaCove Nerd Font. Hyprland starts it through `quickshell-bar`.

## Run

The normal top-edge bar reserves 32 px:

```sh
quickshell-bar
```

Stop the managed instance with:

```sh
quickshell-bar stop
```

The launcher prefers `qs`, falls back to `quickshell`, and resolves the config
from `$QUICKSHELL_BAR_CONFIG`, `~/.config/quickshell`, then this checkout. Run
`quickshell-bar help` for launcher details; arguments after the command or `--`
are forwarded to Quickshell.

## Non-exclusive preview

```sh
quickshell-bar test
```

Test mode puts the bar on the bottom edge with `ExclusionMode.Ignore`. It does
not reserve screen space and may overlap windows. Bar actions still affect the
live system.

## Launcher

The same Quickshell process provides a focused-monitor launcher:

- `Super+Space` opens application search.
- Start a query with `=` or choose **Calc** to evaluate with `qalc`; Enter copies the result.
- `Super+Shift+C`, `$`, or **Clipboard** searches clipboard history; Enter copies the selected item.
- `Super+Shift+/` or **Shortcuts** searches the live Hyprland bindings that have descriptions. Search by action (e.g. `record mic`) or key combo (e.g. `super+e`). Enter copies the keys without running the action.
- Tab and Shift+Tab change modes. Up/Down select, Enter activates the selected row, and Escape closes.

Applications come from Quickshell's desktop-entry index. Elephant remains only
as the private clipboard-history backend; clipboard content is bounded in
memory and is never logged or persisted by Quickshell.

For debugging, the zero-argument IPC calls avoid command-line parser differences:

```sh
config=$(realpath "$HOME/.config/quickshell/shell.qml")
qs ipc -p "$config" call launcher showApps
qs ipc -p "$config" call launcher showCalc
qs ipc -p "$config" call launcher showClipboard
qs ipc -p "$config" call launcher showShortcuts
qs ipc -p "$config" call launcher hide
```

## Power and session menu

`Super+Ctrl+Escape` opens a compact menu on the focused monitor. Lock and available
sleep actions run when selected. The menu checks logind every three seconds
while open. Unsupported sleep actions disappear and temporarily blocked ones
stay dimmed with the blocker listed below the grid. Log out, restart, and shut down first show an
inline confirmation with **Cancel** selected by default. Use arrows or Tab to
select, Enter or Space to activate, and Escape to go back or close the menu.
Clicking the dimmed background also closes it. `Super+Escape` still locks
immediately. Both `Super+Ctrl+Escape` and `Super+Shift+Escape` open the menu so
there is no unconfirmed logout shortcut.

**Keep awake** shares the bar's coffee button. It pauses idle dimming,
locking and sleep until toggled off or Quickshell exits. Explicit locks,
sleep requests and lid policy remain independent. On laptops configured
with `bin/setup-clamshell`, **Clamshell on AC** toggles both user services
persistently. Leave it on for closed-lid SSH access on AC, with or without
an external display. Battery behavior follows the [lid policy](../../docs/laptop-sleep.md).

The `powerMenu` IPC target provides visibility, selection, display controls
and a read-only `status` snapshot from the last menu refresh. It cannot
execute or confirm an action.

## Bluetooth panel

`Super+B` or the bar's Bluetooth icon opens the native panel. Bar clicks target
that bar's monitor; the shortcut targets the focused monitor. Use Up/Down or Tab
to select the adapter, scan control, and devices; Enter or Space activates, `F`
requests forgetting a paired device, and Escape goes back or closes the panel.

Scanning is explicit and stops after 30 seconds. Closing the panel stops only a
scan started by this panel. Pairing uses Quickshell's native BlueZ API and does
not provide a passkey/PIN agent; devices requiring one need an external BlueZ
agent.

## Wi-Fi panel

`Super+N` or the bar's network-status icon opens the Wi-Fi panel. Bar clicks
target that bar's monitor; the shortcut targets the focused monitor. Use
Up/Down or Tab to select, Enter or Space to activate, `A` to toggle a saved
network's autoconnect setting, `F` to request forgetting it, and Escape to go
back or close.

Scanning is always explicit: select **Scan** to refresh the list. The panel uses
iwd for Wi-Fi and is intended for systems using iwd with systemd-networkd; it
does not invoke NetworkManager or `iwctl`. Unknown PSK credentials are held only
in the password field, passed once over the private JSON-line bridge, and
cleared on cancel, submit, or panel close. Enterprise (802.1X), WEP, unknown
security types, and passkey/enterprise credential flows are not supported.
Closing the panel does not cancel an in-progress connection; its visible Cancel
control does.

After a Wi-Fi connection becomes routable, the captive portal assistant checks
a plain HTTP connectivity endpoint. It also honors the standard portal URL from
DHCP when one is present. A blocked or redirected check shows a **Wi-Fi sign-in
required** prompt and adds a **Sign in** action to the Wi-Fi panel. The sign-in
page opens in a temporary Chromium profile that is deleted when the window
closes.

Public DNS remains the normal default. While a portal is blocking access, the
assistant temporarily gives the Wi-Fi link's DHCP-provided DNS a `~.` route so
portal-only names work. It removes that route after the connectivity check
passes or the Wi-Fi disconnects. A root-owned 90-second lease also restores DNS
if the desktop assistant crashes. A narrow Polkit helper permits only this DNS
route change on real wireless interfaces; `bin/install` installs the helper and
its policy on Linux desktops.

## Tailscale panel

Left-click the bar's Tailscale mark to open the full panel on that bar's
monitor. Right-click toggles Tailscale directly. The panel can connect or
disconnect, open an explicit browser login, switch profiles, browse online
peers, copy peer addresses or names, send files with Taildrop, and select or
clear tailnet and Mullvad exit nodes. Operator authorization uses Polkit only
when Tailscale denies profile access.

Use `J`/`K` or Up/Down to select and Enter or Space to activate. `T` toggles,
`R` refreshes, `X` opens exit nodes, and Escape goes back or closes. Peer detail
also supports `C` for address, `N` for name, `D` for DNS name, and `S` for
Taildrop. File selection uses the desktop portal-backed Qt file dialog.

Status, profile, peer, and exit-node data is bounded and sanitized before it is
shown. Commands use literal argument arrays, raw command errors are never shown
or logged, browser login links open only after an explicit action, and the IPC
target exposes no tailnet data. The implementation is adapted from Omarchy's
MIT-licensed Tailscale widget; exact source and license details are under
`assets/tailscale/`.

## Notifications and OSD

Notifications are compact, ephemeral top-right toasts. Expired or dismissed
notifications are destroyed; there is no history or notification tray. A **Copy
code** action appears when a nearby MFA-related phrase and 4–8 character code
are detected; copying does not dismiss the notification.

- `Super+,` dismisses the latest toast.
- `Super+Shift+,` dismisses every toast.
- `Super+Ctrl+,` toggles do not disturb. Notifications received while DND is on are dropped.
- Volume, mute, microphone, brightness, power-profile, and DND changes use the shared bottom-center OSD.

The power profile switches to **power saver** on battery and while plugged in
from 8:00 PM through 8:00 AM; it uses **balanced** on AC during the day. The
automatic profile is applied when the bar starts, the power source changes, or
the schedule crosses either boundary. Selecting another profile from the bar
remains effective until the next one of those events.

## Runtime data

Provider, SSID, device, tailnet, and account data stays out of the repository. AI
provider records use mode `0600` under
`$XDG_STATE_HOME/quickshell/agents/usage`, and scanner caches use
`$XDG_CACHE_HOME/quickshell/agent-usage`, with the usual home-directory
fallbacks. Credentials come from each provider's existing login and are never
written into this repository.

The AI dashboard runs `ai-usage update` every 15 minutes and keeps the last
valid Claude, Codex, Fireworks, and OpenCode Go record if one collector fails.
It includes subscription limits and resets, seven-day/model token charts,
prepaid balance, and local usage from native CLIs, OMP, and OpenCode. Left-click
opens the dashboard, and middle-click changes provider. Refresh inside the panel
forces a rescan.

Optional runtime configuration is environment-only:

```sh
AI_USAGE_PROVIDERS=claude,codex
AI_USAGE_SYNC_DIR="$HOME/Sync/ai-usage"
AI_USAGE_SYNC_DEVICE_ID=laptop
AI_USAGE_SYNC_FILE_NAME=laptop.json
```

Omit `AI_USAGE_SYNC_DIR` to keep cross-device aggregation off. OpenCode Go
reads `OPENCODE_API_KEY`, falling back to the private `.zsh_secrets` file made
by `bin/ss`, and shows its 5-hour, weekly, and monthly subscription limits.
Fireworks can read its existing `FIREWORKS_API_KEY`, `firectl`, or OpenCode login
and optional funding metadata from
`~/.config/quickshell-agent-usage/fireworks.json`. The Claude, Codex, and
Fireworks collectors and their assets are adapted from Omarchy Quattro under
MIT; exact source commits and license text are recorded beside the vendored
files.

## Todoist

The Todoist widget shows overdue and due-today tasks. Click it to open the task
list. In Quickshell, click a task title to open it or its check button to finish
it. In sketchybar, click a task to finish it or right-click to open it. Both
popups also have a link to the Todoist Today view.

Keep the API token outside this public repository. The shared helper checks
`TODOIST_API_TOKEN` first, then this private file:

```sh
install -d -m 700 "$HOME/.config/dotfiles-secrets"
umask 077
restore_echo() { stty echo; }
trap restore_echo EXIT HUP INT TERM
printf 'Todoist API token: '
stty -echo; IFS= read -r TODOIST_TOKEN; restore_echo; printf '\n'
trap - EXIT HUP INT TERM
install -m 600 /dev/null "$HOME/.config/dotfiles-secrets/todoist-api-token"
printf '%s\n' "$TODOIST_TOKEN" > "$HOME/.config/dotfiles-secrets/todoist-api-token"
unset TODOIST_TOKEN
```

Use the private file when the desktop session does not inherit shell
environment variables. The widget refreshes every five minutes and keeps its
last good result in `$XDG_CACHE_HOME/todoist-bar/tasks.json` (or
`~/.cache/todoist-bar/tasks.json`) during a network error.

## Checks

```sh
quickshell-bar self-test
QUICKSHELL_BAR_CONFIG="$HOME/.config/quickshell" quickshell-bar test
QT_LOGGING_RULES='quickshell.*=true' quickshell-bar test
qmllint -I dot-config/quickshell $(find dot-config/quickshell -name '*.qml')
```

For `qmlls`, an empty local `.qmlls.ini` can be useful. Do not commit generated
versions containing machine-specific build or import paths.

## Upstream API references

- [Quickshell guide](https://quickshell.org/docs/v0.3.0/guide/)
- [Quickshell 0.3 type reference](https://quickshell.org/docs/v0.3.0/types/)
- [PanelWindow](https://quickshell.org/docs/v0.3.0/types/Quickshell/PanelWindow/)
- [Process](https://quickshell.org/docs/v0.3.0/types/Quickshell.Io/Process/)
- [SplitParser](https://quickshell.org/docs/v0.3.0/types/Quickshell.Io/SplitParser/)
- [PipeWire](https://quickshell.org/docs/v0.3.0/types/Quickshell.Services.Pipewire/Pipewire/)
- [UPower and power profiles](https://quickshell.org/docs/v0.3.0/types/Quickshell.Services.UPower/)
- [Todoist API v1](https://developer.todoist.com/api/v1/)
- [Hyprland integration](https://quickshell.org/docs/v0.3.0/types/Quickshell.Hyprland/Hyprland/)
