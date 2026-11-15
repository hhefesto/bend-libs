import Base

# Stat: what a path is, by stat(2) (effs/files.c): Base has no such call.
#
# Every def is prefixed `fs.` (a program's defs share one namespace).

def fs.stat.raw(path: String) -> IO(U32 & (Nat & (Nat & Nat))):
  import "./effs/files.c"

# what is at a path: its kind (0 nothing, 1 a file, 2 a directory, 3 other),
# size, and when it last changed (seconds since 1970, nanoseconds after)
type fs.Stat is Data:
  fs.Stat{kind: U32, size: Nat, secs: Nat, ns: Nat}

def fs.stat.of(r: U32 & (Nat & (Nat & Nat))) -> fs.Stat:
  match r:
    case (k, (n, (s, ns))):
      fs.Stat{k, n, s, ns}

def fs.stat(path: String) -> IO(fs.Stat):
  do IO<fs.Stat>:
    r : U32 & (Nat & (Nat & Nat)) <- fs.stat.raw(path)
    return fs.stat.of(r)

# the names in a directory, but "." and "..", bytewise sorted
def fs.ls.raw(path: String) -> IO(Result<&1, &1, U32 & String, List<&2, String>>):
  import "./effs/files.c"
