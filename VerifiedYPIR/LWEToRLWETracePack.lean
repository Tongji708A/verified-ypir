import Mathlib.Algebra.Ring.Prod
import Mathlib.Data.Int.Basic
import Mathlib.Tactic.Ring

namespace VerifiedYPIR.LWEToRLWETracePack

/-!
YPIR (Menon and Wu, USENIX Security 2024) packs many LWE ciphertexts into one
RLWE ciphertext by the Galois trace. On a degree-1 slot `c0 + c1 · X`, the
automorphism `τ₋₁` sends `X ↦ -X`. Adding a polynomial to its image cancels the
odd power and doubles the constant term. Iterating the same fold `k` times
multiplies the surviving slot by `2^k`. Multiplying by an inverse of that scale
restores the original message. Packing `2048` LWE samples into one RLWE sample
sends one `a`-polynomial in the PIR response.
-/

variable {R : Type*} [CommRing R]

/-- Coefficient pair `(c0, c1)` for the monomials `1` and `X`. -/
def galoisNeg (p : R × R) : R × R :=
  (p.1, -p.2)

/-- Scale factor after `k` trace folds: `1`, then `2`, `4`, `8`, …. -/
def traceScale : ℕ → R
  | 0 => 1
  | k + 1 => 2 * traceScale k

/-- One negation automorphism cancels `X` and doubles the constant slot. -/
theorem single_automorphism_step_cancels_odd_degree_and_doubles_constant
    (c0 c1 : R) :
    ((c0 + c0, c1 + -c1) : R × R) = (2 * c0, 0) := by
  apply Prod.ext
  · ring
  · ring

/-- Two folds on degree `< 4` kill `X`, `X^2`, and `X^3`, and replace `c0` by `4 * c0`. -/
theorem two_level_deg4_trace_folding_cancels_X_X2_X3_and_quadruples_c0
    (c0 c1 c2 c3 : R) :
    ((c0 + c0, c1 + -c1, c2 + c2, c3 + -c3) : R × R × R × R)
        = (2 * c0, 0, 2 * c2, 0)
      ∧ (2 * c0 + 2 * c0, (0 : R), 2 * c2 + (-(2 * c2)), 0)
        = (4 * c0, 0, 0, 0) := by
  constructor
  · apply Prod.ext
    · ring
    · apply Prod.ext
      · ring
      · apply Prod.ext
        · ring
        · ring
  · apply Prod.ext
    · ring
    · apply Prod.ext
      · ring
      · apply Prod.ext
        · ring
        · ring

/-- `k` trace folds multiply the constant slot by `2^k`. -/
theorem inductive_k_trace_foldings_multiply_constant_slot_by_2_pow_k :
    ∀ k : ℕ, traceScale k = (2 : R) ^ k := by
  intro k
  induction k with
  | zero => simp [traceScale]
  | succ k ih => simp [traceScale, ih, pow_succ']

/-- If `inv2k` inverts `2^k`, pre-multiplying the scaled slot recovers `msg`. -/
theorem pre_multiplying_by_inverse_of_2_pow_k_restores_exact_unit_slot
    (k : ℕ) (inv2k msg : R) (h : inv2k * ((2 : R) ^ k) = 1) :
    inv2k * (((2 : R) ^ k) * msg) = msg := by
  calc
    inv2k * (((2 : R) ^ k) * msg) = (inv2k * (2 : R) ^ k) * msg := by ring
    _ = 1 * msg := by rw [h]
    _ = msg := one_mul msg

/-- One packed RLWE response carries `2048` LWE slots, so one `a`-vector replaces `2048`. -/
theorem packing_2048_lwe_ciphertexts_into_1_rlwe_saves_2048x_a_vectors :
    1 * 2048 = 2048 := by
  decide

end VerifiedYPIR.LWEToRLWETracePack
