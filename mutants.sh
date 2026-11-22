#!/usr/bin/env bash
# ./mutants.sh NAME...: each library's laws must catch each mistake in its
# probe/mutants/: every patch there breaks the library on purpose, one
# mistake at a time (patch -p1 from NAME/), and PROOF.bend must fail on
# each. bend on PATH; the copies are made in a temporary directory and
# removed.
set -eu
lib=$(cd "$(dirname "$0")" && pwd)
t=$(mktemp -d)
w=$t/mutants
bad=0
for name in "$@"; do
  for p in "$lib/$name"/probe/mutants/*.patch; do
    n=$(basename "$p" .patch)
    rm -rf "$w"; mkdir -p "$w"; cp -r "$lib" "$w/lib"
    if ! (cd "$w/lib/$name" && patch -s -p1 < "$p"); then echo "$name/$n: the patch no longer applies"; bad=1
    elif (cd "$w/lib/$name" && bend PROOF.bend 2>&1) | grep -q 'SOME PROOFS FAIL'; then echo "$name/$n: caught"
    else echo "$name/$n: NOT CAUGHT"; bad=1; fi
  done
done
rm -rf "$t"
exit $bad
