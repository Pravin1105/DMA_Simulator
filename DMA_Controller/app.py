from pathlib import Path
import subprocess
import shutil
import sys

ROOT = Path(__file__).resolve().parent

RTL = ROOT / "rtl"
TB = ROOT / "tb"
SIM = ROOT / "sim"
LOGS = ROOT / "logs"
WAVE = ROOT / "waveforms"

SIM.mkdir(exist_ok=True)
LOGS.mkdir(exist_ok=True)
WAVE.mkdir(exist_ok=True)

# Remove old outputs
for f in [
    SIM / "dma_sim",
    WAVE / "dma.vcd",
    LOGS / "dma_report.txt"
]:
    if f.exists():
        f.unlink()

# Collect RTL files
rtl_files = sorted(str(f) for f in RTL.glob("*.v"))

compile_cmd = [
    "iverilog",
    "-g2012",
    "-o",
    str(SIM / "dma_sim"),
    str(TB / "dma_tb.v"),
] + rtl_files

print("=" * 60)
print("Compiling RTL...")
print("=" * 60)

result = subprocess.run(
    compile_cmd,
    capture_output=True,
    text=True
)

if result.returncode != 0:
    print(result.stderr)
    sys.exit(1)

print("Compilation Successful\n")

print("=" * 60)
print("Running Simulation...")
print("=" * 60)

result = subprocess.run(
    ["vvp", str(SIM / "dma_sim")],
    capture_output=True,
    text=True
)

# Print to terminal
print(result.stdout)

# Save log
log_file = LOGS / "dma_report.txt"

with open(log_file, "w") as f:
    f.write(result.stdout)

print("=" * 60)
print("Simulation Complete")
print("=" * 60)
print(f"Log      : {log_file}")
print(f"Waveform : {WAVE / 'dma.vcd'}")

if shutil.which("gtkwave"):
    ans = input("\nOpen GTKWave? (y/n): ")

    if ans.lower() == "y":
        subprocess.Popen(["gtkwave", str(WAVE / "dma.vcd")])