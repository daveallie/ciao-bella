#!/usr/bin/env bash
# Screenshot the Connect IQ simulator window on macOS.
set -euo pipefail
OUT="${1:-bin/shot.png}"

WID="$(swift -e '
import CoreGraphics
let list = CGWindowListCopyWindowInfo([.optionOnScreenOnly], kCGNullWindowID) as? [[String: Any]] ?? []
var best = 0, bestArea = 0.0
for w in list {
    let owner = (w[kCGWindowOwnerName as String] as? String ?? "").lowercased()
    guard owner.contains("simulator") || owner.contains("connectiq") else { continue }
    // The device window is titled "CIQ Simulator..."; skip open dialogs such as Activity Monitoring.
    let title = w[kCGWindowName as String] as? String ?? ""
    guard title.hasPrefix("CIQ Simulator") else { continue }
    let b = w[kCGWindowBounds as String] as? [String: Double] ?? [:]
    let area = (b["Width"] ?? 0) * (b["Height"] ?? 0)
    if area > bestArea { bestArea = area; best = w[kCGWindowNumber as String] as? Int ?? 0 }
}
print(best)
' 2>/dev/null || echo 0)"

if [ "$WID" = "0" ] || [ -z "$WID" ]; then
  echo "shot-mac: simulator window not found (is it running? Screen Recording permission granted to the terminal?)" >&2
  exit 1
fi
mkdir -p "$(dirname "$OUT")"
screencapture -x -o -l "$WID" "$OUT"
echo "$OUT"
