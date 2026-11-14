import Base
import ../Json.bend as J

# Reads each file named (aeson's output, as the Haskell backend sent it),
# writes it back with js.show, and says whether the text is the same.
#
#   bend probe/Aeson.bend -o aeson && ./aeson FILE...

def pa.diff(a: String, b: String, +i: Nat) -> Nat:
  match a b:
    case SCon{Chr{+x}, at} SCon{Chr{+y}, bt}:
      Bool.pick(Nat, U32.is_eq(x, y), pa.diff(at, bt, 1n+i), i)
    case x y:
      i

def pa.same(+path: String, +text: String, +back: String) -> String:
  Bool.pick(String, String.eq(text, back), "same " ++ path ++ " (" ++ Nat.show(String.length(text)) ++ " chars)",
    "DIFF " ++ path ++ " at " ++ Nat.show(pa.diff(text, back, 0n)) ++ ": " ++ String.take(String.drop(back, Nat.sub(pa.diff(text, back, 0n), 20n)), 60n))

def pa.verdict(+path: String, +text: String, m: Maybe<&2, J.js.Json>) -> String:
  match m:
    case None{}:
      "UNREAD " ++ path
    case Some{j}:
      pa.same(path, text, J.js.show(j))

def pa.check(+path: String, +text: String) -> String:
  pa.verdict(path, text, J.js.parse(text))

def pa.got(+path: String, r: File & Result<&1, &1, U32 & String, String>) -> IO(Unit):
  match r:
    case (f, Fail{e}):
      do IO<Unit>:
        File.close(f)
        IO.print("UNREAD " ++ path)
    case (f, Done{+t}):
      do IO<Unit>:
        File.close(f)
        IO.print(pa.check(path, t))

def pa.sized(+path: String, r: File & Result<&1, &1, U32 & String, U32>) -> IO(Unit):
  match r:
    case (f, Fail{e}):
      do IO<Unit>:
        File.close(f)
        IO.print("UNREAD " ++ path)
    case (f, Done{+n}):
      do IO<Unit>:
        r2 : File & Result<&1, &1, U32 & String, String> <- File.read(f, (n + 16 : U32))
        pa.got(path, r2)

def pa.opened(+path: String, r: Result<&1, &1, U32 & String, File>) -> IO(Unit):
  match r:
    case Fail{e}:
      IO.print("UNREAD " ++ path)
    case Done{f}:
      do IO<Unit>:
        r2 : File & Result<&1, &1, U32 & String, U32> <- File.size(f)
        pa.sized(path, r2)

def pa.one(+path: String) -> IO(Unit):
  do IO<Unit>:
    r : Result<&1, &1, U32 & String, File> <- File.open(path, "r")
    pa.opened(path, r)

def pa.all(ps: List<String>) -> IO(Unit):
  match ps:
    case Nil{}:
      IO.pure(Unit, Unit{})
    case Con{p, t}:
      do IO<Unit>:
        pa.one(p)
        pa.all(t)

def pa.args(as: List<String>) -> IO(Unit):
  match as:
    case Nil{}:
      IO.pure(Unit, Unit{})
    case Con{prog, ps}:
      pa.all(ps)

def main() -> IO(Unit):
  do IO<Unit>:
    as : List<String> <- IO.args()
    pa.args(as)
