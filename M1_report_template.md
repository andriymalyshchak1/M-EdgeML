# M1 Report: Federated Learning on Edge Devices

**Team:** <Team#>  
**Members:** <Name 1>, <Name 2>  
**Date:** April 6, 2026

---

## M1.1 — Baseline FedAvg: IID vs. Non-IID

We trained `Conv5Small` using `FedAvg` with learning rate `0.01` and `1` local epoch per
communication round for `30` communication rounds.

- **Experiment 1:** IID data partition
- **Experiment 2:** non-IID data partition

### Accuracy and Loss Curves

- Insert: `figs/acc_FedAvg.png` (Global test accuracy vs. communication rounds)
- Insert: `figs/loss_FedAvg.png` (Global test loss vs. communication rounds)

### Table 1: Convergence and Timing Metrics

| Metric                                | IID (Exp 1) | Non-IID (Exp 2) |
|---------------------------------------|-------------|------------------|
| Aggregation method                    | FedAvg      | FedAvg           |
| Convergence time [#rounds]            | 12          | 17               |
| Avg. time per communication round [s] | 187.19      | 187.34           |
| Total wall clock time [s]             | 5815.55     | 5863.51          |
| Global test accuracy [%]              | 95.41       | 91.19            |

Additional metric from logs:
- Total wall clock time to reach 90.00% [s]: **2335.83** (IID), **3319.32** (non-IID)

---

## M1.2 — Power, Energy, and Communication Analysis

### Per-Device Metrics

- Insert: `figs/exp1_run1_pow_energy_comm.png` (IID)
- Insert: `figs/exp2_run1_pow_energy_comm.png` (non-IID)

### Table 2: Energy and Communication Metrics

| Metric                                                    | IID (Exp 1) | Non-IID (Exp 2) |
|-----------------------------------------------------------|-------------|------------------|
| Aggregation method                                        | FedAvg      | FedAvg           |
| RPI avg. energy consumption per round [J]                 | 92.77       | 92.79            |
| MC1 avg. energy consumption per round [J]                 | 1332.59     | 1345.69          |
| Total avg. energy consumption per communication round [J] | 1425.36     | 1438.48          |
| Avg. amount of communicated data per comm. round [MB]     | 1.18        | 1.18             |

Additional power metrics:
- RPi avg. power consumption per round [W]: **5.75** (IID), **5.76** (non-IID)
- MC1 avg. power consumption per round [W]: **7.03** (IID), **7.03** (non-IID)

---

## M1.3 — IID vs. Non-IID: Comparison and Discussion

Compared to IID, the non-IID scenario converges more slowly and reaches lower final global
accuracy. IID reaches stable 90% in **12 rounds**, while non-IID requires **17 rounds**.
In addition, IID reaches **95.41%** final global test accuracy, while non-IID reaches
**91.19%**.

The average time per communication round is almost identical (**187.19 s** vs **187.34 s**),
which indicates that data distribution does not significantly change per-round compute cost.
However, the non-IID case needs more communication rounds to reach the target accuracy, so
the wall-clock time to 90% is significantly higher (**3319.32 s** vs **2335.83 s**).

Energy and communication per round are also very similar between IID and non-IID. This is
expected because both experiments use the same model architecture and protocol, so per-round
communication volume remains constant (~**1.18 MB/round**). The total average energy per
round increases slightly in non-IID (**1438.48 J**) compared to IID (**1425.36 J**).

A key system-level observation is that the MC1 dominates per-round energy consumption
(~1333–1346 J) compared with the RPi (~93 J). Therefore, future optimization should focus on
reducing MC1-side compute and reducing the number of communication rounds needed to reach the
accuracy target under non-IID data.

### Summary Table

| Dimension               | Affected by IID vs. non-IID? | Implication |
|-------------------------|-------------------------------|-------------|
| Convergence speed       | Yes (strongly)                | non-IID needs more rounds |
| Final global accuracy   | Yes                           | non-IID degrades peak accuracy |
| Per-round time          | No (nearly identical)         | mostly model/hardware bound |
| Per-round energy        | Slightly                      | mostly model/hardware bound |
| Communication per round | No                            | model-size dominated |

---

## M1.Exploration — Non-IID Configuration Search

> This section should be completed after exploration runs (Exp 3–7) finish.

### Objective

Identify non-IID configurations that improve convergence efficiency and/or reduce per-round
energy cost for M3 competition preparation.

### Exploration Design

Baseline (Exp 2): `Conv5Small`, LR `0.01`, local epochs `1`, non-IID, FedAvg

| Exp | Model       | LR   | Epochs | Parameters Changed |
|-----|-------------|------|--------|--------------------|
| 3   | Conv5Small  | 0.05 | 3      | LR, epochs         |
| 4   | Conv3Lean   | 0.03 | 2      | model, LR, epochs  |
| 5   | Conv5Medium | 0.05 | 2      | model, LR, epochs  |
| 6   | Conv3Lean   | 0.05 | 3      | model, LR, epochs  |
| 7   | Conv5       | 0.05 | 2      | model, LR, epochs  |

### Top 3 Exploration Results (fill after runs complete)

#### Exploration Table 1: Convergence & Timing

| Metric                                | Exp __ | Exp __ | Exp __ |
|---------------------------------------|--------|--------|--------|
| Model                                 |        |        |        |
| Learning Rate                         |        |        |        |
| Local Epochs                          |        |        |        |
| Convergence time [#rounds]            |        |        |        |
| Avg. time per communication round [s] |        |        |        |
| Total wall clock time [s]             |        |        |        |
| Global test accuracy [%]              |        |        |        |

#### Exploration Table 2: Energy & Communication

| Metric                                                    | Exp __ | Exp __ | Exp __ |
|-----------------------------------------------------------|--------|--------|--------|
| RPI avg. energy consumption per round [J]                 |        |        |        |
| MC1 avg. energy consumption per round [J]                 |        |        |        |
| Total avg. energy consumption per communication round [J] |        |        |        |
| Avg. amount of communicated data per round [MB]           |        |        |        |

### Exploration Discussion (fill after runs complete)

- Best candidate for speed (Team Black): Exp ___ because ___
- Best candidate for energy (Team Green): Exp ___ because ___
- Main tradeoff observed: ___
