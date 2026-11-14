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

Laws: not yet stated (wanted: choice associative with `rt.Nothing{}` its
identity; a segment distributes over a choice; print-then-parse of each
capture type).
