<a href="#install"><img alt="SAMEBOX in dripping red letters. Below it a laptop, an equals sign and a desktop: a folder on the laptop appears on the desktop. Stop paying for Dropbox. Your computers already have the space." src="assets/samebox.gif" width="100%"></a>

<p align="center">
  <a href="https://blood-lang.org"><img alt="Written in Blood" src="assets/badge-blood.svg" height="28"></a>
  <a href="#install"><img alt="Runs on macOS, Linux and Windows" src="assets/badge-platforms.svg" height="28"></a>
  <a href="LICENSE"><img alt="MIT licence" src="assets/badge-licence.svg" height="28"></a>
</p>

<p align="center">
  <a href="#install">Install</a> ·
  <a href="#a-minute-to-set-up">Set up</a> ·
  <a href="#what-it-does">Features</a> ·
  <a href="#can-i-trust-it-with-my-files">Can I trust it?</a> ·
  <a href="docs/help.md">Help</a>
</p>

Pick a folder. It is now the same on every computer you own. Save a file on the laptop and it is on the desktop a tenth of a second later, straight across your own network. There is no server to rent, no account to make and nobody in the middle who could read, lose or bill you for your files.

Samebox is a 4 MB download for macOS, 5 MB for Linux and 2 MB for Windows. It is free, open source, and written in [Blood](https://blood-lang.org), window included.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/window-same-dark.png">
  <img alt="The Samebox window. A laptop, an equals sign and a desktop, and below them: Everything is the same." src="assets/window-same-light.png" width="100%">
</picture>

## Install

On macOS and Linux:

```sh
curl -fsSL https://raw.githubusercontent.com/Quavon-dev/samebox/main/install.sh | sh
```

On Windows, in PowerShell:

```powershell
irm https://raw.githubusercontent.com/Quavon-dev/samebox/main/install.ps1 | iex
```

Works on macOS 15 or newer (Apple silicon and Intel) and on Linux with glibc 2.38 or newer (Ubuntu 24.04, Debian 13, Fedora 39). The command alone also runs on older ones, such as Debian 12. 64-bit Windows 10 and 11 are new here and count as a beta: [what to know](docs/help.md#samebox-on-windows). Prefer to click? Get `Samebox.dmg` from the [releases](https://github.com/Quavon-dev/samebox/releases) and read [the note about opening it](docs/help.md#macos-says-it-cannot-check-samebox).

## A minute to set up

1. **On the first computer** choose *New box* and pick a folder.
2. Press *Add a computer*. You get a code.
3. **On the other computer** choose *Join a box* and type the code. Done.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/window-pair-dark.png">
  <img alt="The pairing window with the code k7qp-3m9x-tw4c" src="assets/window-pair-light.png" width="100%">
</picture>

The computers find each other by themselves. The code works once and expires after ten minutes. A third, fourth or tenth computer joins the same way, and from then on they all know each other.

## Why not just use a cloud?

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/ways-dark.png">
  <img alt="The usual way: your files travel to a company and back. Samebox: your files travel across the room." src="assets/ways-light.png" width="100%">
</picture>

| | Dropbox | Samebox |
|---|---|---|
| Price | $11.99 a month for 2 TB | free |
| Space | what you pay for | what your disks have |
| Where your files are | their servers | your computers |
| Account | yes | no |
| Syncs without internet | no | yes, your own network is enough |
| Syncs when your other computers are off | yes | no, unless one of yours [stays on](docs/help.md#a-computer-that-is-always-on) |
| Phone app, sharing links | yes | no |

[Syncthing](https://syncthing.net) has the same idea and is the established choice: it has had many more years of use, runs on more systems and has far more settings. Samebox is for people who want one window, one code and nothing to configure.

## What it does

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/tiles-dark.png">
  <img alt="Nothing gets overwritten: edited in two places at once, both versions stay. Nothing gets lost: every replaced or deleted file waits in the history. Nothing starts over: after a pulled cable it carries on where it stopped." src="assets/tiles-light.png" width="100%">
</picture>

- **Any number of computers.** They talk to each other directly. If one is off, the others carry on.
- **History.** Every version that gets replaced or deleted from another computer stays for 90 days, or as long as you like.
- **Conflicts without fear.** Changed the same file twice while offline? You see both versions side by side and pick one. The other goes to the history. While the window is open, a notification tells you about new ones (not on Windows yet).
- **Only what changed.** Change a few bytes in a 2 GB file and one piece of it travels. Renames and copies are not sent again.
- **A big box on a small laptop.** Choose on each computer which folders it keeps. The others are not affected.
- **Works offline.** Everything is an ordinary folder on your disk. Changes go across when the other computer is back.
- **Pause, speed limit, ignore rules.** Put a [`.sameboxignore`](docs/help.md#leave-files-out) in the folder to leave things out.
- **Reach home from anywhere.** Add an address, for example from Tailscale or WireGuard, and it works outside your network too.
- **Light and dark, small and quiet.** About 0.4% of one core and 10 to 50 MB of memory while nothing happens.

<table>
<tr>
<td width="50%"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/window-history-dark.png"><img alt="The history with a button to restore each old version" src="assets/window-history-light.png"></picture></td>
<td width="50%"><picture><source media="(prefers-color-scheme: dark)" srcset="assets/window-conflict-dark.png"><img alt="A conflict: both versions side by side with a button to keep either" src="assets/window-conflict-light.png"></picture></td>
</tr>
<tr>
<td><picture><source media="(prefers-color-scheme: dark)" srcset="assets/window-syncing-dark.png"><img alt="Three files on their way" src="assets/window-syncing-light.png"></picture></td>
<td><picture><source media="(prefers-color-scheme: dark)" srcset="assets/window-settings-dark.png"><img alt="The settings of a box, with a switch for each folder" src="assets/window-settings-light.png"></picture></td>
</tr>
</table>

## How fast?

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/numbers-dark.png">
  <img alt="0.1 seconds until a saved file is on the other computer. 270 MB per second for a 2 GB file. 4 MB to download the whole app. 0 servers, accounts and subscriptions." src="assets/numbers-light.png" width="100%">
</picture>

| | |
|---|---|
| A small file arrives after | 0.09 s (middle of 60 tries), 0.11 s at worst |
| One 2 GB file | 7 s, about 270 MB/s |
| 7 bytes changed in that file | 3 to 6 s, most of it reading the file again |
| 10,000 small files | 20 s, each one safely on disk |

Measured with both sides on one Apple silicon Mac, so this is what Samebox can do and your network decides the rest. Run it yourself with [`tools/bench.blood`](tools/bench.blood).

## Can I trust it with my files?

A program that touches your files has to earn it, so most of the work went here.

- **It is tested against disaster.** A simulator runs three computers through random edits, deletes, conflicts, cut connections, disk errors and power cuts, and checks after each story that all folders match and that nothing Samebox replaced or deleted is gone. Before this release it ran 120,000 such stories in a row without losing a version.
- **It is tested for real.** Another test runs five real copies, kills one in the middle of a big file, unplugs a drive, changes keys and restores old versions.
- **It never guesses.** A folder that suddenly looks empty is treated as an unplugged drive, not as a mass delete. Every piece is checked against its fingerprint before it becomes a file.
- **Your files stay plain files.** Stop using Samebox at any time and the folder is still there, complete.

Still, this is version 1 of a young program in a young language. And syncing is not a backup: a file you delete is deleted everywhere, even though the history keeps it for a while. Keep a backup of what you cannot lose.

### And the network?

Everything between your computers is encrypted (X25519, ChaCha20-Poly1305), and a computer without the key gets nothing. There is no telemetry and no connection to anyone but your own computers, unless you switch on the notice about new versions, which asks GitHub once a day. The encryption comes from Blood's standard library, which has not had an independent audit. [SECURITY.md](SECURITY.md) explains exactly what is protected and what is not.

## Prefer the terminal?

Everything in the window is also a command.

```console
$ samebox share ~/Work
On the other computer, install samebox and run: samebox join FOLDER
or open the Samebox app and choose "Join a box". Then type this code:

  k7qp-3m9x-tw4c

It works once, for 10 minutes.

$ samebox status
Work  ~/Work
  = everything is the same
  1284 files, 18 GB; old versions take 1.2 GB
  = Studio
  · ThinkPad, last seen 2 h ago

$ samebox history Work budget
$ samebox restore Work "Budget 2027.xlsx"
```

To hand something over once, without a shared folder, choose *Send or receive* in the app, or use a terminal. Two Macs can do it even without a network. For a phone, scan the QR code: it opens a small page in the browser, so the phone needs no app.

```console
$ samebox send ~/Movies/holiday.mov
$ samebox get                      # on the other computer, then type the code
$ samebox phone ~/Movies/holiday.mov   # to a phone
$ samebox phone                    # from a phone, into Downloads
```

`samebox help` lists the rest. On a server or NAS, use the terminal alone or [the container](docs/help.md#a-computer-that-is-always-on).

## Why is it written in Blood?

Because a sync program is mostly things going wrong at the wrong moment, and Blood makes those testable. Files, clocks, networks and randomness are passed in, so the test can swap the disk for one that loses power whenever it likes, and run the same history again from its number. The window, the service, the terminal command, the tests, the benchmark and the program that draws the animation at the top are all Blood. The one exception is the page a phone opens, because browsers only speak their own languages. [How it works](docs/how-it-works.md) goes through it.

## Build it

You need [Blood 0.0.28](https://blood-lang.org).

```sh
blood build --release samebox.cli.main -o samebox
blood build --release samebox.app.main -o samebox-app
```

Keep both next to each other. [CONTRIBUTING.md](CONTRIBUTING.md) covers the tests, the Linux packages for the window and the extra step on Windows.

## License

[MIT](LICENSE), with [notices](THIRD-PARTY-NOTICES.md) for what it is built from. Samebox is not connected to Dropbox or Syncthing; their names belong to them.
