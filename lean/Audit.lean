import Audit.Command

/-!
The audit, run: the build fails naming each declaration of the Shrink modules that rests on anything beyond Lean's
standard axioms, and each constant the audit cannot place. It declares nothing, since a constant declared here is one
no module holds.
-/

#audit_shrink_axioms
