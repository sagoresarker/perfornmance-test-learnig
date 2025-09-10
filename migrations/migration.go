package migrations

import (
	"fmt"
	"log"
	"time"

	"performance-test-todo/models"

	"gorm.io/gorm"
)

// Migration represents a database migration
type Migration struct {
	ID        uint      `gorm:"primaryKey"`
	Version   string    `gorm:"uniqueIndex;not null"`
	Name      string    `gorm:"not null"`
	AppliedAt time.Time `gorm:"not null"`
}

// MigrationFunc represents a migration function
type MigrationFunc func(db *gorm.DB) error

// MigrationEntry represents a migration entry
type MigrationEntry struct {
	Version string
	Name    string
	Up      MigrationFunc
	Down    MigrationFunc
}

// Migrations list all available migrations
var Migrations = []MigrationEntry{
	{
		Version: "001",
		Name:    "create_users_table",
		Up:      createUsersTable,
		Down:    dropUsersTable,
	},
	{
		Version: "002",
		Name:    "add_user_status_field",
		Up:      addUserStatusField,
		Down:    removeUserStatusField,
	},
}

// RunMigrations runs all pending migrations
func RunMigrations(db *gorm.DB) error {

	// Create migrations table if it doesn't exist
	if err := db.AutoMigrate(&Migration{}); err != nil {
		return fmt.Errorf("failed to create migrations table: %w", err)
	}

	// Get applied migrations
	var appliedMigrations []Migration
	if err := db.Find(&appliedMigrations).Error; err != nil {
		return fmt.Errorf("failed to get applied migrations: %w", err)
	}

	appliedVersions := make(map[string]bool)
	for _, migration := range appliedMigrations {
		appliedVersions[migration.Version] = true
	}

	// Run pending migrations
	for _, migration := range Migrations {
		if !appliedVersions[migration.Version] {
			log.Printf("Running migration %s: %s", migration.Version, migration.Name)

			if err := migration.Up(db); err != nil {
				return fmt.Errorf("failed to run migration %s: %w", migration.Version, err)
			}

			// Record migration
			record := Migration{
				Version:   migration.Version,
				Name:      migration.Name,
				AppliedAt: time.Now(),
			}

			if err := db.Create(&record).Error; err != nil {
				return fmt.Errorf("failed to record migration %s: %w", migration.Version, err)
			}

			log.Printf("Migration %s completed successfully", migration.Version)
		}
	}

	log.Println("All migrations completed successfully!")
	return nil
}

// RollbackMigration rolls back the last migration
func RollbackMigration(db *gorm.DB) error {

	// Get the last applied migration
	var lastMigration Migration
	if err := db.Order("applied_at DESC").First(&lastMigration).Error; err != nil {
		if err == gorm.ErrRecordNotFound {
			return fmt.Errorf("no migrations to rollback")
		}
		return fmt.Errorf("failed to get last migration: %w", err)
	}

	// Find the migration entry
	var migrationEntry *MigrationEntry
	for _, migration := range Migrations {
		if migration.Version == lastMigration.Version {
			migrationEntry = &migration
			break
		}
	}

	if migrationEntry == nil {
		return fmt.Errorf("migration %s not found in migration list", lastMigration.Version)
	}

	// Run the down migration
	log.Printf("Rolling back migration %s: %s", lastMigration.Version, lastMigration.Name)
	if err := migrationEntry.Down(db); err != nil {
		return fmt.Errorf("failed to rollback migration %s: %w", lastMigration.Version, err)
	}

	// Remove migration record
	if err := db.Delete(&lastMigration).Error; err != nil {
		return fmt.Errorf("failed to remove migration record: %w", err)
	}

	log.Printf("Migration %s rolled back successfully", lastMigration.Version)
	return nil
}

// GetMigrationStatus returns the status of all migrations
func GetMigrationStatus(db *gorm.DB) ([]MigrationStatus, error) {

	// Get applied migrations
	var appliedMigrations []Migration
	if err := db.Find(&appliedMigrations).Error; err != nil {
		return nil, fmt.Errorf("failed to get applied migrations: %w", err)
	}

	appliedVersions := make(map[string]Migration)
	for _, migration := range appliedMigrations {
		appliedVersions[migration.Version] = migration
	}

	// Build status list
	var status []MigrationStatus
	for _, migration := range Migrations {
		applied, exists := appliedVersions[migration.Version]
		status = append(status, MigrationStatus{
			Version:   migration.Version,
			Name:      migration.Name,
			Applied:   exists,
			AppliedAt: applied.AppliedAt,
		})
	}

	return status, nil
}

// MigrationStatus represents the status of a migration
type MigrationStatus struct {
	Version   string
	Name      string
	Applied   bool
	AppliedAt time.Time
}

// Migration functions

// createUsersTable creates the users table
func createUsersTable(db *gorm.DB) error {
	return db.AutoMigrate(&models.User{})
}

// dropUsersTable drops the users table
func dropUsersTable(db *gorm.DB) error {
	return db.Migrator().DropTable(&models.User{})
}

// addUserIndexes adds indexes to the users table
func addUserIndexes(db *gorm.DB) error {
	// Check if index already exists before creating
	if !db.Migrator().HasIndex(&models.User{}, "idx_users_created_at") {
		if err := db.Migrator().CreateIndex(&models.User{}, "idx_users_created_at"); err != nil {
			return err
		}
	}

	return nil
}

// removeUserIndexes removes indexes from the users table
func removeUserIndexes(db *gorm.DB) error {
	// Only remove the created_at index if it exists (email index is part of table structure)
	if db.Migrator().HasIndex(&models.User{}, "idx_users_created_at") {
		if err := db.Migrator().DropIndex(&models.User{}, "idx_users_created_at"); err != nil {
			return err
		}
	}

	return nil
}

// addUserStatusField adds a status field to the users table
func addUserStatusField(db *gorm.DB) error {
	// Check if column already exists before adding
	if !db.Migrator().HasColumn(&models.User{}, "status") {
		return db.Migrator().AddColumn(&models.User{}, "status")
	}
	return nil
}

// removeUserStatusField removes the status field from the users table
func removeUserStatusField(db *gorm.DB) error {
	// Check if column exists before removing
	if db.Migrator().HasColumn(&models.User{}, "status") {
		return db.Migrator().DropColumn(&models.User{}, "status")
	}
	return nil
}
