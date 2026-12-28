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
| `json/` | aeson, scientific, vector | a JSON value is a tree; aeson's text of it, read back, is it; a shape describes a type and its codec; a document as written (Doc.bend: number texts and member order kept, errors' line and column) (standalone: [bend-json](https://github.com/hhefesto/bend-json), hub `hhefesto-json@1.2.0.0`) |
| `files/` | wai-app-static | a site is a function from paths to files; GET means the file, with its type, time and range |
| `md/` | cmark-gfm, commonmark | GitHub's Markdown as HTML; CommonMark as commonmark-hs writes it, with a safe mode (raw HTML as text, sanitized targets, heading ids), in the standalone [bend-md](https://github.com/hhefesto/bend-md)'s Cm.bend (hub `hhefesto-markdown@1.2.0.0`) |
| `sha2/` | cryptohash-sha256 | SHA-256 (FIPS 180-4) |
| `radix/` | base16-bytestring, base64-bytestring | bytes and their text in base 16 and 64, each the other's inverse |
| `text/` | text, Data.Char | Data.Text's functions on Bend's String (the standalone [bend-text](https://github.com/hhefesto/bend-text) adds toTitle and Data.Char's classes, GHC's, hub `hhefesto-text@1.4.0.0`) |
| `time/` | time, text-iso8601 | days and ISO 8601 times since 1970; a UTCTime read as aeson 2.2 reads one, with its words (standalone: [bend-time](https://github.com/hhefesto/bend-time), hub `hhefesto-time@1.2.0.0`) |
| `entropy/` | entropy | bytes from /dev/urandom |
| `bcrypt/` | bcrypt (Crypto.BCrypt) | bcrypt(cost, salt, password), and its text `$2y$NN$...` |
| `bucket/` | a rate limiter | token buckets: a try is let through iff the visitor's bucket and the shared one hold one |

Libraries in repositories of their own only, written for the Bend ports
of docxty, directo, xpsOasis and Spectra. (Each library above also has one,
`hhefesto/bend-NAME`, where it grows first; a page's runtime is
[bend-frp](https://github.com/hhefesto/bend-frp), hub `hhefesto-frp@1.6.0.0`; its master, 54a4cc6, adds the wall clock (`QClock`), `Visit{url}`, `kit.img` and `Desk.bend` (a desk of free windows: drag, stretch, raise, an 8 px magnet, kept in the browser; a port of AASpectra's AAnalyzer.Desk), not on the hub yet. [bend-wire](https://github.com/hhefesto/bend-wire), `wire/`'s own repository, master b546f07, adds `url.enc.component`, `url.mailto`, `url.email.valid` and a hub package, not on the hub yet.)

| Library | Replaces | Meaning in one line |
|---|---|---|
| [bend-pg](https://github.com/hhefesto/bend-pg) | postgresql-simple | a query is SQL and its arguments (psql variables, never in its text); a script is queries run by one psql, in one transaction when it says so, its answer one JSON value |
| [bend-zip](https://github.com/hhefesto/bend-zip) | zip-archive, zlib's inflate | a ZIP of text files written; a ZIP read as zip-archive 0.4.3.2 reads one, its entries out one at a time; raw DEFLATE inflated, streamed and capped |
| [bend-html](https://github.com/hhefesto/bend-html) | tagsoup, network-uri, css-text, xss-sanitize | HTML read and written as tagsoup 0.14.8 does, sanitized as xss-sanitize 0.3.7.2 does, URIs and style declarations as network-uri and css-text read them |
| [bend-crypto](https://github.com/hhefesto/bend-crypto) | crypton's ECC (P-256) | numbers mod a 256-bit prime (Montgomery), P-256's points, ECDH, ECDSA with RFC 6979's nonce |
| [bend-webpush](https://github.com/hhefesto/bend-webpush) | web-push | a push's payload encrypted for a subscription (aesgcm, RFC 8291's steps), VAPID's JWT signed (ES256), the request a push service takes |
| [bend-libm](https://github.com/hhefesto/bend-libm) | glibc's libm (binary64) | glibc 2.42's generic `exp`, `log`, `pow`, `sin`, `cos`, `log10`, `atan`, `erf`, `erfc` and `hypot`, operation for operation on software binary64 (bend-collections' F64): each answers glibc's bits on x86-64 (its non-FMA build); decimal text read as glibc's `strtod` reads it (correctly rounded, subnormals, overflow, `inf`, `nan`), and as `sscanf`'s `%lf` reads it; `printf`'s `%e %f %g`; a `long double` quotient stored in a double (x87); Delphi's `FloatToStr` and `FormatFloat` (a transcription of its rule, not checked against the RTL); Numerical Recipes' `gaussj`, stops included; Eigen's column-pivoting Householder QR and least squares on a real matrix of three columns (the quadratic through n points), bit for bit as its SSE2 build sums |
| [bend-algebra](https://github.com/hhefesto/bend-algebra) | Agda's stdlib Algebra (IsCommutativeRing, IsCommutativeSemiring, Solver.CommutativeSemiring), Spectra2's Scalar, Matrix and Block | a commutative ring and semiring as template records, vectors and finite sums, a total order compatible with the ring, matrices, block matrices and the Schur complement (M⁻¹'s upper-left block is S⁻¹), a semiring solver by reflection; every law kernel-checked, eleven planted mistakes refused; hub `hhefesto-algebra@1.2.0.0` |
| [bend-rational](https://github.com/hhefesto/bend-rational) | Agda's Data.Rational | a rational is one term (zero, or a sign and a Stern-Brocot path), so equal rationals are the same term; a commutative ring and a total order compatible with it, every law kernel-checked (imports bend-algebra and bend-collections from beside it; hub `hhefesto-rational@1.0.0.0`, over the hub's `hhefesto-algebra` and `bend-collections-laws-containers`) |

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
