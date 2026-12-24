#!/bin/bash
##########################################################################################################
#
# Purpose:  Automate pulling and updating models from Ollama with progress tracking,
#           pre/post ID comparison to detect updates, and disk space safety checks.
#           Prints a comprehensive summary report upon completion.
#
# Date:     10.20.2026
# Author:   slop chop shop (Enhanced)
#
# ==============================================================================
# 1. GLOBAL CONFIGURATIONS & ENVIRONMENT SETTINGS
# ==============================================================================
set -euo pipefail # Fail immediately on syntax bugs, unbound vars, or broken pipes
IFS=$'\n\t'       # Safe internal separator configuration

# ==============================================================================
# 2. GLOBAL VARIABLES & CONSTANTS (Declared at top)
# ==============================================================================
readonly SCRIPT_NAME=$(basename "$0")

# Colorized console layout modifiers
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[0;33m'
readonly BLUE='\033[0;34m'
readonly CYAN='\033[0;36m'
readonly NC='\033[0m'

# Application specific requirements
readonly MIN_SPACE_GB=15

# Global execution collections
readonly MODELS=(
# Global execution collections
readonly MODELS=(
    "codellama:7b"
    "codellama:13b"
    "deepseek-r1:8b"
    "deepseek-r1:14b"
    "deepseek-coder:1.3b"
    "deepseek-coder:6.7b"
    "deepseek-coder-v2:16b"
    "deepcoder:1.5b"
    "deepcoder:14b"
    "llama3.1:8b"
    "llama3.2:3b"
    "llama3:8b"
    "gemma3:4b"
    "gemma3:12b"
    "gemma4:12b"
    "granite4:3b"
    "granite3.1-moe:3b"
    "granite3.1-moe:1b"
    "ministral-3:8b"
    "ministral-3:14b"
    "mistral:7b"
    "neural-chat:7b"
    "olmo-3:7b"
    "ornith:9b"
    "phi3:3.8b"
    "phi3:14b"
    "phi4:14b"
    "qwen2.5:7b"
    "qwen2.5:14b"
    "qwen2.5-coder:7b"
    "qwen2.5-coder:14b"
    "qwen3-vl:8b"
    "qwen3:8b"
    "qwen3:14b"
    "qwen3.5:9b"
    "smollm2:1.7b"
    "zephyr:7b"
)

# Stateful variables (Mutable report tracking registers)
SUCCESS_UPDATED=()
SUCCESS_CURRENT=()
FAILED_LIST=()

# ==============================================================================
# 3. UTILITY & HELPER FUNCTIONS
# ==============================================================================

log_info()    { echo -e "${GREEN}[INFO]${NC} $*"; }
log_warn()    { echo -e "${YELLOW}[WARN]${NC} $*" >&2; }
log_error()   { echo -e "${RED}[ERROR]${NC} $*" >&2; }
log_status()  { echo -e "${BLUE}[OLLAMA]${NC} $*"; }

# Verifies underlying environmental binary dependencies exist
verify_environment() {
    local dep
    for dep in ollama df awk sed; do
        if ! command -v "$dep" &>/dev/null; then
            log_error "Missing underlying component tracking dependency: $dep"
            exit 1
        fi
    done
}

# Calculated evaluation of safe workspace hardware storage
get_available_space() {
    df -BG . | awk 'NR==2 {print $4}' | sed 's/G//'
}

# Queries local Ollama daemon for a model's unique cryptographic ID/digest
get_model_id() {
    local target_model="$1"
    # ollama list format -> NAME:TAG    ID    SIZE    MODIFIED
    ollama list 2>/dev/null | awk -v m="$target_model" '$1 == m {print $2}'
}

# Dedicated execution task block isolating system deployment scopes
pull_model() {
    local target_model="$1"
    local free_space
    free_space=$(get_available_space)

    # Safety structural barrier condition check
    if [ "$free_space" -lt "$MIN_SPACE_GB" ]; then
        log_error "Low disk space threshold crossed! Only ${free_space} GB left."
        log_warn "Halting automation runner safely to save server operations."
        return 99 # Unique exit marker indicating storage hardware abort
    fi

    # Capture model ID prior to pull operation
    local old_id
    old_id=$(get_model_id "$target_model")

    log_status "Checking [${target_model}]... (${free_space} GB available)"

    # Process management and state tracking logic
    if ollama pull "$target_model"; then
        # Capture model ID post pull operation
        local new_id
        new_id=$(get_model_id "$target_model")

        if [ -z "$old_id" ]; then
            log_info "Successfully installed new model: $target_model"
            SUCCESS_UPDATED+=("$target_model (New Install)")
        elif [ "$old_id" != "$new_id" ]; then
            log_info "Successfully updated: $target_model (ID changed)"
            SUCCESS_UPDATED+=("$target_model (Updated)")
        else
            log_info "Already up to date: $target_model"
            SUCCESS_CURRENT+=("$target_model")
        fi
    else
        log_error "Download/Update aborted: $target_model"
        FAILED_LIST+=("$target_model")
    fi
    echo "--------------------------------------------------"
    return 0
}

# Outputs a formatted post-execution evaluation matrix
print_summary_report() {
    echo -e "\n=================================================="
    echo "               AUTOMATION REPORT                  "
    echo "=================================================="
    echo "Total Attempted: ${#MODELS[@]}"
    echo "Updated / Newly Installed: ${#SUCCESS_UPDATED[@]}"
    for item in "${SUCCESS_UPDATED[@]}"; do
        echo -e "  ${GREEN}⚡${NC} $item"
    done

    echo -e "\nAlready Current (No Changes): ${#SUCCESS_CURRENT[@]}"
    for item in "${SUCCESS_CURRENT[@]}"; do
        echo -e "  ${CYAN}—${NC} $item"
    done

    if [ ${#FAILED_LIST[@]} -ne 0 ]; then
        echo -e "\nFailed Operations (${#FAILED_LIST[@]}):"
        for item in "${FAILED_LIST[@]}"; do
            echo -e "  ${RED}✗${NC} $item"
        done
        echo -e "\n${YELLOW}Tip:${NC} Verify the correct naming schemas on the official Ollama library site."
    else
        echo -e "\n${GREEN}✓  All targets verified successfully with zero errors.${NC}"
    fi
    echo "=================================================="
}

# ==============================================================================
# 4. MAIN EXECUTION ROUTINE
# ==============================================================================
main() {
    verify_environment

    echo -e "\n=================================================="
    log_info "Initializing task (${#MODELS[@]} targets total)..."
    echo "=================================================="

    local model
    for model in "${MODELS[@]}"; do
        # Call pull function and catch standard space abort code triggers
        pull_model "$model" || {
            local exit_status=$?
            if [ "$exit_status" -eq 99 ]; then
                break
            fi
        }
    done

    print_summary_report
}

# Safely invoke execution pipeline context passing application parameters
main "$@"
  
