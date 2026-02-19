import yaml
import subprocess

with open("config.yaml", "r") as f:
    cfg = yaml.safe_load(f)

cmd = [
    "python3", "-m", "sglang_router.launch_router",
    "--pd-disaggregation",
    "--host", cfg["router"]["host"],
    "--port", str(cfg["router"]["port"]),
]

for node in cfg.get("prefill_nodes", []):
    cmd += ["--prefill", f"http://{node['ip']}:{node['port']}"]

for node in cfg.get("decode_nodes", []):
    cmd += ["--decode", f"http://{node['ip']}:{node['port']}"]

print("Run cmd:\n", " ".join(cmd))
subprocess.run(cmd)

