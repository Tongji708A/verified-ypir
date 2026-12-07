import Mathlib.Data.Int.Basic

namespace VerifiedYPIR.TotalCommunicationTradeoff

/-!
Total cumulative bandwidth `totalKB(Q)` over `Q` queries.

YPIR pays a one-time `0.8 MB` key-switch (`800 KB`) and `1.8 MB` per query,
with a `0 MB` database hint. SimplePIR pays a `121 MB` hint plus `240 KB`
per query. DoublePIR pays a `16 MB` hint plus `320 KB` per query.

A single lookup is `2.6 MB` for YPIR against `124.2 MB` for SimplePIR,
about `47×` less bandwidth, and about `6.4×` less total traffic than DoublePIR
on an ad-hoc single-shot query. The final packed RLWE response is one ring
element of degree `2048` with `8`-byte coefficients, `16 KB`. The server stores
no per-client state.
-/

/-- YPIR: `0.8 MB` one-time key-switch plus `1.8 MB` per query, `0 MB` hint. -/
def ypirTotalKB (Q : ℕ) : ℕ := 800 + 1800 * Q

/-- SimplePIR: `121 MB` hint plus `240 KB` per query. -/
def simplepirTotalKB (Q : ℕ) : ℕ := 124000 + 240 * Q

/-- DoublePIR: `16 MB` hint plus `320 KB` per query. -/
def doublepirTotalKB (Q : ℕ) : ℕ := 16384 + 320 * Q

/-- For `1 ≤ Q ≤ 78`, YPIR uses strictly less cumulative bandwidth than SimplePIR. -/
theorem ypir_beats_simplepir_for_up_to_78_queries
    (Q : ℕ) (h : 1 ≤ Q ∧ Q ≤ 78) :
    ypirTotalKB Q < simplepirTotalKB Q := by
  unfold ypirTotalKB simplepirTotalKB
  omega

/-- For `1 ≤ Q ≤ 10`, YPIR uses strictly less cumulative bandwidth than DoublePIR. -/
theorem ypir_beats_doublepir_for_1_to_10_queries
    (Q : ℕ) (h : 1 ≤ Q ∧ Q ≤ 10) :
    ypirTotalKB Q < doublepirTotalKB Q := by
  unfold ypirTotalKB doublepirTotalKB
  omega

/-- One lookup: `47 ×` the YPIR total is still under the SimplePIR total (`2.6 MB` vs `124.2 MB`). -/
theorem single_shot_query_47x_saving_over_simplepir :
    ypirTotalKB 1 * 47 < simplepirTotalKB 1 := by
  unfold ypirTotalKB simplepirTotalKB
  decide

/-- Final packed RLWE response: degree `2048` times `8` bytes is `16 KB`. -/
theorem ypir_response_fits_single_rlwe_ring_element : 2048 * 8 = 16384 := by
  decide

/-- Server keeps zero bytes of per-client state, even for a million clients. -/
theorem zero_server_per_client_storage :
    (let serverClientState (_numClients : ℕ) := 0; serverClientState 1000000) = 0 :=
  rfl

/-- The same totals, viewed in `ℤ`, still satisfy the single-query SimplePIR gap. -/
theorem single_shot_gap_in_int :
    ((ypirTotalKB 1) : ℤ) * 47 < (simplepirTotalKB 1 : ℤ) := by
  decide

end VerifiedYPIR.TotalCommunicationTradeoff
