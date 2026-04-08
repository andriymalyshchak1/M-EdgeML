#!/bin/bash

# =============================================================================
# M1.Exploration — Competition-Oriented Experiment Design (Non-IID Only)
# =============================================================================
# Baseline (Exp 2): conv5small, LR=0.01, 1 local epoch, non-IID, FedAvg
#
# Strategy: Systematically explore the LR / model / epoch space to find
#           configurations that (a) converge fastest to 90% and (b) use the
#           least energy per round — the two M3 competition objectives.
#
# Each experiment modifies at least 2 of {learning_rate, model, local_epochs}.
# =============================================================================

############### TODO CHANGE — update for your team's devices and VPN IP
cloud_ip="172.29.203.21"

declare -a devices_configs=(
# hw_type | host | port | cuda_name
  "rpi sld-rpi-21.ece.utexas.edu 9090 cpu"
  "mc1 sld-mc1-21.ece.utexas.edu 9090 cpu"
)
############### TODO END CHANGE

# --- Experiment matrix (all non-IID, FedAvg) ---
# Format: experiment | run | data_iid | model_name | learning_rate | local_epochs_rpi | local_epochs_mc1
#
# Exp 3: Push LR + epochs with baseline model → fast convergence candidate
# Exp 4: Lean 3-layer model + moderate LR + 2 epochs → speed & energy champion candidate
# Exp 5: Medium model + higher LR + 2 epochs → capacity vs. speed tradeoff
# Exp 6: Lean model + aggressive LR + 3 epochs → max speed push
# Exp 7: Full Conv5 + higher LR → upper bound on model capacity benefit

declare -a experiment_configs=(
  "3 1 false conv5small  0.05 3 3"
  "4 1 false conv3lean   0.03 2 2"
  "5 1 false conv5medium 0.05 2 2"
  "6 1 false conv3lean   0.05 3 3"
  "7 1 false conv5       0.05 2 2"
)

loss_func_name="cross_entropy"
loss_type="fedavg"
mu=1.0
beta=10.0
verbose='false'
laptop_number='laptop_1'
cloud_port="9090"
cloud_cuda="cpu"
comm_rounds=30
num_devices=2

for experiment_config in "${experiment_configs[@]}"
do
  read -a exp_config <<< "$experiment_config"
  experiment="${exp_config[0]}"
  run="${exp_config[1]}"

  if [ "$run" -eq 1 ]; then
    seed=2
  elif [ "$run" -eq 2 ]; then
    seed=14
  elif [ "$run" -eq 3 ]; then
    seed=26
  else
    echo "Invalid run value. Please specify 1, 2, or 3."
    exit 1
  fi

  data_iid="${exp_config[2]}"
  model_name="${exp_config[3]}"
  learning_rate="${exp_config[4]}"
  local_epochs_rpi="${exp_config[5]}"
  local_epochs_mc1="${exp_config[6]}"

  declare -a dev_hw_types=()
  declare -a hosts=()
  declare -a ports=()
  declare -a cuda_names=()
  declare -a model_names=()
  declare -a dev_local_epochs=()

  dev_idx=0
  for devs_configs in "${devices_configs[@]}"
  do
    read -a dev_config <<< "$devs_configs"
    dev_hw_types+=("${dev_config[0]}")
    hosts+=("${dev_config[1]}")
    ports+=("${dev_config[2]}")
    cuda_names+=("${dev_config[3]}")
    model_names+=("$model_name")

    if [ "$dev_idx" -eq 0 ]; then
      dev_local_epochs+=("$local_epochs_rpi")
    else
      dev_local_epochs+=("$local_epochs_mc1")
    fi
    dev_idx=$((dev_idx + 1))
  done

  cloud_config_filename="cloud_cfg_exp${experiment}_run${run}.json"
  dev_config_filename="dev_cfg_exp${experiment}_run${run}.json"

  python generate_configs.py \
    --cloud_config_filename "${cloud_config_filename}" \
    --dev_config_filename "${dev_config_filename}" \
    --cloud_ip "${cloud_ip}" \
    --cloud_port "${cloud_port}" \
    --cloud_cuda "${cloud_cuda}" \
    --model_name "${model_name}" \
    --loss_func_name "${loss_func_name}" \
    --loss_type "${loss_type}" \
    --mu "${mu}" \
    --beta "${beta}" \
    --comm_rounds "${comm_rounds}" \
    --learning_rate "${learning_rate}" \
    --verbose "${verbose}" \
    --experiment "${experiment}" \
    --run "${run}" \
    --seed "${seed}" \
    --laptop_number "${laptop_number}" \
    --data_iid "${data_iid}" \
    --num_devices "${num_devices}" \
    --dev_hw_types "${dev_hw_types[*]}" \
    --hosts "${hosts[*]}" \
    --ports "${ports[*]}" \
    --cuda_names "${cuda_names[*]}" \
    --model_names "${model_names[*]}" \
    --dev_local_epochs "${dev_local_epochs[*]}"

  unset dev_hw_types hosts ports cuda_names model_names dev_local_epochs
done

echo ""
echo "===== Exploration configs generated (experiments 3-7) ====="
echo "Run order suggestion (priority by expected impact):"
echo "  1) Exp 6  — conv3lean,   LR=0.05, 3 epochs  (best speed candidate)"
echo "  2) Exp 4  — conv3lean,   LR=0.03, 2 epochs  (best energy candidate)"
echo "  3) Exp 3  — conv5small,  LR=0.05, 3 epochs  (aggressive baseline)"
echo "  4) Exp 5  — conv5medium, LR=0.05, 2 epochs  (capacity test)"
echo "  5) Exp 7  — conv5,       LR=0.05, 2 epochs  (upper bound)"
echo ""
echo "Each experiment takes ~2 hours. Run at least 3 for M1."
