# bcrypt: the password hash (bcrypt, Crypto.BCrypt)

**What it means.** `bc.raw(cost, salt, key)` is bcrypt (Provos and Mazières,
1999): Blowfish's state, set up from pi's digits, takes the key (the
password's bytes, then a 0; the first 72 bytes of it repeated) and the salt
(16 bytes) by ExpandKey, then 2^cost times the key alone and the salt alone;
"OrpheanBeholderScryDoubt", enciphered 64 times under that state, is the hash
(its first 23 bytes). `bc.hash` writes it as `$2y$`, the cost in two digits,
`$`, the salt in 22 characters and the hash in 31 (bcrypt's base 64,
`./A-Za-z0-9`, no padding). `bc.check(pw, text)`: the password gives the
text's hash with the text's cost and salt. `$2b$` and `$2a$` texts read as
`$2y$` ones (they differ only for Openwall's `$2a$` on passwords with bytes
past 127).

**The machine.** Blowfish's state is one `Array<U32>` of 2048 words (the
S-boxes at 0..1023, P at 1024..1041), read and written in place; pi's 1042
words are `Pi.bend`, written by `probe/PiGen.bend` (Machin's formula on
2100-limb numbers). A cost of 10 takes about 60 ms, the backend's 14 about
a second (Crypto.BCrypt's C: about 0.8 s).

**Checked.** That this is bcrypt is not a thing Bend can prove; the probe
(`bend probe/Bcrypt.bend -o /tmp/bp && /tmp/bp`) checks it on 9 vectors of
Openwall's crypt_blowfish tests (OpenBSD's among them: the 72-byte cut, the
empty password, bytes past 127 under `$2y$`/`$2b$`) and on 5 texts the
Haskell backend's library made (Crypto.BCrypt.hashPassword, the password in
UTF-8 as Auth.hs gives it, one of cost 14): each password checks, and each
text is made again from its cost and salt. The Haskell backend's `passwd`
(cost 14) and this one's read each other's hashes (server/test/compare.sh
signs in on a hash the Haskell one made).

No laws yet: the base 64's round trip on whole bytes is the one wanted.
