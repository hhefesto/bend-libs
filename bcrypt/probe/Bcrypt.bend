import Base
import ../Bcrypt.bend as B
import ../../wire/Wire.bend as W

# Is lib/bcrypt bcrypt? On the vectors of Openwall's crypt_blowfish tests
# (wrapper.c; OpenBSD's are among them): each password checks against its
# text, and the text made again from its cost and salt is the text (read
# as "$2y$"); and on texts the Haskell backend's library made. `bend probe/Bcrypt.bend -o /tmp/bp && /tmp/bp`: a line each,
# "ok" or "FAIL", and how long a cost of 10 takes (14, the backend's, is 16
# times it).

type bp.V is Data:
  bp.V{text: String, pw: List<&2, U32>}

def bp.ascii(s: String) -> List<&2, U32>:
  match s:
    case SNil{}:
      []
    case SCon{Chr{c}, t}:
      c <> bp.ascii(t)

def bp.vs() -> List<&2, bp.V>:
  [bp.V{"$2a$05$CCCCCCCCCCCCCCCCCCCCC.E5YPO9kmyuRGyh0XouQYb4YMJKvyOeW", bp.ascii("U*U")},
   bp.V{"$2a$05$CCCCCCCCCCCCCCCCCCCCC.VGOzA784oUp/Z0DY336zx7pLYAy0lwK", bp.ascii("U*U*")},
   bp.V{"$2a$05$XXXXXXXXXXXXXXXXXXXXXOAcXxm9kjPGEMsLznoKqmqw7tc8WCx4a", bp.ascii("U*U*U")},
   bp.V{"$2a$05$abcdefghijklmnopqrstuu5s2v8.iXieOjg/.AySBTTZIIVFJeBui", bp.ascii("0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789chars after 72 are ignored")},
   bp.V{"$2a$05$CCCCCCCCCCCCCCCCCCCCC.7uG0VCzI2bS7j6ymqJi9CdcdxiRTWNy", []},
   bp.V{"$2y$05$/OK.fbVrR/bpIqNJ5ianF.CE5elHaaO4EbggVDjb8P19RukzXSM3e", [255, 255, 163]},
   bp.V{"$2b$05$/OK.fbVrR/bpIqNJ5ianF.CE5elHaaO4EbggVDjb8P19RukzXSM3e", [255, 255, 163]},
   bp.V{"$2y$05$/OK.fbVrR/bpIqNJ5ianF.Sa7shbm4.OzKpvFnX1pQLmQW96oUlCq", [163]},
   bp.V{"$2b$05$/OK.fbVrR/bpIqNJ5ianF.Sa7shbm4.OzKpvFnX1pQLmQW96oUlCq", [163]},
   # made by the Haskell backend's library (Crypto.BCrypt.hashPassword, bcrypt 0.0.11, the password in UTF-8 as Auth.hs gives it)
   bp.V{"$2y$10$KBCwKxOzLha2MUDgW0PjXeRh9uTIfPGjmjfHnmQbWo5T5nfz873Yi", bp.ascii("a password")},
   bp.V{"$2y$14$abcdefghijklmnopqrstuuR.Dq4AGB7Nbc2V3071d1urQAqMtPkf6", bp.ascii("correct horse battery staple")},
   bp.V{"$2y$06$0123456789ABCDEFGHIJKuhX09BUjTr/f/SBM3zQuwmkwGgXHxNma", W.wr.utf8.of("ünïcödé pässwörd")},
   bp.V{"$2y$04$......................w74bL5gU7LSJClZClCa.Pkz14aTv/XO", []},
   bp.V{"$2y$05$zzzzzzzzzzzzzzzzzzzzzuGfScAaBreOF8ORSwo6T5kXcAMQfItWm", bp.ascii(String.repeat("x", 80n))}]

def bp.y(s: String) -> String:
  "$2y$" ++ String.drop(s, 4n)

def bp.again(m: Maybe<&2, B.bc.Set>, +pw: List<&2, U32>) -> String:
  match m:
    case Some{B.bc.Set{+cost, salt, hash}}:
      B.bc.hash(cost, List.take(&2, U32, B.bc.dec64(salt), 16n), pw)
    case None{}:
      ""

def bp.one(v: bp.V) -> String:
  match v:
    case bp.V{+t, +pw}:
      Bool.pick(String, B.bc.check(pw, t) && String.eq(bp.again(B.bc.read(t), pw), bp.y(t)), "ok   ", "FAIL ") ++ t

def bp.all(vs: List<&2, bp.V>) -> String:
  match vs:
    case Nil{}:
      ""
    case Con{v, t}:
      bp.one(v) ++ "\n" ++ bp.all(t)

def main() -> IO(Unit):
  do IO<Unit>:
    IO.write(bp.all(bp.vs()))
    t0 : Nat <- IO.now()
    +h : String = B.bc.hash(10n, bp.ascii("0123456789abcdef"), bp.ascii("a password"))
    IO.print("cost 10: " ++ h)
    t1 : Nat <- IO.now()
    IO.print("cost 10 took " ++ Nat.show(Nat.sub(t1, t0)) ++ " ms")
