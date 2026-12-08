# Backlog

Open work, most important first, one line each.
Background for each item: "Known technical debt" in `architecture.md`.

1. host secrets: write down how the WireGuard key on `nimbus` is set up (or let the configuration provide it); choose a tool for host secrets (git-crypt, sops-nix, agenix), see decision 0002
2. GNOME: screen layouts are only set by hand, not in the repository (laptop at the dock: big screen main, internal off; `bea`: gaming screen off, "gaming screen only" for journey 12 in `docs/product/desktop.md`). The extension display-configuration-switcher supports GNOME 46–50 and is off since GNOME 51. Plan: layouts as `gdctl` commands (the screen tool of mutter) with keys, then remove the extension – medium. **Next step:** write the plan in chat (hosts, layouts and keys, test, rollback) and get approval before any edit
3. GNOME: Qt apps (FreeCAD, OBS, Wireshark, Krita) are not dark – small
4. GNOME: no clipboard history; add only if needed – small
5. check: Ghostty starts and is not slow on `truce`, when `truce` runs this configuration (else try kitty)
6. check: Ghostty in a real niri session (Mod+Enter, network click, light/dark); then remove the Alacritty colours (technical debt in `architecture.md`)
7. niri: no host or virtual machine runs niri, so nothing can be tested (needed before items 6, 8–11) – medium
8. niri: no key or bar item to make notifications quiet (mako) – small
9. niri: fingerprint at the lock screen (swaylock) works only after Enter – small
10. niri: no screen profiles for `bea` (big screen only, gaming screen on, gaming screen only) – small
11. niri: kanshi profiles on `nimbus` (`hosts/nimbus/kanshi.nix`) are unused while `nimbus` runs GNOME; keep for niri, check when niri runs again – small
