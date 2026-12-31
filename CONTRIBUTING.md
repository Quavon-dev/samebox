# Contributing

Bug reports with the output of `samebox doctor` help the most. For a bigger change, please open an issue first.

You need [Blood 0.0.28](https://blood-lang.org). Before you send a change:

```sh
blood check core/ beam/ cli/ app/ tools/ film/ phone/
for file in beam/aes.blood beam/apple.blood beam/archive.blood beam/cert.blood beam/ask.blood beam/code.blood beam/plist.blood beam/quick.blood beam/wake.blood beam/wire.blood beam/words.blood core/*_tests.blood cli/*_tests.blood app/*_tests.blood; do blood test $file --engine native; done
blood test "samebeam.guard.nobody can try connections until the four digits fit" "samebeam.guard.one device that keeps trying does not shut out the others" "samebeam.guard.one device cannot take every seat" "samebeam.mdns.an offer that is written can be read, and broken packets are refused" "samebeam.mdns.an offer ends on time" --engine native
blood test "samebox.mobile.the name a device announces cannot take over a button" "samebox.mobile.arrived files never replace others, and survive a restart" "samebox.mobile.a question is answered once, and only accepted files are awaited" "samebox.mobile.a stranger who was refused or hung up has to wait, and frees the place" "samebox.mobile.files on their way can be stopped without a complaint" "samebox.mobile.only the running transfer changes the screen" "samebox.mobile.nobody has scanned a code that does not exist, and late files are thrown away" "samebox.mobile.a phone that hides its name is shown with the name it had before" "samebox.mobile.sharing from another app ends with the sheet" "samebox.mobile.a scanned phone's name is kept only after the files were sent" --engine native
blood test samebox.engine -k "no version is lost" --engine native --release --seeds 0:3000
```

Folders and test files are named because Blood 0.0.28 refuses a few unused functions in its own `objc` package, which a run over everything includes.

If you touch anything that writes files or talks to another computer, also run the real thing:

```sh
mkdir -p dist
blood build --release samebox.cli.main -o dist/samebox
blood build samebox.tools.e2e.main -o dist/e2e
dist/e2e "$PWD/dist/samebox" "$(mktemp -d)"
```

Every change to how files are replaced needs a story in the tests that fails without it. A shorter program is better than a longer one, and the voice in the window is plain: no "sync engine", no "peers", no "nodes". See [docs/design.md](docs/design.md).

To see the window without opening it: `samebox-app --shot same out.png --dark`.

## The window on Linux

It needs clang 19 or newer, the development packages of Wayland, xkbcommon, XCB, XCB RandR, Fontconfig, FreeType, HarfBuzz and D-Bus, and wgpu-native 29. [`.github/workflows/release.yml`](.github/workflows/release.yml) has the exact steps.

## The window on Windows

You need Clang, LLD, the Visual Studio Build Tools and the Windows SDK. Blood 0.0.28 cannot build one of its own packages there as a dependency. `sh .github/windows.sh` in Git Bash copies it into the workspace first. It changes files in your checkout, so run it once and do not commit them.

## The iPhone app

The screens in `phone/` are written in Blood. Swift in `ios/` does what needs Apple's own parts: pickers, preview, sharing, Bonjour, connections and threads. Only this app needs Xcode and [XcodeGen](https://github.com/yonaskolb/XcodeGen); everything else builds without them.

```sh
ios/project.sh
open ios/Samebox.xcodeproj
```

To sign it with your own team, replace `de.quavon.samebox` in `ios` with your own name first.

## The pictures

`assets/samebox.fig` holds the drawings of the README (`ways`, `tiles`, `numbers`) and opens in [OpenPencil](https://openpencil.dev). The icon comes from `assets/icon.svg`. The animation is a program: `blood run samebox.film.main -- film/layers FRAMES 25` moves the pictures in `film/layers` and writes one picture per frame into the empty folder `FRAMES`.
