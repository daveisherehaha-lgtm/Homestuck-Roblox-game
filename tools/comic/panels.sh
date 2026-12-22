#!/bin/bash
# Downloads the panels of comic pages, for measuring from:   bash tools/comic/panels.sh references/lobby 1905 1972 2305
# Without pages it only gets the index that find.pl and pages.pl read. Then tile them with the sculpt skill's scripts/sheet.ps1.
# Everything lands in references/, which stays out of git: the panels are the comic's, not ours. Flash pages ([S]) have no panel.
root="$(cd "$(dirname "$0")/../.." && pwd)"; data="$root/references/comic"; mkdir -p "$data"; site=https://homestuck.com/assets
[ -s "$data/index.json" ] || curl -s "$site/hs_index.json" -o "$data/index.json"
if [ ! -s "$data/pages.txt" ]; then # page number -> script name. If this comes out empty, the site was rebuilt: find StandardPageView-*.js in its page source
	curl -s "$site/StandardPageView-Db7hA9pP.js" | grep -oh '0[0-9]\{5\}HS-[A-Za-z0-9_-]*\.js' | sort -u > "$data/pages.txt"
fi
[ $# -lt 2 ] && { wc -l "$data/pages.txt"; exit; }
out="$1"; shift; mkdir -p "$out"
get() {
	p=$(printf %06d "$1"); f=$(grep -m1 "^${p}HS" "$data/pages.txt"); n=0
	for x in $(curl -s -m 25 "$site/$f" | grep -o 'panels/[a-zA-Z0-9_/.-]*\.\(gif\|png\|jpg\)' | head -3); do
		curl -s -m 25 "https://storage.homestuck.com/story/homestuck/media/images/$x" -o "$out/${p}_$n.gif"; echo "$1 $x"; n=$((n + 1))
	done
}
for p in "$@"; do get "$p" & done; wait
