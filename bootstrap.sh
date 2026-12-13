#!/usr/bin/env bash
# =============================================================================
# Dotfiles Bootstrap Script (Fedora + Ansible + GNU Stow + Bitwarden SSH)
# =============================================================================
# One-line install:
#   curl -fsSL https://raw.githubusercontent.com/Segandrea/dotfiles/main/bootstrap.sh | bash
#
# Usage:
#   ./bootstrap.sh [options]
#
# Options:
#   --branch <name>     Git branch to clone (default: main)
#   --tags <tags>       Comma-separated Ansible tags to run (e.g. dotfiles,gnome)
#   --bw-item <name>    Bitwarden SSH Key item name or ID for GitHub
#   --skip-ansible      Skip the Ansible playbook run
#   --skip-ssh          Skip Bitwarden SSH key setup and git remote switch
#   --only-ssh          Run only Bitwarden SSH key setup and git remote switch
#   -h, --help          Show this help message

set -euo pipefail

# -----------------------------------------------------------------------------
# Configuration (override via environment variables or CLI flags)
# -----------------------------------------------------------------------------
REPO_HTTPS_URL="${DOTFILES_HTTPS_URL:-https://github.com/Segandrea/dotfiles.git}"
REPO_SSH_URL="${DOTFILES_SSH_URL:-git@github.com:Segandrea/dotfiles.git}"
REPO_BRANCH="${DOTFILES_BRANCH:-main}"
WORKSPACES_DIR="${WORKSPACES_DIR:-${HOME}/Workspaces}"
DOTFILES_DIR="${DOTFILES_DIR:-${WORKSPACES_DIR}/dotfiles}"
BW_GITHUB_SSH_ITEM="${BW_GITHUB_SSH_ITEM:-}"
BW_SERVER="${BW_SERVER:-}"
SSH_KEY_NAME="${SSH_KEY_NAME:-}"

ANSIBLE_TAGS=""
SKIP_ANSIBLE=false
SKIP_SSH=false
BW_UNLOCKED_BY_SCRIPT=false

# -----------------------------------------------------------------------------
# Logging helpers
# -----------------------------------------------------------------------------
if [[ -t 1 ]] && command -v tput >/dev/null 2>&1; then
    RED="$(tput setaf 1)"
    GREEN="$(tput setaf 2)"
    YELLOW="$(tput setaf 3)"
    BLUE="$(tput setaf 4)"
    BOLD="$(tput bold)"
    RESET="$(tput sgr0)"
else
    RED="" GREEN="" YELLOW="" BLUE="" BOLD="" RESET=""
fi

log_info() { printf '%s[INFO]%s %s\n' "${BLUE}" "${RESET}" "$*"; }
log_ok()   { printf '%s[OK]%s   %s\n' "${GREEN}" "${RESET}" "$*"; }
log_warn() { printf '%s[WARN]%s %s\n' "${YELLOW}" "${RESET}" "$*" >&2; }
log_err()  { printf '%s[ERR]%s  %s\n' "${RED}" "${RESET}" "$*" >&2; }

# -----------------------------------------------------------------------------
# Cleanup trap (always lock Bitwarden if we unlocked it)
# -----------------------------------------------------------------------------
cleanup() {
    if [[ "${BW_UNLOCKED_BY_SCRIPT}" == "true" ]] && command -v bw >/dev/null 2>&1; then
        bw lock >/dev/null 2>&1 || true
    fi
    unset BW_SESSION || true
}
trap cleanup EXIT

# -----------------------------------------------------------------------------
# Argument parsing
# -----------------------------------------------------------------------------
usage() {
    sed -n '2,18p' "$0" 2>/dev/null || cat <<'EOF'
Usage: bootstrap.sh [options]
  --branch <name>     Git branch to clone (default: main)
  --tags <tags>       Comma-separated Ansible tags (e.g. dotfiles,gnome)
  --bw-item <name>    Bitwarden SSH Key item name or ID for GitHub
  --skip-ansible      Skip running the Ansible playbook
  --skip-ssh          Skip Bitwarden SSH key setup and git remote switch
  --only-ssh          Run only Bitwarden SSH key setup and git remote switch
  -h, --help          Show this help message
EOF
}

parse_args() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --branch)
                REPO_BRANCH="${2:?--branch requires a value}"
                shift 2
                ;;
            --tags)
                ANSIBLE_TAGS="${2:?--tags requires a value}"
                shift 2
                ;;
            --bw-item)
                BW_GITHUB_SSH_ITEM="${2:?--bw-item requires a value}"
                shift 2
                ;;
            --skip-ansible)
                SKIP_ANSIBLE=true
                shift
                ;;
            --skip-ssh)
                SKIP_SSH=true
                shift
                ;;
            --only-ssh)
                SKIP_ANSIBLE=true
                SKIP_SSH=false
                shift
                ;;
            -h|--help)
                usage
                exit 0
                ;;
            *)
                log_err "Unknown option: $1"
                usage
                exit 1
                ;;
        esac
    done
}

# -----------------------------------------------------------------------------
# Preflight checks
# -----------------------------------------------------------------------------
preflight_checks() {
    if [[ "${EUID}" -eq 0 ]]; then
        log_err "Do not run this script as root. It will prompt for sudo when needed."
        exit 1
    fi

    if [[ -r /etc/os-release ]]; then
        # shellcheck disable=SC1091
        source /etc/os-release
    fi

    if [[ "${ID:-}" != "fedora" ]]; then
        log_err "This bootstrap currently targets Fedora Linux only (detected: ${ID:-unknown})."
        exit 1
    fi
}

# -----------------------------------------------------------------------------
# Step 1: Install Git + Ansible and clone dotfiles repository
# -----------------------------------------------------------------------------
install_bootstrap_deps() {
    local missing=()
    command -v git >/dev/null 2>&1 || missing+=(git)
    command -v ansible-playbook >/dev/null 2>&1 || missing+=(ansible)

    if ! rpm -q python3-libdnf5 >/dev/null 2>&1; then
        missing+=(python3-libdnf5)
    fi

    if [[ "${#missing[@]}" -gt 0 ]]; then
        log_info "Installing bootstrap dependencies via DNF: ${missing[*]}"
        sudo dnf install -y "${missing[@]}"
        log_ok "Bootstrap dependencies installed."
    else
        log_ok "Bootstrap dependencies (git, ansible, python3-libdnf5) already present."
    fi
}

clone_dotfiles_repo() {
    mkdir -p "${WORKSPACES_DIR}"

    if [[ -d "${DOTFILES_DIR}/.git" ]]; then
        log_ok "Dotfiles repository already exists at ${DOTFILES_DIR}."
    else
        log_info "Cloning dotfiles (${REPO_BRANCH}) into ${DOTFILES_DIR}..."
        git clone --branch "${REPO_BRANCH}" "${REPO_HTTPS_URL}" "${DOTFILES_DIR}"
        log_ok "Dotfiles repository cloned."
    fi
}

# -----------------------------------------------------------------------------
# Step 2: Run Ansible playbook (packages, stow, GNOME)
# -----------------------------------------------------------------------------
run_ansible_playbook() {
    local ansible_dir="${DOTFILES_DIR}/ansible"

    log_info "Installing required Ansible Galaxy collections..."
    ansible-galaxy collection install -r "${ansible_dir}/requirements.yml"

    local cmd=(
        ansible-playbook
        -i "${ansible_dir}/inventory.ini"
        "${ansible_dir}/site.yml"
        --ask-become-pass
    )

    if [[ -n "${ANSIBLE_TAGS}" ]]; then
        cmd+=(--tags "${ANSIBLE_TAGS}")
    fi

    log_info "Running Ansible playbook (you will be prompted for your sudo password)..."
    (
        cd "${ansible_dir}"
        "${cmd[@]}"
    )
    log_ok "Ansible provisioning completed."
}

# -----------------------------------------------------------------------------
# Step 3: Fetch GitHub SSH key from Bitwarden (native SSH Key item, type 5)
#         and switch dotfiles git remote to SSH
# -----------------------------------------------------------------------------
ensure_bitwarden_tools() {
    export PATH="/usr/local/bin:${HOME}/.local/bin:${PATH}"

    if ! command -v jq >/dev/null 2>&1; then
        log_info "Installing jq..."
        sudo dnf install -y jq
    fi

    if ! command -v bw >/dev/null 2>&1; then
        log_info "Bitwarden CLI (bw) not found; installing to /usr/local/bin/bw..."
        command -v unzip >/dev/null 2>&1 || sudo dnf install -y unzip
        local tmp_zip
        tmp_zip="$(mktemp /tmp/bw-cli.XXXXXX.zip)"
        curl -fsSL "https://vault.bitwarden.com/download/?app=cli&platform=linux" -o "${tmp_zip}"
        sudo unzip -o -q "${tmp_zip}" -d /usr/local/bin
        sudo chmod 0755 /usr/local/bin/bw
        rm -f "${tmp_zip}"
        log_ok "Bitwarden CLI installed."
    fi
}

unlock_bitwarden() {
    local status
    status="$(bw status | jq -r '.status')"

    if [[ "${status}" == "unauthenticated" ]]; then
        if [[ -n "${BW_SERVER}" ]]; then
            bw config server "${BW_SERVER}"
        else
            local custom_server=""
            printf '\n'
            read -r -p "Bitwarden server URL (press Enter for default bitwarden.com, e.g. https://vault.bitwarden.eu): " custom_server
            if [[ -n "${custom_server}" ]]; then
                bw config server "${custom_server}"
            fi
        fi

        log_info "Logging in to Bitwarden..."
        BW_SESSION="$(bw login --raw || true)"
        if [[ -z "${BW_SESSION}" ]]; then
            BW_SESSION="$(bw unlock --raw)"
        fi
        export BW_SESSION
        BW_UNLOCKED_BY_SCRIPT=true
    elif [[ "${status}" == "locked" ]]; then
        log_info "Unlocking Bitwarden vault..."
        BW_SESSION="$(bw unlock --raw)"
        export BW_SESSION
        BW_UNLOCKED_BY_SCRIPT=true
    elif [[ "${status}" == "unlocked" ]]; then
        if [[ -z "${BW_SESSION:-}" ]]; then
            log_info "Obtaining Bitwarden session token..."
            BW_SESSION="$(bw unlock --raw)"
            export BW_SESSION
            BW_UNLOCKED_BY_SCRIPT=true
        fi
    else
        log_err "Unexpected Bitwarden status: ${status}"
        return 1
    fi

    log_info "Syncing Bitwarden vault..."
    bw sync >/dev/null
    log_ok "Bitwarden vault unlocked and synced."
}

select_bitwarden_ssh_item() {
    local item_json=""

    if [[ -n "${BW_GITHUB_SSH_ITEM}" ]]; then
        log_info "Fetching Bitwarden item '${BW_GITHUB_SSH_ITEM}'..."
        item_json="$(bw get item "${BW_GITHUB_SSH_ITEM}")"
        printf '%s' "${item_json}"
        return 0
    fi

    # List native Bitwarden SSH Key items (item type == 5)
    local items_tsv
    items_tsv="$(bw list items | jq -r '.[] | select(.type == 5) | "\(.id)\t\(.name)"')"

    if [[ -z "${items_tsv}" ]]; then
        log_warn "No native Bitwarden SSH Key items (type 5) were found in your vault."
        local manual_name=""
        read -r -p "Enter Bitwarden item name/ID manually (or press Enter to skip SSH setup): " manual_name
        if [[ -z "${manual_name}" ]]; then
            return 1
        fi
        bw get item "${manual_name}"
        return 0
    fi

    local ids=()
    local names=()
    while IFS=$'\t' read -r id name; do
        [[ -n "${id}" ]] || continue
        ids+=("${id}")
        names+=("${name}")
    done <<< "${items_tsv}"

    local chosen_id=""
    if [[ "${#ids[@]}" -eq 1 ]]; then
        local confirm=""
        read -r -p "Found SSH Key item '${names[0]}'. Use this key for GitHub? [Y/n]: " confirm
        if [[ "${confirm,,}" =~ ^n ]]; then
            return 1
        fi
        chosen_id="${ids[0]}"
    else
        printf '\n%sAvailable Bitwarden SSH Key items:%s\n' "${BOLD}" "${RESET}" >&2
        local i
        for i in "${!names[@]}"; do
            printf '  %d) %s\n' "$((i + 1))" "${names[$i]}" >&2
        done

        local choice=""
        while true; do
            read -r -p "Select the GitHub SSH Key item [1-${#names[@]}] (or 'q' to skip): " choice
            if [[ "${choice,,}" == "q" ]]; then
                return 1
            fi
            if [[ "${choice}" =~ ^[0-9]+$ ]] && (( choice >= 1 && choice <= ${#names[@]} )); then
                chosen_id="${ids[$((choice - 1))]}"
                break
            fi
            log_warn "Invalid selection. Please enter a number between 1 and ${#names[@]}."
        done
    fi

    bw get item "${chosen_id}"
}

install_github_ssh_key() {
    printf '\n'
    local proceed=""
    read -r -p "Set up GitHub SSH key from Bitwarden and switch dotfiles remote to SSH? [Y/n]: " proceed
    if [[ "${proceed,,}" =~ ^n ]]; then
        log_info "Skipping Bitwarden SSH setup. You can run it later with: ${DOTFILES_DIR}/bootstrap.sh --only-ssh"
        return 0
    fi

    ensure_bitwarden_tools
    unlock_bitwarden

    local item_json
    if ! item_json="$(select_bitwarden_ssh_item)"; then
        log_warn "SSH key setup skipped."
        return 0
    fi

    local private_key public_key
    private_key="$(printf '%s' "${item_json}" | jq -r '.sshKey.privateKey // empty')"
    public_key="$(printf '%s' "${item_json}" | jq -r '.sshKey.publicKey // empty')"

    if [[ -z "${private_key}" ]]; then
        log_err "Selected Bitwarden item does not contain sshKey.privateKey."
        log_err "Make sure it is a native Bitwarden 'SSH Key' item (type 5)."
        return 1
    fi

    # Pick a sensible default filename based on the public key algorithm
    local default_key_name="id_ed25519"
    case "${public_key}" in
        ssh-ed25519*)   default_key_name="id_ed25519" ;;
        ssh-rsa*)       default_key_name="id_rsa" ;;
        ecdsa-sha2-*)   default_key_name="id_ecdsa" ;;
        *)              default_key_name="id_github" ;;
    esac

    local key_name="${SSH_KEY_NAME}"
    if [[ -z "${key_name}" ]]; then
        read -r -p "SSH key filename under ~/.ssh/ [${default_key_name}]: " key_name
        key_name="${key_name:-${default_key_name}}"
    fi

    local ssh_dir="${HOME}/.ssh"
    local priv_path="${ssh_dir}/${key_name}"
    local pub_path="${priv_path}.pub"

    mkdir -p "${ssh_dir}"
    chmod 700 "${ssh_dir}"

    if [[ -e "${priv_path}" ]]; then
        local overwrite=""
        read -r -p "${priv_path} already exists. Overwrite it? [y/N]: " overwrite
        if [[ ! "${overwrite,,}" =~ ^y ]]; then
            log_warn "Keeping existing ${priv_path}."
        else
            (
                umask 077
                printf '%s\n' "${private_key}" > "${priv_path}"
            )
            chmod 600 "${priv_path}"
            if [[ -n "${public_key}" ]]; then
                printf '%s\n' "${public_key}" > "${pub_path}"
                chmod 644 "${pub_path}"
            fi
            log_ok "Wrote SSH key pair to ${priv_path} and ${pub_path}."
        fi
    else
        (
            umask 077
            printf '%s\n' "${private_key}" > "${priv_path}"
        )
        chmod 600 "${priv_path}"
        if [[ -n "${public_key}" ]]; then
            printf '%s\n' "${public_key}" > "${pub_path}"
            chmod 644 "${pub_path}"
        fi
        log_ok "Wrote SSH key pair to ${priv_path} and ${pub_path}."
    fi

    # Configure ~/.ssh/config for github.com if not already defined
    local ssh_config="${ssh_dir}/config"
    if [[ ! -f "${ssh_config}" ]] || ! grep -qE '^[[:space:]]*Host[[:space:]]+github\.com([[:space:]]|$)' "${ssh_config}"; then
        (
            umask 077
            cat >> "${ssh_config}" <<EOF

Host github.com
    HostName github.com
    User git
    IdentityFile ${priv_path}
    IdentitiesOnly yes
EOF
        )
        chmod 600 "${ssh_config}"
        log_ok "Added Host github.com entry to ${ssh_config}."
    fi

    # Add GitHub host key to known_hosts if missing
    local known_hosts="${ssh_dir}/known_hosts"
    touch "${known_hosts}"
    chmod 644 "${known_hosts}"
    if ! ssh-keygen -F github.com -f "${known_hosts}" >/dev/null 2>&1; then
        log_info "Adding github.com host key to ${known_hosts}..."
        ssh-keyscan -t ed25519 github.com 2>/dev/null >> "${known_hosts}" || true
    fi

    # Verify GitHub SSH authentication (GitHub returns exit code 1 on success)
    log_info "Testing SSH authentication with GitHub..."
    local ssh_test_output=""
    ssh_test_output="$(ssh -T -o StrictHostKeyChecking=accept-new git@github.com 2>&1 || true)"
    if grep -qi "successfully authenticated" <<< "${ssh_test_output}"; then
        log_ok "GitHub SSH authentication succeeded!"
    else
        log_warn "Could not verify GitHub SSH authentication automatically:"
        printf '  %s\n' "${ssh_test_output}" >&2
    fi

    # Switch dotfiles git remote from HTTPS to SSH
    if [[ -d "${DOTFILES_DIR}/.git" ]]; then
        git -C "${DOTFILES_DIR}" remote set-url origin "${REPO_SSH_URL}"
        log_ok "Updated ${DOTFILES_DIR} remote 'origin' to ${REPO_SSH_URL}."
    else
        log_warn "Dotfiles directory ${DOTFILES_DIR} is not a git repo; skipping remote update."
    fi
}

# -----------------------------------------------------------------------------
# Main entry point (wrapped in a function so curl | bash reads the whole script)
# -----------------------------------------------------------------------------
main() {
    # When executed via `curl ... | bash`, stdin is the pipe.
    # Reattach stdin to the controlling terminal so interactive prompts work.
    if [[ ! -t 0 && -r /dev/tty ]]; then
        exec </dev/tty
    fi

    parse_args "$@"
    preflight_checks

    if [[ "${SKIP_ANSIBLE}" == "false" ]]; then
        install_bootstrap_deps
        clone_dotfiles_repo
        run_ansible_playbook
    fi

    if [[ "${SKIP_SSH}" == "false" ]]; then
        install_github_ssh_key
    fi

    printf '\n'
    log_ok "All done! Restart your shell (or run 'exec bash') to load the new environment."
}

main "$@"
