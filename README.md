# Bend libraries for mugen-web's backend

Each directory is a library that does, in Bend, the job a Hackage library
does for the Haskell backend (`backend/`). Each imports only Base and the
libraries below it (never the app), has its own README (what it means, its
laws, what is checked how), and could become a repository of its own.

| Library | Replaces | Meaning in one line |
|---|---|---|
| `wire/` | http-types, wai, warp | a connection's bytes are the requests they read as, each answered alone; an application is a function from requests to responses, middlewares compose as functions |
| `route/` | servant, servant-server, http-api-data | an API is a value; it means a partial function from requests to its inputs (a sum over its routes), and its server's type is a function of it |
| `json/` | aeson, scientific, vector | a JSON value is a tree; aeson's text of it, read back, is it; a shape describes a type and its codec |
| `files/` | wai-app-static | a site is a function from paths to files; GET means the file, with its type, time and range |
| `sha2/` | cryptohash-sha256 | SHA-256 (FIPS 180-4) |
| `radix/` | base16-bytestring, base64-bytestring | bytes and their text in base 16 and 64, each the other's inverse |
| `text/` | text, Data.Char | Data.Text's functions on Bend's String |
| `time/` | time | days and ISO 8601 times since 1970 |
| `entropy/` | entropy | bytes from /dev/urandom |
| `bcrypt/` | bcrypt (Crypto.BCrypt) | bcrypt(cost, salt, password), and its text `$2y$NN$...` |
| `bucket/` | Limit.hs | token buckets: a try is let through iff the visitor's bucket and the shared one hold one |

Checks: `bend PROOF.bend --verdict` in each library with laws,
`lib/mutants.sh NAME` (each law catches a mistake made on purpose), and the
probes in each `probe/`.
