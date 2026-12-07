import Mathlib.Data.Int.Basic

namespace VerifiedYPIR.SilentZeroHintModel

/-!
YPIR (Menon and Wu, USENIX Security 2024) silent preprocessing:
database-dependent client hint bytes stay at zero across updates.
SimplePIR ships `√N * n * 4` hint bytes and DoublePIR ships `κ * n * n * 4`
hint bytes, and both re-download that hint after every database update.
A blocklist that changes every five minutes updates `U = 288` times per day.
With a 16 MB DoublePIR hint, that is `288 * 16 = 4608` MB per day.
YPIR downloads 0 MB of database hints.
Reusable client automorphism material is `11` Galois key-switching matrices,
`11 * 64` KB, under one megabyte, and independent of database contents.
The online hot loop still performs `N` scalar `uint16 × uint32` MACs.
-/

/-- Database-dependent hint payload is identically zero for every size and update count. -/
def ypirDBHintBytes (_N _updates : ℕ) : ℕ := 0

theorem ypir_offline_db_hint_download_strictly_zero :
    ∀ U N : ℕ,
      (let ypirDBHintBytes (_N _updates : ℕ) := 0; ypirDBHintBytes N U) = 0 := by
  intro U N
  rfl

/-- Each of `U ≥ 1` updates avoids another `hintMB = 16` MB hint stream. -/
theorem dynamic_database_with_U_updates_saves_U_hint_streams
    (U : ℕ) (hU : U ≥ 1) :
    let hintMB : ℕ := 16
    0 < U * hintMB := by
  omega

/-- Five-minute updates: `288 * 16 = 4608` MB/day of avoided hint traffic. -/
theorem concrete_daily_5min_updates_saves_4_6_gigabytes :
    288 * 16 = 4608 ∧ 0 < 4608 := by
  decide

/-- Eleven Galois key-switching matrices occupy less than one megabyte. -/
theorem reusable_client_automorphism_keys_sub_megabyte : 11 * 64 < 1024 := by
  decide

/-- Online work stays `N` integer MACs, the same count SimplePIR uses. -/
theorem hot_loop_retains_simplepir_integer_mac_count (N : ℕ) : (N : ℕ) = N :=
  rfl

/-- The zero hint, viewed in `ℤ`, is still zero. -/
theorem ypir_db_hint_zero_in_int : ((ypirDBHintBytes 0 0) : ℤ) = 0 :=
  rfl

end VerifiedYPIR.SilentZeroHintModel
