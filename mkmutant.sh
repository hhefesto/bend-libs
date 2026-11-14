#!/usr/bin/env bash
# lib/mkmutant.sh NAME FILE MUTANT 'SED': writes lib/NAME/probe/mutants/MUTANT.patch,
# the diff that the sed expression makes to lib/NAME/FILE (it must change it)
set -eu
lib=$(cd "$(dirname "$0")" && pwd)
name=$1 file=$2 mut=$3 expr=$4
w=$lib/../.build/mkmutant
rm -rf "$w"; mkdir -p "$w/a/$(dirname "$file")" "$w/b/$(dirname "$file")"
cp "$lib/$name/$file" "$w/a/$file"; sed -e "$expr" "$lib/$name/$file" > "$w/b/$file"
mkdir -p "$lib/$name/probe/mutants"
if (cd "$w" && diff -u "a/$file" "b/$file") > "$lib/$name/probe/mutants/$mut.patch"; then echo "$mut: the sed changed nothing"; rm "$lib/$name/probe/mutants/$mut.patch"; rm -rf "$w"; exit 1; fi
rm -rf "$w"
