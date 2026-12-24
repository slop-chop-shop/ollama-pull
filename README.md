# Ollama Model Pull Automation

A Bash script designed to automate bulk model downloads from the official **Ollama Library**. Built with strict fail-fast syntax protections (`set -euo pipefail`), colorized tracking logs, and a dynamic hardware circuit-breaker to safeguard underlying server operations.

---

## Key Features

* **Storage Circuit-Breaker**: Automatically samples host hardware space before every download. Aborts execution safely if free directory storage drops below **15 GB**.
* **Progress Diagnostics**: Employs real-time status tags (`[INFO]`, `[WARN]`, `[ERROR]`, `[OLLAMA]`) to trace terminal progress clearly.
* **Unified Post-Execution Report**: Outputs an automated execution summary matrix mapping successful vs. failed operations side-by-side upon completion.
* **Strict POSIX Safety Overrides**: Configured with `IFS=$'\n\t'` and shell execution barriers to guarantee space-delimited string string safety and prevent unbound variable errors.

---

## Inventory Model Manifest

The script comes pre-configured to sync an array of **37 distinct models** optimized for development, reasoning, and security tasks:

* **Reasoning / General**: `llama3.1:8b`, `llama3.2:3b`, `llama3:8b`, `gemma3:4b`, `gemma3:12b`, `gemma4:12b`, `mistral:7b`, `zephyr:7b`
* **Development / Coding**: `codellama:7b`, `codellama:13b`, `deepseek-coder:1.3b`, `deepseek-coder:6.7b`, `deepseek-coder-v2:16b`, `deepcoder:1.5b`, `deepcoder:14b`, `qwen2.5-coder:7b`, `qwen2.5-coder:14b`
* **Enterprise & Security**: `granite4:3b`, `granite3.1-moe:3b`, `granite3.1-moe:1b`, `ministral-3:8b`, `ministral-3:14b`
* **Lightweight & Specialized**: `smollm2:1.7b`, `phi3:3.8b`, `phi3:14b`, `phi4:14b`, `qwen2.5:7b`, `qwen2.5:14b`, `qwen3-vl:8b`, `qwen3:8b`, `qwen3:14b`, `qwen3.5:9b`, `neural-chat:7b`, `olmo-3:7b`, `ornith:9b`, `deepseek-r1:8b`, `deepseek-r1:14b`

---

## Prerequisites & Environment Verification

The script automatically performs pre-flight checks on its host workspace. Ensure your runtime station has access to the following native system tools:

1. **Ollama Service Running**: The underlying daemon must be active. (`systemctl status ollama` or local desktop client active).
2. **Core System Binaries**: The tracking ecosystem requires `df`, `awk`, and `sed` utilities (pre-installed natively on most Linux distributions like Fedora/Ubuntu).

---

## Deployment Instructions

### 1. Setup Execution Rights
Authorize execution rules on your machine:
```bash
chmod +x ollama-pull.sh
```

### 2. Launch the Processing Engine
Execute the script from your terminal:
```bash
./ollama-pull.sh
```

---

## Runtime Operational Logistics

1. **Verification**: Script runs `verify_environment`. Missing variables or tools halt execution instantly to stop partial pipeline runs.
2. **Hardware Space Validation**: The function `get_available_space` monitors storage. If storage maps under 15GB, a unique exit status marker (`return 99`) is broadcasted, breaking the downloader loop immediately.
3. **Download Phase**: Invokes `ollama pull model_name`. Successful downloads populate `SUCCESS_LIST` registers; breaks populate `FAILED_LIST`.
4. **Summary Matrix Output**: Displays a neat ledger of items successfully brought down alongside failed entities for immediate administrative review.

---

## Script Customization

If you want to alter the strict threshold parameters or clean out particular model versions, adjust the **Global Variables** inside Section 2 of the script file:
* **Storage Limits**: Alter `readonly MIN_SPACE_GB=15` to adjust safety tolerances.
* **Tracking Collections**: Modify the values inside the `readonly MODELS=( ... )` bash block array to explicitly add or subtract specific text models.
