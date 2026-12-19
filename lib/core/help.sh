#!/bin/bash

show_clean_help() {
    mole_ln 'Usage: mo clean [OPTIONS]'
    echo ""
    mole_ln 'Clean up disk space by removing caches, logs, temporary files, and app leftovers from already-uninstalled apps.'
    echo ""
    mole_ln 'Options:'
    mole_ln '  --dry-run, -n     Preview cleanup without making changes'
    mole_ln '  --external PATH   Clean OS metadata from a mounted external volume'
    mole_ln '  --whitelist       Manage protected paths'
    mole_ln '  --debug           Show detailed operation logs'
    mole_ln '  -h, --help        Show this help message'
}

show_installer_help() {
    mole_ln 'Usage: mo installer [OPTIONS]'
    echo ""
    mole_ln 'Find and remove installer files (.dmg, .pkg, .iso, .xip, .zip).'
    echo ""
    mole_ln 'Options:'
    mole_ln '  --dry-run         Preview installer cleanup without making changes'
    mole_ln '  --debug           Show detailed operation logs'
    mole_ln '  -h, --help        Show this help message'
}

show_optimize_help() {
    mole_ln 'Usage: mo optimize [OPTIONS]'
    echo ""
    mole_ln 'Refresh system caches and services, repair safe maintenance issues.'
    echo ""
    mole_ln 'Options:'
    mole_ln '  --dry-run, -n     Preview optimization without making changes'
    mole_ln '  --whitelist       Manage protected items'
    mole_ln '  --debug           Show detailed operation logs'
    mole_ln '  -h, --help        Show this help message'
}

show_touchid_help() {
    mole_ln 'Usage: mo touchid [COMMAND]'
    echo ""
    mole_ln 'Configure Touch ID for sudo authentication.'
    echo ""
    mole_ln 'Commands:'
    mole_ln '  enable            Enable Touch ID for sudo'
    mole_ln '  disable           Disable Touch ID for sudo'
    mole_ln '  status            Show current Touch ID status'
    echo ""
    mole_ln 'Options:'
    mole_ln '  --dry-run         Preview Touch ID changes without modifying sudo config'
    mole_ln '  -h, --help        Show this help message'
    echo ""
    mole_ln 'If no command is provided, an interactive menu is shown.'
}

show_uninstall_help() {
    mole_ln 'Usage: mo uninstall [OPTIONS] [APP_NAME | APP_PATH ...]'
    echo ""
    mole_ln 'Interactively remove applications and their leftover files.'
    mole_ln 'Optionally specify one or more app names to uninstall directly, or an'
    mole_ln 'app path such as /Applications/Slack.app when two apps share a name.'
    mole_ln 'For leftovers from apps that are already gone, use mo clean.'
    echo ""
    mole_ln 'Examples:'
    mole_ln '  mo uninstall                   Open interactive app selector'
    mole_ln '  mo uninstall slack             Uninstall Slack'
    mole_ln '  mo uninstall slack zoom        Uninstall Slack and Zoom'
    mole_ln '  mo uninstall --dry-run slack   Preview Slack uninstallation'
    mole_ln '  mo uninstall --with-data slack Uninstall Slack with its data selected'
    mole_ln '  mo uninstall --list            Show installed apps and the names mo uninstall accepts'
    echo ""
    mole_ln 'Options:'
    mole_ln '  --list            List installed apps with the exact name mo uninstall accepts'
    mole_ln '  --dry-run         Preview app uninstallation without making changes'
    mole_ln '  --permanent       Bypass macOS Trash and rm -rf immediately' # SAFE: flag help text describing the option, not a deletion site
    mole_ln '  --with-data       Start with all personal data selected; press D to keep any'
    mole_ln '  --keep-data       Start with no personal data selected; press D to choose'
    mole_ln '  --whitelist       Not supported for uninstall (use clean/optimize)'
    mole_ln '  --debug           Show detailed operation logs'
    mole_ln '  -h, --help        Show this help message'
    echo ""
    mole_ln 'By default, uninstalled files go to the macOS Trash so they can be'
    mole_ln 'recovered. Use --permanent to skip the Trash step.'
}