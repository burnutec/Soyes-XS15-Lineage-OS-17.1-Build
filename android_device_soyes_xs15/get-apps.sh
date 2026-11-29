#!/bin/bash
# Downloads the bundled open-source apps into prebuilt/apps/.
# Run once from anywhere before building; re-run to update them.
#   F-Droid  - app store (GPLv3)       https://f-droid.org
#   NewPipe  - YouTube client (GPLv3) https://newpipe.net
#   GPSTest  - GPS status (Apache 2.0) https://github.com/barbeau/gpstest
set -e
D="$(cd "$(dirname "$0")" && pwd)/prebuilt/apps"
mkdir -p "$D"

echo "F-Droid..."
curl -fL -o "$D/FDroid.apk" https://f-droid.org/F-Droid.apk

echo "NewPipe..."
url=$(curl -fsL https://api.github.com/repos/TeamNewPipe/NewPipe/releases/latest \
      | grep -o '"browser_download_url": *"[^"]*\.apk"' | head -1 | cut -d'"' -f4)
[ -n "$url" ] || { echo "could not find the NewPipe APK"; exit 1; }
curl -fL -o "$D/NewPipe.apk" "$url"

echo "GPSTest..."
urls=$(curl -fsL https://api.github.com/repos/barbeau/gpstest/releases/latest \
       | grep -o '"browser_download_url": *"[^"]*\.apk"' | cut -d'"' -f4)
url=$(echo "$urls" | grep -i osmdroid | head -1)
[ -n "$url" ] || url=$(echo "$urls" | head -1)
if [ -n "$url" ]; then curl -fL -o "$D/GPSTest.apk" "$url"; else echo "GPSTest not found, skipped"; fi

ls -l "$D"/*.apk
