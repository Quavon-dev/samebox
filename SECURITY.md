# Security

## Report a problem

Please use "Report a vulnerability" in the Security tab of this repository instead of a public issue.

## What is protected

- **Every connection between the computers of a box is encrypted and authenticated.** Both prove that they know the key of the box, agree on fresh keys with X25519 for each connection, and encrypt with ChaCha20-Poly1305. Recording the traffic today does not help someone who steals the key later.
- **Pairing codes** carry 60 random bits, work once and expire after ten minutes. Testing one guess costs 200,000 rounds of PBKDF2.
- **Codes for sending** open only what was chosen, never a box. The connection is encrypted like that of a box. They belong to the first computer that uses them and stop working once the files have arrived. Received files never replace yours, and macOS checks received programs like downloads.
- **Devices nearby** can offer files only while you allow it, and that is off until you switch it on. The iPhone app allows it while it is open. Nothing is stored before you accept. The connection is encrypted the way Quick Share does it (P-256, AES-256, HMAC-SHA256), but the names of devices are not proven: compare the four digits, also when you send. The name, the size and the digits are shown before you answer. When you send, the other device learns the names and sizes of the files before you confirm the digits, but not what is in them. Four digits are what Quick Share offers: they stop someone in between with high probability, not with certainty. For secrets, use a code or a box.
- **QR codes for phones** carry a random 128-bit key in the part of the link that browsers do not send. The page encrypts everything with ChaCha20-Poly1305 under a new key for each request. The code belongs to the first phone that opens it, expires ten minutes after its last use, and opens only the files you chose, or the way into one folder. The page can be reached only until such a code expires. Someone who has the code and also recorded the traffic can read what went over it.
- **Keys** are in the settings folder, which only your user can read. Samebox refuses to start if others can. On Windows it checks instead that the folder is inside your user profile, which Windows keeps private.
- **Paths from other computers** are checked before use. They cannot leave the box or follow a link out of it. Names, dates, list sizes and file counts have limits, so a broken computer in your group does not take the others down with it. A hostile one can still be a nuisance: it has the key.
- **Nothing is sent to anyone else.** No telemetry and no server. If you switch on the notice about new versions, Samebox asks GitHub once a day which version is the newest. It is off until you do, and it sends nothing about you or your files.

- **Releases** are built in public by GitHub from pinned tools. `gh attestation verify Samebox.dmg --repo Quavon-dev/samebox` proves that a download came from there. The Mac app is signed by Quavon UG and notarised by Apple.

## What is not

- **A computer you added is trusted.** It can read, change and delete everything in that box. `samebox reset` locks it out of the future, but cannot take back what it already has.
- **Files are not encrypted on your disk.** Use FileVault, LUKS or BitLocker.
- **Other people who use the same Windows PC** may be able to open a box outside your user folder, such as `D:\Box`, with its history. Samebox does not change Windows permissions, and a file only you could read elsewhere gets those of its folder there. Keep private boxes inside your user folder. A program of another user can also keep the local port busy and so block the window, but not read or change anything through it.
- **Someone on your network** can see that Samebox is running and how much it sends, and can disturb the connection. They cannot read or change what a box or a code sends. Devices nearby rest on the four digits, see above, and QR codes for phones are an exception, see below. With "Nearby", they can also see the name of this computer. While you look for devices nearby on Windows or Linux, anyone within Bluetooth range can notice that too, but not your name or files.
- **Someone who can change what your network carries**, such as whoever runs a hostile Wi-Fi, could give a phone a false page and with it get the key in the QR code. A browser has no way to check a computer without a certificate. Listening alone is not enough. Use QR codes on networks you trust; codes between computers do not have this weakness.
- **Someone on your network can keep "Nearby" busy.** After a few connections that show no question, and after each "no", that device has to wait. One address alone can delay the others for some minutes, but not keep them out. Two can take most of the time and more can take all of it, and one device can have several, because all of them together get only a few tries. Boxes and codes are not affected. In the iPhone app a question also closes an open photo picker or preview. It also counts all devices that reach it over IPv6 as one, so there one device can keep out the others.
- **Someone near your Mac** can see that it is sending or receiving with a code, perhaps also the name the Mac has on the network, and can try to connect or get in the way without being on your network. To get any files they need the code or a key, like anyone else.
- **The cryptography has had no independent audit.** Most of it comes from Blood's standard library, and Blood is still young. AES for devices nearby (`beam/aes.blood`) and the encryption in the page for phones (`core/page.blood`) are our own code, and so are the way the computers agree on keys (`core/session.blood`) and the Quick Share protocol (`beam/quick.blood`).
