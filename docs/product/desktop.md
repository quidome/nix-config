# Desktop

What the operator needs from **any** graphical session (GNOME, Plasma or niri), written as
journeys: stories from a day of work, not a feature list. A good desktop is often a step the
operator does not have to do; such steps are written as "continues" or "stays".

Use the journeys as a test: after a change to a desktop, walk through each journey. The result is
"works" or "breaks at step N". Update this file when a need changes.

## What matters most
1. **No repeated tasks.** Settings such as screen layouts come from the repository, not from the
   operator's hands. A rebuild or a desktop upgrade must not ask for them again.
2. **Keyboard first.** Each common task has a key: start an app, switch screen layout, move and
   tile windows, lock, screenshot, make notifications quiet.
3. **Browser and terminal.** Most work happens in Firefox and Ghostty, so the journeys "do focused
   work" and "join a video call" must always work.

## Places and devices
- **Laptops** (`nimbus`, `truce`) are mobile: connected to the workplace or not.
- **Desktop** (`bea`) stays at the workplace. It has two screens: the **big screen** for desktop
  work, and the **gaming screen** only for games. The operator cannot see the gaming screen during
  desktop work.
- **Workplace in the attic**: the big screen has a built-in USB hub with wired network, keyboard,
  mouse and webcam. The hub goes to a laptop (over USB-C) or to `bea` (over USB-B); the operator
  switches it. The screen switches its picture with the hub; when both computers are connected,
  the operator can choose the input. A laptop never uses the gaming screen.
- **Other devices**: a wireless keyboard and mouse on `bea`; a headset on a USB port of the `bea`
  motherboard; a Bluetooth headset for a laptop.
- **VPN**: Tailscale is the main VPN, WireGuard is the backup.

## Journeys on every host
1. **Do focused work.** Start apps from the keyboard in a few keys. Move, resize and tile windows
   with the keyboard; use more than one workspace. Copy and paste works between all apps (also
   Electron and Flatpak apps). Take a screenshot of the screen, a window or an area.
2. **Join a video call.** Open the call in Firefox. Share the screen or one window. Change the sound
   output (speakers, headset). Make notifications quiet.
3. **Leave the computer.** The screen locks when I leave (or close the lid) and asks for my password
   when I come back; on `nimbus` also fingerprint.
4. **Look.** Dark theme is the same in all apps (GTK, Qt, Electron). Text is sharp.
5. **The desktop breaks.** Reset it to the repository state (`desktop-reset`) and continue in
   minutes.

## Journeys on a laptop
6. **Connect at the attic workplace.** One USB-C cable. Keyboard, mouse, webcam and wired network
   from the hub work at once. The big screen becomes the main screen. The internal screen goes off,
   but I can turn it on again, for example for a chat window. Wired network gets priority over
   Wi-Fi; Tailscale stays up. The battery charges.
7. **Disconnect.** All windows move to the internal screen. The network continues on Wi-Fi (it was
   already connected); Tailscale stays up. The battery drains, and I can see its level.
8. **Work away from the desk.** Connect to a new Wi-Fi network. Connect a Bluetooth headset. Close
   the lid, open it later, and continue where I stopped.

## Journeys on the desktop (`bea`)
9. **Desktop work.** The big screen is the only screen; the gaming screen is off in the display
   settings. The hub is switched to `bea`: keyboard, mouse and webcam work. The screen's wired
   network appears, but the network ports on the motherboard keep priority.
10. **Hub goes to a laptop.** `bea` loses the hub devices and the screen's wired network. Nothing
    breaks; the network continues on the motherboard.
11. **Gaming.** Turn on the gaming screen. Use the wireless keyboard and mouse.
12. **Two computers at the same time.** A laptop uses the big screen and the hub; `bea` uses only
    the gaming screen with the wireless keyboard and mouse. `bea` must not put windows on the big
    screen.

## What the journeys ask from the configuration
| Need | Laptop | Desktop (`bea`) |
|------|--------|-----------------|
| Display layout follows the connected screens (display profiles) | big screen main; internal off, can come back | big screen only by default; gaming screen on for games; "gaming screen only" profile for journey 12 |
| Network priority (route metric: the number that decides which connection is used first) | dock wired before Wi-Fi | motherboard wired before screen wired |
| Power | charge on cable, drain off cable, battery level visible | – |
| VPN | Tailscale, WireGuard as backup; stays up when the network changes | same |

## Errors and limits
- **Journey 12: `bea` does not know that the big screen shows the laptop.** The screen cable stays
  connected, so `bea` still sees the big screen and can open windows there. A display profile
  "gaming screen only", selected by hand or with a key, is a possible solution (not built).
- **Tailscale runs only on `nimbus` now** (`hosts/nimbus/system.nix`).
- **Not checked**: these journeys have not been walked through on any host or desktop yet.
