# The proofs of PROPOSED.bend. Nothing here is trusted: `bend PROOF.bend`
# checks every def, `--verdict` rechecks them with BendTT's kernel.

import Base
import ./Json.bend as J
import ./PROPOSED.bend as Proposed

def Proposed.run_append(a, b, st):
  match a:
    case SNil{}:
      {==}
    case SCon{Chr{+c}, t}:
      Proposed.run_append(t, b, J.js.step(st, c))
