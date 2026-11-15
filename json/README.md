# json: JSON in Bend (aeson, scientific, vector)

**What it means.** A JSON value is null, a truth value, a number (a decimal,
as written: sign, integer digits, fraction digits, exponent; aeson's
Scientific), a string (code points), an array (a list of values) or an
object (a finite map from strings to values, held as its keys and values in
two lists). `js.show` writes a value as aeson writes one; `js.parse` reads
JSON text (RFC 8259) back, one character at a time (`js.step`, a fold over
the text).

A shape (`Codec.bend`, `js.Sh`) describes a type: `js.Val(s)` is the type
(a function on the description, where aeson has a type class), `js.to(s, v)`
its JSON as aeson's generic instances make it (fields by name, `Maybe` as
null, a two-constructor sum as `{"contents":..,"tag":..}`), `js.from(s, j)`
the value read back.

`Real.bend`: a time as the Double Haskell writes (`rl.time(secs, ns)`): the
Double nearest secs + ns/10^9, ties to even, and of the decimals that read
back as it the shortest, the nearest (floatToDigits), with a 16-bit-limb
bignum where Bend's Nat (2^48) is too small.

**Checked.** `probe/Aeson.bend` reads the Haskell backend's own responses
(aeson's bytes) and writes them back: the same bytes, every one; the stamps
`/api/wait` sends are the same bytes as the Haskell backend's
(`server/test/compare.sh`).

**Laws** (`PROPOSED.bend`, proved in `PROOF.bend`, `--verdict` too): `run_append`,
the reader is a fold over the text (reading two pieces one after the other
is reading them joined), so a text read piece by piece as it comes reads as
the whole. Mutant (`../mutants.sh json`): end-of-text-forgets, caught.

Not yet (wanted: `js.parse(js.show(j)) == Some j`, and
`js.from(s, Some(js.to(s, v))) == Some v`).
