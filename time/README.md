# time: dates and ISO 8601 (time)

A day is a number of days since 1970-01-01; a time a number of milliseconds
since 1970-01-01T00:00Z (UTC, no leap seconds), or seconds and nanoseconds
(Bend's Nat holds 2^48). `tm.ymd`/`tm.days` (civil from days and back),
`tm.iso.read` (iso8601ParseM), `tm.iso`/`tm.iso.ns` (iso8601Show).
`probe/Time.bend`: every day 1970..2100 there and back, and the chat's
dates: "time ok".
