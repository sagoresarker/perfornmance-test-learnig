package main

import (
	"log"
	"net/http"
	_ "net/http/pprof"
	"os"

	"performance-test-todo/database"
	"performance-test-todo/handlers"

	"github.com/gin-gonic/gin"
	"github.com/joho/godotenv"
)

func main() {
	// Load environment variables
	if err := godotenv.Load(); err != nil {
		log.Println("No .env file found, using default values")
	}

	// Connect to database
	database.ConnectDB()

	// Start profiling server in background
	go func() {
		log.Println("Profiling server starting on :6060")
		log.Println("Profiling endpoints:")
		log.Println("  - http://localhost:6060/debug/pprof/")
		log.Println("  - http://localhost:6060/debug/pprof/profile")
		log.Println("  - http://localhost:6060/debug/pprof/heap")
		log.Println("  - http://localhost:6060/debug/pprof/goroutine")
		log.Println(http.ListenAndServe("localhost:6060", nil))
	}()

	// Set Gin mode
	if os.Getenv("GIN_MODE") == "release" {
		gin.SetMode(gin.ReleaseMode)
	}

	// Create Gin router
	router := gin.Default()

	// Add CORS middleware
	router.Use(func(c *gin.Context) {
		c.Header("Access-Control-Allow-Origin", "*")
		c.Header("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS")
		c.Header("Access-Control-Allow-Headers", "Content-Type, Authorization")

		if c.Request.Method == "OPTIONS" {
			c.AbortWithStatus(204)
			return
		}

		c.Next()
	})

	// Health check endpoint
	router.GET("/health", func(c *gin.Context) {
		c.JSON(200, gin.H{
			"status":  "ok",
			"message": "Server is running",
		})
	})

	// Database health check endpoint
	router.GET("/health/db", func(c *gin.Context) {
		stats := database.GetDBStats()
		if stats == nil {
			c.JSON(http.StatusServiceUnavailable, gin.H{
				"status": "DOWN",
				"error":  "Database not connected",
			})
			return
		}

		// Check if we can ping the database
		sqlDB, err := database.DB.DB()
		if err != nil {
			c.JSON(http.StatusServiceUnavailable, gin.H{
				"status": "DOWN",
				"error":  "Failed to get database connection",
			})
			return
		}

		if err := sqlDB.Ping(); err != nil {
			c.JSON(http.StatusServiceUnavailable, gin.H{
				"status": "DOWN",
				"error":  "Database ping failed",
			})
			return
		}

		c.JSON(http.StatusOK, gin.H{
			"status":          "UP",
			"database":        "PostgreSQL",
			"connection_pool": stats,
		})
	})

	// API routes
	api := router.Group("/api/v1")
	{
		// User routes
		users := api.Group("/users")
		{
			users.POST("", handlers.CreateUser)       // Create user
			users.GET("", handlers.GetUsers)          // Get all users
			users.GET("/:id", handlers.GetUser)       // Get user by ID
			users.PUT("/:id", handlers.UpdateUser)    // Update user
			users.DELETE("/:id", handlers.DeleteUser) // Delete user
		}
	}

	// Get port from environment or use default
	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}

	log.Printf("Server starting on port %s", port)
	log.Printf("Health check: http://localhost:%s/health", port)
	log.Printf("API endpoints: http://localhost:%s/api/v1/users", port)

	// Start server
	if err := router.Run(":" + port); err != nil {
		log.Fatal("Failed to start server:", err)
	}
}
