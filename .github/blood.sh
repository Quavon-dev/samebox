#!/bin/sh
set -eu
version=0.0.28
case "$(uname -s)-$(uname -m)" in
  Darwin-arm64) host=macos-arm64 sum=67037f4b13d6e8eacfd9f320dac2a02f9f6fe393263bed06d02ba281db2d9ee1 ;;
  Linux-aarch64) host=linux-arm64 sum=657610f36a2c0b04148a651f2f1308f58ef304e11f2991a4b7e0ad2207db1bce ;;
  Linux-x86_64) host=linux-x86_64 sum=6722f48ec0407017595c0539682077132385607710f1657e3766884a6483365b ;;
  MINGW*-x86_64) host=windows-x86_64 sum=096ab95093b94792736121437f43f5eed7a240d14030196c126db79dd1f6aa0b ;;
  *) echo "no Blood for $(uname -sm)" >&2; exit 1 ;;
esac
case "$host" in windows*) kind=zip ;; *) kind=tar.gz ;; esac
to="$HOME/blood-$version"
mkdir -p "$to"
curl -fsSL --proto '=https' "https://github.com/anomalyco/blood/releases/download/v$version/blood-$version-$host.$kind" -o "$to.$kind"
if command -v sha256sum >/dev/null; then check="sha256sum -c -"; else check="shasum -a 256 -c -"; fi
echo "$sum  $to.$kind" | $check
if [ "$kind" = zip ]; then
  "$SYSTEMROOT/System32/tar.exe" -xf "$(cygpath -w "$to.zip")" -C "$(cygpath -w "$to")"
  cygpath -w "$to/bin" >> "$GITHUB_PATH"
else
  tar -xzf "$to.tar.gz" -C "$to"
  echo "$to" >> "$GITHUB_PATH"
fi
