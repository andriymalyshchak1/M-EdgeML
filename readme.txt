================================================================================
ECE 361E — Federated Learning Framework
readme.txt — ALL CHANGES TO THE BASE FRAMEWORK (M1 submission)
================================================================================

Team:    <Team#>
Members: <Name 1>, <Name 2>

IMPORTANT BEFORE ZIPPING FOR SUBMISSION
--------------------------------------------------------------------------------
- Remove or redact real passwords from utils/general_utils.py (device + laptop).
  Graders only need to know WHAT to configure, not your secrets.
- Ensure cloud_ip in config_1.bash / config_2.bash matches YOUR VPN tunnel IP
  (devices must be able to SSH/SCP to the laptop; campus WiFi IP alone may fail).
- After pulling this zip on a new machine: create the laptop sync directory, e.g.:
    mkdir -p /Users/<you>/ece_361e_fl_runtime/files1
  (path must match laptop local_path in get_hw_info for laptop_1.)

================================================================================
1. SUMMARY OF CHANGES
================================================================================

We extended the stock course framework for:

  (A) M1.Exploration — new CNN architectures + config_2.bash (experiments 3–7).

  (B) Reliability / debugging — faster-fail SCP, visible errors, correct device
      handshake assert, laptop file path that works with macOS privacy rules.

Unchanged at a high level: cloud.py, device.py, generate_configs.py, FL training
logic in utils/train_test.py, aggregation in utils/fl_utils.py, dataset loading.

================================================================================
2. FILES MODIFIED (with reason)
================================================================================

models/conv5.py
  ADDED: class Conv5_medium
    - 5 conv layers, channels 24→48→48→48→48, FC 768→384→10 (~372K params).
    - Same pooling pattern as Conv5_small; supports fedavg / fedmax.

  ADDED: class Conv3_lean
    - 3 conv layers, channels 16→32→32, three max-pools, FC 512→128→10 (~81K).
    - Intended for lower communication + faster per-round training on edge CPUs.

models/get_model.py
  ADDED: model_name "conv5medium" → Conv5_medium
  ADDED: model_name "conv3lean"   → Conv3_lean

utils/general_utils.py
  CHANGED: get_hw_info() for laptop (laptop_1)
    - local_path set to: /Users/cindeyxiao/ece_361e_fl_runtime
      (NOT under Documents/). macOS TCC often blocks remote SSH/SCP writes into
      ~/Documents/... with "Operation not permitted"; this path avoids that.
    - username: cindeyxiao (adjust if your Mac username differs)
    - Device passwords: set per assigned RPi/MC1 (same as course account).

utils/communication.py — function scp_file()
  CHANGED: Paramiko connect timeouts reduced from very large values to 20s so
           failed SSH does not appear to "hang" for tens of minutes.
  CHANGED: On SCP failure, ALWAYS print error to stdout (even when verbose=False)
           so cloud debugging is possible without turning on full verbose mode.

device_handler.py
  FIXED: After receive_msg for setup ack, assertion was wrong in Python:
         "is not 'done_setup'" is not the same as != (string identity bug).
         Replaced with: assert done_setup == "done_setup", ...

config_1.bash (team-specific)
  UPDATED: cloud_ip to UT VPN tunnel IP (e.g. 172.29.x.x) so edge devices can
            reach the laptop for inbound SCP.
  UPDATED: device hostnames to sld-rpi-21 / sld-mc1-21.
  OPTIONAL: verbose='true' may be set during debugging (regenerate configs after).

config_2.bash (added — see section 3)
  Full exploration matrix; same cloud_ip / devices as above.

================================================================================
3. FILES ADDED (not in original v1 bundle)
================================================================================

config_2.bash
  Generates JSON for M1.Exploration experiments 3–7 (non-IID only, FedAvg).
  Each experiment changes at least two of: learning_rate, model_name, local_epochs.

  Exp | model_name   | LR   | local epochs (both devices)
  ----|--------------|------|---------------------------
   3  | conv5small   | 0.05 | 3
   4  | conv3lean    | 0.03 | 2
   5  | conv5medium  | 0.05 | 2
   6  | conv3lean    | 0.05 | 3
   7  | conv5        | 0.05 | 2

readme.txt
  This file.

M1_report_template.md, M1_slides_outline.md
  Course deliverable helpers (not required for code execution).

================================================================================
4. MODEL SIZE REFERENCE (all < 1M parameters)
================================================================================

  conv3lean    ~81K
  conv5small   ~166K   (required M1 baseline model)
  conv5medium  ~372K
  conv5        ~659K

Register in configs as: conv3lean | conv5small | conv5medium | conv5

================================================================================
5. HOW TO REPRODUCE OUR EXPERIMENTS
================================================================================

5.1 Environment (laptop)
  cd <path-to>/ece_361e_fl
  python3 -m venv ece_361e_fl_env
  source ece_361e_fl_env/bin/activate
  pip install torch torchvision torchaudio paramiko scp tqdm matplotlib pandas

5.2 Configure
  - utils/general_utils.py: passwords, laptop username, local_path, laptop_number
  - config_1.bash / config_2.bash: cloud_ip (VPN), device hostnames

5.3 Push code/models to BOTH devices (required for conv3lean / conv5medium)
  scp models/*.py student@sld-rpi-XX.ece.utexas.edu:/home/student/ece_361e_fl/models/
  scp models/*.py student@sld-mc1-XX.ece.utexas.edu:/home/student/ece_361e_fl/models/

5.4 Baselines (M1.1 / M1.2)
  bash config_1.bash
  # devices: exp 1 then exp 2; cloud: cloud_cfg_exp1_run1 + dev_cfg_exp1_run1, then exp2
  python generate_figs.py --exps 1 2 --exp_labels IID Non-IID --runs 1 1 \
    --plot_title FedAvg --accuracy --time --power --energy --communication

5.5 Exploration (M1.Exploration)
  bash config_2.bash
  # For each exp N in {3..7}: start RPi + MC1 with --exp N --r 1 --seed 2, then:
  python cloud.py --cloud_cfg configs/cloud_cfg_expN_run1.json \
                  --dev_cfg configs/dev_cfg_expN_run1.json

5.6 Notes
  - Exploration models MUST exist on devices; otherwise training/aggregation breaks.
  - If conv3lean runs stay ~10% accuracy, sync models/*.py again and try lower LR
    (e.g. Exp 4 before Exp 6).

================================================================================
6. FILE CHANGE CHECKLIST (for graders / diff review)
================================================================================

  [x] models/conv5.py          — Conv5_medium, Conv3_lean
  [x] models/get_model.py      — new name strings
  [x] utils/general_utils.py   — laptop local_path + credentials (redact in zip)
  [x] utils/communication.py — scp_file timeouts + error prints
  [x] device_handler.py        — done_setup assert fix
  [x] config_1.bash            — team cloud_ip, devices, optional verbose
  [x] config_2.bash            — exploration experiments 3–7
  [x] readme.txt               — this document

================================================================================
END OF readme.txt
================================================================================
