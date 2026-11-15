# route: an HTTP API as a value (servant)

**What it means.** An API (`rt.Api`) is a description: literal segments,
captures, query parameters, headers, the peer, a JSON or byte body, a method
and the shape it answers, a raw application, choices. It means:

- `rt.In(api)`: the type of what a request gives it (a sum over its routes,
  each the product of what that route reads);
- `rt.go(api, req)`: the request read as that: a hit, a miss (try the next
  alternative: 404, 405, 415, or a capture that does not read) or a final
  error (400), with servant's order of what is checked when;
- `rt.Server(api)`: the type of its server, a function on the description
  (servant's type family): a choice is a pair of servers, a capture a function
  of its value, a method an IO of its reply;
- `rt.serve(api, server, req)`: apply the server to what `go` read, and
  write its reply as JSON.

A choice is left-biased: the first hit, or the first final error, else the
most telling miss. `rt.docs(api)` lists the endpoints from the same value.

**Laws** (`PROPOSED.bend`, proved in `PROOF.bend`; `bend PROOF.bend
--verdict`: ALL PROOFS CHECK). An API means what serving it does, so each
law is an equation of `rt.serve` on every request and every server:

- `alt_id_left`, `alt_id_right`: `Nothing` is choice's identity, on either
  side (no miss tells less than `Nothing`'s NotFound);
- `alt_assoc`: choice is associative (the servers grouped the same way):
  the first to answer, the first final error, or the most telling miss, as
  misses are ordered (`max_assoc`, the order's 64 cases computed);
- `seg_dist`: a segment distributes over a choice: `/p` before `a | b`
  serves as `/p a | /p b`;
- `text_round`: a text capture reads back what is printed for it.

Mutants (`../mutants.sh route`, each caught; the proof that fails first):
nothing-hides-misses (`id_left.res`), second-bad-is-a-miss (`id_left.res`),
second-sees-no-path (`alt_id_left`), unsupported-yields (`id_right.res`),
misses-in-a-ring (`max_assoc`), segment-read-twice (`seg.ps`),
text-trimmed (`text_round`).

Not yet: a number capture's print-then-parse (it needs Nat.show's digits
reasoned about), and a router built from the description proved equal to it.
