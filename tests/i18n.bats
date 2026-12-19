#!/usr/bin/env bats

load helpers/common

setup_file() {
    mole_test_setup_home home
}

teardown_file() {
    mole_test_teardown_home
}

@test "mole_t translates a registered string under a Chinese locale" {
    run /bin/bash --noprofile --norc <<EOF
unset MOLE_LANG LC_ALL LC_MESSAGES
export MOLE_TEST_MODE=1 LANG=zh_CN.UTF-8
source "$PROJECT_ROOT/lib/core/common.sh"
mole_t 'Clean Your Mac'
EOF

    [ "$status" -eq 0 ]
    [ "$output" = "清理你的 Mac" ]
}

@test "mole_t keeps English when MOLE_LANG=en overrides a Chinese locale" {
    run /bin/bash --noprofile --norc <<EOF
export MOLE_TEST_MODE=1 MOLE_LANG=en LANG=zh_CN.UTF-8
source "$PROJECT_ROOT/lib/core/common.sh"
mole_t 'Clean Your Mac'
EOF

    [ "$status" -eq 0 ]
    [ "$output" = "Clean Your Mac" ]
}

@test "mole_t falls back to the source for unregistered strings" {
    run /bin/bash --noprofile --norc <<EOF
unset MOLE_LANG LC_ALL LC_MESSAGES
export MOLE_TEST_MODE=1 LANG=zh_CN.UTF-8
source "$PROJECT_ROOT/lib/core/common.sh"
mole_t 'This string is not registered'
EOF

    [ "$status" -eq 0 ]
    [ "$output" = "This string is not registered" ]
}

@test "the main menu renders in Chinese under MOLE_LANG=zh" {
    run /bin/bash --noprofile --norc <<'EOF'
set -euo pipefail
export HOME MOLE_TEST_MODE=1 MOLE_SKIP_MAIN=1 MOLE_LANG=zh
source "$PROJECT_ROOT/mole"
show_brand_banner() { printf 'banner\n'; }
show_menu_option() { printf '%s\n' "$2"; }
MAIN_MENU_BANNER=""
MAIN_MENU_UPDATE_MESSAGE=""
MAIN_MENU_SHOW_UPDATE=false
show_main_menu 1 true
EOF

    [ "$status" -eq 0 ]
    [[ "$output" == *"清理"* ]] || return 1
    [[ "$output" == *"释放磁盘空间"* ]] || return 1
    [[ "$output" != *"Free up disk space"* ]] || return 1
}

@test "the help panel renders in Chinese under MOLE_LANG=zh" {
    run env HOME="$HOME" MOLE_TEST_MODE=1 MOLE_LANG=zh "$PROJECT_ROOT/mole" --help

    [ "$status" -eq 0 ]
    [[ "$output" == *"命令"* ]] || return 1
    [[ "$output" == *"释放磁盘空间"* ]] || return 1
    [[ "$output" != *"COMMANDS"* ]] || return 1
}

@test "the version panel renders labels in Chinese under MOLE_LANG=zh" {
    run env HOME="$HOME" MOLE_TEST_MODE=1 MOLE_LANG=zh "$PROJECT_ROOT/mole" --version

    [ "$status" -eq 0 ]
    [[ "$output" == *"Mole 版本"* ]] || return 1
    [[ "$output" != *"Mole version"* ]] || return 1
}