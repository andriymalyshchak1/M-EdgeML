import os
import random
import numpy as np
import torch


def get_hw_info(hw_type, device_number=None):
    if hw_type == 'rpi':
        password = "1Mb9Aj1M"
    elif hw_type == 'mc1':
        password = "3So3Nd5L"
    elif hw_type.split('_')[0] == 'laptop':
        password = "SilverFox9!!!"  # TODO: put your macOS login password here
        username = "cindeyxiao"
        local_path = "/Users/cindeyxiao/ece_361e_fl_runtime"
    else:
        print("[!] ERROR wrong device type.")
        return None

    if device_number is not None:
        device_number_str = str(device_number).zfill(2)
        return password, "student", f"/home/student/ece_361e_fl/logs", f"sld-{hw_type}-{device_number_str}.ece.utexas.edu"
    elif hw_type == 'rpi' or hw_type == 'mc1':
        return password, "student", f"/home/student/ece_361e_fl/files/"
    elif hw_type.split('_')[0] == "laptop":
        return password, username, f"{local_path}/files{hw_type.split('_')[1]}/"


def get_loss_func(loss_name):
    if loss_name == "cross_entropy":
        return torch.nn.CrossEntropyLoss()


def seed_everything(seed=42, verbose=False):
    """
    Sets seed for all the possible sources of randomness to ensure reproducibility.

    Parameters:
        seed (int): The seed value to be set.
    """

    # Set the seed for Python's random module
    random.seed(seed)

    # Set the seed for Python's hash-based operations
    os.environ['PYTHONHASHSEED'] = str(seed)

    # Set the seed for numpy operations
    np.random.seed(seed)

    # Set the seed for PyTorch operations
    torch.manual_seed(seed)

    # Set the seed for PyTorch GPU operations if available
    if torch.cuda.is_available():
        torch.cuda.manual_seed(seed)

        # Ensuring deterministic behavior in PyTorch for certain cudnn algorithms
        torch.backends.cudnn.deterministic = True
        torch.backends.cudnn.benchmark = False
    if verbose:
        print(f"[+] Seeds for all randomness sources set to: {seed}")
