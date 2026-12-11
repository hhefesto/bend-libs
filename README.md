# bend-libs: a web backend's libraries in Bend

Each directory is a library that does, in [Bend](https://github.com/HigherOrderCO/Bend)
2, the job a Hackage library does for a Haskell web backend. Each imports
only Base and the libraries beside it, and has its own README: what it
means, its laws, and what is checked how.

They were written for mugen-app (mugen's chat in a browser), as the Bend
backend that replaced its Haskell one, and are kept apart from it here. A
README's `backend/`, `server/` or `server/test/compare.sh` is that app's
(its Haskell backend, its Bend server, and the script that compares the
two).

| Library | Replaces | Meaning in one line |
|---|---|---|
| `wire/` | http-types, wai, warp | a connection's bytes are the requests they read as, each answered alone; an application is a function from requests to responses, middlewares compose as functions |
| `route/` | servant, servant-server, http-api-data | an API is a value; it means a partial function from requests to its inputs (a sum over its routes), and its server's type is a function of it |
| `json/` | aeson, scientific, vector | a JSON value is a tree; aeson's text of it, read back, is it; a shape describes a type and its codec |
| `files/` | wai-app-static | a site is a function from paths to files; GET means the file, with its type, time and range |
| `md/` | cmark-gfm, commonmark | GitHub's Markdown as HTML; CommonMark as commonmark-hs writes it, with a safe mode (raw HTML as text, sanitized targets, heading ids), in the standalone [bend-md](https://github.com/hhefesto/bend-md)'s Cm.bend (hub `hhefesto-markdown@1.2.0.0`) |
| `sha2/` | cryptohash-sha256 | SHA-256 (FIPS 180-4) |
| `radix/` | base16-bytestring, base64-bytestring | bytes and their text in base 16 and 64, each the other's inverse |
| `text/` | text, Data.Char | Data.Text's functions on Bend's String (the standalone [bend-text](https://github.com/hhefesto/bend-text) adds toTitle and Data.Char's classes, GHC's, hub `hhefesto-text@1.1.0.0`) |
| `time/` | time, text-iso8601 | days and ISO 8601 times since 1970; a UTCTime read as aeson 2.2 reads one, with its words (standalone: [bend-time](https://github.com/hhefesto/bend-time), hub `hhefesto-time@1.2.0.0`) |
| `entropy/` | entropy | bytes from /dev/urandom |
| `bcrypt/` | bcrypt (Crypto.BCrypt) | bcrypt(cost, salt, password), and its text `$2y$NN$...` |
| `bucket/` | a rate limiter | token buckets: a try is let through iff the visitor's bucket and the shared one hold one |

## Using them

A Bend file imports a library by its path, so put this repository beside
your code and import what you need:

```python
import Base
import ../bend-libs/json/Json.bend as J
import ../bend-libs/route/Route.bend as R
```

In a Nix build, copy the flake's source next to yours (mugen-app copies it
to `lib/` and imports `../lib/json/Json.bend`). `wire/`'s and `files/`'s C
effects (`effs/`) are built in by `bend FILE.bend -o BINARY` with clang.

## Checks

`nix flake check` runs them all with the pinned Bend (2.0.39, from
bend-frp):

- **proofs**: `bend PROOF.bend --verdict` in each library with laws
  (`wire`, `route`, `json`, `md`, `bucket`), rechecked by the BendTT kernel;
- **mutants**: `./mutants.sh NAME`: each patch in a library's
  `probe/mutants/` breaks it on purpose, and its laws must catch every one;
- **modules**: `bend FILE.bend --check-only` on every library's modules
  (`wire/Serve.bend` and `files/` use foreign effects, which the check
  names and nothing else);
- the probes in each `probe/` compare a library against the Hackage one's
  answers, and are run by hand.
