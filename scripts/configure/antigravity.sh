#!/usr/bin/env bash
# @id: configure/antigravity
# @name: Antigravity Customizations and Plugins
# @order: 60
# @depends: install/antigravity-cli
#
# Synchronizes managed Google Antigravity plugins from config/antigravity/plugins/
# into ~/.gemini/config/plugins/ as real directories tracked by a local state manifest.

set -Eeuo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=../utils/core.sh
source "${SCRIPT_DIR}/../utils/core.sh"

readonly PLUGINS_SOURCE_DIR="${DOTFILES_CONFIG_DIR}/antigravity/plugins"
readonly GEMINI_PLUGINS_TARGET_DIR="${HOME}/.gemini/config/plugins"
readonly MANAGED_MANIFEST_FILE="${DOTFILES_STATE_DIR}/antigravity-plugins.list"

# Discovers valid plugin directory names under config/antigravity/plugins/.
#
# Globals:
#   PLUGINS_SOURCE_DIR (string, read-only) - Repository source directory for plugins.
# Arguments:
#   None
# Outputs:
#   Writes sorted plugin directory basenames (one per line) to stdout.
# Returns:
#   0 on success.
discover_source_plugins() {
    local dir
    local found=()

    for dir in "${PLUGINS_SOURCE_DIR}"/*; do
        if [[ -d "${dir}" && -f "${dir}/plugin.json" ]]; then
            found+=("$(basename "${dir}")")
        fi
    done

    if [[ ${#found[@]} -gt 0 ]]; then
        printf '%s\n' "${found[@]}" | LC_ALL=C sort
    fi
}

# Reads the previously synchronized managed plugin names from the local manifest.
#
# Globals:
#   MANAGED_MANIFEST_FILE (string, read-only) - Path to the local managed plugins manifest.
# Arguments:
#   None
# Outputs:
#   Writes sorted unique plugin names (one per line) to stdout if the manifest exists.
# Returns:
#   0 on success.
read_managed_manifest() {
    if [[ -f "${MANAGED_MANIFEST_FILE}" ]]; then
        grep -v '^[[:space:]]*$' "${MANAGED_MANIFEST_FILE}" | LC_ALL=C sort -u || true
    fi
}

# Atomically writes the current list of managed plugins to the local state manifest.
#
# Globals:
#   DOTFILES_STATE_DIR (string, read-only) - Runtime state directory.
#   MANAGED_MANIFEST_FILE (string, read-only) - Path to the local managed plugins manifest.
# Arguments:
#   None
# Returns:
#   0 on success; non-zero if writing or moving the temporary manifest fails.
write_managed_manifest() {
    mkdir -p "${DOTFILES_STATE_DIR}"

    local tmp_manifest
    tmp_manifest="$(mktemp "${DOTFILES_STATE_DIR}/.antigravity-plugins.list.XXXXXX")"
    discover_source_plugins > "${tmp_manifest}"
    mv "${tmp_manifest}" "${MANAGED_MANIFEST_FILE}"
}

# Checks whether a plugin name is recorded in the managed plugins manifest.
#
# Globals:
#   MANAGED_MANIFEST_FILE (string, read-only) - Path to the local managed plugins manifest.
# Arguments:
#   $1 (string) - Plugin directory name to look up.
# Returns:
#   0 if the plugin is tracked in the manifest; 1 otherwise.
is_manifest_entry() {
    local plugin_name="$1"
    [[ -f "${MANAGED_MANIFEST_FILE}" ]] && grep -Fxq -- "${plugin_name}" "${MANAGED_MANIFEST_FILE}"
}

# Checks whether a managed plugin at the target path is a real directory identical to source.
#
# Globals:
#   PLUGINS_SOURCE_DIR (string, read-only) - Repository source directory for plugins.
#   GEMINI_PLUGINS_TARGET_DIR (string, read-only) - Target Antigravity plugins directory.
# Arguments:
#   $1 (string) - Plugin directory name to verify.
# Returns:
#   0 if target is a non-symlink directory with identical contents; 1 otherwise.
is_plugin_in_sync() {
    local plugin_name="$1"
    local source_dir="${PLUGINS_SOURCE_DIR}/${plugin_name}"
    local target_dir="${GEMINI_PLUGINS_TARGET_DIR}/${plugin_name}"

    if [[ -L "${target_dir}" || ! -d "${target_dir}" ]]; then
        return 1
    fi

    diff -rq "${source_dir}" "${target_dir}" >/dev/null 2>&1
}

# Identifies plugins recorded in the manifest that no longer exist in the repository source.
#
# Globals:
#   PLUGINS_SOURCE_DIR (string, read-only) - Repository source directory for plugins.
# Arguments:
#   None
# Outputs:
#   Writes orphaned plugin names (one per line) to stdout.
# Returns:
#   0 on success.
find_orphaned_plugins() {
    local recorded_plugins
    recorded_plugins="$(read_managed_manifest)"

    local plugin_name
    while IFS= read -r plugin_name; do
        [[ -z "${plugin_name}" ]] && continue
        if [[ ! -d "${PLUGINS_SOURCE_DIR}/${plugin_name}" || ! -f "${PLUGINS_SOURCE_DIR}/${plugin_name}/plugin.json" ]]; then
            printf '%s\n' "${plugin_name}"
        fi
    done <<< "${recorded_plugins}"
}

# Checks whether all discovered plugins are synchronized and no orphaned entries remain.
#
# Globals:
#   MANAGED_MANIFEST_FILE (string, read-only) - Path to the local managed plugins manifest.
# Arguments:
#   None
# Returns:
#   0 if all plugins and the manifest are up to date; 1 otherwise.
is_antigravity_configured() {
    local current_plugins
    current_plugins="$(discover_source_plugins)"

    local plugin_name
    while IFS= read -r plugin_name; do
        [[ -z "${plugin_name}" ]] && continue
        if ! is_plugin_in_sync "${plugin_name}"; then
            return 1
        fi
    done <<< "${current_plugins}"

    local orphans
    orphans="$(find_orphaned_plugins)"
    if [[ -n "${orphans}" ]]; then
        return 1
    fi

    if [[ ! -f "${MANAGED_MANIFEST_FILE}" ]]; then
        return 1
    fi

    local recorded_plugins
    recorded_plugins="$(read_managed_manifest)"
    if [[ "${recorded_plugins}" != "${current_plugins}" ]]; then
        return 1
    fi

    return 0
}

# Synchronizes a single plugin directory using a staging copy and safe replacement.
#
# Migrates legacy dotfiles symlinks in place, backs up unmanaged conflicts via
# backup_conflict_path, and replaces previously managed copies cleanly so deleted
# source files do not linger in the target directory.
#
# Globals:
#   PLUGINS_SOURCE_DIR (string, read-only) - Repository source directory for plugins.
#   GEMINI_PLUGINS_TARGET_DIR (string, read-only) - Target Antigravity plugins directory.
# Arguments:
#   $1 (string) - Plugin directory name to synchronize.
# Returns:
#   0 on success or skip; non-zero if staging or replacement fails.
sync_plugin_dir() {
    local plugin_name="$1"
    local source_dir="${PLUGINS_SOURCE_DIR}/${plugin_name}"
    local target_dir="${GEMINI_PLUGINS_TARGET_DIR}/${plugin_name}"

    if is_plugin_in_sync "${plugin_name}"; then
        log_skip "Plugin ${plugin_name} is already synchronized."
        return 0
    fi

    local staging_dir
    staging_dir="$(mktemp -d "${GEMINI_PLUGINS_TARGET_DIR}/.${plugin_name}.staging.XXXXXX")"
    if ! cp -a "${source_dir}/." "${staging_dir}/"; then
        rm -rf "${staging_dir}"
        log_error "Failed to stage plugin ${plugin_name} from ${source_dir}"
        return 1
    fi

    if [[ -L "${target_dir}" ]]; then
        local current_link
        current_link="$(readlink "${target_dir}")"
        if [[ "${current_link}" == "${source_dir}" ]]; then
            log_step "Migrating legacy symlink for plugin ${plugin_name}..."
            rm -f "${target_dir}"
        else
            backup_conflict_path "${target_dir}"
        fi
    elif [[ -e "${target_dir}" ]]; then
        if is_manifest_entry "${plugin_name}"; then
            rm -rf "${target_dir}"
        else
            backup_conflict_path "${target_dir}"
        fi
    fi

    mv "${staging_dir}" "${target_dir}"
    log_ok "Synchronized plugin ${plugin_name} to ${target_dir}"
}

# Archives managed plugins that were removed from config/antigravity/plugins/.
#
# Preserves unmanaged and Marketplace plugins by only acting on names recorded in
# the local manifest, moving orphaned directories to backups/ instead of deleting them.
#
# Globals:
#   GEMINI_PLUGINS_TARGET_DIR (string, read-only) - Target Antigravity plugins directory.
# Arguments:
#   None
# Returns:
#   0 on success.
prune_removed_plugins() {
    local orphans
    orphans="$(find_orphaned_plugins)"

    local plugin_name
    while IFS= read -r plugin_name; do
        [[ -z "${plugin_name}" ]] && continue
        local target_path="${GEMINI_PLUGINS_TARGET_DIR}/${plugin_name}"
        if [[ -e "${target_path}" || -L "${target_path}" ]]; then
            log_step "Archiving removed managed plugin ${plugin_name}..."
            backup_conflict_path "${target_path}"
            log_ok "Archived removed plugin ${plugin_name}"
        fi
    done <<< "${orphans}"
}

# Synchronizes all discovered plugins, archives removed ones, and updates the manifest.
#
# Globals:
#   GEMINI_PLUGINS_TARGET_DIR (string, read-only) - Target Antigravity plugins directory.
# Arguments:
#   None
# Returns:
#   0 on success; non-zero if any plugin synchronization fails.
configure_antigravity_plugins() {
    log_step "Synchronizing Antigravity plugins..."
    mkdir -p "${GEMINI_PLUGINS_TARGET_DIR}"

    local current_plugins
    current_plugins="$(discover_source_plugins)"

    local plugin_name
    while IFS= read -r plugin_name; do
        [[ -z "${plugin_name}" ]] && continue
        log_step "Synchronizing plugin ${plugin_name}..."
        sync_plugin_dir "${plugin_name}"
    done <<< "${current_plugins}"

    prune_removed_plugins
    write_managed_manifest
}

main() {
    log_info "Starting Antigravity configuration"

    if [[ ! -d "${PLUGINS_SOURCE_DIR}" ]]; then
        log_error "Antigravity plugins source directory not found: ${PLUGINS_SOURCE_DIR}"
        return 1
    fi

    if is_antigravity_configured; then
        log_skip "Antigravity plugins are already synchronized."
        return 0
    fi

    configure_antigravity_plugins
    log_ok "Antigravity configuration completed successfully."
}

main "$@"
