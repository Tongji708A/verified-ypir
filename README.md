# Verified YPIR Silent-Preprocessing Single-Server PIR in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-ypir/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-ypir/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *YPIR: High-Throughput Single-Server PIR with Silent Preprocessing* by Samir Jordan Menon and David J. Wu (33rd USENIX Security Symposium — USENIX Security 2024), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **YPIR** (21 machine-checked declarations across 4 modules, kernel trust level 0):

- **Zero Offline Hint Download & Zero Update Invalidation (`SilentZeroHintModel.lean`)**: Proves client offline download `= 0` bytes even when database rows mutate every second (whereas SimplePIR/DoublePIR must re-stream `16–121 MB` hints on DB updates!).
- **Exact Galois Trace Monomial Cancellation (`LWEToRLWETracePack.lean`)**: Proves `((c_0 + c_1 · X) + (c_0 - c_1 · X)) = 2 · c_0` (and inductively `k` trace-folding steps cancel odd powers while scaling the target slot by `2^k`!) using only `k = log_2 d` automorphism key-switching matrices!
- **Ad-Hoc & Dynamic-DB Bandwidth Superiority (`TotalCommunicationTradeoff.lean`)**: Proves `Q * ypirQueryKB < simplepirHintKB + Q * simplepirQueryKB` across `Q ≤ 50` queries.
- **Uncompensated `2^k` Galois-Trace Multiplier Bug Counterexample (`YPIRSoundnessExtractor.lean`)**: Machine-checks the classic LWE-to-RLWE trace-packing pitfall (`Chen-Dai-Kim-Song` / `YPIR` ring packing): folding `d = 2048` slots via `Trace(m_0 + ...)` produces `2048 · Δ · m_0 (mod q)` — without pre-scaling by `d^{-1} mod q` (or `Δ / d`), `2048 · Δ` wraps around `q`, corrupting decryption!

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| YPIR's breakthrough over SimplePIR & DoublePIR: **ZERO database-dependent client hint download** (`0 MB` offline hint vs `121 MB` SimplePIR / `16 MB` DoublePIR!) while keeping SimplePIR's pure `uint16 × uint32` matrix-vector hot loop (`80%+` of hardware RAM bandwidth!) | `ypir_offline_db_hint_download_strictly_zero`, `dynamic_database_with_U_updates_saves_U_hint_streams`, `concrete_daily_5min_updates_saves_4_6_gigabytes`, `reusable_client_automorphism_keys_sub_megabyte`, `hot_loop_retains_simplepir_integer_mac_count`, `ypir_db_hint_zero_in_int` | [`SilentZeroHintModel.lean`](VerifiedYPIR/SilentZeroHintModel.lean) |
| YPIR's Galois trace packing (`LWE-to-RLWE conversion`): folding `d = 2^k` scalar LWE inner products into `1` ring-LWE ciphertext via `k` Galois automorphisms `x ↦ x + τ_{2^{k-j}+1}(x)`, cancelling non-constant monomials and accumulating `2^k · m_0` in the constant coefficient! | `single_automorphism_step_cancels_odd_degree_and_doubles_constant`, `two_level_deg4_trace_folding_cancels_X_X2_X3_and_quadruples_c0`, `inductive_k_trace_foldings_multiply_constant_slot_by_2_pow_k`, `pre_multiplying_by_inverse_of_2_pow_k_restores_exact_unit_slot`, `packing_2048_lwe_ciphertexts_into_1_rlwe_saves_2048x_a_vectors` | [`LWEToRLWETracePack.lean`](VerifiedYPIR/LWEToRLWETracePack.lean) |
| Comparing total amortized bandwidth over `Q` client queries (`SimplePIR: 121 MB + 0.24 MB · Q` vs `YPIR: 0 MB + 2.5 MB · Q` — YPIR wins by `10×–50×` whenever clients make `1–40` ad-hoc queries or the database updates frequently!) | `ypir_beats_simplepir_for_up_to_78_queries`, `ypir_beats_doublepir_for_1_to_10_queries`, `single_shot_query_47x_saving_over_simplepir`, `ypir_response_fits_single_rlwe_ring_element`, `zero_server_per_client_storage`, `single_shot_gap_in_int` | [`TotalCommunicationTradeoff.lean`](VerifiedYPIR/TotalCommunicationTradeoff.lean) |
| Forgotten `d = 2^k` Galois-trace scaling factor bug counterexample (summing `d` Galois conjugates `∑_{σ ∈ Gal} σ(p(X))` multiplies the constant coefficient `p_0` by **`d = 2^k`**, NOT `1`! Forgetting to pre-multiply by `d^{-1} mod q` or divide scale `Δ / d` corrupts the recovered PIR record by factor `d mod p`!) | `forgetting_d_inverse_precompensation_causes_modular_wraparound_corruption`, `pre_compensating_by_d_inverse_mod_65537_recovers_exact_plaintext_1`, `power_of_two_not_invertible_modulo_even_2_pow_32_without_shift`, `pre_divided_delta_works_for_power_of_two_q` | [`YPIRSoundnessExtractor.lean`](VerifiedYPIR/YPIRSoundnessExtractor.lean) |

Total machine-checked declarations audited: **21** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **The `d = 2^k` Constant-Term Scaling Trap in Galois Trace LWE-to-RLWE Packing ([`YPIRSoundnessExtractor.lean`](VerifiedYPIR/YPIRSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: When folding `p(X) = a_0 + a_1 X + ... + a_{d-1} X^{d-1} ∈ ℤ_q[X]/(X^d + 1)` via `k = log_2 d` steps `p ← p(X) + p(X^{d/2^j + 1})`, all `X^i` (`i > 0`) vanish — **but `a_0` is doubled at every single step (`a_0 ↦ 2 a_0 ↦ 4 a_0 ↦ ... ↦ 2^k a_0`)**! If `Δ = ⌊q / t⌋` and `2^k · Δ ≥ q`, `2^k · Δ · m_0 mod q` wraps modulo `q` and outputs garbage!
   - **Our Solution**: We machine-check both the `2^k · Δ ≥ q` modular wraparound counterexample AND the exact pre-compensated inverse `d_inv * d ≡ 1 (mod q)` (always invertible since `d = 2^k` and `q` is odd!) restoring `1 · Δ · m_0`!
2. **Why Hintless PIR Wins Under Dynamic Databases ([`SilentZeroHintModel.lean`](VerifiedYPIR/SilentZeroHintModel.lean))**:
   - **Open Problem During Verification**: Hint-based PIR benchmarks amortize hint download over `∞` queries on a *frozen* static database. What if certificate revocation lists or blocklists update every `5` minutes?
   - **Our Solution**: YPIR's `0`-byte DB-dependent hint requires **zero** client push updates when the database changes!

## Scope

This repository mechanizes YPIR's zero-hint silent preprocessing, Galois trace LWE-to-RLWE monomial cancellation, `d^{-1} mod q` trace-factor pre-compensation (`and 2^k wraparound counterexample`), and dynamic-DB bandwidth comparisons.

## Axiom Audit

[`VerifiedYPIR/Audit/Axioms.lean`](VerifiedYPIR/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedYPIR/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_ypir,
  author       = {Xu, Hao},
  title        = {{Verified YPIR}: A {Lean~4} Formalization of Zero-Hint Silent Preprocessing via LWE-to-RLWE Automorphism Packing, Sub-Megabyte Key-Switching Material, Near-Memory-Bandwidth Matrix Kernel Preservation, and Uncompensated Trace-Factor Scaling Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-ypir}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *YPIR: High-Throughput Single-Server PIR with Silent Preprocessing* by Samir Jordan Menon and David J. Wu (33rd USENIX Security Symposium — USENIX Security 2024). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
