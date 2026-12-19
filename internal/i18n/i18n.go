// Package i18n provides lightweight English/Simplified Chinese localization
// for Mole's Go TUIs (cmd/status, cmd/analyze).
//
// The display language is resolved once from the environment, with the same
// precedence as the shell side (lib/core/i18n.sh): MOLE_LANG wins, then
// LC_ALL, LC_MESSAGES, LANG; a "zh" prefix selects Simplified Chinese and
// everything else falls back to English.
//
// T returns the registered translation of s when the active language is zh,
// and s itself otherwise. Unregistered strings pass through unchanged, so
// partial coverage degrades to English instead of printing blanks or keys.
package i18n

import (
	"os"
	"strings"
	"sync"
)

var (
	langOnce sync.Once
	langVal  string
)

// resolveLang picks the first non-empty language variable and maps a "zh"
// prefix to Simplified Chinese; anything else (including an empty set) is
// English.
func resolveLang() string {
	for _, key := range []string{"MOLE_LANG", "LC_ALL", "LC_MESSAGES", "LANG"} {
		v := os.Getenv(key)
		if v == "" {
			continue
		}
		if strings.HasPrefix(v, "zh") || strings.HasPrefix(v, "ZH") {
			return "zh"
		}
		return "en"
	}
	return "en"
}

// IsZh reports whether the display language is Simplified Chinese.
func IsZh() bool {
	langOnce.Do(func() { langVal = resolveLang() })
	return langVal == "zh"
}

// zhTexts maps every registered English source string to its Simplified
// Chinese display text. Keep keys byte-identical to the call sites.
var zhTexts = map[string]string{
	// cmd/status/view.go
	"Terminal too small. Enlarge the window to view status.": "终端窗口太小。请放大窗口以查看状态。",
	"Status":    "状态",
	"Health ":   "健康度 ",
	"Health %s": "健康度 %s",
	"up ":       "已运行 ",
	"Memory":    "内存",
	"Disk":      "磁盘",
	"Processes": "进程",
	"Network":   "网络",
	"Power":     "电源",
	"Per-core data unavailable, using averaged load": "每核数据不可用，使用平均负载",
	"Status warn":                          "状态警告",
	"Status critical":                      "状态严重",
	"Collecting...":                        "收集中...",
	"No disks detected":                    "未检测到磁盘",
	"Failing":                              "故障",
	"Back up now":                          "立即备份",
	"UNKNOWN · process sample unavailable": "未知 · 进程采样不可用",
	"No battery":                           "无电池",
	"ERROR: ":                              "错误：",

	// cmd/status/metrics_health.go
	"Service Soon": "需要维护",
	"Fair":         "一般",
	"Healthy":      "健康",

	// cmd/status/diagnosis.go
	"Memory pressure high":       "内存压力偏高",
	"CPU load high":              "CPU 负载偏高",
	"CPU temperature high":       "CPU 温度偏高",
	"%s memory pressure":         "%s 内存占用偏高",
	"%s high CPU":                "%s CPU 占用偏高",
	"SMART failing, back up now": "SMART 状态欠佳，建议备份",
	"Disk low, %s free":          "磁盘偏低，剩余 %s",
	"Battery condition: ":        "电池状况：",
	"Battery health low":         "电池健康偏低",
	"Battery cycles high":        "电池循环次数偏高",
	"Disk I/O busy":              "磁盘 I/O 繁忙",
	"All clear":                  "一切正常",

	// cmd/status/main.go
	"Loading...": "加载中...",
	"Use 'mo status --help' for usage information": "使用 'mo status --help' 查看用法说明",

	// cmd/analyze/view.go
	"Analyze Disk  ":                "分析磁盘  ",
	"Select a location to explore:": "选择要探索的位置：",
	"Type to filter":                "输入以过滤",
	"Enter Apply":                   "回车 应用",
	"Esc Clear filter":              "Esc 清除过滤",
	"Esc Clear":                     "Esc 清除",
	"Space Select":                  "空格 选择",
	"Esc Back":                      "Esc 返回",
	"R Refresh":                     "R 刷新",
	"O Open":                        "O 打开",
	"P Preview":                     "P 预览",
	"F File":                        "F 文件",
	"C Copy":                        "C 复制",
	"/ Edit":                        "/ 编辑",
	"⌫ Del":                         "⌫ 删除",
	"Esc/Q Quit":                    "Esc/Q 退出",
	"Q/Ctrl+C Quit":                 "Q/Ctrl+C 退出",
	"Ctrl+C Quit":                   "Ctrl+C 退出",
	"Q Quit":                        "Q 退出",
}

// T returns the localized display text for s.
func T(s string) string {
	if !IsZh() {
		return s
	}
	if t, ok := zhTexts[s]; ok {
		return t
	}
	return s
}
