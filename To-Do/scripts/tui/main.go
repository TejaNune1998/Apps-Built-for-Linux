package main

import (
	"fmt"
	"os"
	"path/filepath"

	tea "charm.land/bubbletea/v2"
)

// completeTask marks a task or sub-task Completed without opening the UI.
// Its sub-tasks follow, and a repeating task gets its next occurrence. The
// "Done" button of the alert notification uses this.
func completeTask(path string) error {
	if _, err := os.Stat(filepath.Join(path, ".tmp", "title")); err != nil {
		return fmt.Errorf("not a task folder: %s", path)
	}
	if closedKind(filepath.Base(path)) != "" {
		return fmt.Errorf("already closed: %s", path)
	}
	return closeEntity(path, "DONE", "Completed", "No", "")
}

func main() {
	if len(os.Args) == 3 && os.Args[1] == "--complete" {
		if err := completeTask(os.Args[2]); err != nil {
			fmt.Fprintln(os.Stderr, err)
			os.Exit(1)
		}
		fmt.Println("Marked as completed:", os.Args[2])
		return
	}
	if len(os.Args) == 3 && os.Args[1] == "--today" {
		if err := runToday(os.Args[2]); err != nil {
			fmt.Fprintln(os.Stderr, err)
			os.Exit(1)
		}
		return
	}
	alt := true // alternate screen keeps mouse clicks exactly on the cells
	dir := ""
	for _, a := range os.Args[1:] {
		switch a {
		case "--inline":
			alt = false
		case "--alt":
			alt = true
		default:
			dir = a
		}
	}
	if dir == "" {
		fmt.Println("Usage: to-do-tui [--inline] <task-directory>")
		os.Exit(1)
	}
	if _, e := os.Stat(dir); e != nil {
		fmt.Println("Task directory not found:", dir)
		os.Exit(1)
	}
	if _, e := tea.NewProgram(newModel(dir, alt)).Run(); e != nil {
		fmt.Println("Error:", e)
		os.Exit(1)
	}
}
