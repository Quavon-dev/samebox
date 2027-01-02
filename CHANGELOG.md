# Changelog

## Unreleased

- Look into a box without copying it to this computer: choose *Just look* when you join. Walk through its folders, search, open a file or save a copy, and sync the box later without a new code. In a terminal: `samebox look` and `samebox fetch`. See [the help](docs/help.md#look-into-a-box-without-copying-it)
- Two or three devices on the same network can no longer keep everyone else from sending to this computer through "Nearby" for long. Each address now has its own small share of the tries. Someone who uses about ten addresses or more at once still can, see [SECURITY.md](SECURITY.md#what-is-not)
- A transfer with a phone by QR code goes on where it stopped after the phone was off or its page was closed. The computer waits for it for a day instead of ten minutes, and can show the code again. See [the help](docs/help.md#send-something-once)
- Sending and receiving show how fast it goes, how long it took and how long it will take: in the window, in the terminal and on the page a phone opens

## 1.1.1

- Sending to a device nearby says that the files went there only after that device has confirmed it. If it just ends the connection or does not confirm within about a minute, Samebox says that they probably arrived and asks you to check there. What a phone confirms is the end of the transfer, see [the help](docs/help.md#send-something-once). A window from before this version, still open after the update, shows such a transfer as arrived
- A computer whose remembered address once belonged to another of your computers is called there again. Before, this stopped for as long as that other computer was connected
- With three or more computers, a conflict that you had just solved could come back, for example when one of them was switched off meanwhile. Once all of them have this version, new conflicts normally stay solved. No file was lost by this
- A saved old version could be missing if the same file was replaced twice, by solving a conflict or bringing back an old version, at exactly the same clock value. The clocks used here count in steps of a microsecond or less, so this is very unlikely; it was found in a simulation whose clock stands still
- After receiving files, a hidden folder called `.samebox-….partial` could still be in the target folder, on Windows above all if another program held a file open. Samebox now removes it before it says that the files are there, and tries for about two seconds
- If the same file was on two of your computers and only one of them kept it private, so that other users of the computer cannot read it, it could stay readable for them on the others. Samebox now makes it private on all macOS and Linux computers with this version, also where this has happened already, unless it may not change the file
- On Windows, if the other device cancelled while you were sending to a device nearby, Samebox could say that the connection was lost instead of that the other side cancelled

## 1.1.0

- Get text from a phone: the page behind "From a phone" has a box for it, and text that an Android phone shares with Quick Share is now shown as text instead of arriving as `Text.txt`. You can copy it, save it or open a web address. Texts are not saved unless you do it; only an empty or very long one from Quick Share, or more than 20 at once, arrives as a file. In a terminal: `samebox phone --text` and `samebox texts`
- While you look for devices nearby, Linux also calls Android phones over Bluetooth, as Windows does. They can then show up without opening Quick Share, but not every time. It needs `bluetoothctl`, systemd and GNU `timeout`, and is tested with simulated Bluetooth adapters, not yet with a real one or a real phone

## 1.0.1

- An iPhone app that sends to and receives from Android phones and computers nearby. For now you build it yourself, see [CONTRIBUTING.md](CONTRIBUTING.md#the-iphone-app)
- Cancelling no longer deletes files after the sending device was told that they have arrived. This could happen in the last moment with a device nearby, and after a crash with a code
- Files from a device nearby that had arrived and been saved completely before a crash are put in place at the next start instead of being deleted after an hour. If that fails, Samebox keeps them and the window says where
- Samebox notices when a computer was restored from a backup. A file you change there before it has caught up no longer replaces a newer version from another computer, or is replaced by it; you get both. See [the help](docs/help.md#restored-a-computer-from-a-backup) for the cases it cannot see at once
- A file that was changed under more than 64 names, for example after very many restores, stops alone and Samebox names it. It no longer holds up the whole box

## 1.0.0

The first release.

- Folders that stay the same on any number of computers, straight across your network
- A window for macOS, Linux and Windows (beta), and a command that can do everything the window can, except AirDrop
- Pairing with a code that works once
- A history of replaced and deleted files, 90 days by default
- Conflicts keep both versions, tell you about it and let you choose
- Choose which folders each computer keeps
- Empty folders are synced too
- An optional notice about new versions, off until you switch it on
- Pause, speed limits, ignore rules, addresses outside your network, starting with the computer
- Send files or folders once to another computer on your network without sharing a box: choose "Send or receive" in the app, or use `samebox send` and `samebox get`. On a Mac the app also hands files to AirDrop
- Two Macs next to each other are meant to reach each other over Wi-Fi without a shared network. This is not tested between two real Macs yet
- Send files to a phone and get photos from it by scanning a QR code; the phone needs no app. In a terminal: `samebox phone`
- Send to Android phones with Quick Share and to other computers nearby without a code: choose them under "Nearby". A computer appears there, and can receive, once "Let devices nearby send to this computer" is switched on; you are asked each time. In a terminal: `samebox nearby`, `samebox give` and `samebox accept`
- Choosing a synced folder for what you receive is possible; Samebox tells you that it then goes to your other computers too
