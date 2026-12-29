#!/bin/bash
# Exports the social images and the preview card from site/2026/index.html.
set -euo pipefail

root=$(cd "$(dirname "$0")/../.." && pwd)
out="$root/social/2026"
page="file://$root/site/2026/index.html"
chrome="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
[ -f "$root/site/2026/index.html" ] || { echo "site/2026/index.html is missing" >&2; exit 1; }
tmp=$(mktemp -d)
# On the way out, stop any Chrome still running and remove the temporary files
trap 'kill $(jobs -p) 2>/dev/null || true; wait; rm -rf "$tmp" || true' EXIT

# shoot <file> <url> <chrome flags...>: each run needs its own profile to run in parallel
shoot() {
    local file=$1 url=$2
    shift 2
    # Headless Chrome sometimes hangs, so give up after 30 seconds (macOS has no timeout command)
    exec perl -e 'alarm 30; exec @ARGV' "$chrome" --headless --no-first-run --user-data-dir="$tmp/profile-$file" \
        --virtual-time-budget=5000 "$@" "$url" >"$tmp/$file.log" 2>&1
}

wait_all() {
    local pid
    for pid in "${pids[@]}"; do wait "$pid" || { cat "$tmp"/*.log >&2; exit 1; }; done
    pids=()
}

# Chrome can exit 0 without writing a file, so check before replacing the old outputs
check_size() {
    local size
    size=$(sips -g pixelWidth -g pixelHeight "$tmp/$1" | awk '/pixel/ { print $2 }' | paste -sd x -)
    [ "$size" = "$2" ] || { echo "$1 is ${size:-missing}, expected $2" >&2; exit 1; }
}

pids=()
for n in 1 2 3 4; do
    shoot "x-$n.png" "$page?only=$((n + 1))" --window-size=540,540 --force-device-scale-factor=2 \
        --screenshot="$tmp/x-$n.png" & pids+=($!)
done
shoot og.png "$page?only=2" --window-size=1200,630 --force-device-scale-factor=1 --screenshot="$tmp/og.png" & pids+=($!)
wait_all
for n in 1 2 3 4 5 6; do
    shoot "page-$n.png" "$page?only=$n" --window-size=540,675 --force-device-scale-factor=2 \
        --screenshot="$tmp/page-$n.png" & pids+=($!)
done
wait_all
for n in 1 2 3 4 5 6; do check_size "page-$n.png" 1080x1350; done

# The PDF is built from screenshots because Chrome prints the emoji at low resolution
{
    echo '<style>@page { size: 540px 675px; margin: 0 } body { margin: 0 } img { display: block; width: 540px; height: 675px; break-inside: avoid }</style>'
    for n in 1 2 3 4 5 6; do echo "<img src=\"page-$n.png\">"; done
} >"$tmp/linkedin.html"
shoot linkedin.pdf "file://$tmp/linkedin.html" --print-to-pdf="$tmp/linkedin.pdf" --no-pdf-header-footer & pids+=($!)
wait_all

for n in 1 2 3 4; do check_size "x-$n.png" 1080x1080; done
check_size og.png 1200x630
pages=$(grep -ao '/MediaBox \[0 0 404\.8[0-9]* 505\.9' "$tmp/linkedin.pdf" | wc -l) || true
[ "${pages:-0}" -eq 6 ] || { echo "linkedin.pdf should have 6 pages at 4:5" >&2; exit 1; }

mv "$tmp"/x-[1-4].png "$tmp/linkedin.pdf" "$out/"
mv "$tmp/og.png" "$root/site/2026/og.png"
echo "Exported x-1.png to x-4.png, linkedin.pdf and og.png"
