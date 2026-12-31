#!/bin/sh
set -eu
# Blood 0.0.28 cannot build ui.desktop on Windows as a dependency, only as part of the workspace.
from="$(cygpath "$LOCALAPPDATA")/blood/cache/v1/pkgs"
blood pkg fetch
package="$(grep -l 'name: "ui.desktop"' "$from"/*/package.blood | head -1)"
mkdir vendor
cp -r "$(dirname "$package")" vendor/desktop
rm vendor/desktop/*_tests.blood
sed -i 's/ui\.desktop/samebox.desktop/g' vendor/desktop/*.blood app/*.blood
sed -i 's/name: "samebox.desktop", source: .Blood/name: "samebox.desktop"/' app/package.blood
sed -i 's|"film"|"film", "vendor/desktop"|' workspace.blood
pins() { grep -E '^ *(commit|hash):' package.lock | sort -u; }
pins > pins.txt
blood pkg lock
if pins | grep -vxFf pins.txt; then echo "a dependency changed" >&2; exit 1; fi
