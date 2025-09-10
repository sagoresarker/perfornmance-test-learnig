# Makefile for Go CRUD API

.PHONY: help build run clean test deps docker-up docker-down migrate-status migrate-up migrate-down perf-test perf-profile

# Default target
help:
	@echo "Available commands:"
	@echo "  deps           - Install dependencies"
	@echo "  build          - Build the application"
	@echo "  run            - Run the application"
	@echo "  docker-up      - Start PostgreSQL with Docker Compose"
	@echo "  docker-down    - Stop PostgreSQL with Docker Compose"
	@echo "  clean          - Clean build artifacts"
	@echo "  test           - Run tests"
	@echo "  migrate-status - Show migration status"
	@echo "  migrate-up     - Run pending migrations"
	@echo "  migrate-down   - Rollback last migration"
	@echo "  perf-test      - Run performance tests"
	@echo "  perf-profile   - Start profiling analysis"
	@echo "  jmeter-test    - Run JMeter tests"
	@echo "  jmeter-gui     - Open JMeter GUI"

# Install dependencies
deps:
	go mod tidy
	go mod download

# Build the application
build:
	go build -o bin/crud-api main.go

# Run the application
run:
	go run main.go

# Start PostgreSQL with Docker Compose
docker-up:
	docker-compose up -d

# Stop PostgreSQL with Docker Compose
docker-down:
	docker-compose down

# Clean build artifacts
clean:
	rm -rf bin/

# Run tests (if any)
test:
	go test ./...

# Full setup: start database and run application
dev: docker-up run

# Production build
prod: build
	@echo "Built binary: bin/crud-api"

# Migration commands
migrate-status:
	go run cmd/migrate/main.go -command=status

migrate-up:
	go run cmd/migrate/main.go -command=up

migrate-down:
	go run cmd/migrate/main.go -command=down

# Performance testing commands
perf-test:
	@echo "Running performance tests..."
	./performance-tests/run-tests.sh

perf-profile:
	@echo "Starting profiling analysis..."
	@echo "Profiling endpoints available at:"
	@echo "  - http://localhost:6060/debug/pprof/"
	@echo "  - http://localhost:6060/debug/pprof/profile"
	@echo "  - http://localhost:6060/debug/pprof/heap"
	@echo ""
	@echo "To analyze profiles:"
	@echo "  go tool pprof -http=:8081 http://localhost:6060/debug/pprof/profile"
	@echo "  go tool pprof -http=:8081 http://localhost:6060/debug/pprof/heap"

# JMeter testing commands
jmeter-test:
	@echo "Running JMeter tests..."
	./performance-tests/jmeter/run-jmeter-tests.sh

jmeter-gui:
	@echo "Opening JMeter GUI..."
	jmeter

# PostgreSQL Cluster commands
cluster-setup:
	@echo "Setting up PostgreSQL cluster..."
	./setup-cluster.sh

cluster-monitor:
	@echo "Monitoring PostgreSQL cluster..."
	./monitor-cluster.sh

cluster-stop:
	@echo "Stopping PostgreSQL cluster..."
	docker-compose -f docker-compose.cluster.yml down

cluster-logs:
	@echo "Showing cluster logs..."
	docker-compose -f docker-compose.cluster.yml logs -f

cluster-run:
	@echo "Running application with cluster configuration..."
	export $$(cat config.cluster.env | xargs) && go run main.go
