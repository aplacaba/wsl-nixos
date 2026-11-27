# wsl-nixos

NixOS-WSL configuration for my development environment — Emacs GUI via
VcXsrv, tmux with Emacs-friendly keybindings, Zsh, and dev tooling.

> **For AI agents** → see [`AGENTS.md`](AGENTS.md) for architecture,
> decisions, and conventions.
>
> **For detailed handoff notes** → see `HANDOFF.md` (local-only, not in repo).

---

## Quick Start

```bash
sudo nixos-rebuild switch
```

---

## What's Included

| Category | What |
|----------|------|
| **Editor** | Emacs (X11 GUI via VcXsrv), launched from Windows shortcut |
| **Terminal** | Zsh + starship prompt, tmux (C-b prefix, emacs keybindings) |
| **Dev tools** | git, ripgrep, gnumake, cmake, gcc, nodejs, btop |
| **Cloud/Infra** | kubectl, terraform, azure-cli, awscli2 |
| **Languages** | sbcl (Common Lisp), nodejs |
| **Other** | ssh-agent, nix-ld (dynamic binary compat), Nerd Fonts |

## Tmux Quick Reference

Tmux is configured with Emacs-friendly bindings:

| Binding | Action |
|---------|--------|
| **`C-b`** | Prefix key |
| **`C-b` `c`** | New window (current dir) |
| **`C-b` `C-c`** | New window (current dir) |
| **`C-b` `%`** | Split vertical |
| **`C-b` `"`** | Split horizontal |
| **`C-b` `\|`** | Split vertical |
| **`C-b` `-`** | Split horizontal |
| **`C-b` `,`** | Rename window |
| **`C-b` `C-k`** | Kill pane |
| **`C-b` `d`** | Detach |
| **`C-b` `s`** | Session picker |
| **`C-b` `[`** | Enter copy mode |
| **`C-b` `]`** | Paste |
| **`C-b` `n`** / **`C-b` `p`** | Next / previous window |
| **`M-arrows`** | Navigate panes |
| **`M-S-arrows`** | Resize panes (5 units) |
| **`C-space`** | Begin selection (copy mode) |
| **`C-w`** | Copy selection and exit (copy mode) |

Copy mode uses Emacs-style motion (`C-p`, `C-n`, `C-f`, `C-b`, `C-a`,
`C-e`, `M-f`, `M-b`, `M-v`, `C-v`).

> **Note:** `C-b C-b` sends a literal `C-b` to the terminal (passthrough).

## Running Emacs from a Windows Shortcut

Emacs is launched via a PowerShell script that starts VcXsrv if needed,
then runs Emacs in WSL with the correct `DISPLAY`:

```
emacs.bat → launch-emacs.ps1 → wsl → emacs
```

### Setup

Install VcXsrv (`winget install marha.VcXsrv`), then copy these to
`%USERPROFILE%\Emacs-WSL\`:

- `windows/emacs.bat`
- `windows/launch-emacs.ps1`
- `emacs.ico` from the Emacs package (`share/icons/hicolor/scalable/apps/`)

Create a shortcut that runs
`powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File %USERPROFILE%\Emacs-WSL\launch-emacs.ps1`
(this machine has **Emacs (NixOS)** on the Desktop and in Start Menu → NixOS),
or double-click `emacs.bat`. The launcher calls `emacs-gui` inside WSL, so
Emacs outlives the `wsl.exe` call.

**Keyboard layout:** VcXsrv doesn't recognise the Windows Colemak layout and
falls back to US QWERTY. The launcher reads the active Windows layout and runs
`emacs-gui colemak` (or `dvorak`), which applies it with `setxkbmap`. Any other
layout gets plain US, which is right for a keyboard that remaps in firmware.
To fix a running session by hand:
`setxkbmap -display "$(ip route show default | awk '{print $3}'):0" -layout us -variant colemak`.

**Pointer:** VcXsrv isn't DPI-aware, so with Windows display scaling the X
pointer looks small, and Windows crops it to the cursor size a DPI-unaware app
gets (32×32). The launcher passes `XCURSOR_SIZE` = min(24 × DPI/96, that limit)
through `WSLENV`, and `emacs-gui` starts Emacs with the Breeze Dark cursors
(`breeze_cursors`, copied out of `kdePackages.breeze`) at that size. Restart
Emacs after changing Windows scaling.

> **Prerequisites:**
> - [VcXsrv](https://vcxsrv.com/) installed on Windows
> - `.wslconfig` has `guiApplications=false` (unless using WSLg)
> - WSL distro named `NixOS` (or adjust `-d NixOS` in the script)

## Prerequisites

- [NixOS-WSL](https://github.com/nix-community/NixOS-WSL) installed
- A Windows X server (e.g. [VcXsrv](https://vcxsrv.com/)) on the host
- `.wslconfig` (`%USERPROFILE%\.wslconfig`) should have
  `guiApplications=false` when using a third-party X server
- WSL distribution must be named `NixOS`
