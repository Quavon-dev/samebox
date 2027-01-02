# Help

The commands below need `samebox` in your terminal. The install command puts it there. If you used the disk image, it is `/Applications/Samebox.app/Contents/MacOS/samebox`. On Windows, open a new terminal after installing.

## The computers do not find each other

Run `samebox doctor` on both. The usual reasons:

- **They are on different networks.** Guest Wi-Fi often keeps devices apart. Use the same network, or [an address](#reach-a-computer-outside-your-network).
- **macOS blocks the local network.** Open System Settings, Privacy & Security, Local Network, and switch Samebox on. If you started it from a terminal, the terminal needs the switch.
- **A firewall is in the way.** On Windows, [allow Samebox](#samebox-on-windows). Samebox uses TCP port 47320 for files and UDP port 47321 to find other computers. A phone uses TCP port 47322, which is open only from showing a QR code until ten minutes after its last use. Devices nearby are found through UDP port 5353, and they send to a TCP port that changes, so allow the program and not single ports.
- **The code is old.** It works once and for ten minutes. Make a new one.

## Reach a computer outside your network

Samebox has no servers, so it cannot connect two homes by itself. A private network such as Tailscale or WireGuard can. Take the address your other computer has there and add it in the window under Settings, or:

```sh
samebox address Work 100.64.0.2
```

When joining for the first time: `samebox join ~/Work 100.64.0.2` or fill in the address below the code in the window. You can also forward TCP port 47320 on your router; nobody gets in without the key, but they can see that something answers.

## Send something once

In the app, choose "Send or receive" on both computers. Pick the files on one, type the code on the other. On a Mac, "AirDrop" hands the files to macOS instead, for an iPhone, an iPad or a Mac without Samebox.

"Nearby" lists Android phones with Quick Share and computers with Samebox that allow it (see below) and can be seen right now. Choose one and pick the files. When the other side has accepted, compare the four digits on both devices and choose "Yes, send". Until then the other device knows only the names and sizes. At the end Samebox waits about a minute for the other device to confirm. "Probably arrived" means that Samebox handed everything over but got no confirmation. Files can then be missing, for example when the Wi-Fi broke at the end, so please check on that device. In a terminal this also counts as success (exit code 0). A phone can also confirm the end of a transfer although it could not save a file; Quick Share does not tell the two apart. If an Android phone is missing, open Quick Share on it. On Windows and Linux, Samebox also calls Android phones over Bluetooth while the list is open. That does not work every time. On Linux it needs `bluetoothctl`, `busctl` from systemd and the GNU version of `timeout` (the one in BusyBox does not work). Samebox cannot tell whether the call really went out. This is tested with simulated Bluetooth adapters, not yet with a real adapter or a real phone. With several adapters, Samebox uses the first of up to eight that is on; if that one has no Bluetooth LE, nothing goes out.

To receive the same way, switch on "Let devices nearby send to this computer". Until you switch it off, everyone on your network can see the name of this computer and offer files. Nothing arrives before you accept. If you decline, that device has to wait a little before it can ask again, longer each time. If a device keeps trying while it has to wait or while another question is open, it can be declined for up to an hour. Without an open window, the question appears as a small dialog; on Linux that needs the program `zenity`. In a terminal: `samebox nearby on`, then `samebox status` shows an offer, and `samebox accept` or `samebox decline` answers it. A script can answer with `samebox accept CODE`. To send: `samebox give "NAME" FILE`. Links, empty folders and the old versions of a box are left out, and on a Mac or Linux a received program has to be made executable again.

The iPhone app, which for now you have to [build yourself](../CONTRIBUTING.md#the-iphone-app), is found and chosen under "Nearby" like any other device. While it is open, everyone on your Wi-Fi can see its name and offer files, and it asks you each time. Close it and it is gone. iOS does not let an app call Android phones over Bluetooth: if one is missing, open Quick Share on it, or tap "QR code" in the app, pick the files, and scan the code with it.

With any other phone, use the QR code. To send to it, pick the files and choose "For a phone". To get photos or files from it, choose "From a phone". Scan the code with the phone's camera and open the link; there is nothing to install. The phone must be on the same Wi-Fi as the computer. If the page does not open, press "Not opening?" to try the computer's next address, check the firewall, and switch off a VPN on the phone. Guest networks often keep devices apart.

On an iPhone, "Save" puts a file in the Files app. To add a picture to Photos, hold it and choose "Save to Photos". A phone can take up to 500 files at once, each up to 2 GB; large ones may be too much for its browser. Keep the page open and the phone unlocked until it is done.

If files arrive from a phone or a device nearby but cannot be put into your folder, for example because the folder can no longer be changed, Samebox on the computer keeps them and says where.

In a terminal, `samebox phone FILE` shows a code for sending to a phone and `samebox phone` one for getting files from it.

In a terminal, `samebox send FILE` shows a code. On the other computer `samebox get` asks for it and puts the files in Downloads. `samebox get FOLDER` puts them elsewhere; in the container, for example, `samebox get /box/Inbox`. If the computers do not find each other, add the sender's address: `samebox get FOLDER HOST`.

Ctrl-C on either side stops it. After a crash, run `samebox get` again with the same code within ten minutes and it carries on. What an interrupted transfer left behind is removed after an hour. Files from a device nearby that had already arrived and been saved completely are put in place when Samebox starts again.

### Text from a phone

The page that "From a phone" opens also has a box for text. Type or paste something and press "Send text", as often as you like. Sending files ends the page, so send the text first. An Android phone can also share text with Quick Share, once "Let devices nearby send to this computer" is on; you are asked as usual. The iPhone app still gets such a text as a file.

The text appears under "Send or receive". There you can copy it, save it as a file, or, if it is nothing but a web address, open it. Samebox does none of that by itself. Notices, lists and the log say only "Text", never what is in it.

Texts are not saved. Samebox keeps the last 20, at most 8 MB together, in memory until you remove them or it quits. Your system may write memory to its own swap file. One text can be up to 1 MB. The page refuses a longer one; with Quick Share the question says that it will be saved as a file. The same goes for an empty text, and for what is over 1 MB or 20 texts in one offer.

In a terminal, `samebox phone --text` prints what arrives, also into a file or another program, until you press Ctrl-C. `samebox texts` shows the texts again and `samebox texts clear` removes them. On the screen, characters that could control the terminal are replaced by �.

## A computer that is always on

Your computers must be on at the same time to become the same. One that is always on, such as a small server, a NAS or an old laptop, solves that: the others meet through it.

On a Linux server, install Samebox, join the box and run `samebox autostart on`. To keep it running while you are logged out, also run `loginctl enable-linger`.

With Docker, download the archive for your processor from the releases next to the [Dockerfile](../Dockerfile), then:

```sh
docker build -t samebox .
docker run -d --name samebox --restart unless-stopped --network host -v samebox-files:/box -v samebox-state:/state samebox
docker exec -it samebox samebox join /box
```

`--network host` lets it find your other computers by itself. Without it, publish TCP port 47320 and give the server's address when joining. `samebox phone` and `samebox nearby` need `--network host`.

## Leave files out

Put a text file called `.sameboxignore` into the folder, one rule per line. The file itself is synced, so the rules are the same everywhere.

```
node_modules/
*.log
/build
drafts/*.tmp
```

A rule with a slash at the end is for folders only. A rule with a slash elsewhere starts at the top of the box. `*` stands for any text and `?` for one character. `.DS_Store`, `Thumbs.db`, `desktop.ini`, half-finished downloads and lock files of office programs are always left out. Up to 1000 rules and 64 KB count.

## Keep only some folders on a computer

Every folder at the top of a box can be left out on a computer. In the window, open Settings and switch it off under *Folders here*, or:

```sh
samebox folders Work
samebox folders Work Videos off
```

From then on this computer neither gets nor sends changes in that folder. What is already there stays on the disk; delete it if you need the space, the other computers keep theirs. Switch the folder on again and the missing files come back. Files that are different by then are kept in both versions, and a file still on this disk comes back even if it was deleted elsewhere. To start fresh, delete the folder here before you switch it on.

You can still get single files out of a folder that is off. Choose *Look inside* next to it in Settings. It works like [looking into a box](#look-into-a-box-without-copying-it): walk through the folders, search, open a file or save a copy. That does not switch the folder on, and changes to a copy do not go back into the box. An opened copy is deleted after a day, or when you forget the box or give it a new key. In a terminal:

```sh
samebox look Work Videos                 # what is in it
samebox fetch Work "Videos/film.mov"     # a copy, into Downloads
```

You see what the connected computers have. While such a copy arrives, syncing goes on; both share the connection, and a speed limit for this box on the sending computer covers both. A copy saved inside the same box is synced like any other file, and Samebox refuses to save one where the folder that is off would be.

## Look into a box without copying it

On a computer that is short of space, you can look into a box and get single files out of it. On a computer that has the box, make a code as for joining. In the window, choose *Join a box*, type the code and choose *Just look*. You can then walk through the folders, search, open a file or save a copy of a file or folder. *Open* shows a read-only copy that is deleted after a day or when you stop looking. To change a file, save a copy somewhere else first. Only that copy is deleted: what you save next to it, or a copy you change or rename, stays; files that could be programs can only be saved. In a terminal:

```sh
samebox look new                     # asks for the code
samebox look Work                    # what is at the top
samebox look Work "Photos/2026"      # what is in a folder
samebox look Work --find invoice     # find files and folders by name
samebox fetch Work "Photos/2026"     # get a folder or a file, into Downloads
samebox look Work --sync ~/Work      # keep everything here from now on
samebox forget Work                  # stop looking
```

If the computers do not find each other, add the address: `samebox look new 100.64.0.2`.

Nothing is stored except what you fetch, and a fetched file is a copy: changes to it do not go back into the box. You see what the computers that are on right now have, at most eight of them at once, and at most three of those that only another computer has told of. What only a further one has is missing from the list. If none is on, there is nothing to see. To keep everything here, choose *Sync this box here*; that needs no new code.

Someone who looks has the same key as everybody else in the box. Samebox changes nothing in the box while you look, but the code is no protection against a person: give it only to computers that could also join.

On the computers that keep the box, the window and `samebox status` say who is looking. Samebox 1.1.1 and older do not know about looking. They list such a computer like any other, as one that still has everything to get, and may say that everything is the same although it keeps no files. Update them if that is confusing.

## Hear about new versions

Off until you want it: `samebox updates on`, or the switch on the page about this computer. Samebox then asks GitHub once a day for the newest version number and tells you. It never installs anything by itself.

## Samebox on Windows

Windows is the newest home of Samebox. Its tests run on every change, but far fewer people have used it there, so keep a backup and [tell us](https://github.com/Quavon-dev/samebox/issues) what breaks.

- **Windows asks about the network.** When Samebox starts for the first time, allow it for the kind of network you use. Without that, this PC does not find other computers by itself, and they cannot reach it. To allow it later, first make your home network private in Settings, *Network & internet*, because Windows often treats it as public. Then open Windows Security, *Firewall & network protection*, *Allow an app through firewall*, and tick `samebox` and *Private*.
- **Keep private boxes inside your user folder.** Other people who use the same PC may be able to open a folder such as `D:\Box`, and a file that only you can read elsewhere is not special there. [More about it](../SECURITY.md#what-is-not).
- **No notifications yet.** The window shows conflicts and everything else.
- **The programs are not signed yet.** If you download the zip yourself, Windows may warn about an unknown publisher. The install command from the README avoids this.
- **Some names do not exist on Windows**, such as `a:b.txt`, `con.txt` or a name with a dot at the end. They stay on your other computers, and the window and `samebox status` tell you about them.
- **Two names that differ only in capital letters** cannot live in one folder, like on a Mac.

## What is not synced

- Links (symbolic links), and names with control characters or a backslash.
- File owners, tags and comments. The time of the last change and whether a file can be run are kept. A file only you can read stays that way on other Macs and Linux computers.
- On a Mac and on Windows, two names that differ only in capital letters cannot live in one folder. The first one stays, and the window and `samebox status` tell you about the second.

## Which disks work?

Any disk that supports hard links and private permissions: APFS, Mac OS Extended, NTFS, ext4, Btrfs, XFS, ZFS. FAT and exFAT sticks do not. A new version is written completely before it replaces the old one, so there must be room for a second copy of the largest file.

## Where do old versions go?

Into the hidden folder `.samebox/history` inside the box, on each computer that received the change. They are removed after 90 days; change that in Settings or with `samebox keep Work 30`. Versions you replace yourself, on your own computer, are not kept there, but the other computers keep them.

## Restored a computer from a backup?

Restore while Samebox is not running, then start it. It notices that the box or its own settings went back to an older state, and then brings the older files up to date. If you already changed a file that is newer on another computer, you get both versions, as with any other conflict.

Samebox notices this from the hidden folder in the box and from a small note in its settings. This is tested with copies made by `cp`, `rsync`, `ditto` and `tar`, but not yet with a real Time Machine restore, and not with backup programs on Windows. Three cases are harder to see:

- If Samebox was not stopped properly, for example after a crash, an older copy written over the same files can be missed when it is from after the last start.
- When a whole virtual machine or disk goes back to a snapshot, everything still fits together. Samebox then learns about it only from the other computers.
- If a program keeps changing the hidden folder `.samebox` while Samebox is not running, Samebox stops relying on some of the signs after eight times. `samebox doctor` tells you.

To be safe in these cases, wait until Samebox says that everything is the same before you change files.

Each time, the computer starts to count its changes under a new name. If Samebox cannot save that name because the folder with its settings is full or read-only, the box stops and says so, until saving works again.

A file can carry 64 such names. That takes very many restores, or a box on a drive that two computers use in turn: each change of computer adds one name to the files you then edit. After that the file no longer syncs; all other files go on. The window and `samebox status` name it on at least one of the computers, but another one can keep an older version without a word, so look on all of them. Give the newest version a new name, then delete what is left of the old one on the other computers: they cannot be told that it is gone, and may say so only at the next connection. With three or more computers the message can stay until you pause and resume the box. An empty folder with that many names does not arrive on the others and may not be named. Do not use the old name again in this box.

If you want an old version from the backup back, copy that file into the box after everything is the same.

## Stop using a box, or Samebox

`samebox forget Work`, or *Stop using this box* in Settings. Every file stays. To forget the history too, delete the hidden folder `.samebox` in it afterwards.

To remove Samebox:

```sh
samebox autostart off
samebox stop
rm -f ~/.local/bin/samebox ~/.local/bin/samebox-app
```

On Windows close the window, run the first two commands, then delete the folder `%LOCALAPPDATA%\Programs\Samebox` and the shortcut in the Start menu, and remove that folder from `Path` in your environment variables. Your settings are in `%LOCALAPPDATA%\samebox-data`.

On a Mac or Linux delete `Samebox.app`, or `~/.local/share/samebox` and `~/.local/share/applications/samebox.desktop` on Linux. Settings are in `~/Library/Application Support/samebox` on a Mac and in `~/.local/state/samebox` on Linux.

## A computer was lost or stolen

It has the files and the key. On one of your remaining computers run `samebox reset Work`, or *Make a new key* in Settings. On each of the others stop using the box (`samebox forget Work`), then join the same folder again with a new code; nothing is copied twice. The lost one is locked out of everything that happens from then on.
