# Skip the systemd-boot countdown

On a desktop using systemd-boot, check `bootctl list` for the intended default
and a fallback entry. Record the current timeout and check for an existing
`LoaderConfigTimeout` EFI override before replacing it.

Run `sudo bootctl set-timeout 0` to boot the default immediately on this machine.
Hold **Space** during firmware startup to show the menu and select a fallback.
Avoid `menu-disabled`, which prevents this keyboard shortcut.

To undo the change, run `sudo bootctl set-timeout ''` to use the timeout in
`loader.conf` again. If there was a previous EFI override, restore its value
with `sudo bootctl set-timeout SECONDS` instead.

Compare the loader time in `systemd-analyze` across normal boots. Check menu
access separately, since holding Space changes the timing.

## Moonrise Plymouth theme

Run `sudo bin/setup-plymouth` on an Arch desktop with Plymouth and ImageMagick
installed. This opt-in setup expects one archinstall `*_linux.conf` entry,
the standard linux preset, and busybox udev, encrypt and resume hooks.
It rebuilds both images, adds quiet and splash to the normal entry, and
removes the old Moonrise preview. Kernel updates use the same configuration.

Hold Space during startup to select the text-mode fallback. Press Escape
during the splash for boot details. Verify the unlock prompt, desktop
handoff, shutdown and hibernation on the target hardware.

To revert, remove `/etc/mkinitcpio.conf.d/70-moonrise.conf`, change the
fallback skip list in `/etc/mkinitcpio.d/linux.preset` back to `-S autodetect`,
and remove the added `quiet splash` from the normal entry. Restore the
previous theme with `sudo plymouth-set-default-theme bgrt` if it was bgrt.
Run `sudo mkinitcpio -p linux` and confirm both builds succeed before rebooting.

## Authenticated desktop login

The desktop installer runs `bin/setup-greetd`. It enables Cage and ReGreet
on tty1 at the next boot and keeps an authenticated console on Ctrl+Alt+F2.
Run it again after installing Moonrise to pick up the wordmark on a new machine.

ReGreet opens directly at the password prompt. Setup seeds the invoking
account and Moonrise session in local state. Cancel to change accounts.
ReGreet remembers the last successful login. The session loads the user's
Zsh environment and launches Hyprland through UWSM. Logout returns to greetd.

If login fails, switch to tty2 and check `journalctl -b -u greetd`.
To return to password-protected console login on the next boot, run
`sudo systemctl disable greetd.service` and
`sudo systemctl enable getty@tty1.service`. Keep the old autologin override
disabled while using authenticated login.

## One-boot unified kernel image trial

On the standard Arch linux preset with Moonrise, encrypt and resume configured,
run `bin/setup-uki --trial` before enabling Secure Boot. This copies the normal
entry's options into an unsigned UKI. It pins the normal Arch entry as the
persistent default and selects `moonrise-trial.efi` once. Hold Space for the
boot menu and select Arch Linux (linux) if needed.

After boot, confirm the selected entry with `sudo bootctl list`, check the
greeter and desktop, and verify resume separately. The trial is a snapshot.
Remove it before updating the kernel. To cancel a pending trial, run
`sudo bootctl set-oneshot ''`. Remove the image with
`sudo rm /boot/EFI/Linux/moonrise-trial.efi`. Once removed, use
`sudo bootctl set-default ''` to return to automatic entry selection if
there was no prior EFI override.

## Make the UKI permanent

After a successful trial, run `bin/setup-uki --install`. The linux preset
now builds both the standard initramfs and `/boot/EFI/Linux/moonrise.efi`
on kernel upgrades. The installer verifies the embedded kernel, initramfs
and options before switching the default and removing the trial. It leaves
the standard and fallback entries available through Space at startup.

Run the same command after manually changing the normal entry's options.
The laptop sleep setup synchronizes resume changes automatically. The
machine-specific command line stays in `/etc/kernel/moonrise.cmdline`.

To revert while Secure Boot is disabled, select the original linux entry
with `sudo bootctl set-default ENTRY_ID` using its ID from `sudo bootctl list`.
Boot that entry before removing the Moonrise UKI block from the linux preset,
the generated EFI file and the local command-line file.

## Prepare Secure Boot on a Moonrise machine

This is per machine. Keep Secure Boot disabled during preparation. Verify
that you can enter firmware setup, disable enforcement, and unlock the
disk with its passphrase. Have bootable recovery media available. Back up
the EFI partition, preset and firmware key databases outside this repo.
Keep signing keys private and back them up securely off the machine.

1. Check `sudo sbctl status`. Only on a new installation without keys, run
   `sudo sbctl create-keys`. Never regenerate an enrolled key set in place.
2. Register the signed systemd-boot build for package updates.

   ```sh
   loader=/usr/lib/systemd/boot/efi/systemd-bootx64.efi
   sudo sbctl sign -s -o "$loader.signed" "$loader"
   ```

3. Keep the normal UKI settings. Add these lines to the linux preset once.
   Keep Plymouth excluded from the fallback initramfs.

   ```sh
   fallback_uki="/boot/EFI/Linux/moonrise-recovery.efi"
   fallback_cmdline="/etc/kernel/moonrise.cmdline"
   ```

4. Run `sudo mkinitcpio -p linux`. Confirm the packaged sbctl post hook signs
   **both** UKIs. Run `sudo bootctl --variables=no update`, enable
   `systemd-boot-update.service` and inspect `sudo sbctl verify`. Check both
   UKIs and the active loaders under EFI/BOOT and EFI/systemd. An older
   loader backup and the standalone vmlinuz may remain unsigned. Do not
   rely on the split kernel/initramfs entries with enforcement enabled.
5. Test `sudo bootctl set-oneshot moonrise-recovery.efi` with a normal
   reboot. Expect a text disk unlock prompt. Confirm the selected ID with
   `sudo bootctl list` and boot normally again before firmware enrollment.

Keep firmware enrollment separate. Review the machine's vendor key recovery
options and [sbctl guidance](https://github.com/Foxboron/sbctl) before
changing trust databases. Never clear the TPM as part of Secure Boot setup.
After enrollment and enforcement, verify both boot paths and hibernation.
If firmware rejects the loader, disable Secure Boot in firmware and boot
the original linux entry via Space. Recheck signatures before re-enabling.

## TPM automatic unlock

After testing both signed boot paths, `bin/setup-tpm --trial` builds a
one-time systemd initramfs with signed early-boot PCR measurements.
Enrollment is separate. Keep a verified LUKS passphrase and encrypted
backups of the LUKS header and PCR signing keys outside the repository.
After verifying automatic unlock on the trial, run `bin/setup-tpm --install`
from that boot. It adds the TPM image to the linux preset and makes
`moonrise-tpm.efi` the default. Kernel updates regenerate all three UKIs.

Hold Space and select the fallback UKI for manual passphrase recovery.
To return to the previous default, run `sudo bootctl set-default moonrise.efi`.
Changing the default leaves the enrolled TPM slot intact. After manual
boot option changes, refresh the original UKI first, then rerun the TPM
installer from a boot with the matching PCR key.

### Unlock policy and recovery

The tested enrollment binds PCR 7 to the current Secure Boot policy and
requires a signed PCR 11 measurement for the `enter-initrd` phase. Only the
TPM preset uses the signing key under `/etc/kernel/moonrise-pcr`. Protect
that key like the Secure Boot keys. Firmware trust changes may require
manual disk unlock. Older images signed by the same policy key can remain
eligible. The graphical login and screen lock protect an unattended laptop
once the TPM unlocks the disk. Never pair this setup with autologin.

To retire TPM unlock, keep recovery material available independently of
the laptop. Identify the underlying LUKS partition with `lsblk -f` and set
`device` to its path. Check `sudo systemd-cryptenroll "$device"` for the
password and TPM slot numbers. Verify the password slot with
`sudo cryptsetup open --test-passphrase --key-slot PASSWORD_SLOT "$device"`,
substituting the actual number. Boot the signed passphrase entry and
confirm that manual unlock works before removing any slot.

After backing up the header, remove only the verified TPM slot with
`sudo systemd-cryptenroll --wipe-slot=TPM_SLOT "$device"`, substituting its
number. Verify the password slot again and refresh the encrypted backup.
An old header backup can restore a revoked slot. Protect it accordingly.
Remove the Moonrise TPM preset block and its generated EFI image only
after switching the default away from it. See the
[systemd-cryptenroll manual](https://man.archlinux.org/man/systemd-cryptenroll.1.en).
