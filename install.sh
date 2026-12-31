#!/bin/sh
set -eu
{

from="${SAMEBOX_FROM:-https://github.com/Quavon-dev/samebox/releases/latest/download}"
bin="$HOME/.local/bin"

say() { printf '%s\n' "$*"; }
fail() { say "samebox: $*" >&2; exit 1; }

case "$(uname -s)-$(uname -m)" in
  Darwin-*) name=samebox-macos.tar.gz ;;
  Linux-aarch64 | Linux-arm64) name=samebox-linux-arm64.tar.gz ;;
  Linux-x86_64) name=samebox-linux-amd64.tar.gz ;;
  *) fail "there is no build for $(uname -s) on $(uname -m) yet" ;;
esac
if [ "$(uname -s)" = Darwin ] && [ "$(sw_vers -productVersion | cut -d. -f1)" -lt 15 ]; then fail "needs macOS 15 or newer"; fi

running=
target=
finish() {
  trap : HUP INT TERM
  [ -z "$target" ] || [ -e "$target" ] || [ ! -e "$target.old" ] || mv "$target.old" "$target" || say "Your previous version is in $target.old" >&2
  [ -z "$running" ] || for app in "$target/$inside" "$bin/samebox"; do [ -x "$app" ] && "$app" status >/dev/null && break; done || true
  [ -z "$target" ] || [ ! -e "$target" ] || rm -rf "$target.old" || true
  rm -rf "$work" ${target:+"$target.new"}
}
work="$(mktemp -d)"
trap finish EXIT
trap 'exit 1' HUP INT TERM
say "Downloading Samebox..."
curl -fsSL "$from/$name" -o "$work/$name" || fail "cannot download $from/$name"
curl -fsSL "$from/SHA256SUMS" -o "$work/SHA256SUMS" || fail "cannot download the checksums"
grep "  $name\$" "$work/SHA256SUMS" > "$work/sum" || fail "there is no checksum for $name"
if command -v sha256sum >/dev/null; then check="sha256sum -c sum"; else check="shasum -a 256 -c sum"; fi
(cd "$work" && $check >/dev/null 2>&1) || fail "the download is damaged, please try again"
tar -xzf "$work/$name" -C "$work"

if [ "$(uname -s)" = Darwin ]; then new="$work/Samebox.app/Contents/MacOS/samebox"; else new="$work/samebox/samebox"; fi
version="$("$new" --version 2>/dev/null | cut -d' ' -f2)"
[ -n "$version" ] || fail "this build does not run here; it needs macOS 15, or Linux with glibc 2.34 or newer"

mkdir -p "$bin"
if [ "$(uname -s)" = Darwin ]; then
  apps=/Applications
  [ -w "$apps" ] || apps="$HOME/Applications"
  apps="${SAMEBOX_APPS:-$apps}"
  inside=Contents/MacOS/samebox
  target="$apps/Samebox.app"
else
  share="${XDG_DATA_HOME:-$HOME/.local/share}"
  inside=samebox
  target="$share/samebox"
fi
running=yes
case "$("$new" stop 2>/dev/null)" in *stopped*) ;; *) running= ;; esac

swap() {
  rm -rf "$target.new" && mv "$1" "$target.new" || fail "cannot write to $target"
  if [ -e "$target" ]; then
    rm -rf "$target.old" || fail "please delete $target.old and try again"
    mv "$target" "$target.old" || fail "cannot replace $target"
  fi
  mv "$target.new" "$target" || fail "cannot write to $target"
}

if [ "$(uname -s)" = Darwin ]; then
  mkdir -p "$apps"
  swap "$work/Samebox.app"
  ln -sf "$apps/Samebox.app/Contents/MacOS/samebox" "$bin/samebox"
  open="open $apps/Samebox.app"
else
  mkdir -p "$share/applications"
  swap "$work/samebox"
  ln -sf "$share/samebox/samebox" "$bin/samebox"
  ln -sf "$share/samebox/samebox-app" "$bin/samebox-app"
  printf '[Desktop Entry]\nType=Application\nName=Samebox\nComment=The same folder on all your computers\nExec="%s"\nIcon=%s\nCategories=Utility;FileTools;\nTerminal=false\n' "$share/samebox/samebox-app" "$share/samebox/icon.png" > "$share/applications/samebox.desktop"
  open="samebox-app"
  "$share/samebox/samebox-app" --shot 2>&1 | grep -q names: || open="not on this system; it needs a desktop and glibc 2.38 or newer"
fi

say "Samebox $version is ready."
say ""
say "  Window     $open"
say "  Terminal   samebox share ~/Samebox"
case ":$PATH:" in *":$bin:"*) ;; *) say ""; say "Add $bin to your PATH to use the samebox command." ;; esac

}
