package database

import (
	"fmt"
	"log"
	"os"
	"time"

	"performance-test-todo/migrations"

	"gorm.io/driver/postgres"
	"gorm.io/gorm"
	"gorm.io/gorm/logger"
)

var DB *gorm.DB

// ConnectDB initializes the database connection with connection pooling
func ConnectDB() {
	var err error

	// Database connection string with PgBouncer
	dsn := fmt.Sprintf(
		"host=%s user=%s password=%s dbname=%s port=%s sslmode=disable TimeZone=UTC",
		getEnv("DB_HOST", "localhost"),
		getEnv("DB_USER", "cruduser"),
		getEnv("DB_PASSWORD", "crudpass"),
		getEnv("DB_NAME", "cruddb"),
		getEnv("DB_PORT", "5434"), // PgBouncer port
	)

	// Get connection pool settings from environment
	maxIdleConns := getEnvInt("DB_MAX_IDLE_CONNS", 10)
	maxOpenConns := getEnvInt("DB_MAX_OPEN_CONNS", 100)
	connMaxLifetime := getEnvInt("DB_CONN_MAX_LIFETIME", 3600) // 1 hour
	connMaxIdleTime := getEnvInt("DB_CONN_MAX_IDLE_TIME", 600) // 10 minutes

	// Connect to database with optimized settings
	DB, err = gorm.Open(postgres.Open(dsn), &gorm.Config{
		Logger: logger.Default.LogMode(logger.Info),
		NowFunc: func() time.Time {
			return time.Now().UTC()
		},
	})

	if err != nil {
		log.Fatal("Failed to connect to database:", err)
	}

	// Configure connection pool
	sqlDB, err := DB.DB()
	if err != nil {
		log.Fatal("Failed to get underlying sql.DB:", err)
	}

	// Set connection pool parameters
	sqlDB.SetMaxIdleConns(maxIdleConns)
	sqlDB.SetMaxOpenConns(maxOpenConns)
	sqlDB.SetConnMaxLifetime(time.Duration(connMaxLifetime) * time.Second)
	sqlDB.SetConnMaxIdleTime(time.Duration(connMaxIdleTime) * time.Second)

	// Test the connection
	if err := sqlDB.Ping(); err != nil {
		log.Fatal("Failed to ping database:", err)
	}

	log.Printf("Database connected successfully!")
	log.Printf("Connection pool: MaxIdle=%d, MaxOpen=%d, MaxLifetime=%ds, MaxIdleTime=%ds",
		maxIdleConns, maxOpenConns, connMaxLifetime, connMaxIdleTime)

	// Run migrations
	if err := migrations.RunMigrations(DB); err != nil {
		log.Fatal("Failed to run migrations:", err)
	}
}

// getEnv gets an environment variable with a fallback value
func getEnv(key, fallback string) string {
	if value := os.Getenv(key); value != "" {
		return value
	}
	return fallback
}

// getEnvInt gets an environment variable as integer with a fallback value
func getEnvInt(key string, fallback int) int {
	if value := os.Getenv(key); value != "" {
		if intValue, err := fmt.Sscanf(value, "%d", &fallback); err == nil && intValue == 1 {
			return fallback
		}
	}
	return fallback
}

// GetDBStats returns database connection pool statistics
func GetDBStats() map[string]interface{} {
	if DB == nil {
		return nil
	}

	sqlDB, err := DB.DB()
	if err != nil {
		return nil
	}

	stats := sqlDB.Stats()
	return map[string]interface{}{
		"max_open_connections": stats.MaxOpenConnections,
		"open_connections":     stats.OpenConnections,
		"in_use":               stats.InUse,
		"idle":                 stats.Idle,
		"wait_count":           stats.WaitCount,
		"wait_duration":        stats.WaitDuration.String(),
		"max_idle_closed":      stats.MaxIdleClosed,
		"max_idle_time_closed": stats.MaxIdleTimeClosed,
		"max_lifetime_closed":  stats.MaxLifetimeClosed,
	}
}
