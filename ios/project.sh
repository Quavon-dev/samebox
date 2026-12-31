#!/bin/sh
set -e
cd "$(dirname "$0")/.."
blood pkg fetch
export BLOOD_UI="${BLOOD_PKG_CACHE:-$HOME/.cache/blood/v1/pkgs}/$(awk '/name: "ui"$/ { on = 1 } on && /hash:/ { split($2, part, /[:"]/); print part[3]; exit }' package.lock)"
cd ios
xcodegen
