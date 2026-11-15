# The proofs of PROPOSED.bend. Nothing here is trusted: `bend PROOF.bend`
# checks every def, `--verdict` rechecks them with BendTT's kernel.

import Base
import ../wire/Wire.bend as W
import ./Route.bend as R
import ./PROPOSED.bend as Proposed

# A request read by Nothing then by a: what a reads, as a's own.
law id_left.res:
  for a: R.rt.Api
  for s: R.rt.Server(a)
  for r: R.rt.Res<R.rt.In(a)>
  {R.rt.fin(R.rt.Alt{R.rt.Nothing{}, a}, (Unit{}, s), R.rt.alt.second(Empty, R.rt.In(a), R.rt.NotFound{}, r)) == R.rt.fin(a, s, r) : IO(W.wr.Resp)}

def id_left.res(a, s, r):
  match r:
    case R.rt.Hit{v}:
      {==}
    case R.rt.Bad{m}:
      {==}
    case R.rt.No{w}:
      {==}

def Proposed.alt_id_left(a, s, req):
  id_left.res(a, s, R.rt.go(a, req, W.wr.req.path(req)))

def Proposed.text_round(v):
  {==}

# Nothing on the right: a's answer, or its miss (no miss tells less than
# NotFound, Nothing's)
law id_right.res:
  for +a: R.rt.Api
  for s: R.rt.Server(a)
  for r: R.rt.Res<R.rt.In(a)>
  {R.rt.fin(R.rt.Alt{a, R.rt.Nothing{}}, (s, Unit{}), R.rt.alt(R.rt.In(a), Empty, r, u => R.rt.No{R.rt.NotFound{}})) == R.rt.fin(a, s, r) : IO(W.wr.Resp)}

def id_right.res(a, s, r):
  match r:
    case R.rt.Hit{v}:
      {==}
    case R.rt.Bad{m}:
      {==}
    case R.rt.No{w}:
      match w:
        case R.rt.NotFound{}:
          {==}
        case R.rt.NotAllowed{}:
          {==}
        case R.rt.Unsupported{}:
          {==}
        case R.rt.Unread{m}:
          {==}

def Proposed.alt_id_right(a, s, req):
  id_right.res(a, s, R.rt.go(a, req, W.wr.req.path(req)))

# The order of misses is a total one with ties kept left: its max is
# associative (each of the 64 cases computed).
law max_assoc:
  for x: R.rt.Why
  for y: R.rt.Why
  for z: R.rt.Why
  {R.rt.why.max(R.rt.why.max(x, y), z) == R.rt.why.max(x, R.rt.why.max(y, z)) : R.rt.Why}

def max_assoc(x, y, z):
  match x y z:
    case R.rt.NotFound{} R.rt.NotFound{} R.rt.NotFound{}:
      {==}
    case R.rt.NotFound{} R.rt.NotFound{} R.rt.NotAllowed{}:
      {==}
    case R.rt.NotFound{} R.rt.NotFound{} R.rt.Unsupported{}:
      {==}
    case R.rt.NotFound{} R.rt.NotFound{} R.rt.Unread{m3}:
      {==}
    case R.rt.NotFound{} R.rt.NotAllowed{} R.rt.NotFound{}:
      {==}
    case R.rt.NotFound{} R.rt.NotAllowed{} R.rt.NotAllowed{}:
      {==}
    case R.rt.NotFound{} R.rt.NotAllowed{} R.rt.Unsupported{}:
      {==}
    case R.rt.NotFound{} R.rt.NotAllowed{} R.rt.Unread{m3}:
      {==}
    case R.rt.NotFound{} R.rt.Unsupported{} R.rt.NotFound{}:
      {==}
    case R.rt.NotFound{} R.rt.Unsupported{} R.rt.NotAllowed{}:
      {==}
    case R.rt.NotFound{} R.rt.Unsupported{} R.rt.Unsupported{}:
      {==}
    case R.rt.NotFound{} R.rt.Unsupported{} R.rt.Unread{m3}:
      {==}
    case R.rt.NotFound{} R.rt.Unread{m2} R.rt.NotFound{}:
      {==}
    case R.rt.NotFound{} R.rt.Unread{m2} R.rt.NotAllowed{}:
      {==}
    case R.rt.NotFound{} R.rt.Unread{m2} R.rt.Unsupported{}:
      {==}
    case R.rt.NotFound{} R.rt.Unread{m2} R.rt.Unread{m3}:
      {==}
    case R.rt.NotAllowed{} R.rt.NotFound{} R.rt.NotFound{}:
      {==}
    case R.rt.NotAllowed{} R.rt.NotFound{} R.rt.NotAllowed{}:
      {==}
    case R.rt.NotAllowed{} R.rt.NotFound{} R.rt.Unsupported{}:
      {==}
    case R.rt.NotAllowed{} R.rt.NotFound{} R.rt.Unread{m3}:
      {==}
    case R.rt.NotAllowed{} R.rt.NotAllowed{} R.rt.NotFound{}:
      {==}
    case R.rt.NotAllowed{} R.rt.NotAllowed{} R.rt.NotAllowed{}:
      {==}
    case R.rt.NotAllowed{} R.rt.NotAllowed{} R.rt.Unsupported{}:
      {==}
    case R.rt.NotAllowed{} R.rt.NotAllowed{} R.rt.Unread{m3}:
      {==}
    case R.rt.NotAllowed{} R.rt.Unsupported{} R.rt.NotFound{}:
      {==}
    case R.rt.NotAllowed{} R.rt.Unsupported{} R.rt.NotAllowed{}:
      {==}
    case R.rt.NotAllowed{} R.rt.Unsupported{} R.rt.Unsupported{}:
      {==}
    case R.rt.NotAllowed{} R.rt.Unsupported{} R.rt.Unread{m3}:
      {==}
    case R.rt.NotAllowed{} R.rt.Unread{m2} R.rt.NotFound{}:
      {==}
    case R.rt.NotAllowed{} R.rt.Unread{m2} R.rt.NotAllowed{}:
      {==}
    case R.rt.NotAllowed{} R.rt.Unread{m2} R.rt.Unsupported{}:
      {==}
    case R.rt.NotAllowed{} R.rt.Unread{m2} R.rt.Unread{m3}:
      {==}
    case R.rt.Unsupported{} R.rt.NotFound{} R.rt.NotFound{}:
      {==}
    case R.rt.Unsupported{} R.rt.NotFound{} R.rt.NotAllowed{}:
      {==}
    case R.rt.Unsupported{} R.rt.NotFound{} R.rt.Unsupported{}:
      {==}
    case R.rt.Unsupported{} R.rt.NotFound{} R.rt.Unread{m3}:
      {==}
    case R.rt.Unsupported{} R.rt.NotAllowed{} R.rt.NotFound{}:
      {==}
    case R.rt.Unsupported{} R.rt.NotAllowed{} R.rt.NotAllowed{}:
      {==}
    case R.rt.Unsupported{} R.rt.NotAllowed{} R.rt.Unsupported{}:
      {==}
    case R.rt.Unsupported{} R.rt.NotAllowed{} R.rt.Unread{m3}:
      {==}
    case R.rt.Unsupported{} R.rt.Unsupported{} R.rt.NotFound{}:
      {==}
    case R.rt.Unsupported{} R.rt.Unsupported{} R.rt.NotAllowed{}:
      {==}
    case R.rt.Unsupported{} R.rt.Unsupported{} R.rt.Unsupported{}:
      {==}
    case R.rt.Unsupported{} R.rt.Unsupported{} R.rt.Unread{m3}:
      {==}
    case R.rt.Unsupported{} R.rt.Unread{m2} R.rt.NotFound{}:
      {==}
    case R.rt.Unsupported{} R.rt.Unread{m2} R.rt.NotAllowed{}:
      {==}
    case R.rt.Unsupported{} R.rt.Unread{m2} R.rt.Unsupported{}:
      {==}
    case R.rt.Unsupported{} R.rt.Unread{m2} R.rt.Unread{m3}:
      {==}
    case R.rt.Unread{m1} R.rt.NotFound{} R.rt.NotFound{}:
      {==}
    case R.rt.Unread{m1} R.rt.NotFound{} R.rt.NotAllowed{}:
      {==}
    case R.rt.Unread{m1} R.rt.NotFound{} R.rt.Unsupported{}:
      {==}
    case R.rt.Unread{m1} R.rt.NotFound{} R.rt.Unread{m3}:
      {==}
    case R.rt.Unread{m1} R.rt.NotAllowed{} R.rt.NotFound{}:
      {==}
    case R.rt.Unread{m1} R.rt.NotAllowed{} R.rt.NotAllowed{}:
      {==}
    case R.rt.Unread{m1} R.rt.NotAllowed{} R.rt.Unsupported{}:
      {==}
    case R.rt.Unread{m1} R.rt.NotAllowed{} R.rt.Unread{m3}:
      {==}
    case R.rt.Unread{m1} R.rt.Unsupported{} R.rt.NotFound{}:
      {==}
    case R.rt.Unread{m1} R.rt.Unsupported{} R.rt.NotAllowed{}:
      {==}
    case R.rt.Unread{m1} R.rt.Unsupported{} R.rt.Unsupported{}:
      {==}
    case R.rt.Unread{m1} R.rt.Unsupported{} R.rt.Unread{m3}:
      {==}
    case R.rt.Unread{m1} R.rt.Unread{m2} R.rt.NotFound{}:
      {==}
    case R.rt.Unread{m1} R.rt.Unread{m2} R.rt.NotAllowed{}:
      {==}
    case R.rt.Unread{m1} R.rt.Unread{m2} R.rt.Unsupported{}:
      {==}
    case R.rt.Unread{m1} R.rt.Unread{m2} R.rt.Unread{m3}:
      {==}

law assoc.res:
  for +a: R.rt.Api
  for +b: R.rt.Api
  for +c: R.rt.Api
  for sa: R.rt.Server(a)
  for sb: R.rt.Server(b)
  for sc: R.rt.Server(c)
  for ra: R.rt.Res<R.rt.In(a)>
  for rb: R.rt.Res<R.rt.In(b)>
  for rc: R.rt.Res<R.rt.In(c)>
  {R.rt.fin(R.rt.Alt{R.rt.Alt{a, b}, c}, ((sa, sb), sc),
      R.rt.alt(R.rt.In(R.rt.Alt{a, b}), R.rt.In(c), R.rt.alt(R.rt.In(a), R.rt.In(b), ra, u => rb), u => rc))
   == R.rt.fin(R.rt.Alt{a, R.rt.Alt{b, c}}, (sa, (sb, sc)),
      R.rt.alt(R.rt.In(a), R.rt.In(R.rt.Alt{b, c}), ra, u => R.rt.alt(R.rt.In(b), R.rt.In(c), rb, v => rc))) : IO(W.wr.Resp)}

def assoc.res(a, b, c, sa, sb, sc, ra, rb, rc):
  match ra:
    case R.rt.Hit{v}:
      {==}
    case R.rt.Bad{m}:
      {==}
    case R.rt.No{w}:
      match rb:
        case R.rt.Hit{v}:
          {==}
        case R.rt.Bad{m}:
          {==}
        case R.rt.No{w2}:
          match rc:
            case R.rt.Hit{v}:
              {==}
            case R.rt.Bad{m}:
              {==}
            case R.rt.No{w3}:
              %max_assoc(w, w2, w3) : {IO.pure(W.wr.Resp, R.rt.miss(R.rt.why.max(R.rt.why.max(w, w2), w3))) == IO.pure(W.wr.Resp, R.rt.miss(_)) : IO(W.wr.Resp)}
              {==}

def Proposed.alt_assoc(a, b, c, sa, sb, sc, req):
  assoc.res(a, b, c, sa, sb, sc, R.rt.go(a, req, W.wr.req.path(req)), R.rt.go(b, req, W.wr.req.path(req)), R.rt.go(c, req, W.wr.req.path(req)))

# Under a segment, the choice's answer and the choice of the two segments'
law seg.res:
  for p: String
  for +a: R.rt.Api
  for +b: R.rt.Api
  for sa: R.rt.Server(a)
  for sb: R.rt.Server(b)
  for ra: R.rt.Res<R.rt.In(a)>
  for rb: R.rt.Res<R.rt.In(b)>
  {R.rt.fin(R.rt.Seg{p, R.rt.Alt{a, b}}, (sa, sb), R.rt.alt(R.rt.In(a), R.rt.In(b), ra, u => rb))
   == R.rt.fin(R.rt.Alt{R.rt.Seg{p, a}, R.rt.Seg{p, b}}, (sa, sb), R.rt.alt(R.rt.In(a), R.rt.In(b), ra, u => rb)) : IO(W.wr.Resp)}

def seg.res(p, a, b, sa, sb, ra, rb):
  match ra:
    case R.rt.Hit{v}:
      {==}
    case R.rt.Bad{m}:
      {==}
    case R.rt.No{w}:
      match rb:
        case R.rt.Hit{v}:
          {==}
        case R.rt.Bad{m}:
          {==}
        case R.rt.No{w2}:
          {==}

# the segment matched or not
law seg.hit:
  for +p: String
  for +a: R.rt.Api
  for +b: R.rt.Api
  for sa: R.rt.Server(a)
  for sb: R.rt.Server(b)
  for +req: W.wr.Req
  for +rest: List<&2, String>
  for hit: Bool
  {R.rt.fin(R.rt.Seg{p, R.rt.Alt{a, b}}, (sa, sb), R.rt.seg.at(R.rt.In(R.rt.Alt{a, b}), hit, u => R.rt.go(R.rt.Alt{a, b}, req, rest)))
   == R.rt.fin(R.rt.Alt{R.rt.Seg{p, a}, R.rt.Seg{p, b}}, (sa, sb), R.rt.alt(R.rt.In(R.rt.Seg{p, a}), R.rt.In(R.rt.Seg{p, b}),
        R.rt.seg.at(R.rt.In(a), hit, u => R.rt.go(a, req, rest)), u => R.rt.seg.at(R.rt.In(b), hit, v => R.rt.go(b, req, rest)))) : IO(W.wr.Resp)}

def seg.hit(p, a, b, sa, sb, req, rest, hit):
  match hit:
    case True{}:
      seg.res(p, a, b, sa, sb, R.rt.go(a, req, rest), R.rt.go(b, req, rest))
    case False{}:
      {==}

# on every path still to go
law seg.ps:
  for +p: String
  for +a: R.rt.Api
  for +b: R.rt.Api
  for sa: R.rt.Server(a)
  for sb: R.rt.Server(b)
  for +req: W.wr.Req
  for ps: List<&2, String>
  {R.rt.fin(R.rt.Seg{p, R.rt.Alt{a, b}}, (sa, sb), R.rt.go(R.rt.Seg{p, R.rt.Alt{a, b}}, req, ps))
   == R.rt.fin(R.rt.Alt{R.rt.Seg{p, a}, R.rt.Seg{p, b}}, (sa, sb), R.rt.go(R.rt.Alt{R.rt.Seg{p, a}, R.rt.Seg{p, b}}, req, ps)) : IO(W.wr.Resp)}

def seg.ps(p, a, b, sa, sb, req, ps):
  match ps:
    case Nil{}:
      {==}
    case Con{+q, +rest}:
      seg.hit(p, a, b, sa, sb, req, rest, String.eq(p, q))

def Proposed.seg_dist(p, a, b, sa, sb, req):
  seg.ps(p, a, b, sa, sb, req, W.wr.req.path(req))
