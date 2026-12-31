# samebox

**Stop paying for Dropbox. Your computers already have the space.**

One folder, identical on two computers. No account, no cloud, no server. One app under 1 MB, written in [Blood](https://blood-lang.org).

> **Early prototype.** Use it with copies of your files, not the only copy. The encryption uses Blood's standard library, which has not been independently audited.

## Try it

Needs [Blood 0.0.28](https://github.com/anomalyco/blood) on macOS 15+ (Apple silicon) or Linux.

```sh
blood build --release -o ./samebox
```

On the first computer:

```sh
./samebox start ~/Box
```

It shows a pairing code. On the second computer, on the same network:

```sh
./samebox join ~/Box
```

and type the code.

If the network blocks discovery, add the first computer's address: `./samebox join ~/Box 192.168.1.20:47320`. To reconnect later, run the same commands again. To pair a folder again, remove `.samebox/link` on both computers first.

## What happens to your files

- **An edit** appears on the other computer in about a quarter of a second.
- **A replaced or deleted file** is kept in `.samebox/history` on the computer that received the change. It is never removed automatically.
- **Edits on both sides** are both kept. One gets `(conflict …)` in its name.
- **A file edited here that became a folder there** is kept next to the folder with `(conflict …)` in its name.
- **A dropped connection** resumes with the pieces that are missing.
- **A renamed file** is not sent again.

## How it is tested

```sh
blood test
blood test samebox.store -k "no version is lost" --engine native --release --seeds 0:1000
scripts/e2e.sh
scripts/bench.sh
```

The second command simulates 1,000 histories of two computers with random edits, deletes, renames, power loss, disk errors and cut transfers. After each one, both folders must match and every version the app promised to keep must still exist. `scripts/e2e.sh` runs two real processes and kills them in the middle of a 300 MB transfer.

Measured with `scripts/bench.sh`, both sides on one Mac:

| | |
|---|---|
| Edit visible on the other side | about 0.2 s |
| 1 GB file | about 4 s |
| 2,000 small files | about 26 s |
| Idle | 2 to 8% of one core, 7 to 14 MB of memory |

## Security

The pairing code carries 100 random bits. Both computers prove they know it, agree on fresh keys for each connection (X25519) and encrypt everything (ChaCha20-Poly1305). The code stays valid, so treat it like a password. It is stored in `.samebox/link`, readable only by you.

A paired computer is trusted: it can add, change and delete files in the folder and use disk space. Someone on the same network without the code cannot read or change anything, but can see that samebox is running and can disturb the connection.

## Limits

- Two computers, one folder, the same network. Both must be on at the same time.
- Received files are readable and writable only by you. The executable flag is not synced.
- Symbolic links, empty folders, `.DS_Store` files, names over 255 bytes and names with a backslash, control or text-direction characters are skipped.
- A folder left empty by a delete is removed on the other computer.
- Receiving a file needs free space for a second copy of it until it is complete. History also uses space.
- The disk must support hard links and private permissions, so exFAT drives do not work.
- Reading a large folder for the first time can take longer than the other computer waits. It then reconnects by itself.
- Two names that differ only in upper and lower case cannot both sync to a Mac.
- If a program saves a file in the instant between the last check and the replacement, that save can be lost.
- Changing a file sends whole 256 KB pieces. Inserting bytes near the start resends the rest.
- This is not a backup. Deletes and bad edits sync too.

## License

MIT
