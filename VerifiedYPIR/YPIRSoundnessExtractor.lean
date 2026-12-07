import Mathlib.Data.Int.Basic

namespace VerifiedYPIR.YPIRSoundnessExtractor

/-!
Uncompensated Galois-trace scale `d = 2^k` wraps a BFV-style encoding
`Δ * m` modulo an odd RLWE prime. For `q = 65537`, `p = 16`, `Δ = 4096`,
and `d = 2048`, eleven uncompensated doublings send plaintext `1` to a
representative that rounds back to `0`. Multiplying by the modular inverse
of `d` before the folds restores `1`. Modulo a pure power of two, `2^k` is
never a unit, so the same inverse does not exist and the scale must be
removed by dividing `Δ` first.
-/

/-- Eleven uncompensated doublings wrap `2048 * Δ` and decode `1` as `0`. -/
theorem forgetting_d_inverse_precompensation_causes_modular_wraparound_corruption :
    (2048 * 4096) % 65537 = 65409 ∧
      ((65409 + 2048) / 4096) % 16 = 0 ∧
        0 ≠ 1 := by
  decide

/-- Pre-scaling by `d⁻¹ = 65505` restores plaintext `1` after eleven folds. -/
theorem pre_compensating_by_d_inverse_mod_65537_recovers_exact_plaintext_1 :
    (65505 * 2048) % 65537 = 1 ∧
      ((2048 * ((65505 * 4096) % 65537)) % 65537 + 2048) / 4096 = 1 := by
  decide

/-- `2048` shares a factor with `2^32`, so no residue multiplies it to `1`. -/
theorem power_of_two_not_invertible_modulo_even_2_pow_32_without_shift :
    ∀ x : ℕ, (2048 * x) % 4294967296 ≠ 1 := by
  intro x
  omega

/-- Dividing `Δ = 2^24` by `2048` before the trace scale restores `Δ`. -/
theorem pre_divided_delta_works_for_power_of_two_q :
    (2048 * (16777216 / 2048)) = 16777216 := by
  decide

end VerifiedYPIR.YPIRSoundnessExtractor
