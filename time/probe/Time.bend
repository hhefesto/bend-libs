import Base
import ../Time.bend as T

def pt.back(+d: Nat, m: Maybe<&2, Nat>) -> Bool:
  match m:
    case Some{ns}:
      Nat.is_eq(ns, Nat.mul(Nat.mul(d, 86400n), 1000n))
    case None{}:
      False{}

def pt.round(+d: Nat) -> Bool:
  pt.back(d, T.tm.iso.read(T.tm.ymd(d) ++ "T00:00:00Z"))

def pt.all(+n: Nat) -> Bool:
  match n:
    case 0n:
      pt.round(0n)
    case 1n+p:
      pt.round(1n+p) && pt.all(p)

def pt.iso.got(+s: String, m: Maybe<&2, Nat>) -> Bool:
  match m:
    case Some{ns}:
      String.eq(T.tm.iso(ns), s)
    case None{}:
      False{}

def pt.iso(+s: String) -> Bool:
  pt.iso.got(s, T.tm.iso.read(s))

def main() -> IO(Unit):
  IO.print(Bool.pick(String, pt.all(47482n) && (pt.iso("2026-10-21T19:13:16.619Z")
    && (pt.iso("2026-11-14T02:13:31Z") && (String.eq(T.tm.ymd(20770n), "2026-11-13")
    && String.eq(T.tm.iso.ns(1794622980n, 506142472n), "2026-11-14T02:23:00.506142472Z")))), "time ok", "time WRONG"))
