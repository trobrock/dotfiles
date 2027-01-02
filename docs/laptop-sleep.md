# Laptop sleep / hibernate

Goal: closing the lid should resume quickly for short moves, but a closed laptop off power should eventually hibernate so it does not drain in a backpack.

## Policy

- Lid close: `suspend-then-hibernate`
- Hypridle open-session battery idle: `suspend-then-hibernate`
- Hibernate delay: `45min`
- On AC: stay suspended; the hibernate countdown starts after AC is disconnected
- By default, closing the lid suspends even with an external display.

Tracked templates:

- `system/etc/systemd/logind.conf.d/70-lid-suspend-then-hibernate.conf`
- `system/etc/systemd/sleep.conf.d/70-suspend-then-hibernate.conf`

## Keep a laptop reachable over SSH on AC

Run `bin/setup-clamshell enable` from the laptop's Hyprland account.
This opts in only this machine. It installs a user service for lid
handling and a user service for the local display. Run it again to update
the installed copies. SSH and networking must already be configured.

| Power and display | Closing the lid |
| --- | --- |
| AC with an independent external display | Stay awake and move windows to the external display |
| AC without an independent external display | Stay awake and lock the local desktop |
| Battery, with or without a display | Suspend, then hibernate after 45 minutes |

The power service holds a lid-switch inhibitor while on external power,
including at the greeter and after logout when user lingering is enabled.
Check with `loginctl show-user "$USER" -p Linger`. It leaves explicit sleep commands
alone. Removing the monitor while still on AC locks the local session and
keeps the laptop running. Reopening the lid reloads Hyprland's monitor
configuration if the built-in panel was disabled. Unplugging power releases
the inhibitor so logind can recheck the closed lid and suspend.

With the lid open, check `systemd-inhibit --list` for a Clamshell entry on
AC. From another machine, verify an SSH session stays connected and a new
connection works after lid close, both with and without a display. Confirm
the screen is locked after reopening without a display. Disconnect power
with the lid closed and check the sleep journal after waking. Inspect
`journalctl --user -b -u clamshell-power.service` and
`journalctl --user -b -u clamshell.service` for troubleshooting.

To restore the default behavior, open the lid and run
`bin/setup-clamshell disable`. No reboot or logind restart is required.

## Repeatable system setup

`bin/install --profile desktop` runs this automatically on Linux machines with a battery.

You can also run just this setup from the repo root:

```sh
bin/setup-laptop-sleep --swap-size 96g
```

The setup script is intended to be idempotent. It:

1. Installs the tracked systemd logind/sleep drop-ins under `/etc/systemd/`.
2. Disables the stale unowned amd-debug `s2idle-hook` if it is present.
3. Creates `/swap/swapfile` on btrfs for hibernation, keeping zram as higher-priority swap.
4. Adds the `resume` mkinitcpio hook.
5. Adds `resume=` and `resume_offset=` to systemd-boot entries.
6. Regenerates initramfs when the mkinitcpio hook changes.

Reboot after running it.

## Validation

After reboot:

```sh
systemctl hibernate
```

Then test the full path with a temporarily short `HibernateDelaySec` if needed:

```sh
sudoedit /etc/systemd/sleep.conf.d/70-suspend-then-hibernate.conf
# set HibernateDelaySec=3min just for testing
systemctl suspend-then-hibernate
```

Useful logs:

```sh
journalctl -b -u systemd-suspend-then-hibernate.service --no-pager
journalctl -b | rg -i 'suspend|hibernate|s2idle|PM:|systemd-sleep'
```
