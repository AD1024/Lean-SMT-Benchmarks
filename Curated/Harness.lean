import Hammer

/-!
# LeanHammer lane

Binds `benchmark_tactic` to LeanHammer's `hammer`, which always uses the local
context, plus any premises the case names. Premise selection is LeanHammer's
local Sine Qua Non selector; the driver sets the solver and wallclock limits.
-/

open Lean Elab Tactic

private def runBenchmarkHammer (premises : TSyntaxArray `term) : TacticM Unit := do
  let tactic ←
    if premises.isEmpty then `(tactic| hammer) else `(tactic| hammer [$premises,*])
  let start ← IO.monoMsNow
  try
    evalTactic tactic
    logInfo m!"BENCHMARK_MS={(← IO.monoMsNow) - start}"
  catch e =>
    logInfo m!"BENCHMARK_MS={(← IO.monoMsNow) - start}"
    throw e

syntax "benchmark_tactic" : tactic
syntax "benchmark_tactic" "[" term,* "]" : tactic

elab_rules : tactic
  | `(tactic| benchmark_tactic) => runBenchmarkHammer #[]
  | `(tactic| benchmark_tactic [$premises,*]) => runBenchmarkHammer premises
