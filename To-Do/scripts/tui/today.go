package main

import (
	"encoding/json"
	"fmt"
	"os"
	"path/filepath"
	"time"
)

// todayItem is one start or due time of the current day.
type todayItem struct {
	Time    string `json:"time"`
	Kind    string `json:"kind"` // "start" or "due"
	Title   string `json:"title"`
	Label   string `json:"label"`
	Sub     bool   `json:"sub"`
	Parent  string `json:"parent"` // title of the parent task, for sub-tasks
	Overdue bool   `json:"overdue"`
	Path    string `json:"path"`
}

// todayFeed is what the menu bar panel reads (to-do-tui --today <dir>).
type todayFeed struct {
	Date     string      `json:"date"`     // 2026-11-28
	DayLabel string      `json:"dayLabel"` // Sat 28 Nov
	Updated  string      `json:"updated"`  // 20:18
	Starting int         `json:"starting"`
	Due      int         `json:"due"`
	Overdue  int         `json:"overdue"`
	Items    []todayItem `json:"items"`
}

// buildToday lists the same items as the Today panel of the TUI.
func buildToday(workDir string, now time.Time) todayFeed {
	m := &model{workDir: workDir, expanded: map[string]bool{}}
	start := dayStart(now)
	f := todayFeed{Date: now.Format("2006-01-02"), DayLabel: now.Format("Mon 02 Jan"), Updated: now.Format("15:04"), Items: []todayItem{}}
	for _, a := range m.agenda(start, start.AddDate(0, 0, 1)) {
		over := a.kind == "due" && a.at.Before(now) // judged against the given time, so it can be tested
		it := todayItem{Time: a.at.Format("15:04"), Kind: a.kind, Title: a.title, Label: a.label, Sub: a.isSub, Overdue: over, Path: a.path}
		if a.isSub {
			it.Parent = loadEntity(workDir, filepath.Dir(a.path)).title
		}
		switch a.kind {
		case "start":
			f.Starting++
		case "due":
			f.Due++
			if over {
				f.Overdue++
			}
		}
		f.Items = append(f.Items, it)
	}
	return f
}

func runToday(workDir string) error {
	if _, err := os.Stat(workDir); err != nil {
		return fmt.Errorf("task directory not found: %s", workDir)
	}
	b, err := json.Marshal(buildToday(workDir, time.Now()))
	if err != nil {
		return err
	}
	fmt.Println(string(b))
	return nil
}
