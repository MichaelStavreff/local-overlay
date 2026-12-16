# local-overlay — fingerprint setup for Gentoo (Goodix 27c6:55b4)

Experimental support for the built-in Goodix `27c6:55b4` (GF3268) fingerprint
sensor, so it can be used with `fprintd` (→ hyprlock, doas, polkit/KeePassXC).

## What's here

- `overlay/` — a local Portage overlay providing `sys-auth/libfprint-1.94.7-r100`,
  built from https://github.com/GuNanOvO/goodix-55x4-linux
  (commit `aaa9393d`, a fork of libfprint 1.94.6 with the experimental
  `goodixtls55x4` driver). Only that one driver is built.

## Setup (manual)

```sh
# 1. deploy overlay
doas cp -a /home/salad/.local-overlay/overlay /var/db/repos/local-overlay
doas chown -R root:root /var/db/repos/local-overlay

# 2. register overlay
doas tee /etc/portage/repos.conf/local-overlay.conf <<'EOF'
[local-overlay]
location = /var/db/repos/local-overlay
masters = gentoo
auto-sync = no
priority = 10
EOF

# 3. pin libfprint so portage keeps the patched build
doas tee /etc/portage/package.mask/libfprint-goodix55x4 <<'EOF'
>sys-auth/libfprint-1.94.7-r100
EOF

# 4. OpenCV: features2d is required by the driver; trim heavy backends
doas tee /etc/portage/package.use/opencv-goodix55x4 <<'EOF'
media-libs/opencv features2d -ffmpeg -qt6 -vulkan -vaapi -opengl -openmp -wayland
EOF

# 5. build opencv with fewer jobs (7.5 GiB RAM box)
doas mkdir -p /etc/portage/env /etc/portage/package.env
doas tee /etc/portage/env/opencv-lowjobs.conf <<'EOF'
MAKEOPTS="-j6"
EOF
doas tee /etc/portage/package.env/opencv-goodix55x4 <<'EOF'
media-libs/opencv opencv-lowjobs.conf
EOF

# 6. generate Manifest (fetches the fork tarball for checksums)
doas ebuild /var/db/repos/local-overlay/sys-auth/libfprint/libfprint-1.94.7-r100.ebuild manifest

# 7. build & install (opencv is the long part, 30-60+ min)
doas emerge -av sys-auth/fprintd
```

After that:

```sh
fprintd-enroll        # first sensor contact; may write a PSK if one is
                      # present from Windows provisioning (not a firmware flash)
fprintd-verify
fprintd-list $USER
```

## About the sensor writes (important)

- **No firmware flashing.** The driver only *checks* the firmware string
  (`GF3268_RTSEC_APP_*` — accepted family). Nothing erases/writes sensor flash.
- On first activation the driver reads the sensor's PSK; **only if it differs**
  from the community key does it write the community PSK ("reprovision").
  On a Linux-only machine this is harmless. Windows (dual-boot, unused) will
  re-provision its own key if it ever touches the sensor again.
- The heavier community tools (`goodix-fp-dump` / `run_55b4.py`) which *do*
  flash firmware are **not** used and only needed if the driver rejects the
  firmware, which is not expected for this sensor.

## Reset-on-abort patch (2026-10-22)

`files/goodix55x4-reset-on-cancel.patch` fixes the sensor wedging after a
verification is aborted during activation (Ctrl-C, PAM timeout, non-interactive
`doas`, unlocking with a password in hyprlock). The driver sets a
`needs_reset` flag when activation fails or is cancelled, and USB-resets the
sensor on the next open before claiming it. Normal successful verifications are
unchanged (no extra reset or latency).

Cancellation is checked at the start of each activation state, again when the
activation SSM finishes, and again when the TLS handshake finishes. Without the
completion checks, a cancel that arrives while the last command is in flight is
missed: the activation completes "successfully", starts TLS, clears the flag,
and leaves fprintd holding the claim (`AlreadyInUse`). A timed-out deactivation
(idle command `0x70`) also sets the flag, so the next open resets the sensor.

## FDT settle delay (2026-10-23)

The same patch also adds `GOODIX55X4_FDT_SETTLE_MS` (150 ms). The MCU reports
FDT-down as soon as it detects contact, but the finger may still be rolling into
place; the driver then read a frame immediately. The new
`SCAN_STAGE_FDT_SETTLE` state waits 150 ms after each FDT-down before reading.
The first frame is still discarded and the second is used, so the captured
frame now lands roughly 300 ms after the initial detection. This gives time for
small placement adjustments and avoids capturing a partial contact.

No matcher thresholds or MCU configuration bytes were changed. The delay is
cancellation-safe because `fpi_ssm_next_state_delayed()` is owned by the scan
SSM. If the delay feels sluggish, lower the constant; if captures are still
early, raise it in 25–50 ms steps.

## Background calibration fix (2026-10-25)

The settle delay alone did not fix repeated failures. Debug logs showed the
real failure mode:

- A verify that started with the finger already resting on the sensor captured
  that finger as the "empty" background frame.
- Every later frame was then background-subtracted against the finger itself,
  so the matcher saw an empty/weak image and returned score **0/48**.
- A verify that started with the sensor clear matched normally (e.g.
  **738/48**). Leaving the finger down across attempts made all later attempts
  fail, which looked like a matcher or debounce problem.

The fix is in the same cumulative patch. On a cold calibration the driver now:

1. switches to FDT mode 2,
2. waits for the MCU to report finger-up (FDT 0x34),
3. reads the background frame,
4. switches to FDT mode and waits for a fresh finger-down.

The cached background is only reused after it was captured with the sensor
clear, so a finger left on the sensor no longer poisons the whole session.
Matcher thresholds were not changed. Re-enrollment with the settle patch
produced a good template; the old template was from before the settle patch
and scored 0 even on a clean press.

Measured after the fix:

- normal verify: **5/5 match**, including consecutive attempts with different
  ordinary placements;
- regression test with the finger already on the sensor at verify start:
  **match, 129/48** after the lift-and-replace prompt;
- no `min_match`, `distance_match`, or `bz3_threshold` changes.

## Two-frame capture fix and re-enrollment (2026-11-30)

A frame dump showed that the driver was never capturing the intended second
frame. `self->frames` was initialised with `g_slist_alloc()`, which creates a
one-element list whose data is `NULL`; `g_slist_length()` therefore already
returned 1 and `scan_on_read_img()` skipped the second capture. The list is now
`NULL` (genuinely empty) in all three places, so the driver captures `f0` and
`f1` and the matcher uses `f1`. The diagnostic dump was removed again after the
investigation.

After the fix, a fresh enrollment (2026-11-30) produced 24 templates that score
**0.5M-6.2M** against a normal press (the matcher gate is 48). A controlled
test gave:

- cold (fresh claim, like `doas`): **5/5 match**, scores 18k-517k
- warm (single claim, like hyprlock retries): **4/4 match**, scores 18k-195k

The previous month-old enrollment shared only 9-17 SIFT descriptors with
current presses, which is why it needed near-perfect placement and still failed
often. Re-enrolling with the fixed driver was the fix; matcher thresholds were
not changed.

A verify stopped immediately after a match used to collide with the scan's
final FDT-up command: the idle command `0x70` timed out (1 s) and could turn
the completed match into `verify-no-match`. The driver now tracks whether the
scan already reported an image; a deactivate after that point lets the scan
finish its FDT-up cleanup instead of cancelling it, so no `0x70` collision
happens. The wait is bounded to 200 ms: if the sensor does not ACK FDT-up
(usually because the finger is still on it), the driver cancels the scan and
resets the sensor on the next open. This keeps a synchronous `Release` from
stalling, without the old 1 s idle-command timeout.

Manual recovery is still useful if fprintd itself is stuck or the reset fails:

```sh
doas sh -c 'pkill -x fprintd; echo 0 > /sys/bus/usb/devices/3-5/authorized; sleep 1; echo 1 > /sys/bus/usb/devices/3-5/authorized'
```

## Known issue: fingerprint after suspend (2026-12-07, hyprlock 0.9.7)

Symptom: fingerprint unlock works after a normal lock, but if the screen stays
locked across a suspend/resume the sensor stops responding. hyprlock falls back
to the password, and a following `doas` can drop straight to its password prompt
with no fingerprint prompt. A fresh `fprintd` verifies normally (`verify-match`),
so the sensor and enrollment are fine.

Cause: `fprintd` keeps running while hyprlock holds the device claimed, so it can
stay alive across suspend instead of restarting. hyprlock 0.9.7's
`PrepareForSleep` handler assumes fprintd will cancel verification for it
(upstream commit `dd4c1d5`, PR #722). fprintd 1.94.3 does not: hyprlock's
`verifying` flag stays true, so its wake handler skips `startVerify()`, and the
pre-suspend scan keeps a stale libfprint/USB handle. Evidence from 2026-12-07:
fprintd was last activated by hyprlock on Dec 6 21:51 and stayed alive until the
lock was released on Dec 7 17:15, across several suspend/resume cycles; no new
D-Bus activation was logged for the failed hyprlock or `doas` attempts.

Why `doas` can fall through instantly: `/etc/pam.d/doas` starts with
`auth sufficient pam_fprintd.so`, so a non-success from `pam_fprintd` continues
to `system-auth` (password). `pam_fprintd` calls `Claim` before it ever prompts
for a finger. If the device is still claimed/in the middle of a hung `Release`
from the stale hyprlock session, fprintd answers
`net.reactivated.Fprint.Error.AlreadyInUse`, and the PAM module returns
`PAM_AUTHINFO_UNAVAIL` immediately. The `timeout=10` only applies after a
successful claim, while waiting for a finger, so there is no 10 s wait in this
case.

This is not patched locally (hyprlock is a Portage package). Until upstream
fixes the suspend path, the practical behaviour is:

- after a resume, unlock the first time with the password; subsequent locks use
  a fresh hyprlock/fprintd and fingerprint works again;
- if a terminal `doas` drops instantly, clear the daemon and retry:
  `doas pkill -x fprintd` (the first `doas` may ask for the password), then run
  the original command again.

## Reverting

```sh
doas rm -f /etc/portage/repos.conf/local-overlay.conf \
           /etc/portage/package.mask/libfprint-goodix55x4 \
           /etc/portage/package.use/opencv-goodix55x4 \
           /etc/portage/package.env/opencv-goodix55x4
doas rm -rf /var/db/repos/local-overlay
doas emerge -1 sys-auth/libfprint   # back to the stock package
```

(Courtesy: the Goodix community — TheWeirdDev, jedbillyb, mpi3d, GuNanOvO,
goodix-fp-linux-dev. Driver is experimental; treat it as convenience, not a
security boundary.)
