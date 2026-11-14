import Base
import ../wire/Wire.bend as W
import ../time/Time.bend as T
import ../text/Text.bend as X
import ./Stat.bend as S

# Files: a directory served over HTTP as wai-app-static's
# defaultFileServerSettings serve it (with ssAddTrailingSlash): the site's
# files in the Haskell backend.
#
# What it means: a site is a function from paths (wai's pieces) to what is
# there: a file (its bytes, kind, size and time), a directory, or nothing.
# A request means, for GET and HEAD only (else 405): a piece that starts
# with "." is forbidden (403); a file is sent (200) with its media type (by its
# name's end, as mime-types has it), Last-Modified and Accept-Ranges, or
# 304 if If-Modified-Since says that very time, or 206 for one byte range;
# a directory named with its "/" is its index.html; one named without it is
# a 302 to the same path with "/"; anything else is 404.
#
# `fs.plan` is that meaning, pure (what to answer, given what stat says);
# `fs.serve` asks stat and answers.
#
# Every def is prefixed `fs.` (a program's defs share one namespace).

# Media types (mime-types' defaultMimeMap, for what a site holds)
# --------------------------------------------------------------

def fs.last(xs: List<&2, String>) -> String:
  match xs:
    case Nil{}:
      ""
    case Con{x, Nil{}}:
      x
    case Con{x, t}:
      fs.last(t)

def fs.ext.of(ps: List<&2, String>) -> String:
  match ps:
    case Nil{}:
      ""
    case Con{x, Nil{}}:
      ""
    case Con{x, t}:
      fs.last(t)

# a name's extension: what follows its last "." ("" none), lower case
def fs.ext(+name: String) -> String:
  String.to_lower(fs.ext.of(X.tx.split.on(".", name)))

def fs.mimes() -> List<&2, W.wr.Two>:
  [W.wr.Two{"html", "text/html"}, W.wr.Two{"htm", "text/html"}, W.wr.Two{"css", "text/css"}, W.wr.Two{"js", "text/javascript"},
   W.wr.Two{"mjs", "text/javascript"}, W.wr.Two{"json", "application/json"}, W.wr.Two{"svg", "image/svg+xml"},
   W.wr.Two{"png", "image/png"}, W.wr.Two{"gif", "image/gif"}, W.wr.Two{"jpg", "image/jpeg"}, W.wr.Two{"jpeg", "image/jpeg"},
   W.wr.Two{"webp", "image/webp"}, W.wr.Two{"ico", "image/x-icon"}, W.wr.Two{"txt", "text/plain"}, W.wr.Two{"woff", "font/woff"},
   W.wr.Two{"woff2", "font/woff2"}, W.wr.Two{"wasm", "application/wasm"}, W.wr.Two{"xml", "application/xml"},
   W.wr.Two{"pdf", "application/pdf"}, W.wr.Two{"mp4", "video/mp4"}, W.wr.Two{"webm", "video/webm"}, W.wr.Two{"mp3", "audio/mpeg"}]

def fs.mime.go(ms: List<&2, W.wr.Two>, +e: String) -> String:
  match ms:
    case Nil{}:
      "application/octet-stream"
    case Con{W.wr.Two{+k, v}, t}:
      Bool.pick(String, String.eq(k, e), v, fs.mime.go(t, e))

# a file's media type, by its name
def fs.mime(+name: String) -> String:
  fs.mime.go(fs.mimes(), fs.ext(name))

# HTTP dates (RFC 7231's IMF-fixdate)
# ---------------------------------

def fs.nth(n: Nat, xs: List<&2, String>) -> String:
  match n xs:
    case x Nil{}:
      ""
    case 0n Con{h, t}:
      h
    case 1n+p Con{h, t}:
      fs.nth(p, t)

def fs.wday(+days: Nat) -> String:
  fs.nth(Nat.mod(days, 7n), ["Thu", "Fri", "Sat", "Sun", "Mon", "Tue", "Wed"])

def fs.month(m: Maybe<&2, Nat>) -> String:
  match m:
    case Some{n}:
      fs.nth(n, ["", "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"])
    case None{}:
      ""

def fs.date.ymd(+days: Nat, +ymd: String) -> String:
  fs.wday(days) ++ ", " ++ String.take(String.drop(ymd, 8n), 2n) ++ " " ++ fs.month(T.tm.num(String.take(String.drop(ymd, 5n), 2n)))
    ++ " " ++ String.take(ymd, 4n)

# seconds since 1970 as an HTTP date: "Sat, 14 Nov 2026 02:29:53 GMT"
def fs.date(+secs: Nat) -> String:
  fs.date.ymd(Nat.div(secs, 86400n), T.tm.ymd(Nat.div(secs, 86400n))) ++ " " ++ T.tm.clock(Nat.mod(secs, 86400n)) ++ " GMT"

# Ranges: "bytes=a-b", "bytes=a-", "bytes=-n" of a file of size n
# -----------------------------------------------------------------

type fs.Span is Data:
  fs.Span{from: Nat, to: Nat}

def fs.span.mk(a: Maybe<&2, Nat>, b: Maybe<&2, Nat>, +size: Nat) -> Maybe<&2, fs.Span>:
  match a b:
    case Some{+x} Some{+y}:
      Bool.pick(Maybe<&2, fs.Span>, Nat.is_le(x, y) && Nat.is_lt(x, size), Some{fs.Span{x, Nat.min(y, Nat.sub(size, 1n))}}, None{})
    case Some{+x} None{}:
      Bool.pick(Maybe<&2, fs.Span>, Nat.is_lt(x, size), Some{fs.Span{x, Nat.sub(size, 1n)}}, None{})
    case None{} Some{+n}:
      Bool.pick(Maybe<&2, fs.Span>, Nat.is_gt(n, 0n) && Nat.is_gt(size, 0n), Some{fs.Span{Nat.sub(size, Nat.min(n, size)), Nat.sub(size, 1n)}}, None{})
    case x y:
      None{}

def fs.span.two(p: X.tx.Two, +size: Nat) -> Maybe<&2, fs.Span>:
  match p:
    case X.tx.Two{+a, +b}:
      fs.span.mk(T.tm.num(a), T.tm.num(String.drop(b, 1n)), size)

def fs.span.of(m: Maybe<&2, String>, +size: Nat) -> Maybe<&2, fs.Span>:
  match m:
    case None{}:
      None{}
    case Some{+r}:
      Bool.pick(Maybe<&2, fs.Span>, String.contains(r, ","), None{}, fs.span.two(X.tx.break.on("-", r), size))

# the one range a Range header asks for, if it reads
def fs.span(+range: String, +size: Nat) -> Maybe<&2, fs.Span>:
  fs.span.of(X.tx.strip.prefix("bytes=", X.tx.strip(range)), size)

# The meaning
# -----------

def fs.text(+status: U32, body: String) -> W.wr.Resp:
  W.wr.Resp{status, [W.wr.H{"Content-Type", "text/plain"}], W.wr.Text{body}}

def fs.missing() -> W.wr.Resp:
  fs.text(404, "File not found")

def fs.file.span(m: Maybe<&2, fs.Span>, +path: String, +hs: List<&2, W.wr.H>, +size: Nat) -> W.wr.Resp:
  match m:
    case None{}:
      W.wr.Resp{200, hs, W.wr.File{path, 0, U32.from_nat(size)}}
    case Some{fs.Span{+a, +b}}:
      W.wr.Resp{206, List.append(&2, W.wr.H, hs, [W.wr.H{"Content-Range", "bytes " ++ Nat.show(a) ++ "-" ++ Nat.show(b) ++ "/" ++ Nat.show(size)}]),
        W.wr.File{path, U32.from_nat(a), U32.from_nat(Nat.sub(1n+b, a))}}

# A file: 304 when the request's If-Modified-Since is its time, else the
# file (or the range of it asked for)
def fs.file(+path: String, +name: String, st: S.fs.Stat, +req: W.wr.Req) -> W.wr.Resp:
  match st:
    case S.fs.Stat{k, +size, +secs, ns}:
      Bool.pick(W.wr.Resp, String.eq(W.wr.header(W.wr.req.headers(req), "if-modified-since"), fs.date(secs)),
        W.wr.Resp{304, [], W.wr.Text{""}},
        fs.file.span(Bool.pick(Maybe<&2, fs.Span>, W.wr.has.header(W.wr.req.headers(req), "range"), fs.span(W.wr.header(W.wr.req.headers(req), "range"), size), None{}),
          path, [W.wr.H{"Content-Type", fs.mime(name)}, W.wr.H{"Last-Modified", fs.date(secs)}, W.wr.H{"Accept-Ranges", "bytes"}], size))

def fs.hidden(ps: List<&2, String>) -> Bool:
  match ps:
    case Nil{}:
      False{}
    case Con{+p, t}:
      String.starts_with(p, ".") || fs.hidden(t)

def fs.slashed(ps: List<&2, String>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, Nil{}}:
      String.eq(p, "")
    case Con{p, t}:
      fs.slashed(t)

# The machine
# -----------

def fs.index.at(st: S.fs.Stat, +path: String, +req: W.wr.Req) -> W.wr.Resp:
  match st:
    case S.fs.Stat{+k, size, secs, ns}:
      Bool.pick(W.wr.Resp, U32.is_eq(k, 1), fs.file(path, path, S.fs.Stat{k, size, secs, ns}, req), fs.missing())

def fs.dir(slashed: Bool, +full: String, +req: W.wr.Req) -> IO(W.wr.Resp):
  match slashed:
    case True{}:
      do IO<W.wr.Resp>:
        st : S.fs.Stat <- S.fs.stat(full ++ "index.html")
        return fs.index.at(st, full ++ "index.html", req)
    case False{}:
      IO.pure(W.wr.Resp, W.wr.Resp{302, [W.wr.H{"Content-Type", "text/plain"}, W.wr.H{"Location", W.wr.req.raw(req) ++ "/"}], W.wr.Text{"Redirect"}})

def fs.at(st: S.fs.Stat, +full: String, +req: W.wr.Req) -> IO(W.wr.Resp):
  match st:
    case S.fs.Stat{+k, size, secs, ns}:
      Bool.pick(IO(W.wr.Resp), U32.is_eq(k, 1), IO.pure(W.wr.Resp, fs.file(full, full, S.fs.Stat{k, size, secs, ns}, req)),
        Bool.pick(IO(W.wr.Resp), U32.is_eq(k, 2), fs.dir(fs.slashed(W.wr.req.path(req)), full, req), IO.pure(W.wr.Resp, fs.missing())))

def fs.look(+full: String, +req: W.wr.Req) -> IO(W.wr.Resp):
  do IO<W.wr.Resp>:
    st : S.fs.Stat <- S.fs.stat(full)
    fs.at(st, full, req)

def fs.get(ok: Bool, hidden: Bool, +root: String, +req: W.wr.Req) -> IO(W.wr.Resp):
  match ok hidden:
    case False{} x:
      IO.pure(W.wr.Resp, fs.text(405, "Only GET or HEAD is supported"))
    case True{} True{}:
      IO.pure(W.wr.Resp, fs.text(403, "Forbidden"))
    case True{} False{}:
      fs.look(root ++ "/" ++ String.join(W.wr.req.path(req), "/"), req)

def fs.site(none: Bool, +root: String, +req: W.wr.Req) -> IO(W.wr.Resp):
  match none:
    case True{}:
      IO.pure(W.wr.Resp, W.wr.Resp{404, [], W.wr.Text{"no site here"}})
    case False{}:
      fs.get(String.eq(W.wr.req.method(req), "GET") || String.eq(W.wr.req.method(req), "HEAD"), fs.hidden(W.wr.req.path(req)), root, req)

# A request to the site under root ("": no site)
def fs.serve(+root: String, +req: W.wr.Req) -> IO(W.wr.Resp):
  fs.site(String.eq(root, ""), root, req)
