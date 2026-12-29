#!/bin/sh
# Opens every link in the README. Fails if one does not open, or if there are none.
set -u
cd "$(dirname "$0")/.." || exit 1
links=$(grep -oE 'https://[^) >"]+' README.md | sort -u)
[ -n "$links" ] || { echo "no links found in README.md"; exit 1; }
bad=0
for link in $links; do
  # The code is read here because some versions of curl report success for a 404 when --retry is set.
  code=$(curl -sSL --retry 3 --max-time 30 -o /dev/null -w '%{http_code}' "$link")
  if [ "$code" = 200 ]; then echo "ok      $link"; else echo "broken  $link ($code)"; bad=1; fi
done
exit $bad
