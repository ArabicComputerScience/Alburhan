import Lean
/-!
# `قيم` على عبارة معرّفة باسم

`قيم 1 < 3` يعطي `true`، لأن Lean يجد كيف يبتّ في العبارة. لكن بعد
`عرف شرط : عبارة := 1 < 3` لا يفتح Lean التعريف ليبحث، فيقول
`failed to synthesize قابل_للبت شرط`.

Here `قيم` (`#eval`) of a statement that Lean cannot decide opens the definitions of
statements in it (`شرط`, or `مضاعف_اثنين 4` after `عرف مضاعف_اثنين (ن : عدد) : عبارة := …`),
then decides it as `قيم 1 < 3` does. Anything else goes to Lean's `#eval`, unchanged:
this elaborator gives way (`throwUnsupportedSyntax`) and leaves no message behind.
-/
open Lean Elab Command Term Meta

namespace AlBurhan

/-- A definition whose value is a statement, maybe after arguments: `عبارة`, `عدد → عبارة`. -/
def definesStatement (env : Environment) (n : Name) : Bool :=
  match env.find? n with
  | some (.defnInfo d) => d.type.getForallBody == .sort .zero && !isInstanceCore env n &&
    -- Lean already sees through `>` and `≠`, and `<` is a field: opening them would hide them.
    getReducibilityStatusCore env n != .reducible && (env.getProjectionFnInfo? n).isNone
  | _ => false

/-- `true` or `false` for a statement that Lean decides once its definitions are opened. -/
def decideStatement (stx : Syntax) : TermElabM (Option Bool) := do
  let e ← withoutErrToSorry <| elabTerm stx none
  synthesizeSyntheticMVarsNoPostponing
  let e ← instantiateMVars e
  if e.hasMVar || e.hasFVar || !(← isProp e) then return none
  -- What Lean decides by itself stays with Lean.
  if (← trySynthInstance (mkApp (mkConst ``Decidable) e)) matches .some _ then return none
  let env ← getEnv
  -- `GT.gt` too is opened, into `(fun a b => b < a) 1 3`: beta gives `3 < 1`.
  let e ← Core.betaReduce (← deltaExpand e (definesStatement env))
  let .some inst ← trySynthInstance (mkApp (mkConst ``Decidable) e) | return none
  let r ← whnf (mkApp2 (mkConst ``Decidable.decide) e inst)
  if r.isConstOf ``Bool.true then return some true
  if r.isConstOf ``Bool.false then return some false
  return none

@[command_elab Lean.Parser.Command.eval]
def evalStatement : CommandElab := fun stx => do
  let before ← get
  let r ← try liftTermElabM (decideStatement stx[1]) catch _ => pure none
  set before
  match r with
  | some b => logInfoAt stx[0] (if b then "صحيح" else "خطأ")
  | none => throwUnsupportedSyntax

end AlBurhan
