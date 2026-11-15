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
# a directory named with its "/" is its index.html (or .htm), or else its
# listing (defaultListing's HTML, below); one named without it is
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

# A directory's listing (wai-app-static's defaultListing)
# ------------------------------------------------------
#
# What it means: a directory with no index is shown as an HTML table of what
# it holds but hidden names: its folders, then its files, each by name
# (folders first, ".." the first of them below the top), each file with its
# time ("%d-%b-%Y %X", UTC) and size (B, KB, MB, GB, each step past 1024, in
# whole units with commas), rows alternating; the same bytes as
# defaultListing's.

type fs.Ent is Data:
  fs.Dir{name: String}
  fs.Doc{name: String, size: Nat, secs: Nat}

# blaze-html's escaping (in text and in attributes)
def fs.esc(s: String) -> String:
  match s:
    case SNil{}:
      ""
    case SCon{Chr{+c}, t}:
      Bool.pick(String, U32.is_eq(c, 38), "&amp;", Bool.pick(String, U32.is_eq(c, 60), "&lt;", Bool.pick(String, U32.is_eq(c, 62), "&gt;",
        Bool.pick(String, U32.is_eq(c, 34), "&quot;", Bool.pick(String, U32.is_eq(c, 39), "&#39;", SCon{Chr{c}, ""}))))) ++ fs.esc(t)

# digits (least significant first) with a comma before each three that more follow
def fs.commas.go(s: String) -> String:
  match s:
    case SCon{a, SCon{b, SCon{c, SCon{d, e}}}}:
      SCon{a, SCon{b, SCon{c, SCon{Chr{44}, fs.commas.go(SCon{d, e})}}}}
    case x:
      x

def fs.commas(+n: Nat, +unit: String) -> String:
  String.reverse(fs.commas.go(String.reverse(Nat.show(n)))) ++ " " ++ unit

def fs.size(+n: Nat) -> String:
  Bool.pick(String, Nat.is_le(n, 1024n), fs.commas(n, "B"),
  Bool.pick(String, Nat.is_le(Nat.div(n, 1024n), 1024n), fs.commas(Nat.div(n, 1024n), "KB"),
  Bool.pick(String, Nat.is_le(Nat.div(n, 1048576n), 1024n), fs.commas(Nat.div(n, 1048576n), "MB"), fs.commas(Nat.div(n, 1073741824n), "GB"))))

# "14-Nov-2026 02:29:54"
def fs.stamp.ymd(+ymd: String, +secs: Nat) -> String:
  String.take(String.drop(ymd, 8n), 2n) ++ "-" ++ fs.month(T.tm.num(String.take(String.drop(ymd, 5n), 2n))) ++ "-" ++ String.take(ymd, 4n)
    ++ " " ++ T.tm.clock(Nat.mod(secs, 86400n))

def fs.stamp(+secs: Nat) -> String:
  fs.stamp.ymd(T.tm.ymd(Nat.div(secs, 86400n)), secs)

def fs.ent.name(e: fs.Ent) -> String:
  match e:
    case fs.Dir{n}:
      n
    case fs.Doc{n, s, t}:
      n

def fs.ent.le(a: fs.Ent, b: fs.Ent) -> Bool:
  match a b:
    case fs.Dir{x} fs.Dir{y}:
      String.is_le(x, y)
    case fs.Doc{x, s, t} fs.Doc{y, s2, t2}:
      String.is_le(x, y)
    case fs.Dir{x} fs.Doc{y, s, t}:
      True{}
    case fs.Doc{x, s, t} fs.Dir{y}:
      False{}

def fs.show.name(+n: String) -> String:
  Bool.pick(String, String.is_empty(n), "root", n)

def fs.ups(n: Nat) -> String:
  match n:
    case 0n:
      ""
    case 1n+p:
      "../" ++ fs.ups(p)

# the heading: "root", then each piece, each but the last a link up to it
def fs.heading(+slash: Bool, ps: List<&2, String>) -> String:
  match ps:
    case Nil{}:
      "/"
    case Con{+x, Nil{}}:
      fs.esc(fs.show.name(x))
    case Con{+x, +t}:
      "<a href=\"" ++ fs.esc(Bool.pick(String, Nat.is_eq(Nat.sub(List.length(&2, String, t), Bool.pick(Nat, slash, 0n, 1n)), 0n), ".",
          fs.ups(Nat.sub(List.length(&2, String, t), Bool.pick(Nat, slash, 0n, 1n))))) ++ "\">" ++ fs.esc(fs.show.name(x)) ++ "</a> / " ++ fs.heading(slash, t)

# a row's link: the name, under the current directory when the path has no "/" at its end
def fs.href(rev: List<&2, String>, +name: String) -> String:
  match rev:
    case Nil{}:
      name
    case Con{+cur, t}:
      Bool.pick(String, String.is_empty(cur), name, cur ++ "/" ++ name)

def fs.row(e: fs.Ent, +alt: Bool, +rev: List<&2, String>, +folder: String) -> String:
  match e:
    case fs.Dir{+n}:
      Bool.pick(String, alt, "<tr class=\"alt\">", "<tr>") ++ "<td class=\"first\"><img src=\"" ++ fs.esc(folder) ++ "\" alt=\"Folder\"></td><td><a href=\""
        ++ fs.esc(fs.href(rev, Bool.pick(String, String.is_empty(n), "..", n))) ++ "\">" ++ fs.esc(Bool.pick(String, String.is_empty(n), "..", n))
        ++ "</a></td><td class=\"date\"></td><td class=\"size\"></td></tr>"
    case fs.Doc{+n, +size, +secs}:
      Bool.pick(String, alt, "<tr class=\"alt\">", "<tr>") ++ "<td class=\"first\"></td><td><a href=\"" ++ fs.esc(fs.href(rev, n)) ++ "\">" ++ fs.esc(n)
        ++ "</a></td><td class=\"date\">" ++ fs.stamp(secs) ++ "</td><td class=\"size\">" ++ fs.size(size) ++ "</td></tr>"

def fs.rows(es: List<&2, fs.Ent>, +alt: Bool, +rev: List<&2, String>, +folder: String) -> String:
  match es:
    case Nil{}:
      ""
    case Con{e, t}:
      fs.row(e, alt, rev, folder) ++ fs.rows(t, Bool.not(alt), rev, folder)

def fs.style() -> String:
  String.join(["table { margin: 0 auto; width: 760px; border-collapse: collapse; font-family: 'sans-serif'; }",
    "table, th, td { border: 1px solid #353948; }",
    "td.size { text-align: right; font-size: 0.7em; width: 50px }",
    "td.date { text-align: right; font-size: 0.7em; width: 130px }",
    "td { padding-right: 1em; padding-left: 1em; }",
    "th.first { background-color: white; width: 24px }",
    "td.first { padding-right: 0; padding-left: 0; text-align: center }",
    "tr { background-color: white; }",
    "tr.alt { background-color: #A3B5BA}",
    "th { background-color: #3C4569; color: white; font-size: 1.125em; }",
    "h1 { width: 760px; margin: 1em auto; font-size: 1em; font-family: sans-serif }",
    "img { width: 20px }",
    "a { text-decoration: none }", ""], "\n")

def fs.top(ps: List<&2, String>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, Nil{}}:
      String.is_empty(p)
    case x:
      False{}

def fs.nonempty(ps: List<&2, String>) -> List<&2, String>:
  List.filter(~String, ~(s => Bool.not(String.is_empty(s))), ps)

# The listing of a directory at the path's pieces, of what it holds
def fs.listing(+ps: List<&2, String>, +es: List<&2, fs.Ent>) -> String:
  "<html><head><title>" ++ fs.esc(Bool.pick(String, String.is_empty(String.join(ps, "/")), "root folder", String.join(ps, "/"))) ++ "</title><style>" ++ fs.style()
    ++ "</style></head><body><h1>" ++ fs.heading(fs.slashed(ps), "" <> fs.nonempty(ps)) ++ "</h1><table><thead><th class=\"first\"><img src=\""
    ++ fs.esc(fs.ups(Nat.sub(List.length(&2, String, ps), 1n)) ++ ".hidden/haskell.png") ++ "\"></th><th>Name</th><th>Modified</th><th>Size</th></thead><tbody>"
    ++ fs.rows(List.sort(~fs.Ent, ~(a => b => fs.ent.le(a, b)), Bool.pick(List<&2, fs.Ent>, fs.top(ps), es, fs.Dir{""} <> es)), False{}, List.reverse(&2, String, ps),
         fs.ups(Nat.sub(List.length(&2, String, ps), 1n)) ++ ".hidden/folder.png")
    ++ "</tbody></table></body></html>"

def fs.ent.of(+n: String, st: S.fs.Stat) -> List<&2, fs.Ent>:
  match st:
    case S.fs.Stat{+k, +size, +secs, ns}:
      Bool.pick(List<&2, fs.Ent>, U32.is_eq(k, 1), [fs.Doc{n, size, secs}], Bool.pick(List<&2, fs.Ent>, U32.is_eq(k, 2), [fs.Dir{n}], []))

def fs.ents.at(hidden: Bool, +dir: String, +n: String, rest: Unit -> IO(List<&2, fs.Ent>)) -> IO(List<&2, fs.Ent>):
  match hidden:
    case True{}:
      rest(Unit{})
    case False{}:
      IO.bind(S.fs.Stat, List<&2, fs.Ent>, S.fs.stat(dir ++ n),
        st => IO.bind(List<&2, fs.Ent>, List<&2, fs.Ent>, rest(Unit{}), es => IO.pure(List<&2, fs.Ent>, List.append(&2, fs.Ent, fs.ent.of(n, st), es))))

def fs.ents(+dir: String, ns: List<&2, String>) -> IO(List<&2, fs.Ent>):
  match ns:
    case Nil{}:
      IO.pure(List<&2, fs.Ent>, [])
    case Con{+n, t}:
      fs.ents.at(String.starts_with(n, "."), dir, n, u => fs.ents(dir, t))

def fs.listed(+ps: List<&2, String>, es: List<&2, fs.Ent>) -> W.wr.Resp:
  W.wr.Resp{200, [W.wr.H{"Content-Type", "text/html; charset=utf-8"}], W.wr.Text{fs.listing(ps, es)}}

def fs.ls.got(+dir: String, +ps: List<&2, String>, r: Result<&1, &1, U32 & String, List<&2, String>>) -> IO(W.wr.Resp):
  match r:
    case Fail{e}:
      IO.pure(W.wr.Resp, fs.missing())
    case Done{ns}:
      IO.bind(List<&2, fs.Ent>, W.wr.Resp, fs.ents(dir, ns), es => IO.pure(W.wr.Resp, fs.listed(ps, es)))

# a directory (its path ends in "/") listed
def fs.list(+dir: String, +req: W.wr.Req) -> IO(W.wr.Resp):
  do IO<W.wr.Resp>:
    r : Result<&1, &1, U32 & String, List<&2, String>> <- S.fs.ls.raw(dir)
    fs.ls.got(dir, W.wr.req.path(req), r)

# The machine
# -----------

def fs.index.pick(file: Bool, +path: String, st: S.fs.Stat, +req: W.wr.Req, other: Unit -> IO(W.wr.Resp)) -> IO(W.wr.Resp):
  match file:
    case True{}:
      IO.pure(W.wr.Resp, fs.file(path, path, st, req))
    case False{}:
      other(Unit{})

def fs.index.or(st: S.fs.Stat, +path: String, +req: W.wr.Req, other: Unit -> IO(W.wr.Resp)) -> IO(W.wr.Resp):
  match st:
    case S.fs.Stat{+k, size, secs, ns}:
      fs.index.pick(U32.is_eq(k, 1), path, S.fs.Stat{k, size, secs, ns}, req, other)

# a directory's index (a file by that name in it), else other
def fs.index(+full: String, +name: String, +req: W.wr.Req, other: Unit -> IO(W.wr.Resp)) -> IO(W.wr.Resp):
  do IO<W.wr.Resp>:
    st : S.fs.Stat <- S.fs.stat(full ++ name)
    fs.index.or(st, full ++ name, req, other)

# a directory named with its "/": its index.html or index.htm, else its
# listing; named without: a 302 to the path with "/"
def fs.dir(slashed: Bool, +full: String, +req: W.wr.Req) -> IO(W.wr.Resp):
  match slashed:
    case True{}:
      fs.index(full, "index.html", req, u => fs.index(full, "index.htm", req, v => fs.list(full, req)))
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
