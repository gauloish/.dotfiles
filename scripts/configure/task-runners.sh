#!/usr/bin/env bash
# @id: configure/task-runners
# @name: Task Runners Configuration
# @order: 56
# @depends: install/task-runners
#
# Creates a user-local symlink (~/.local/bin/task -> /usr/bin/go-task) so that
# Fedora's go-task package can be invoked using the standard `task` command.

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../utils/core.sh
source "${SCRIPT_DIR}/../utils/core.sh"

readonly TASK_SOURCE_BIN="/usr/bin/go-task"
readonly TASK_TARGET_DIR="${HOME}/.local/bin"
readonly TASK_TARGET_LINK="${TASK_TARGET_DIR}/task"

# Checks whether the `task` symlink already points to Fedora's `go-task` binary.
#
# Globals:
#   TASK_SOURCE_BIN (string, read-only) - Expected target binary path.
#   TASK_TARGET_LINK (string, read-only) - Symlink path under ~/.local/bin.
# Arguments:
#   None
# Returns:
#   0 if the symlink exists and points to TASK_SOURCE_BIN; 1 otherwise.
is_task_symlink_configured() {
    [[ -L "${TASK_TARGET_LINK}" && "$(readlink "${TASK_TARGET_LINK}")" == "${TASK_SOURCE_BIN}" ]]
}

# Creates the ~/.local/bin/task symlink pointing to /usr/bin/go-task, backing up
# any conflicting file or symlink first.
#
# Globals:
#   TASK_SOURCE_BIN (string, read-only) - Expected target binary path.
#   TASK_TARGET_DIR (string, read-only) - Parent directory for user-local binaries.
#   TASK_TARGET_LINK (string, read-only) - Symlink path to create.
# Arguments:
#   None
# Returns:
#   0 on success; 1 if TASK_SOURCE_BIN is missing or not executable.
configure_task_symlink() {
    if [[ ! -x "${TASK_SOURCE_BIN}" ]]; then
        log_error "Expected go-task binary not found or not executable: ${TASK_SOURCE_BIN}"
        return 1
    fi

    if [[ -L "${TASK_TARGET_LINK}" || -e "${TASK_TARGET_LINK}" ]]; then
        backup_conflict_path "${TASK_TARGET_LINK}"
    fi

    if [[ ! -d "${TASK_TARGET_DIR}" ]]; then
        log_step "Creating directory ${TASK_TARGET_DIR}..."
        mkdir -p "${TASK_TARGET_DIR}"
    fi

    log_step "Linking ${TASK_TARGET_LINK} -> ${TASK_SOURCE_BIN}..."
    ln -s "${TASK_SOURCE_BIN}" "${TASK_TARGET_LINK}"
}

# Entry point for configuring task runner symlinks.
#
# Globals:
#   TASK_SOURCE_BIN (string, read-only) - Expected target binary path.
#   TASK_TARGET_LINK (string, read-only) - Symlink path under ~/.local/bin.
# Arguments:
#   $@ - Unused.
# Returns:
#   0 on success or skip; non-zero on failure.
main() {
    log_info "Checking task runners configuration"

    if is_task_symlink_configured; then
        log_skip "Task symlink already configured: ${TASK_TARGET_LINK} -> ${TASK_SOURCE_BIN}"
        return 0
    fi

    configure_task_symlink
    log_ok "Task runners configured successfully (${TASK_TARGET_LINK} -> ${TASK_SOURCE_BIN})."
}

main "$@"
