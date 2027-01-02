# How Samebox works

Samebox is a small service in the background and two ways to talk to it: a window (`samebox-app`) and a command (`samebox`). Both speak to the service through a private socket in your home folder. Windows has no such sockets for this, so there it is a port that only this computer can reach. The service and its two clients prove to each other that they know a secret from your settings folder before anything is said.

## Files become lists of fingerprints

Every file is cut into pieces of 256 KB. Files above 256 MB use pieces of 1 MB, and files above 4 GB pieces of 4 MB. Each piece has a SHA-256 fingerprint. A computer sends the list of its files with their fingerprints and asks only for pieces it does not have anywhere. That is why renames, copies and small changes are cheap, and why an interrupted transfer carries on where it stopped.

## Who changed what

Every file carries a small counter per computer. A computer that was restored from a backup would count again from an old number, so it starts a new counter instead; see [the help](help.md#restored-a-computer-from-a-backup) for what Samebox notices and what it cannot. If one version has seen everything the other has seen, it is newer and wins. If each has seen something the other has not, both were changed at once: that is a conflict. All computers then make the same choice without talking about it. One version takes the name, the other one gets `(conflict …)` in its name, and the choice syncs like any other file. Several computers can make the same `(conflict …)` copy on their own, so its counter starts under one shared name; then solving the conflict on one computer solves it on all. If Samebox is stopped just after making a copy, that copy counts as a file of this computer. If the same two versions meet again in a later conflict, a computer may take an earlier solution for the new one too; the copy then goes, and its content stays in the history of that computer. Clocks are never compared, so a computer with the wrong time does no harm.

## Replacing a file without losing it

1. The new version is written to a hidden folder and pushed to the disk.
2. The old version gets a second name in the history.
3. That is made permanent.
4. Samebox checks that nobody has touched the file since, then swaps the new one in with a single rename.
5. That is made permanent, and only then is it written down in the index.

Whenever the power goes, the file is either the old or the new version, never half of one, and the old one is in the history before it is replaced. Up to 200 files go through these steps together, which is what makes many small files bearable.

The same care goes the other way: a file you just saved is made permanent before Samebox writes it down and tells the others. Otherwise a power cut could make it vanish, and it would look as if you had deleted it.

There is one gap when files are replaced. A program that saves in the instant between the check and the rename can lose that save. Operating systems offer no way to close it completely.

## Finding each other

Each computer calls out on the local network every five seconds, and every second right after it starts or while a code is open. The call contains a random number and one short code per box that only a computer with the key of that box can recognise. Once two computers are connected they also tell each other where the rest of the group is.

## Pairing

A pairing code has 60 random bits. Both computers stretch it into a temporary key, prove to each other that they know it, and the first one hands over the real key of the box through the encrypted connection. The code is then used up.

## Looking without keeping

A computer that only looks says so when it connects. It gets the list of files and asks for pieces like any other, but it never sends a list, and the others do not count it as a computer that has the files. When several computers are on, their lists are put together and the newest version of each file is shown, by the same rule that syncing uses. The list is only in memory and goes half a minute after the last look. A fetched file is put together next to its destination, piece by piece, each checked against its fingerprint. If a computer leaves, the next one that has the same version carries on. A file you only open goes into `opened` in the folder of the settings, and is used again if it is still the same version.

A folder that is turned off on a computer works the same way, over the connection that syncs the box anyway. The other computers send the names of all their files there, and Samebox keeps those of the folders that are off in a list of their own, only in memory and at most 100 MB for all boxes together. That list never mixes with the one for syncing: this computer does not count as having those files and never tells others about them. A copy asks for at most 4 MB before it waits for an answer, so syncing always gets its turn.

The lists take memory. Measured on a Mac with 100,000 files while nothing happened: 175 MB on the computer that keeps them, and 95 MB on one where their folder is turned off.

## Sending once

`samebox send` makes a code like the one for pairing, but stretches it into a different key, so it cannot open a box. The other computer finds the sender by that code and gets a list of names and sizes. It checks every name, collects the files in a hidden folder and compares each with its SHA-256 fingerprint. Only when all have arrived do they appear in the folder you chose. A name that is taken gets a number. After a broken connection the transfer carries on where it stopped.

Macs have a second way, meant for when there is no shared network. It is not tested between two real Macs without one yet. From making the code until the files have arrived or the code has expired, the sender offers itself through Apple's Network framework, which can also connect nearby Macs over Wi-Fi directly. The offer is named after random characters and a mark that only someone with the code can recognize, so the receiver ignores all others. That connection only carries bytes to the service's usual port, so the handshake, the encryption and the checks are the same as on a network.

### Nearby

Android phones and computers find each other with Quick Share, which Samebox speaks through its library [`beam/`](../beam). A device that can receive announces itself with multicast DNS. While someone looks, Windows and Linux also send a short Bluetooth call, so that Android phones nearby start to announce themselves; it contains neither the name of the computer nor anything about the files. The two agree on keys (UKEY2, P-256) and encrypt with AES-256 and HMAC-SHA256. The four digits come from those keys, so they match if nobody sits in between. Four digits could be hit by trying again and again, so after a few connections that led to no question a receiver makes that device wait, for up to a minute. Each address gets at most 12 such connections in an hour, and all together at most 24 in a minute and 150 in an hour. And a sender waits at most a minute for the answer. A sender tells the names and sizes first, because the other side shows them with its question, but sends nothing from the files until the person has confirmed that both sides show the same digits. After the last byte it waits for the other side to end the connection with a goodbye. Samebox says goodbye only once the files are saved; other programs may also do it after an error. Everything arrives in the same hidden folder as other transfers and is put in place at the end without replacing anything. Names that Samebox uses itself are changed.

Only one question can be open at a time. After each "no" that device has to wait: 5 seconds, then 20, up to 5 minutes. The others wait too, up to 2 minutes, if more than one device was refused in the last hour. After more than 10 refusals in an hour, a device that was refused at least twice waits until nobody has been refused for 5 minutes. An offer that comes during such a wait, or while another question is open, is declined at once and counts as a connection without a question.

### With a phone

From showing a QR code until ten minutes after its last use, the service also answers on TCP port 47322 and gives anyone who asks a small page without secrets. The link in the QR code ends with `#` and a key, which the browser keeps to itself. The page derives a new key from it for each request and encrypts names, sizes and contents with ChaCha20-Poly1305. It brings its own implementation, because browsers offer theirs only to pages with a certificate, and a computer at home has none. A request without a valid mark is dropped before its contents are read, and none is accepted twice.

Photos travel in pieces of 4 MB. The computer answers each with how much of the file it has, so a lost answer or a phone that slept carries on at the right place. The files wait in the same hidden folder as other transfers and appear together at the end. If they cannot be put in place then, they stay there and the message names the folder.

A text is one message with a random number. If the answer gets lost, the page sends the same message again, and the computer recognises the number and keeps the text once. Texts are only in the memory of the service. The window gets the first 500 bytes to show and the whole text when you copy it.

## How it is tested

Blood passes the disk, the clock, the network and randomness into a function as things it needs. The tests replace the disk with a simulated one that can fail any write, forget everything that was not made permanent and cut the power.

```sh
blood test samebox.engine -k "no version is lost" --engine native --release --seeds 0:3000
```

This runs 3,000 stories of three computers. In each, files are edited, renamed, deleted and turned into folders while links break, disks fail and power goes. At the end all three folders must be identical and every text that Samebox replaced or deleted must still exist somewhere: in a file, a conflict copy or the history. A failing story has a number and can be replayed exactly. The rarest bug found this way appeared once in about 100,000 stories: a disk error, a restart and a power cut in just the wrong order.

[`tools/e2e.blood`](../tools/e2e.blood) does the same kind of thing with five real services, including `kill -9` in the middle of a big file.

## Where things are

| | |
|---|---|
| `core/state.blood` | versions, conflicts, names and ignore rules |
| `core/store.blood` | everything that touches the disk |
| `core/engine.blood` | decides what to fetch, replace and announce |
| `core/session.blood` | pairing and encryption |
| `core/node.blood` | one connection between two computers |
| `core/parcel.blood` | sending files once |
| `core/air.blood` | direct Wi-Fi between Macs |
| `core/phone.blood`, `core/page.blood`, `core/qr.blood` | sending with a phone: the service, its page and the QR code |
| `core/near.blood` | devices nearby |
| `core/look.blood` | looking into a box: the connection, and one list from several computers; no files, no settings |
| `core/shelf.blood` | the same in the service: who is asked, what is shown, fetching |
| `core/texts.blood` | texts that arrived: limits, what is shown, saving one |
| `beam/` | Samebeam, the library that speaks Quick Share and AirDrop |
| `core/world.blood`, `core/service.blood` | boxes, computers and the background service |
| `cli/`, `app/` | the command and the window |
| `phone/`, `ios/` | the iPhone app: its screens in Blood, and Swift for what only Apple's own parts can do |
| `tools/` | end-to-end test, benchmark and packager |
| `film/` | draws the animation in the README |
