# Ollama Model Pull Automation

A Bash script designed to automate bulk model downloads and updates from the official **Ollama Library**. Built with strict fail-fast protections (`set -euo pipefail`), pre/post model ID comparison, colorized progress logs, and a configurable disk space check to safeguard host storage.

---

## Key Features

- **Configurable Disk Guard**: Samples available space via `df -BG .` before each pull and stops cleanly if free space drops below `MIN_SPACE_GB` (default: **15 GB**).
- **Update Detection**: Compares each model's local ID (`ollama list`) before and after `ollama pull` to distinguish between newly installed, updated, and already-current models.
- **Progress Diagnostics**: Uses real-time status prefixes (`[INFO]`, `[WARN]`, `[ERROR]`, `[OLLAMA]`) to trace terminal progress.
- **Post-Execution Report**: Prints a sequential summary listing totals and details for updated/newly installed, already-current, and failed models.
- **Bash Safety Flags**: Configured with `set -euo pipefail` and `IFS=$'\n\t'` to fail fast on errors/pipes, guard against unbound variables, and safely handle whitespace in strings.

---

## Inventory Model Manifest

The script is pre-configured to sync **37 distinct models** in `readonly MODELS=( ... )`:

- **Reasoning / General**: `llama3.1:8b`, `llama3.2:3b`, `llama3:8b`, `gemma3:4b`, `gemma3:12b`, `gemma4:12b`, `mistral:7b`, `zephyr:7b`, `deepseek-r1:8b`, `deepseek-r1:14b`
- **Development / Coding**: `codellama:7b`, `codellama:13b`, `deepseek-coder:1.3b`, `deepseek-coder:6.7b`, `deepseek-coder-v2:16b`, `deepcoder:1.5b`, `deepcoder:14b`, `qwen2.5-coder:7b`, `qwen2.5-coder:14b`
- **Enterprise & Security**: `granite4:3b`, `granite3.1-moe:3b`, `granite3.1-moe:1b`, `ministral-3:8b`, `ministral-3:14b`
- **Lightweight, Vision & Specialized**: `smollm2:1.7b`, `phi3:3.8b`, `phi3:14b`, `phi4:14b`, `qwen2.5:7b`, `qwen2.5:14b`, `qwen3-vl:8b`, `qwen3:8b`, `qwen3:14b`, `qwen3.5:9b`, `neural-chat:7b`, `olmo-3:7b`, `ornith:9b`

---

## Dependencies

Ensure your system has the following tools and runtime state before running the script:

1. **Bash 4+**: Required for indexed arrays and `set -o pipefail`.
2. **Core System Binaries**: `ollama`, `df` (GNU `df` with `-BG` support, standard on Linux distributions), `awk`, and `sed`.
3. **Running Ollama Service**: The Ollama daemon must be active and reachable (e.g., `systemctl status ollama` or a running local client), with network access to pull models.

---

## Deployment Instructions

### 1. Make the Script Executable
chmod +x ollama-pull.sh

### 2. Run the Script
./ollama-pull.sh

---

## Runtime Operational Flow

1. **Verification**: `verify_environment` confirms that `ollama`, `df`, `awk`, and `sed` are available in `PATH`. If any binary is missing, the script logs an error and exits immediately.
2. **Disk Space Check**: `get_available_space` checks free space in the current working directory. If free space is below `MIN_SPACE_GB` (default: `15`), `pull_model` returns exit code `99` and breaks out of the download loop.
3. **Download & ID Comparison**: Captures the existing model ID via `get_model_id` before running `ollama pull <model>`.
   - New or changed IDs are appended to `SUCCESS_UPDATED` (labeled `New Install` or `Updated`).
   - Unchanged IDs are appended to `SUCCESS_CURRENT`.
   - Failed pulls are appended to `FAILED_LIST`.
4. **Summary Report**: `print_summary_report` outputs total attempted models followed by sequential lists for `SUCCESS_UPDATED`, `SUCCESS_CURRENT`, and `FAILED_LIST` (if any).

---

## Script Customization

To adjust thresholds or the model list, edit the **Global Variables** in Section 2 of the script:

- **Storage Limit**: Change `readonly MIN_SPACE_GB=15` to your preferred minimum free space threshold (in GB).
- **Model List**: Add or remove entries inside the `readonly MODELS=( ... )` array.
