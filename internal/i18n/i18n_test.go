package i18n

import "testing"

func TestResolveLangPrecedence(t *testing.T) {
	cases := []struct {
		name string
		env  map[string]string
		want string
	}{
		{"empty environment", map[string]string{}, "en"},
		{"Chinese LANG", map[string]string{"LANG": "zh_CN.UTF-8"}, "zh"},
		{"English LANG", map[string]string{"LANG": "en_US.UTF-8"}, "en"},
		{"MOLE_LANG overrides a Chinese locale", map[string]string{"MOLE_LANG": "en", "LANG": "zh_CN.UTF-8"}, "en"},
		{"MOLE_LANG selects Chinese", map[string]string{"MOLE_LANG": "zh", "LANG": "en_US.UTF-8"}, "zh"},
		{"LC_ALL beats LANG", map[string]string{"LC_ALL": "zh_TW.UTF-8", "LANG": "en_US.UTF-8"}, "zh"},
		{"zh prefix without region", map[string]string{"LANG": "zh-Hans"}, "zh"},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			for _, key := range []string{"MOLE_LANG", "LC_ALL", "LC_MESSAGES", "LANG"} {
				t.Setenv(key, tc.env[key])
			}
			if got := resolveLang(); got != tc.want {
				t.Errorf("resolveLang() = %q, want %q", got, tc.want)
			}
		})
	}
}

func TestTFallsBackToSourceWhenEnglish(t *testing.T) {
	t.Setenv("MOLE_LANG", "en")
	if got := T("Status"); got != "Status" {
		t.Errorf("T(%q) with MOLE_LANG=en = %q", "Status", got)
	}
	if got := T("Not registered anywhere"); got != "Not registered anywhere" {
		t.Errorf("unregistered string did not pass through: %q", got)
	}
}

func TestZhTextsCoverKeyLabels(t *testing.T) {
	for _, key := range []string{"Status", "Memory", "Disk", "Network", "Processes", "Collecting..."} {
		if _, ok := zhTexts[key]; !ok {
			t.Errorf("zhTexts is missing the key %q", key)
		}
	}
}
