import Base
import ./Json.bend as J

# Codec: typed JSON, aeson's ToJSON and FromJSON as the Haskell backend's
# generic instances have them, as functions of a shape.
#
# A shape describes a type: `js.Val(s)` is the type it describes (as
# servant's and aeson's type classes are functions of a type, here the type
# is a function of a value). `js.to(s, v)` is v's JSON, `js.from(s, j)` reads
# a value of the type back. A record is its fields, each a name and a shape,
# in the order aeson writes them (by name); `Maybe` is null or the value
# (missing reads as None); a pair is a two-element array; a sum of two
# constructors is aeson's tagged object, {"contents": .., "tag": name}.
#
# Every def is prefixed `js.` (a program's defs share one namespace).

# two values, a Data pair (Bend's `&` pairs are Types)
type js.P<-A: Data, -B: Data> is Data:
  js.P{a: A, b: B}

type js.Sh is Data:
  js.SBool{}
  js.SNat{}
  js.SNum{}
  js.SText{}
  js.SAny{}
  js.SList{t: js.Sh}
  js.SMaybe{t: js.Sh}
  js.SPair{a: js.Sh, b: js.Sh}
  js.SField{k: String, t: js.Sh, rest: js.Sh}
  js.SEnd{}
  js.SSum{c1: String, a: js.Sh, c2: String, b: js.Sh}

# The type a shape describes
def js.Val(s: js.Sh) -> Data:
  match s:
    case js.SBool{}:
      Bool
    case js.SNat{}:
      Nat
    case js.SNum{}:
      J.js.Num
    case js.SText{}:
      String
    case js.SAny{}:
      J.js.Json
    case js.SList{t}:
      List<&2, js.Val(t)>
    case js.SMaybe{t}:
      Maybe<&2, js.Val(t)>
    case js.SPair{a, b}:
      js.P<js.Val(a), js.Val(b)>
    case js.SField{k, t, r}:
      js.P<js.Val(t), js.Val(r)>
    case js.SEnd{}:
      Unit
    case js.SSum{c1, a, c2, b}:
      Either<&2, &2, js.Val(a), js.Val(b)>

# a field before the object of the rest
def js.field(+k: String, v: J.js.Json, o: J.js.Json) -> J.js.Json:
  match o:
    case J.js.Obj{ks, vs}:
      J.js.Obj{k <> ks, v <> vs}
    case x:
      J.js.Obj{[k], [v]}

# a value before the array of the rest
def js.cons(x: J.js.Json, a: J.js.Json) -> J.js.Json:
  match a:
    case J.js.Arr{xs}:
      J.js.Arr{x <> xs}
    case y:
      J.js.Arr{[x]}

# A value's JSON
def js.to(+s: js.Sh, v: js.Val(s)) -> J.js.Json:
  match s v:
    case js.SBool{} b:
      J.js.Bool{b}
    case js.SNat{} n:
      J.js.nat(n)
    case js.SNum{} n:
      J.js.Number{n}
    case js.SText{} t:
      J.js.Str{t}
    case js.SAny{} j:
      j
    case js.SList{+t} Nil{}:
      J.js.Arr{[]}
    case js.SList{+t} Con{x, xs}:
      js.cons(js.to(t, x), js.to(js.SList{t}, xs))
    case js.SMaybe{+t} None{}:
      J.js.Null{}
    case js.SMaybe{+t} Some{x}:
      js.to(t, x)
    case js.SPair{+a, +b} js.P{x, y}:
      J.js.Arr{[js.to(a, x), js.to(b, y)]}
    case js.SField{+k, +t, +r} js.P{x, y}:
      js.field(k, js.to(t, x), js.to(r, y))
    case js.SEnd{} u:
      J.js.Obj{[], []}
    case js.SSum{+c1, +a, +c2, +b} Inl{x}:
      J.js.Obj{["contents", "tag"], [js.to(a, x), J.js.Str{c1}]}
    case js.SSum{+c1, +a, +c2, +b} Inr{y}:
      J.js.Obj{["contents", "tag"], [js.to(b, y), J.js.Str{c2}]}

# Reading
# -------

def js.get.m(m: Maybe<&2, J.js.Json>, +k: String) -> Maybe<&2, J.js.Json>:
  match m:
    case Some{j}:
      J.js.get(j, k)
    case None{}:
      None{}

def js.from.cons(-A: Data, x: Maybe<&2, A>, xs: Maybe<&2, List<&2, A>>) -> Maybe<&2, List<&2, A>>:
  match x xs:
    case Some{y} Some{ys}:
      Some{y <> ys}
    case a b:
      None{}

def js.from.pair(-A: Data, -B: Data, x: Maybe<&2, A>, y: Maybe<&2, B>) -> Maybe<&2, js.P<A, B>>:
  match x y:
    case Some{a} Some{b}:
      Some{js.P{a, b}}
    case a b:
      None{}

def js.from.some(-A: Data, x: Maybe<&2, A>) -> Maybe<&2, Maybe<&2, A>>:
  match x:
    case Some{a}:
      Some{Some{a}}
    case None{}:
      None{}

def js.from.inl(-A: Data, -B: Data, x: Maybe<&2, A>) -> Maybe<&2, Either<&2, &2, A, B>>:
  match x:
    case Some{a}:
      Some{Inl{a}}
    case None{}:
      None{}

def js.from.inr(-A: Data, -B: Data, x: Maybe<&2, B>) -> Maybe<&2, Either<&2, &2, A, B>>:
  match x:
    case Some{b}:
      Some{Inr{b}}
    case None{}:
      None{}

def js.from.sum(one: Bool, two: Bool, -A: Data, -B: Data, x: Maybe<&2, A>, y: Maybe<&2, B>) -> Maybe<&2, Either<&2, &2, A, B>>:
  match one two:
    case True{} _:
      js.from.inl(A, B, x)
    case False{} True{}:
      js.from.inr(A, B, y)
    case False{} False{}:
      None{}

def js.tag(m: Maybe<&2, J.js.Json>) -> String:
  match m:
    case Some{J.js.Str{s}}:
      s
    case x:
      ""

# A value read back from JSON that may be missing (an object's field)
def js.from(+s: js.Sh, +m: Maybe<&2, J.js.Json>) -> Maybe<&2, js.Val(s)>:
  match s m:
    case js.SBool{} Some{J.js.Bool{b}}:
      Some{b}
    case js.SNat{} Some{J.js.Number{n}}:
      J.js.n.whole(n)
    case js.SNum{} Some{J.js.Number{n}}:
      Some{n}
    case js.SText{} Some{J.js.Str{t}}:
      Some{t}
    case js.SAny{} Some{j}:
      Some{j}
    case js.SList{+t} Some{J.js.Arr{Nil{}}}:
      Some{[]}
    case js.SList{+t} Some{J.js.Arr{Con{x, xs}}}:
      js.from.cons(js.Val(t), js.from(t, Some{x}), js.from(js.SList{t}, Some{J.js.Arr{xs}}))
    case js.SMaybe{+t} None{}:
      Some{None{}}
    case js.SMaybe{+t} Some{J.js.Null{}}:
      Some{None{}}
    case js.SMaybe{+t} Some{j}:
      js.from.some(js.Val(t), js.from(t, Some{j}))
    case js.SPair{+a, +b} Some{J.js.Arr{Con{x, Con{y, Nil{}}}}}:
      js.from.pair(js.Val(a), js.Val(b), js.from(a, Some{x}), js.from(b, Some{y}))
    case js.SField{+k, +t, +r} o:
      js.from.pair(js.Val(t), js.Val(r), js.from(t, js.get.m(o, k)), js.from(r, o))
    case js.SEnd{} Some{J.js.Obj{ks, vs}}:
      Some{Unit{}}
    case js.SSum{+c1, +a, +c2, +b} o:
      js.from.sum(String.eq(js.tag(js.get.m(o, "tag")), c1), String.eq(js.tag(js.get.m(o, "tag")), c2),
        js.Val(a), js.Val(b), js.from(a, js.get.m(o, "contents")), js.from(b, js.get.m(o, "contents")))
    case x y:
      None{}

# text read as a value of a shape
def js.decode(+s: js.Sh, t: String) -> Maybe<&2, js.Val(s)>:
  js.from(s, J.js.parse(t))

def js.encode(+s: js.Sh, v: js.Val(s)) -> String:
  J.js.show(js.to(s, v))
