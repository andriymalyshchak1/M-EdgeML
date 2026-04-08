# M1 Presentation — Slide-by-Slide Script
# 5 content slides + cover page | Max 3 minutes
# Target: demonstrate depth of analysis and competition readiness

================================================================================
 SLIDE 0 — COVER PAGE
================================================================================

 Title:   Federated Learning on Edge Devices — Milestone 1
 Team:    Team <#>
 Members: <Name 1>, <Name 2>
 Date:    April 6, 2026

================================================================================
 SLIDE 1 — EXPLORATION APPROACH (1 slide, ~30 seconds)
================================================================================

 Title: "Exploration Strategy"

 Content:
 ┌─────────────────────────────────────────────────────────────────┐
 │ Goal: Find optimal config for M3 competition under non-IID     │
 │                                                                 │
 │ Baseline (Exp 2): Conv5Small, LR=0.01, 1 epoch                │
 │                                                                 │
 │ New architectures designed for edge efficiency:                 │
 │                                                                 │
 │   Model       │ Params │ Layers │ Rationale                    │
 │   Conv3Lean   │   81K  │   3    │ Speed & energy champion      │
 │   Conv5Medium │  372K  │   5    │ Balanced capacity             │
 │                                                                 │
 │ 5 experiments, each varying ≥2 of {LR, model, epochs}:        │
 │                                                                 │
 │   Exp │ Model       │ LR   │ Epochs │ Targeting                │
 │    3  │ Conv5Small  │ 0.05 │   3    │ Fast convergence         │
 │    4  │ Conv3Lean   │ 0.03 │   2    │ Low energy               │
 │    5  │ Conv5Medium │ 0.05 │   2    │ Accuracy headroom        │
 │    6  │ Conv3Lean   │ 0.05 │   3    │ Maximum speed            │
 │    7  │ Conv5       │ 0.05 │   2    │ Capacity upper bound     │
 └─────────────────────────────────────────────────────────────────┘

 Talking point: "We designed experiments targeting both M3 objectives —
 Team Black (speed) with Conv3Lean+aggressive LR, and Team Green (energy)
 with Conv3Lean+moderate LR. Conv3Lean has half the params of Conv5Small,
 meaning faster training AND less communication per round."

================================================================================
 SLIDE 2 — BASELINE RESULTS: IID vs NON-IID (1 slide, ~40 seconds)
================================================================================

 Title: "Baseline — IID vs. Non-IID (M1.1 & M1.2)"

 Layout: Left = accuracy plot, Right = key metrics

 Content:
 ┌──────────────────────────┬──────────────────────────────────────┐
│                          │ Metric                               │ IID    │ Non-IID  │
│  [acc_FedAvg.png]        │ Convergence time [#rounds]         │ 12     │ 17       │
│  Accuracy vs. Rounds     │ Avg. time per comm round [s]       │ 187.19 │ 187.34   │
│  (IID curve above        │ Total wall clock time [s]          │ 5815.55│ 5863.51  │
│   Non-IID curve)         │ Total wall clock to 90% [s]       │ 2335.83│ 3319.32  │
│                          │ Global test accuracy [%]          │ 95.41  │ 91.19    │
 └──────────────────────────┴──────────────────────────────────────┘

 Key insight (bold on slide):
Non-IID hurts convergence efficiency (rounds to 90%), not per-round compute/communication.
→ Improving convergence efficiency is the primary lever for M3.

 Talking point: "IID converges in ___ rounds vs ___ for non-IID. Per-round
energy and communication are nearly identical — the bottleneck is purely how
many rounds are needed.

Numbers: IID reaches stable 90% in 12 rounds (~2335.83s) vs non-IID in 17 rounds
(~3319.32s). IID also achieves higher global test accuracy (95.41% vs 91.19%)."

================================================================================
 SLIDE 3 — TOP EXPLORATION RESULTS (1 slide, ~50 seconds)
================================================================================

Title: "Energy & Communication Baseline (Table 2)"

 Layout: Accuracy comparison plot + results table

 Content:
┌──────────────────────────┬──────────────────────────────────────┐
│                          │ Metric                               │ IID     │ Non-IID │
│  [exp1_run1_pow_energy_comm.png] │ RPi avg energy per round [J] │ 92.77   │ 92.79   │
│  [exp2_run1_pow_energy_comm.png] │ MC1 avg energy per round [J] │ 1332.59  │ 1345.69 │
│                                   │ Total avg energy per round [J] │ 1425.36  │ 1438.48 │
│                                   │ Avg communicated data per round [MB] │ 1.18 │ 1.18 │
└──────────────────────────┴──────────────────────────────────────┘

Key insight (bold on slide):
MC1 dominates energy consumption; communication per round is essentially model-size dominated (same model → same ~1.18MB/round).

Talking point: "Energy per round is very similar between IID and non-IID (1425.36J vs 1438.48J),
while convergence to 90% is slower for non-IID. That means non-IID mostly impacts *how many* rounds we need,
not the per-round energy footprint."

================================================================================
 SLIDE 4 — KEY INSIGHTS (1 slide, ~40 seconds)
================================================================================

 Title: "What We Learned"

 Content (3 bullet points with supporting evidence):

1. NORMALIZATION / DATA DISTRIBUTION MISMATCH (non-IID effect)
    "Non-IID causes feature/statistic mismatch across clients, which makes
    local updates drift and slows convergence. In our results, non-IID
    needs 17 rounds vs 12 rounds to reach stable 90%."
    → Evidence: Exp 1 vs Exp 2 convergence + time-to-90%

2. PRUNING / MODEL EFFICIENCY (competition system lever)
    "Our efficiency-oriented architecture search (e.g., Conv3Lean) is
    a pruning-style mindset: reduce parameter count to lower compute and
    communication per round. Even in the baseline, communication per round
    is fixed by model size (~1.18MB/round), so smaller models can
    directly improve energy/time competitiveness."
    → Evidence: Table 2 shows communication is identical for IID/non-IID

3. DROPOUT / REGULARIZATION ANALOGY (stabilizing training on skewed data)
    "Local training under non-IID can over-specialize to each client's skew.
    Dropout-style regularization is an intuition for why we need mechanisms
    that prevent client drift from dominating aggregation. This motivates
    our M2/M3 direction: FedProx/FedMAX (stabilize updates / reduce divergence),
    and architecture choices that generalize well under skew."
    → Evidence: baseline shows accuracy drop for non-IID (95.41% → 91.19%)

================================================================================
 SLIDE 5 — CONCLUSION & M2/M3 PLANS (1 slide, ~20 seconds)
================================================================================

 Title: "Conclusion & Next Steps"

 Content:

 M1 TAKEAWAYS
• Non-IID is the primary challenge — it increases rounds to reach 90%
  (12 rounds IID vs 17 rounds non-IID), while per-round cost is similar
  (energy: 1425.36J vs 1438.48J; communication: ~1.18MB/round).
• Best speed (baseline): IID (Exp 1) → 12 rounds to 90%, ~2335.83s
• Best energy (baseline): IID (Exp 1) → ~1425.36J per comm round
• Model efficiency will likely matter most for M3: Conv3Lean is our key
  candidate for pruning-style speed/energy wins

 M2 PLANS
 • Test FedMAX and FedProx to combat non-IID client drift
 • FedProx (mu regularization) should stabilize convergence
 • FedMAX (activation uniformity) may help with class imbalance
 • Explore per-device LR and local epochs (RPi vs MC1 can differ)

 M3 STRATEGY
 • Team [Black / Green] — targeting [speed / energy]
 • Combine best architecture (Conv3Lean) + best aggregation
   (FedAvg/FedProx/FedMAX) + tuned hyperparameters
