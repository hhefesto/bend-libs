import Base

# Writes Pi.bend: Blowfish's initial P-array and S-boxes, which are the hex
# digits of pi's fraction (8336 of them, 1042 words), computed here by
# Machin's formula, pi = 16 atan(1/5) - 4 atan(1/239), on fixed-point
# numbers of 2100 16-bit limbs (most significant first, the first one the
# integer part).
#
#   bend probe/PiGen.bend > Pi.bend

def pg.w() -> Nat:
  2101n

def pg.zero(n: Nat) -> List<&2, Nat>:
  match n:
    case 0n:
      []
    case 1n+p:
      0n <> pg.zero(p)

# k / x as a fixed-point number: the first limb k, then zeros, divided by x
def pg.unit(+k: Nat) -> List<&2, Nat>:
  k <> pg.zero(Nat.sub(pg.w(), 1n))

type pg.D is Data:
  pg.D{q: List<&2, Nat>, r: Nat}

def pg.d.cons(+x: Nat, d: pg.D) -> pg.D:
  match d:
    case pg.D{q, r}:
      pg.D{x <> q, r}

# a divided by a small d (most significant limb first)
def pg.div.go(a: List<&2, Nat>, +d: Nat, +r: Nat) -> List<&2, Nat>:
  match a:
    case Nil{}:
      []
    case Con{+x, t}:
      Nat.div(Nat.add(Nat.mul(r, 65536n), x), d) <> pg.div.go(t, d, Nat.mod(Nat.add(Nat.mul(r, 65536n), x), d))

def pg.div(a: List<&2, Nat>, +d: Nat) -> List<&2, Nat>:
  pg.div.go(a, d, 0n)

type pg.C is Data:
  pg.C{c: Nat, xs: List<&2, Nat>}

def pg.c.top(+x: Nat, +y: Nat, r: pg.C) -> pg.C:
  match r:
    case pg.C{+c, xs}:
      pg.C{Nat.div(Nat.add(Nat.add(x, y), c), 65536n), Nat.mod(Nat.add(Nat.add(x, y), c), 65536n) <> xs}

def pg.add.go(a: List<&2, Nat>, b: List<&2, Nat>) -> pg.C:
  match a b:
    case Con{+x, at} Con{+y, bt}:
      pg.c.top(x, y, pg.add.go(at, bt))
    case x y:
      pg.C{0n, []}

def pg.xs(r: pg.C) -> List<&2, Nat>:
  match r:
    case pg.C{c, xs}:
      xs

def pg.add(a: List<&2, Nat>, b: List<&2, Nat>) -> List<&2, Nat>:
  pg.xs(pg.add.go(a, b))

# a - b, a >= b: as a + (2^(16w) - b) dropping the carry: the complement
def pg.not.go(b: List<&2, Nat>) -> List<&2, Nat>:
  match b:
    case Nil{}:
      []
    case Con{+x, t}:
      Nat.sub(65535n, x) <> pg.not.go(t)

def pg.one() -> List<&2, Nat>:
  List.append(&2, Nat, pg.zero(Nat.sub(pg.w(), 1n)), [1n])

def pg.sub(a: List<&2, Nat>, b: List<&2, Nat>) -> List<&2, Nat>:
  pg.add(a, pg.add(pg.not.go(b), pg.one()))

def pg.small(a: List<&2, Nat>) -> Bool:
  match a:
    case Nil{}:
      True{}
    case Con{+x, t}:
      Nat.is_eq(x, 0n) && pg.small(t)

def pg.if(-A: Data, b: Bool, t: Unit -> A, e: Unit -> A) -> A:
  match b:
    case True{}:
      t(Unit{})
    case False{}:
      e(Unit{})

def pg.term.at(even: Bool, s: List<&2, Nat>, d: List<&2, Nat>) -> List<&2, Nat>:
  match even:
    case True{}:
      pg.add(s, d)
    case False{}:
      pg.sub(s, d)

# atan(1/x) = sum over k of (-1)^k / ((2k+1) x^(2k+1)): t the power term,
# s the sum so far (fuel: the most terms)
def pg.atan.go(fuel: Nat, +x2: Nat, +t: List<&2, Nat>, +k: Nat, +s: List<&2, Nat>) -> List<&2, Nat>:
  match fuel:
    case 0n:
      s
    case 1n+f:
      pg.if(List<&2, Nat>, pg.small(t), u => s,
        u => pg.atan.go(f, x2, pg.div(t, x2), 1n+k, pg.term.at(Nat.is_eq(Nat.mod(k, 2n), 0n), s, pg.div(t, Nat.add(Nat.mul(2n, k), 1n)))))

# m * atan(1/x)
def pg.atan(+m: Nat, +x: Nat) -> List<&2, Nat>:
  pg.atan.go(20000n, Nat.mul(x, x), pg.div(pg.unit(m), x), 0n, pg.zero(pg.w()))

def pg.pi() -> List<&2, Nat>:
  pg.sub(pg.atan(16n, 5n), pg.atan(4n, 239n))

def pg.hex.d(+d: Nat) -> String:
  SCon{Chr{Bool.pick(U32, Nat.is_lt(d, 10n), (U32.from_nat(d) + 48 : U32), (U32.from_nat(d) + 87 : U32))}, ""}

def pg.hex4(+x: Nat) -> String:
  pg.hex.d(Nat.div(x, 4096n)) ++ pg.hex.d(Nat.mod(Nat.div(x, 256n), 16n)) ++ pg.hex.d(Nat.mod(Nat.div(x, 16n), 16n)) ++ pg.hex.d(Nat.mod(x, 16n))

# the fraction's limbs, two a word, as a number (Bend has no hex literals)
def pg.words(n: Nat, ls: List<&2, Nat>) -> List<&2, String>:
  match n ls:
    case 0n x:
      []
    case 1n+p Con{+a, Con{+b, t}}:
      Nat.show(Nat.add(Nat.mul(a, 65536n), b)) <> pg.words(p, t)
    case 1n+p x:
      []

def pg.drop1(ls: List<&2, Nat>) -> List<&2, Nat>:
  match ls:
    case Con{h, t}:
      t
    case Nil{}:
      []

def pg.lines(ws: List<&2, String>) -> String:
  match ws:
    case Nil{}:
      ""
    case Con{w, Nil{}}:
      w
    case Con{w, t}:
      w ++ ", " ++ pg.lines(t)

def main() -> IO(Unit):
  do IO<Unit>:
    IO.print("import Base\n\n# Blowfish's initial P-array (18 words) and S-boxes (4 times 256): the\n# digits of pi's fraction, 1042 words of them, in hex 243f6a88 85a308d3 ... (written by\n# probe/PiGen.bend, Machin's formula on 2100-limb numbers).\n#\n# Every def is prefixed `bc.` (a program's defs share one namespace).\n\ndef bc.pi() -> List<&2, U32>:\n  [" ++ pg.lines(pg.words(1042n, pg.drop1(pg.pi()))) ++ "]")
