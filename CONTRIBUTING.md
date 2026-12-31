# Contributing

Bug reports with the output of `samebox doctor` help the most. For a bigger change, please open an issue first.

You need [Blood 0.0.28](https://blood-lang.org). Before you send a change:

```sh
blood check
for part in state session world node parcel service engine cli app; do blood test samebox.$part --engine native; done
blood test samebox.engine -k "no version is lost" --engine native --release --seeds 0:3000
```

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

## The pictures

`assets/samebox.fig` holds the drawings and opens in [OpenPencil](https://openpencil.dev). The animation is a program: `film/main.blood`.
