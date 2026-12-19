#!/bin/bash
# Mole - i18n: lightweight localization for user-facing text.
#
# Language selection, in priority order:
#   1. MOLE_LANG (zh / en; prefixes such as zh_CN.UTF-8 or zh-Hans also work)
#   2. LC_ALL / LC_MESSAGES / LANG auto-detection (zh* -> Simplified Chinese)
#   3. English fallback
#
# mole_t prints the Chinese translation of a known user-facing string when the
# active language is Chinese, and the original string otherwise. Unlisted
# strings pass through unchanged, so partial coverage degrades gracefully to
# English instead of printing blanks or keys.
#
# This file must stay dependency-free (Bash 3.2 compatible, no borrows from
# base.sh or common.sh): several entry points source it before anything else,
# and bin scripts force LC_ALL=C early for byte-safe string handling, so the
# language is resolved once here and frozen for the process.

set -euo pipefail

if [[ -n "${MOLE_I18N_LOADED:-}" ]]; then
    return 0
fi
readonly MOLE_I18N_LOADED=1

# Resolve the display language once per process, before the LC_ALL=C export
# below so auto-detection sees the user's real locale. MOLE_LANG wins so
# callers (the mole router, bin scripts, tests) can pin a language
# explicitly. Only ASCII code sits above that export, so it lexes safely
# under any ambient locale.
_mole_i18n_resolve_lang() {
    local candidate="${MOLE_LANG:-${LC_ALL:-${LC_MESSAGES:-${LANG:-}}}}"
    case "$candidate" in
        zh* | ZH*) printf 'zh' ;;
        *) printf 'en' ;;
    esac
}

MOLE_I18N_LANG="$(_mole_i18n_resolve_lang)"
readonly MOLE_I18N_LANG

# Bash 3.2's lexer decodes this file with the ambient locale. Under a
# multi-byte non-UTF-8 locale (ja_JP.eucJP and friends) a CJK character
# whose last UTF-8 byte is a valid lead byte swallows the byte that
# follows it, including the closing quote of a translation, and the whole
# file fails to parse. Parsing the rest of the file as C keeps every quote
# literal. The language resolution above runs before this export, so
# auto-detection still sees the user's real locale settings. Entry points
# that need the user's locale for subprocesses capture it before this
# module loads (see bin/uninstall.sh).
export LC_ALL=C

# _mole_i18n_into <dest-var> <text>: fork-free translation into a variable.
# Hot paths (log helpers, section headers) use this so a translated run never
# pays a subshell per message. Unregistered strings copy through verbatim.
_mole_i18n_into() {
    local _dest="$1"
    local text="${2:-}"
    local translated=""
    if [[ "$MOLE_I18N_LANG" == "zh" ]]; then
        case "$text" in
        # ===== Main menu (mole router) =====
        "Clean        Free up disk space") translated="清理         释放磁盘空间" ;;
        "Uninstall    Remove apps completely") translated="卸载         彻底移除应用" ;;
        "Optimize     Refresh caches and services") translated="优化         刷新缓存与服务" ;;
        "Analyze      Explore disk usage") translated="分析         查看磁盘占用" ;;
        "Status       Monitor system health") translated="状态         监控系统健康" ;;
        "↑↓  |  Enter  |  M More  |  V Version") translated="↑↓  |  Enter  |  M 更多  |  V 版本" ;;
        "  |  T TouchID") translated="  |  T 触控 ID" ;;
        "  |  U Update") translated="  |  U 更新" ;;
        "  |  Q Quit") translated="  |  Q 退出" ;;
        "Deep clean and optimize your Mac.") translated="深度清理，优化你的 Mac。" ;;

        # ===== Top-level errors and guards =====
        "Run Mole without sudo; it requests administrator access when needed.") translated="请勿使用 sudo 运行 Mole；需要时它会自行请求管理员权限。" ;;
        "Run Mole without sudo; mo slim only changes apps you own.") translated="请勿使用 sudo 运行 Mole；mo slim 只会更改你自己拥有的应用。" ;;
        "Reinstall manually: ") translated="手动重装：" ;;
        "Retrying with a direct reinstall from GitHub...") translated="正在尝试从 GitHub 直接重新安装..." ;;
        "To try main: brew uninstall mole && brew install --HEAD mole") translated="想试用 main：brew uninstall mole && brew install --HEAD mole" ;;
        "Logs") translated="日志" ;;
        "Slim complete") translated="瘦身完成" ;;
        "Slim incomplete") translated="瘦身未完成" ;;
        "No apps were slimmed") translated="没有应用被瘦身" ;;
        "No matches") translated="没有匹配项" ;;
        "No items available") translated="没有可选项" ;;
        "Quit") translated="退出" ;;
        "Select Artifacts to Purge") translated="选择要清理的项目" ;;
        " unmeasured") translated=" 项未测量" ;;
        "Path:") translated="路径：" ;;
        "[] Projects / Find") translated="[] 项目/查找" ;;
        "Enter Confirm") translated="回车 确认" ;;
        "I Invert") translated="I 反选" ;;
        "X Skip Project") translated="X 跳过项目" ;;
        "Q Quit") translated="Q 退出" ;;
        "X Skip") translated="X 跳过" ;;
        "Project discovery was incomplete; using completed roots without saving them. Run mo purge --paths to review search paths.") translated="项目扫描不完整；使用已完成的根目录，暂不保存。运行 mo purge --paths 查看搜索路径。" ;;
        "Cloud-synced artifacts may also be removed from other devices.") translated="云同步的项目也可能在其他设备上被移除。" ;;
        "Use 'mo purge --paths' to exclude cloud storage roots.") translated="用 'mo purge --paths' 排除云存储根目录。" ;;
        "artifact") translated="个项目" ;;
        "artifacts") translated="个项目" ;;
        "No artifacts found in the completed project scans") translated="已完成的扫描中没有找到项目文件" ;;
        "No old project artifacts to clean") translated="没有可清理的旧项目文件" ;;
        "No eligible project artifacts to purge") translated="没有符合条件的项目文件" ;;
        "No artifacts could be prepared for review") translated="没有可整理待审的项目文件" ;;
        "No artifacts found to purge") translated="没有找到可清理的项目文件" ;;
        "No items selected") translated="未选择任何项" ;;
        "unknown") translated="未知" ;;
        "Select Installers to Remove") translated="选择要移除的安装包" ;;
        "Delete ") translated="删除 " ;;
        "installers") translated="个安装包" ;;
        "No installer files to clean") translated="没有可清理的安装包" ;;
        "No installer files will be removed") translated="不会移除安装包文件" ;;
        "No apps will be changed") translated="不会更改任何应用" ;;
        "No app files or settings will be modified") translated="不会更改应用文件或设置" ;;
        "Select apps to slim") translated="选择要瘦身的 App" ;;
        "Apps to slim:") translated="待瘦身的 App：" ;;
        "Originals move to the Trash. App updates bring the Intel code back.") translated="原文件将移入废纸篓。App 更新后 Intel 代码会恢复。" ;;
        "Running apps are skipped, quit them before you confirm.") translated="运行中的 App 会跳过，确认前请先退出。" ;;
        "Slim ") translated="瘦身 " ;;
        " app") translated=" 个应用" ;;
        "No apps with Intel code to remove") translated="没有需要移除 Intel 代码的 App" ;;
        "Warning:") translated="警告：" ;;
        "No installed application at ") translated="未找到已安装的应用 " ;;
        "No application found matching ") translated="未找到匹配 " ;;
        "Files to be removed:") translated="待移除的文件：" ;;
        "Steam launcher only; game files managed by Steam are not included") translated="仅 Steam 启动器；由 Steam 管理的游戏文件不包含在内" ;;
        "Personal data to remove") translated="待移除的个人数据" ;;
        "Personal data to remove:") translated="待移除的个人数据：" ;;
        "Personal data kept") translated="保留的个人数据" ;;
        "Personal data kept:") translated="保留的个人数据：" ;;
        ", press ") translated="，按 " ;;
        " to choose:") translated=" 选择：" ;;
        "System: ") translated="系统：" ;;
        "Review only: ") translated="仅审查：" ;;
        "Select the app again and review the new removal plan") translated="重新选择该应用并查看新的移除计划" ;;
        "Run mo uninstall from an interactive terminal; nothing was changed") translated="在交互式终端中运行 mo uninstall；未做任何更改" ;;
        "Cannot access the current directory. Run cd ~, then retry Mole.") translated="无法访问当前目录。请先运行 cd ~，然后重试 Mole。" ;;
        "mole: too many symlink hops resolving the entrypoint") translated="mole：解析入口脚本时符号链接层数过多" ;;
        "Unknown command: ") translated="未知命令：" ;;
        "Use 'mole --help' for usage information.") translated="使用 'mole --help' 查看用法说明。" ;;

        # ===== Main help (lib/manage/update.sh show_help) =====
        "COMMANDS") translated="命令" ;;
        "OPTIONS") translated="选项" ;;
        "Main menu") translated="主菜单" ;;
        "Preview cleanup") translated="预览清理" ;;
        "Manage protected caches") translated="管理受保护的缓存" ;;
        "Preview optimization") translated="预览优化" ;;
        "Manage protected items") translated="管理受保护项目" ;;
        "Preview app uninstall") translated="预览应用卸载" ;;
        "Export cleanup history") translated="导出清理历史" ;;
        "Preview project purge") translated="预览项目清除" ;;
        "Preview installer cleanup") translated="预览安装包清理" ;;
        "Preview Intel code removal") translated="预览 Intel 代码移除" ;;
        "Preview Touch ID setup") translated="预览触控 ID 配置" ;;
        "Preview shell completion edits") translated="预览补全脚本改动" ;;
        "Configure scan directories") translated="配置扫描目录" ;;
        "Analyze external drives only") translated="仅分析外部磁盘" ;;
        "Force reinstall latest stable version") translated="强制重装最新正式版" ;;
        "Install latest unreleased main branch build") translated="安装 main 分支最新预览构建" ;;
        "Preview Mole removal") translated="预览移除 Mole" ;;
        "Show detailed operation logs") translated="显示详细操作日志" ;;
        "Show help") translated="显示帮助" ;;

        # ===== Command descriptions (lib/core/commands.sh) =====
        "Free up disk space") translated="释放磁盘空间" ;;
        "Remove apps completely") translated="彻底移除应用" ;;
        "Refresh caches and services") translated="刷新缓存与服务" ;;
        "Explore disk usage") translated="查看磁盘占用" ;;
        "Monitor system health") translated="监控系统健康" ;;
        "Review cleanup activity") translated="回顾清理记录" ;;
        "Remove old project artifacts") translated="清除旧的项目构建产物" ;;
        "Find and remove installer files") translated="查找并移除安装包文件" ;;
        "Remove Intel code from universal apps") translated="移除通用应用中的 Intel 代码" ;;
        "Configure Touch ID for sudo") translated="为 sudo 配置触控 ID" ;;
        "Setup shell tab completion") translated="配置 Shell 标签补全" ;;
        "Update to latest version") translated="更新到最新版本" ;;
        "Remove Mole from system") translated="从系统移除 Mole" ;;
        "Show version") translated="显示版本" ;;

        # ===== Version panel (show_version) =====
        "Mole version ") translated="Mole 版本 " ;;
        "Channel: Nightly") translated="更新通道：Nightly" ;;
        "Channel: Nightly (") translated="更新通道：Nightly（" ;;
        "Architecture: ") translated="架构：" ;;
        "Kernel: ") translated="内核：" ;;
        "Disk Free: ") translated="磁盘可用：" ;;
        "Install: ") translated="安装方式：" ;;
        "Shell: ") translated="Shell：" ;;
        "Manual") translated="手动安装" ;;
        "Unknown") translated="未知" ;;

        # ===== Clean command (bin/clean.sh) =====
        "Clean Your Mac") translated="清理你的 Mac" ;;
        "Clean External Volume") translated="清理外部卷" ;;
        "Dry Run Mode") translated="预演模式" ;;
        ", Preview only, no deletions") translated="，仅预览，不删除" ;;
        "Running in non-interactive mode") translated="以非交互模式运行" ;;
        "System-level cleanup enabled, sudo session active") translated="系统级清理已启用，sudo 会话有效" ;;
        "System-level cleanup skipped, requires sudo") translated="系统级清理已跳过，需要 sudo" ;;
        "User-level cleanup will proceed automatically") translated="用户级清理将自动进行" ;;
        "System caches need sudo. ") translated="系统缓存需要 sudo。" ;;
        " continue, ") translated=" 继续，" ;;
        "Space") translated="空格" ;;
        " skip: ") translated=" 跳过：" ;;
        "Press Enter to continue, or Space to skip") translated="按 Enter 继续，或按 Space 跳过" ;;
        "Admin access granted") translated="已获得管理员权限" ;;
        "Admin access available, system preview included") translated="管理员权限可用，预演包含系统部分" ;;
        "Admin access already available") translated="管理员权限已就绪" ;;
        "System caches need sudo, run ") translated="系统缓存需要 sudo，运行 " ;;
        " for full preview") translated=" 可查看完整预演" ;;
        "Use --dry-run to preview, --whitelist to manage protected paths") translated="用 --dry-run 预览，用 --whitelist 管理受保护路径" ;;
        "Nothing to clean") translated="没有可清理的内容" ;;
        "User app cache") translated="用户应用缓存" ;;
        "Protected items found") translated="发现受保护项目" ;;
        "Potential space: ") translated="预计可释放：" ;;
        "Free space: ") translated="可用空间：" ;;
        "Test mode complete") translated="测试模式完成" ;;
        "Test mode - no actual cleanup performed") translated="测试模式 - 未执行实际清理" ;;
        "Cleanup complete") translated="清理完成" ;;
        "Cleanup cancelled") translated="清理已取消" ;;
        "Cleanup interrupted") translated="清理已中断" ;;
        "Cleanup incomplete") translated="清理未完成" ;;
        "Dry run complete - no changes made") translated="预演完成 - 未做任何更改" ;;
        "Dry run cancelled") translated="预演已取消" ;;
        "Dry run interrupted") translated="预演已中断" ;;
        "Dry run incomplete") translated="预演未完成" ;;
        "Dry run incomplete - no changes made") translated="预演未完成 - 未做任何更改" ;;
        "Whitelist: ") translated="白名单：" ;;
        " patterns active") translated=" 条规则生效" ;;
        " core") translated=" 条核心" ;;
        " custom") translated=" 条自定义" ;;
        " patterns active (") translated=" 条规则生效（" ;;
        "Grant Full Disk Access to your terminal in System Settings for best results") translated="在系统设置为终端授予「完全磁盘访问权限」可获得最佳效果" ;;
        "Unable to create a safe cleanup preview file") translated="无法创建安全的清理预演文件" ;;
        "Missing path for --external") translated="--external 缺少路径" ;;
        "Use 'mo clean --dry-run' to preview cleanup and 'mo clean --whitelist' to protect paths.") translated="用 'mo clean --dry-run' 预览清理，用 'mo clean --whitelist' 保护路径。" ;;
        "Unknown option for mo clean: ") translated="mo clean 的未知选项：" ;;
        "Run 'mo clean --help' for usage.") translated="运行 'mo clean --help' 查看用法。" ;;
        "Unexpected argument for mo clean: ") translated="mo clean 的意外参数：" ;;
        "Preparing summary...") translated="正在生成摘要..." ;;
        "Nothing was removed.") translated="未删除任何内容。" ;;
        " mo clean cannot remove files from this shell") translated=" mo clean 无法从此 Shell 删除文件" ;;

        # ===== Clean section names (start_section / logs) =====
        "App caches") translated="应用缓存" ;;
        "App leftovers") translated="应用残留" ;;
        "Apple Silicon updates") translated="Apple Silicon 更新" ;;
        "Application Support") translated="应用支持数据" ;;
        "Apps & utilities") translated="应用与工具" ;;
        "Browsers") translated="浏览器" ;;
        "Cloud & Office") translated="云与办公" ;;
        "Developer tools") translated="开发者工具" ;;
        "Device backups & firmware") translated="设备备份与固件" ;;
        "External volume") translated="外部卷" ;;
        "Large files") translated="大文件" ;;
        "Project artifacts") translated="项目构建产物" ;;
        "System") translated="系统" ;;
        "Time Machine") translated="时间机器" ;;
        "User essentials") translated="用户必备" ;;
        "Virtualization") translated="虚拟化" ;;
        "System caches") translated="系统缓存" ;;
        "Uncategorized") translated="未分类" ;;

        # ===== Uninstall command =====
        "Select Apps to Remove") translated="选择要卸载的应用" ;;
        "No apps selected") translated="未选择应用" ;;
        "No applications found to uninstall.") translated="没有找到可卸载的应用。" ;;
        "No applications found to uninstall") translated="没有找到可卸载的应用" ;;
        "No applications found.") translated="没有找到应用。" ;;
        "No matching applications found.") translated="没有找到匹配的应用。" ;;
        "Checking application list...") translated="正在检查应用列表..." ;;
        "Preparing ") translated="正在准备 " ;;
        " applications...    ") translated=" 个应用...    " ;;
        "Run mo uninstall without a name to choose one, or pass one of these paths.") translated="不带名称运行 mo uninstall 进行选择，或传入其中之一之路径。" ;;
        "Unknown uninstall option: ") translated="未知的卸载选项：" ;;
        "Whitelist management is currently supported by: mo clean --whitelist / mo optimize --whitelist") translated="白名单管理目前由以下命令支持：mo clean --whitelist / mo optimize --whitelist" ;;
        "Use 'mo uninstall --help' for supported options.") translated="使用 'mo uninstall --help' 查看支持的选项。" ;;
        "Press ") translated="按 " ;;
        " to confirm, ") translated=" 确认，" ;;
        " to cancel: ") translated=" 取消：" ;;

        # ===== Remove Mole (lib/manage/remove.sh) =====
        "No Mole installation detected") translated="未检测到 Mole 安装" ;;
        "Detecting installations...") translated="正在检测安装..." ;;
        "DRY RUN MODE") translated="预演模式" ;;
        ", no files will be removed") translated="，不会删除任何文件" ;;
        ", No files will be modified") translated="，不会修改任何文件" ;;
        "Remove Mole") translated="移除 Mole" ;;
        ", would delete the following:") translated="，将删除以下内容：" ;;
        ", will delete the following:") translated="，将删除以下内容：" ;;
        "Would run: ") translated="将运行：" ;;
        "Would remove: ") translated="将移除：" ;;
        "Would move to Trash: ") translated="将移入废纸篓：" ;;
        " (kept for manual review)") translated="（保留供手动检查）" ;;
        " (kept, operation history)") translated="（保留，操作历史）" ;;
        " (to Trash)") translated="（移入废纸篓）" ;;
        "Dry run complete, no changes made") translated="预演完成，未做任何更改" ;;
        "Mole via Homebrew") translated="通过 Homebrew 安装的 Mole" ;;
        "Mole shell completion in ") translated="Mole Shell 补全位于 " ;;
        "Mole shell completion from ") translated="Mole Shell 补全来自 " ;;
        "Removal confirmation needs an interactive terminal; Mole was not removed.") translated="移除确认需要交互式终端；Mole 未被移除。" ;;
        "Run mo remove from an interactive terminal, or use mo remove --dry-run to preview") translated="在交互式终端运行 mo remove，或使用 mo remove --dry-run 预览" ;;
        "Could not read the removal confirmation; Mole was not removed.") translated="无法读取移除确认；Mole 未被移除。" ;;
        "Run mo remove from an interactive terminal; nothing was changed") translated="在交互式终端运行 mo remove；未做任何更改" ;;

        # ===== Optimize command =====
        "Optimize") translated="优化" ;;
        "Missing dependency: bc") translated="缺少依赖：bc" ;;
        "Install with: ") translated="安装方式：" ;;
        "Check if awk, sysctl, and df commands are available") translated="检查 awk、sysctl 和 df 命令是否可用" ;;
        "Active Whitelist: ") translated="生效白名单：" ;;
        " System  %s/%s GB RAM | %s/%s GB Disk | Uptime %sd") translated=" 系统  %s/%s GB 内存 | %s/%s GB 磁盘 | 运行时间 %s 天" ;;

        # ===== Touch ID command =====
        "Touch ID is enabled for sudo") translated="sudo 的触控 ID 已启用" ;;
        "Touch ID is not configured for sudo") translated="sudo 尚未配置触控 ID" ;;
        "Touch ID is already enabled, no changes needed") translated="触控 ID 已启用，无需更改" ;;
        "Touch ID is already enabled") translated="触控 ID 已启用" ;;
        "[DRY RUN] Would enable Touch ID for sudo") translated="[预演] 将为 sudo 启用触控 ID" ;;
        "[DRY RUN] Would disable Touch ID for sudo") translated="[预演] 将为 sudo 停用触控 ID" ;;
        "Target files: ") translated="目标文件：" ;;
        " and/or ") translated=" 和/或 " ;;
        "Cancelled") translated="已取消" ;;
        "This Mac may not support Touch ID") translated="这台 Mac 可能不支持触控 ID" ;;
        "Continue anyway? [y/N] ") translated="仍要继续？[y/N] " ;;
        "Cleanup legacy configuration") translated="清理旧版配置" ;;
        "Touch ID is not currently enabled") translated="触控 ID 当前未启用" ;;
        "Touch ID disabled, removed from sudo_local") translated="触控 ID 已停用，并从 sudo_local 移除" ;;
        "Touch ID disabled") translated="触控 ID 已停用" ;;
        "Failed to disable Touch ID from sudo_local") translated="无法从 sudo_local 停用触控 ID" ;;
        "Failed to create backup") translated="创建备份失败" ;;
        "Failed to disable Touch ID") translated="停用触控 ID 失败" ;;
        "Could not find Touch ID configuration to disable") translated="找不到要停用的触控 ID 配置" ;;
        " to disable, ") translated=" 停用，" ;;
        " to enable, ") translated=" 启用，" ;;
        " to quit: ") translated=" 退出：" ;;
        "Invalid key") translated="无效按键" ;;
        ", No sudo authentication files will be modified") translated="，不会修改任何 sudo 认证文件" ;;

        # ===== Sudo prompts (lib/core/sudo.sh) =====
        "Enter your credentials:") translated="输入凭据：" ;;
        "Tip: run ") translated="提示：运行 " ;;
        " to use Touch ID instead of the password") translated=" 改用触控 ID，免去密码" ;;
        ", Touch ID or password") translated="，触控 ID 或密码" ;;

        # ===== History command =====
        "Mole History") translated="Mole 历史记录" ;;
        "Usage: mo history [OPTIONS]") translated="用法：mo history [选项]" ;;
        "Review recent Mole operation and deletion activity.") translated="查看近期的 Mole 操作与删除记录。" ;;
        "Options:") translated="选项：" ;;
        "  --json           Output history as JSON") translated="  --json           以 JSON 输出历史记录" ;;
        "  --limit N        Show the most recent N entries, 1-200") translated="  --limit N        显示最近 N 条记录，1-200" ;;
        "  -h, --help       Show this help message") translated="  -h, --help       显示本帮助" ;;
        "Missing value for --limit") translated="--limit 缺少值" ;;
        "Invalid value for --limit: ") translated="--limit 的值无效：" ;;
        "Unknown option for mo history: ") translated="mo history 的未知选项：" ;;
        "Run 'mo history --help' for usage.") translated="运行 'mo history --help' 查看用法。" ;;
        "Unexpected argument for mo history: ") translated="mo history 的意外参数：" ;;
        " optimize tasks failed") translated=" 个优化任务失败" ;;

        # ===== Optimize task catalog (display names and descriptions) =====
        "Finder Cache Refresh") translated="访达缓存刷新" ;;
        "Refresh QuickLook thumbnails & icon services cache") translated="刷新 QuickLook 缩略图与图标服务缓存" ;;
        "App State Cleanup") translated="应用状态清理" ;;
        "Remove old saved application states (30+ days)") translated="移除旧的应用保存状态（30 天以上）" ;;
        "Broken Config Repair") translated="损坏配置修复" ;;
        "Fix corrupted preferences files") translated="修复损坏的偏好设置文件" ;;
        "Network Cache Refresh") translated="网络缓存刷新" ;;
        "Refresh DNS cache") translated="刷新 DNS 缓存" ;;
        "Database Optimization") translated="数据库优化" ;;
        "Compress SQLite databases for Mail, Safari & Messages (skips if apps are running)") translated="压缩邮件、Safari 与信息的 SQLite 数据库（应用运行时跳过）" ;;
        "Prevent Finder .DS_Store") translated="阻止访达写入 .DS_Store" ;;
        "Set a persistent Finder preference to stop writing .DS_Store on SMB/AFP/NFS and USB volumes") translated="设置持久的访达偏好，阻止在 SMB/AFP/NFS 与 USB 卷上写入 .DS_Store" ;;
        "Legacy Overrides") translated="旧版覆盖项" ;;
        "Remove hidden App Nap and disk-image verification overrides left by old tweak tools") translated="移除旧调优工具遗留的隐藏 App Nap 与磁盘镜像验证覆盖项" ;;
        "Network Stack Refresh") translated="网络栈刷新" ;;
        "Flush routing table and ARP cache to resolve network issues") translated="刷新路由表与 ARP 缓存以解决网络问题" ;;
        "Permission Repair") translated="权限修复" ;;
        "Fix user directory permission issues") translated="修复用户目录权限问题" ;;
        "Spotlight Optimization") translated="Spotlight 优化" ;;
        "Rebuild index if search is slow (smart detection)") translated="搜索缓慢时重建索引（智能检测）" ;;
        "Spotlight Orphan Rules") translated="Spotlight 孤儿规则" ;;
        "Remove Spotlight search-rule entries for apps that are no longer installed") translated="移除已卸载应用的 Spotlight 搜索规则条目" ;;
        "Periodic Maintenance") translated="定期维护" ;;
        "Run macOS daily/weekly/monthly maintenance scripts if stale") translated="在过期时运行 macOS 日/周/月维护脚本" ;;
        "Shared File Lists") translated="共享文件列表" ;;
        "Repair corrupted Finder favorites and recent documents") translated="修复损坏的访达个人收藏与最近项目" ;;
        "Disk Health") translated="磁盘健康" ;;
        "Verify filesystem integrity") translated="校验文件系统完整性" ;;
        "Login Items") translated="登录项" ;;
        "Login Items Audit") translated="登录项检查" ;;
        "Audit login items for broken entries") translated="检查登录项中的失效条目" ;;
        "Quarantine Database Cleanup") translated="隔离数据库清理" ;;
        "Clear Gatekeeper download tracking history") translated="清理 Gatekeeper 下载跟踪记录" ;;
        "Launch Agents Cleanup") translated="Launch Agents 清理" ;;
        "Report LaunchAgents whose binaries no longer exist") translated="报告二进制文件已不存在的 LaunchAgents" ;;
        "Notifications") translated="通知" ;;
        "Clean old delivered notifications to reduce database bloat") translated="清理旧通知，减少数据库膨胀" ;;
        "Usage Data") translated="使用数据" ;;
        "Clean old usage tracking data") translated="清理旧的使用跟踪数据" ;;

        # ===== Slim command =====
        "Usage: mo slim [OPTIONS]") translated="用法：mo slim [选项]" ;;
        "Remove the Intel code from universal apps on Apple Silicon.") translated="在 Apple Silicon 上移除通用应用中的 Intel 代码。" ;;
        "Each app is slimmed on a copy that must pass code signing and Gatekeeper") translated="每个应用都在副本上瘦身，并须通过代码签名与 Gatekeeper 校验" ;;
        "App updates bring the Intel code back.") translated="应用更新会把 Intel 代码带回来。" ;;
        "Apps protected by ~/.config/mole/whitelist are skipped.") translated="受 ~/.config/mole/whitelist 保护的应用会被跳过。" ;;
        "App Store app") translated="App Store 应用" ;;
        "Apple app") translated="Apple 应用" ;;
        "Apple Silicon code missing") translated="缺少 Apple Silicon 代码" ;;
        "Gatekeeper check failed") translated="Gatekeeper 校验失败" ;;
        "Unknown option: ") translated="未知选项：" ;;
        "Use 'mo slim --help' for supported options.") translated="使用 'mo slim --help' 查看支持的选项。" ;;

        # ===== Purge / installer / whitelist =====
        "Purge complete") translated="清除完成" ;;
        "Usage:") translated="用法：" ;;
        "Downloads") translated="下载" ;;
        "Desktop") translated="桌面" ;;
        "Documents") translated="文稿" ;;
        "Public") translated="公共" ;;
        "Library") translated="资源库" ;;
        "Shared") translated="共享" ;;
        "Mail") translated="邮件" ;;
        "Cancelled, no changes saved") translated="已取消，未保存更改" ;;
        "No items provided") translated="没有可选项" ;;
        "Go build cache") translated="Go 构建缓存" ;;
        "Go module cache") translated="Go 模块缓存" ;;
        "GitHub CLI cache") translated="GitHub CLI 缓存" ;;
        "Clang module cache") translated="Clang 模块缓存" ;;
        "Finder metadata") translated="访达元数据" ;;

        # ===== Update command help =====
        "Usage: mo update [--force] [--nightly]") translated="用法：mo update [--force] [--nightly]" ;;
        "Update Mole to the latest release.") translated="将 Mole 更新到最新版本。" ;;
        "  -f, --force       Force reinstall latest stable version") translated="  -f, --force       强制重装最新正式版" ;;
        "  --nightly         Install latest unreleased main branch build") translated="  --nightly         安装 main 分支最新预览构建" ;;
        "  -h, --help        Show this help message") translated="  -h, --help        显示本帮助" ;;
        "Unknown update option: ") translated="未知的更新选项：" ;;
        "Use 'mole update [--force] [--nightly]' for supported options.") translated="使用 'mole update [--force] [--nightly]' 查看支持的选项。" ;;

        # ===== Remove command help =====
        "Usage: mo remove [--dry-run]") translated="用法：mo remove [--dry-run]" ;;
        "Remove Mole from this Mac. Operation logs in ~/Library/Logs/mole are kept.") translated="从这台 Mac 移除 Mole。~/Library/Logs/mole 中的操作日志会保留。" ;;
        "  -n, --dry-run     Preview Mole removal") translated="  -n, --dry-run     预览移除 Mole" ;;
        "Unknown remove option: ") translated="未知的移除选项：" ;;
        "Use 'mole remove [--dry-run]' for supported options.") translated="使用 'mole remove [--dry-run]' 查看支持的选项。" ;;

        # ===== Per-command help (lib/core/help.sh) =====
        "Usage: mo clean [OPTIONS]") translated="用法：mo clean [选项]" ;;
        "Clean up disk space by removing caches, logs, temporary files, and app leftovers from already-uninstalled apps.") translated="通过移除缓存、日志、临时文件以及已卸载应用的残留文件来清理磁盘空间。" ;;
        "  --dry-run, -n     Preview cleanup without making changes") translated="  --dry-run, -n     预览清理，不做实际更改" ;;
        "  --external PATH   Clean OS metadata from a mounted external volume") translated="  --external PATH   清理已挂载外部卷上的系统元数据" ;;
        "  --whitelist       Manage protected paths") translated="  --whitelist       管理受保护路径" ;;
        "  --debug           Show detailed operation logs") translated="  --debug           显示详细操作日志" ;;
        "Usage: mo installer [OPTIONS]") translated="用法：mo installer [选项]" ;;
        "Find and remove installer files (.dmg, .pkg, .iso, .xip, .zip).") translated="查找并移除安装包文件（.dmg、.pkg、.iso、.xip、.zip）。" ;;
        "  --dry-run         Preview installer cleanup without making changes") translated="  --dry-run         预览安装包清理，不做实际更改" ;;
        "Usage: mo optimize [OPTIONS]") translated="用法：mo optimize [选项]" ;;
        "Refresh system caches and services, repair safe maintenance issues.") translated="刷新系统缓存与服务，修复安全的维护问题。" ;;
        "  --dry-run, -n     Preview optimization without making changes") translated="  --dry-run, -n     预览优化，不做实际更改" ;;
        "  --whitelist       Manage protected items") translated="  --whitelist       管理受保护项目" ;;
        "Usage: mo touchid [COMMAND]") translated="用法：mo touchid [命令]" ;;
        "Configure Touch ID for sudo authentication.") translated="为 sudo 认证配置触控 ID。" ;;
        "Commands:") translated="命令：" ;;
        "  enable            Enable Touch ID for sudo") translated="  enable            为 sudo 启用触控 ID" ;;
        "  disable           Disable Touch ID for sudo") translated="  disable           为 sudo 停用触控 ID" ;;
        "  status            Show current Touch ID status") translated="  status            显示当前触控 ID 状态" ;;
        "  --dry-run         Preview Touch ID changes without modifying sudo config") translated="  --dry-run         预览触控 ID 改动，不修改 sudo 配置" ;;
        "If no command is provided, an interactive menu is shown.") translated="未提供命令时，会显示交互式菜单。" ;;
        "Usage: mo uninstall [OPTIONS] [APP_NAME | APP_PATH ...]") translated="用法：mo uninstall [选项] [应用名 | 应用路径 ...]" ;;
        "Interactively remove applications and their leftover files.") translated="以交互方式移除应用及其残留文件。" ;;
        "Optionally specify one or more app names to uninstall directly, or an") translated="也可以直接指定一个或多个应用名进行卸载，或指定" ;;
        "app path such as /Applications/Slack.app when two apps share a name.") translated="应用路径（如 /Applications/Slack.app），适用于两个应用同名的情况。" ;;
        "For leftovers from apps that are already gone, use mo clean.") translated="已卸载应用的残留请用 mo clean 清理。" ;;
        "Examples:") translated="示例：" ;;
        "  mo uninstall                   Open interactive app selector") translated="  mo uninstall                   打开交互式应用选择器" ;;
        "  mo uninstall slack             Uninstall Slack") translated="  mo uninstall slack             卸载 Slack" ;;
        "  mo uninstall slack zoom        Uninstall Slack and Zoom") translated="  mo uninstall slack zoom        卸载 Slack 和 Zoom" ;;
        "  mo uninstall --dry-run slack   Preview Slack uninstallation") translated="  mo uninstall --dry-run slack   预览卸载 Slack" ;;
        "  mo uninstall --with-data slack Uninstall Slack with its data selected") translated="  mo uninstall --with-data slack 卸载 Slack 并默认选中其数据" ;;
        "  mo uninstall --list            Show installed apps and the names mo uninstall accepts") translated="  mo uninstall --list            显示已安装应用及 mo uninstall 接受的名称" ;;
        "  --list            List installed apps with the exact name mo uninstall accepts") translated="  --list            列出已安装应用及 mo uninstall 接受的确切名称" ;;
        "  --dry-run         Preview app uninstallation without making changes") translated="  --dry-run         预览应用卸载，不做实际更改" ;;
        "  --permanent       Bypass macOS Trash and rm -rf immediately") translated="  --permanent       跳过 macOS 废纸篓，直接 rm -rf" ;; # SAFE: dictionary value describing the flag, not a deletion site
        "  --with-data       Start with all personal data selected; press D to keep any") translated="  --with-data       默认选中全部个人数据；按 D 保留任意项" ;;
        "  --keep-data       Start with no personal data selected; press D to choose") translated="  --keep-data       默认不选中个人数据；按 D 进行选择" ;;
        "  --whitelist       Not supported for uninstall (use clean/optimize)") translated="  --whitelist       卸载不支持（请用 clean/optimize）" ;;
        "By default, uninstalled files go to the macOS Trash so they can be") translated="默认情况下，卸载的文件会进入 macOS 废纸篓以便恢复。" ;;
        "recovered. Use --permanent to skip the Trash step.") translated="使用 --permanent 可跳过废纸篓步骤。" ;;

        # ===== Install / completion dialogs =====
        "Choose one:") translated="请选择：" ;;
        "To use mole from anywhere, add this line to your shell profile:") translated="要在任意位置使用 mole，请把这一行加入你的 Shell 配置文件：" ;;
        "For example, add it to ~/.zshrc or ~/.bash_profile") translated="例如，加入 ~/.zshrc 或 ~/.bash_profile" ;;
        "Please update via Homebrew:") translated="请通过 Homebrew 更新：" ;;

        # ===== Clean command details (bin/clean.sh, lib/core/base.sh) =====
        "Canceled") translated="已取消" ;;
        "Skipped") translated="已跳过" ;;
        "Authentication failed") translated="认证失败" ;;
        ", continuing with user-level cleanup") translated="，继续以用户级清理" ;;
        "Mole Cleanup Preview") translated="Mole 清理预览" ;;
        "How to protect files:") translated="如何保护文件：" ;;
        "1. Run mo clean --whitelist and press Enter to save your selections") translated="1. 运行 mo clean --whitelist 并按 Enter 保存所选项目" ;;
        "2. Append paths below to ~/.config/mole/whitelist, one per line") translated="2. 将下方路径逐行追加到 ~/.config/mole/whitelist" ;;
        "A saved file replaces optional defaults; built-in safety protections still apply.") translated="保存的文件会替换可选默认值；内置的安全保护仍然生效。" ;;
        "Example:") translated="示例：" ;;
        ", ") translated="，" ;;
        " items") translated=" 项" ;;
        ", counted under ") translated="，已计入 " ;;
        "Cancelled: ") translated="已取消：" ;;
        "Cancelled: a scan or size check") translated="已取消：扫描或大小检查" ;;
        "Cancelled: a cleanup step") translated="已取消：某个清理步骤" ;;
        " timed out (exit ") translated=" 超时（退出码 " ;;
        " was interrupted (exit ") translated=" 被中断（退出码 " ;;
        ").") translated="）。" ;;
        "A required cleanup step failed (exit ") translated="某个必需的清理步骤失败（退出码 " ;;
        " Remaining cleanup was skipped.") translated=" 其余清理已跳过。" ;;
        "Free space: Unknown") translated="可用空间：未知" ;;
        "Summary") translated="摘要" ;;
        "Potential cleanup: ") translated="预计可清理：" ;;
        "Items: ") translated="项目数：" ;;
        "Categories: ") translated="类别数：" ;;
        "Removed: ") translated="已释放：" ;;
        "Partially measured") translated="部分测量" ;;
        "No additional reclaimable space detected.") translated="未检测到其他可释放空间。" ;;
        "No additional space freed.") translated="未释放额外空间。" ;;
        "No significant reclaimable space detected, system already clean.") translated="未检测到明显可释放空间，系统已经很干净。" ;;
        "System was already clean; no additional space freed.") translated="系统已经很干净；未释放额外空间。" ;;
        "Detailed file list: ") translated="详细文件列表：" ;;
        "Cleanup preview file could not be written safely") translated="清理预览文件无法安全写入" ;;
        "Skipped in this preview · ") translated="本次预览中已跳过 · " ;;
        "Disk still ") translated="磁盘已使用 " ;;
        "% full, run ") translated="，运行 " ;;
        " to see the biggest folders") translated=" 查看最大的文件夹" ;;
        " was removed in this release.") translated=" 在此版本中已移除。" ;;
        "mo clean cannot remove files from this shell: writing to ") translated="mo clean 无法从此 Shell 删除文件：写入 " ;;
        " was refused (") translated=" 被拒绝（" ;;
        " If this shell runs in a sandbox, run mo clean in your own terminal.") translated=" 如果此 Shell 运行在沙箱中，请在你自己的终端中运行 mo clean。" ;;
        "item") translated="项目" ;;
        "dir") translated="目录" ;;
        "Nothing to tidy") translated="无需清理" ;;

        # ===== Sudo / admin prompts =====
        "System cleanup requires admin access") translated="系统清理需要管理员权限" ;;
        "System optimization requires admin access") translated="系统优化需要管理员权限" ;;
        "Cleaning Xcode documentation cache requires admin access") translated="清理 Xcode 文档缓存需要管理员权限" ;;
        "Cleaning Xcode Simulator system cache requires admin access") translated="清理 Xcode 模拟器系统缓存需要管理员权限" ;;
        "Admin access required") translated="需要管理员权限" ;;
        "Admin required to uninstall selected apps") translated="卸载所选应用需要管理员权限" ;;
        "Admin required for system apps: ") translated="系统应用需要管理员权限：" ;;
        "Admin required for Homebrew casks: ") translated="Homebrew cask 需要管理员权限：" ;;
        "Admin access denied") translated="管理员拒绝访问" ;;
        "Scanning projects · ") translated="正在扫描项目 · " ;;
        "Scanning project artifacts...") translated="正在扫描项目构建产物..." ;;
        "Scanning...") translated="正在扫描..." ;;
        "Preparing app list...") translated="正在准备应用列表..." ;;
        " application(s)") translated=" 个应用" ;;
        "Remove with:") translated="移除方式：" ;;
        "Matched ") translated="匹配到 " ;;
        " app(s):") translated=" 个应用：" ;;
        "Selected ") translated="已选 " ;;
        " apps:") translated=" 个应用：" ;;
        "Remove ") translated="移除 " ;;
        " apps") translated=" 个应用" ;;
        "[Running]") translated="运行中" ;;
        ", including personal data") translated="，包含个人数据" ;;
        " confirm, ") translated=" 确认，" ;;
        " cancel: ") translated=" 取消：" ;;
        "Press Enter to return to the app list, press q to exit (") translated="按 Enter 返回应用列表，按 q 退出（" ;;
        "Uninstall aborted: ") translated="卸载已中止：" ;;
        "Dry run complete; the list above is the plan and no apps were removed.") translated="预演完成；上方列表即计划内容，未移除任何应用。" ;;
        "Uninstall confirmation needs an interactive terminal; no apps were removed.") translated="卸载确认需要交互式终端；未移除任何应用。" ;;
        "Run mo uninstall from an interactive terminal, or use mo uninstall --list to inspect apps") translated="在交互式终端运行 mo uninstall，或使用 mo uninstall --list 查看应用" ;;
        "Could not read the uninstall confirmation; no apps were removed.") translated="无法读取卸载确认；未移除任何应用。" ;;
        "No applications found for uninstallation") translated="没有找到可卸载的应用" ;;
        "No applications available for uninstallation") translated="没有可供卸载的应用" ;;
        "For a name several apps share, run mo uninstall without a name and choose one.") translated="如果多个应用共用一个名称，请不带名称运行 mo uninstall 进行选择。" ;;
        "Collecting system info...") translated="正在收集系统信息..." ;;
        "Unknown optimize option: ") translated="未知的优化选项：" ;;
        "Use 'mo optimize --help' for supported options.") translated="使用 'mo optimize --help' 查看支持的选项。" ;;
        "Failed to collect system health data") translated="收集系统健康数据失败" ;;
        "Invalid system health data format") translated="系统健康数据格式无效" ;;
        "Optimize task outcomes are incomplete") translated="优化任务结果不完整" ;;
        "Skipping sudo-required optimizations: admin access not granted") translated="跳过需要 sudo 的优化项：未获得管理员权限" ;;
        "Skipped (whitelisted): ") translated="已跳过（受白名单保护）：" ;;
        "Touch ID migrated to sudo_local") translated="触控 ID 已迁移到 sudo_local" ;;
        "Touch ID enabled, via sudo_local, try: sudo ls") translated="触控 ID 已启用（通过 sudo_local），试试：sudo ls" ;;
        "Touch ID enabled, try: sudo ls") translated="触控 ID 已启用，试试：sudo ls" ;;
        "Refusing to write to directory: ") translated="拒绝写入目录：" ;;
        "Failed to write to sudo_local") translated="写入 sudo_local 失败" ;;
        "Failed to modify configuration") translated="修改配置失败" ;;
        "Failed to enable Touch ID") translated="启用触控 ID 失败" ;;
        "Only one touchid command is supported per run") translated="每次运行只支持一个 touchid 命令" ;;
        "Mole Purge") translated="Mole 清除" ;;
        ", Clean old project build artifacts") translated="，清理旧的项目构建产物" ;;
        "  --paths         Edit custom scan directories") translated="  --paths         编辑自定义扫描目录" ;;
        "  --dry-run       Preview purge actions without making changes") translated="  --dry-run       预览清除操作，不做实际更改" ;;
        "  --include-empty Show zero-size project artifact directories") translated="  --include-empty  显示零大小的项目构建产物目录" ;;
        "  --yes           Confirm unattended cleanup of eligible artifacts") translated="  --yes           确认无人值守清理符合条件的产物" ;;
        "  --debug         Enable debug logging") translated="  --debug         启用调试日志" ;;
        "  -h, --help      Show this help message") translated="  -h, --help      显示本帮助" ;;
        "Default Paths:") translated="默认路径：" ;;
        "Use 'mo purge --help' for usage information") translated="使用 'mo purge --help' 查看用法说明" ;;
        "checks before it replaces the original, which moves to the Trash.") translated="校验通过后才会替换原应用，原应用将移入废纸篓。" ;;
        "  --dry-run, -n     List apps and reclaimable space without changes") translated="  --dry-run, -n     列出应用与可回收空间，不做更改" ;;
        "  --debug           Show why apps were skipped") translated="  --debug           显示应用被跳过的原因" ;;
        " apps, ") translated=" 个应用，" ;;
        " of Intel code") translated=" 的 Intel 代码" ;;
        "Quit ") translated="退出 " ;;
        ", then run mo slim again") translated="，然后再次运行 mo slim" ;;
        "mo slim needs an Apple Silicon Mac; on an Intel Mac the Intel code is the code that runs.") translated="mo slim 需要 Apple Silicon Mac；在 Intel Mac 上，Intel 代码就是实际运行的代码。" ;;
        "Run mo slim in a terminal to choose apps.") translated="在终端中运行 mo slim 以选择应用。" ;;
        "Run mo installer in a terminal to choose files.") translated="在终端中运行 mo installer 以选择文件。" ;;
        "whitelisted") translated="已在白名单中" ;;
        "symlink") translated="符号链接" ;;
        "not an app bundle") translated="不是应用包" ;;
        "not owned by you") translated="不属于当前用户" ;;
        "folder not writable") translated="文件夹不可写" ;;
        "no bundle identifier") translated="缺少 Bundle Identifier" ;;
        "protected app") translated="受保护的应用" ;;
        "set to open using Rosetta") translated="已设置为通过 Rosetta 打开" ;;
        "contains files owned by another user") translated="包含其他用户拥有的文件" ;;
        "still running") translated="仍在运行" ;;
        "code signature check failed") translated="代码签名校验失败" ;;
        "signing team changed") translated="签名团队已变化" ;;
        "changed since scan") translated="扫描后已发生变化" ;;
        "Recent sessions") translated="近期会话" ;;
        "No operation history yet.") translated="暂无操作历史。" ;;
        ", legacy run attribution uncertain") translated="，旧版运行归属不确定" ;;
        "not ended") translated="未结束" ;;
        ", ended ") translated="，结束于 " ;;
        "Deletion audit") translated="删除审计" ;;
        "No deletion audit entries yet.") translated="暂无删除审计条目。" ;;
        "Could not remove ") translated="无法移除 " ;;
        "Could not move ") translated="无法移动 " ;;
        " to Trash; left in place") translated=" 到废纸篓；已保留原处" ;;
        "Removed Fish completions: ") translated="已移除 Fish 补全：" ;;
        "Removed shell completion from ") translated="已移除 Shell 补全：" ;;
        "Could not remove shell completion from ") translated="无法移除 Shell 补全：" ;;
        "Could not resolve shell completion file: ") translated="无法解析 Shell 补全文件：" ;;
        "Could not prepare a temporary file to clean shell completion in ") translated="无法准备临时文件来清理其中的 Shell 补全：" ;;
        "Could not rewrite shell completion file: ") translated="无法重写 Shell 补全文件：" ;;
        ": admin access is unavailable in test mode") translated="：测试模式下管理员权限不可用" ;;
        "Attempting to uninstall Mole via Homebrew...") translated="正在尝试通过 Homebrew 卸载 Mole..." ;;
        "Homebrew uninstallation failed:") translated="Homebrew 卸载失败：" ;;
        "Mole uninstalled via Homebrew.") translated="已通过 Homebrew 卸载 Mole。" ;;
        "Homebrew command not found. Please ensure Homebrew is installed and in your PATH.") translated="未找到 Homebrew 命令。请确认已安装 Homebrew 并将其加入 PATH。" ;;
        "Manual step: brew uninstall --force mole") translated="手动步骤：brew uninstall --force mole" ;;
        "Mole was installed via Nix. Self-removal is disabled.") translated="Mole 通过 Nix 安装，已禁用自移除。" ;;
        "Mole Optimization Whitelist - These checks will be skipped during optimization") translated="Mole 优化白名单 - 这些检查将在优化期间跳过" ;;
        "Mole Whitelist - Protected paths won't be deleted") translated="Mole 白名单 - 受保护的路径不会被删除" ;;
        "Saved selections replace optional defaults; built-in safety protections still apply.") translated="保存的选择会替换可选默认值；内置的安全保护仍然生效。" ;;
        "Add one pattern per line to keep items safe.") translated="每行添加一个模式即可保护对应项目。" ;;
        "Whitelist Manager, Select optimize tasks to ignore") translated="白名单管理，选择要忽略的优化任务" ;;
        "Whitelist Manager, Select caches to protect") translated="白名单管理，选择要保护的缓存" ;;
        "Edit: ") translated="编辑：" ;;
        ", any path added there is protected too") translated="，添加到该文件的任意路径同样受保护" ;;
        "Whitelist Updated") translated="白名单已更新" ;;
        "Protected ") translated="已保护 " ;;
        " predefined + ") translated=" 个预定义 + " ;;
        " custom patterns") translated=" 个自定义模式" ;;
        " caches") translated=" 个缓存" ;;
        "Config: ") translated="配置：" ;;
        ", shell config files will not be modified") translated="，不会修改 Shell 配置文件" ;;
        "Will write Fish completions to:") translated="Fish 补全将写入：" ;;
        "[DRY RUN] Would write Fish completions to:") translated="[预演] Fish 补全将写入：" ;;
        "Fish completions written to ") translated="Fish 补全已写入 " ;;
        "[DRY RUN] Would remove stale completion entries from ") translated="[预演] 将清理过期补全条目：" ;;
        "Removed stale completion entries from ") translated="已清理过期补全条目：" ;;
        "[DRY RUN] Would normalize completion entry in ") translated="[预演] 将规范化以下文件中的补全条目：" ;;
        "Unsupported shell: ") translated="不支持的 Shell：" ;;
        "Shell completion updated in ") translated="Shell 补全已更新于 " ;;
        "Will add to ") translated="将添加到 " ;;
        ":") translated="：" ;;
        "Enable completion for ") translated="为 " ;;
        "? ") translated="？" ;;
        "Enter confirm / Q cancel") translated="Enter 确认 / Q 取消" ;;
        "To activate now:") translated="现在即可生效：" ;;
        "Completion added to ") translated="已添加补全至 " ;;
        "mole not found in PATH, install Mole before enabling completion") translated="PATH 中未找到 mole，启用补全前请先安装 Mole" ;;
        "Mole is installed via Homebrew") translated="Mole 已通过 Homebrew 安装" ;;
        "1. Update via Homebrew: ") translated="1. 通过 Homebrew 更新：" ;;
        "2. Switch to manual: ") translated="2. 切换为手动安装：" ;;
        " then re-run this") translated=" 然后重新运行本命令" ;;
        "Interactive menu") translated="交互式菜单" ;;
        "Deep cleanup") translated="深度清理" ;;
        "Remove apps + leftovers") translated="移除应用及残留文件" ;;
        "Check and maintain system") translated="检查并维护系统" ;;
        "Show all commands") translated="显示所有命令" ;;
        "This tool is designed for macOS only") translated="本工具仅支持 macOS" ;;
        "Installation verification failed") translated="安装验证失败" ;;
        "Another install or update is running, wait for it to finish and retry") translated="另有安装或更新正在进行，请等待其完成后重试" ;;
        "Failed to fetch source files. Ensure curl or git is available.") translated="获取源文件失败。请确保 curl 或 git 可用。" ;;
        "Cache credentials first, then retry: sudo -v && mo update") translated="先缓存凭据再重试：sudo -v && mo update" ;;
        "Admin access required, blocked in test mode") translated="需要管理员权限，测试模式下已阻止" ;;
        "Admin access required for /usr/local/bin") translated="/usr/local/bin 需要管理员权限" ;;
        "Could not resolve the latest release tag; installing from main (nightly source)") translated="无法解析最新 release 标签；将从 main（nightly 源码）安装" ;;
        "Invalid pinned source commit") translated="固定的源提交无效" ;;
        "Run the Homebrew update without sudo.") translated="请勿使用 sudo 运行 Homebrew 更新。" ;;
        "Cannot update Homebrew-managed Mole without full installation") translated="无法在不完整安装的情况下更新 Homebrew 管理的 Mole" ;;
        "This is a testing version; use 'mo update' to switch to stable") translated="这是测试版本；使用 'mo update' 切换到正式版" ;;
        "Could not write install channel metadata") translated="无法写入安装通道元数据" ;;
        "Verify sw_vers works, then retry the installation") translated="请确认 sw_vers 可用，然后重试安装" ;;
        "Upgrade macOS before installing this release") translated="请先升级 macOS，再安装此版本" ;;
        "Installed Mole did not answer the bounded help probe") translated="已安装的 Mole 未响应限时帮助探测" ;;
        "Leaving the Homebrew install untouched; this run installs the manual copy beside it") translated="保留 Homebrew 安装不动；本次运行将在其旁边安装手动副本" ;;
        "To remove the Homebrew copy instead: brew uninstall --force mole") translated="如要改为移除 Homebrew 副本：brew uninstall --force mole" ;;
        "Missing value for --prefix") translated="--prefix 缺少值" ;;
        "Missing value for --config") translated="--config 缺少值" ;;
        "QuickLook thumbnails refreshed") translated="QuickLook 缩略图已刷新" ;;
        "Icon services cache rebuilt") translated="图标服务缓存已重建" ;;
        "Spotlight indexing") translated="Spotlight 索引" ;;
        "External enterprise agent pressure detected. Mole will not terminate enterprise security processes; restart or policy checks must happen outside Mole.") translated="检测到外部企业代理压力。Mole 不会终止企业安全进程；重启或策略检查需在 Mole 之外进行。" ;;
        "Gatekeeper and code-signature assessment activity is elevated.") translated="Gatekeeper 与代码签名评估活动偏高。" ;;
        "Metadata indexing or import work is consuming CPU.") translated="元数据索引或导入工作正在占用 CPU。" ;;
        "Performance diagnosis") translated="性能诊断" ;;
        "No sustained high-CPU bottleneck detected") translated="未检测到持续性高 CPU 瓶颈" ;;
        "Memory is tight") translated="内存紧张" ;;

        # ===== Update flow (lib/manage/update.sh) =====
        "macOS: ") translated="系统版本：" ;;
        "SIP: ") translated="SIP：" ;;
        ")") translated="）" ;;
        "Enabled") translated="已启用" ;;
        "Disabled") translated="已停用" ;;
        "Updated to ") translated="已更新到 " ;;
        "latest version") translated="最新版本" ;;
        "nightly build") translated="nightly 构建" ;;
        "Downloading latest version...") translated="正在下载最新版本..." ;;
        "Installing update...") translated="正在安装更新..." ;;
        "Downloading nightly installer...") translated="正在下载 nightly 安装程序..." ;;
        "Installing nightly update...") translated="正在安装 nightly 更新..." ;;
        "Checking for updates...") translated="正在检查更新..." ;;
        "Switching to stable channel...") translated="正在切换到正式版通道..." ;;
        "Downloading repair installer...") translated="正在下载修复安装程序..." ;;
        "Repairing Mole installation...") translated="正在修复 Mole 安装..." ;;
        "Mole was installed via Nix. Self-update is disabled.") translated="Mole 通过 Nix 安装，已禁用自更新。" ;;
        "Nightly update is only available for script installations. Homebrew installs follow stable releases.") translated="Nightly 更新仅适用于脚本安装；Homebrew 安装跟随正式版发布。" ;;
        "Unable to resolve current Mole path") translated="无法解析当前 Mole 路径" ;;
        "Unable to resolve current Mole install directory") translated="无法解析当前 Mole 安装目录" ;;
        "Unable to resolve latest nightly commit. No update was installed.") translated="无法获取最新的 nightly 提交。未安装更新。" ;;
        "Check GitHub access and try again.") translated="请检查 GitHub 访问后重试。" ;;
        "To explicitly reinstall anyway: ") translated="仍要显式重装：" ;;
        "Already on latest nightly, ") translated="已是最新 nightly，" ;;
        "Unable to check for updates. Check network connection.") translated="无法检查更新。请检查网络连接。" ;;
        "Check if you can access GitHub, https://github.com") translated="请检查能否访问 GitHub：https://github.com" ;;
        "Try again with: ") translated="重试命令：" ;;
        "Try again later or use: ") translated="请稍后重试，或使用：" ;;
        "Already on latest version, ") translated="已是最新版本，" ;;
        "Could not resolve host. Check DNS or network connection.") translated="无法解析主机。请检查 DNS 或网络连接。" ;;
        "Failed to connect. Check network or proxy settings.") translated="连接失败。请检查网络或代理设置。" ;;
        "HTTP 404 Not Found. The installer may have moved.") translated="HTTP 404 未找到。安装程序可能已移动。" ;;
        "Connection timed out. Try again or check firewall.") translated="连接超时。请重试或检查防火墙。" ;;
        "TLS connection reset. A local proxy or VPN is likely blocking GitHub.") translated="TLS 连接被重置。可能是本地代理或 VPN 阻断了 GitHub。" ;;
        "Check network connection and try again.") translated="请检查网络连接后重试。" ;;
        "Install curl with: ") translated="安装 curl：" ;;
        "Update failed, wget error") translated="更新失败，wget 错误" ;;
        "curl or wget required") translated="需要 curl 或 wget" ;;
        "To update Mole: nix profile upgrade mole, or update the Mole input in your Nix configuration") translated="更新 Mole：运行 nix profile upgrade mole，或在你的 Nix 配置中更新 Mole input" ;;
        "New nightly commit ") translated="发现新的 nightly 提交 " ;;
        " available, run mo update --nightly") translated="，运行 mo update --nightly" ;;
        "Update ") translated="发现新版本 " ;;
        " available, run mo update") translated="，运行 mo update" ;;
        "Run ") translated="在终端运行 " ;;
        " from a terminal, or cache credentials first: ") translated="，或先缓存凭据：" ;;

        # ===== Menu controls (lib/ui) =====
        "Space Select") translated="空格 选择" ;;
        " selected") translated=" 已选" ;;
        " selected)") translated=" 已选）" ;;
        "/ Search: ") translated="/ 搜索：" ;;
        "(type to search)") translated="（输入以搜索）" ;;
        " | Space | Enter Save | Q Cancel") translated=" | 空格 | 回车 保存 | Q 取消" ;;
        "Enter Save") translated="回车 保存" ;;
        "Enter Apply") translated="回车 应用" ;;
        "Q Cancel") translated="Q 取消" ;;
        "h/l Page") translated="h/l 翻页" ;;
        "A All") translated="A 全选" ;;
        "/ Search") translated="/ 搜索" ;;
        "Esc Clear") translated="Esc 清除" ;;
        "Ctrl+U Clear") translated="Ctrl+U 清除" ;;
        "Date") translated="日期" ;;
        "Name") translated="名称" ;;
        "Size") translated="大小" ;;

        # ===== Status Go TUI (cmd/status) =====
        "Status") translated="状态" ;;
        "Terminal too small. Enlarge the window to view status.") translated="终端窗口太小。请放大窗口以查看状态。" ;;
        "Health ") translated="健康度 " ;;
        "Health") translated="健康度" ;;
        "Memory") translated="内存" ;;
        "Disk") translated="磁盘" ;;
        "Network") translated="网络" ;;
        "Processes") translated="进程" ;;
        "Battery") translated="电池" ;;
        "Uptime") translated="运行时间" ;;
        "Total") translated="总计" ;;
        "Used") translated="已用" ;;
        "Free") translated="可用" ;;
        "Per-core data unavailable, using averaged load") translated="每核数据不可用，使用平均负载" ;;

            *)
                translated="$text"
                ;;
        esac
    else
        translated="$text"
    fi
    printf -v "$_dest" '%s' "$translated"
}

# mole_t <text>: translate a user-facing string for display.
# Returns the zh translation when the active language is zh and the string is
# registered in _mole_i18n_into; otherwise returns the input verbatim.
mole_t() {
    local _mole_t_out=""
    _mole_i18n_into _mole_t_out "${1:-}"
    printf '%s' "$_mole_t_out"
}

# mole_ln <text>: print a translated line, newline included. Call sites that
# previously read echo "$(mole_t ...)" use this instead; it keeps the intent
# obvious and avoids shellcheck SC2005 on a substitution-only echo.
mole_ln() {
    local _mole_ln_out=""
    _mole_i18n_into _mole_ln_out "${1:-}"
    printf '%s\n' "$_mole_ln_out"
}
