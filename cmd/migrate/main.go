package main

import (
	"flag"
	"fmt"
	"log"
	"os"

	"performance-test-todo/database"
	"performance-test-todo/migrations"
	_ "net/http/pprof"
)

func main() {
	var (
		command = flag.String("command", "status", "Migration command: status, up, down, reset")
	)
	flag.Parse()

	// Connect to database
	database.ConnectDB()

	switch *command {
	case "status":
		showMigrationStatus()
	case "up":
		runMigrations()
	case "down":
		rollbackMigration()
	case "reset":
		resetMigrations()
	default:
		fmt.Printf("Unknown command: %s\n", *command)
		fmt.Println("Available commands: status, up, down, reset")
		os.Exit(1)
	}
}

func showMigrationStatus() {
	status, err := migrations.GetMigrationStatus(database.DB)
	if err != nil {
		log.Fatal("Failed to get migration status:", err)
	}

	fmt.Println("Migration Status:")
	fmt.Println("=================")
	fmt.Printf("%-8s %-25s %-10s %-20s\n", "Version", "Name", "Applied", "Applied At")
	fmt.Println("-------- ------------------------- ---------- --------------------")

	for _, s := range status {
		applied := "No"
		appliedAt := "N/A"
		if s.Applied {
			applied = "Yes"
			appliedAt = s.AppliedAt.Format("2006-01-02 15:04:05")
		}
		fmt.Printf("%-8s %-25s %-10s %-20s\n", s.Version, s.Name, applied, appliedAt)
	}
}

func runMigrations() {
	fmt.Println("Running migrations...")
	if err := migrations.RunMigrations(database.DB); err != nil {
		log.Fatal("Failed to run migrations:", err)
	}
	fmt.Println("Migrations completed successfully!")
}

func rollbackMigration() {
	fmt.Println("Rolling back last migration...")
	if err := migrations.RollbackMigration(database.DB); err != nil {
		log.Fatal("Failed to rollback migration:", err)
	}
	fmt.Println("Migration rolled back successfully!")
}

func resetMigrations() {
	fmt.Println("Resetting all migrations...")
	// This would require implementing a reset function in migrations package
	fmt.Println("Reset functionality not implemented yet.")
}
