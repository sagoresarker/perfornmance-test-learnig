# Performance Testing Learning Project

A Go CRUD API with PostgreSQL clustering, PgBouncer connection pooling, and comprehensive performance testing tools.

## Features

- **Go CRUD API** with Gin framework and GORM
- **PostgreSQL Clustering** (Primary + Replica)
- **PgBouncer** connection pooling
- **Performance Testing** with k6 and JMeter
- **Go Profiling** with pprof
- **Database Migrations** system

## Quick Start

### 1. Basic Setup
```bash
# Install dependencies
go mod tidy

# Start PostgreSQL cluster with PgBouncer
make cluster-setup

# Run application
make cluster-run
```

### 2. Performance Testing
```bash
# Run k6 tests
make perf-test

# Run JMeter tests
make jmeter-test

# View Go profiling
make perf-profile
```

## Architecture

```
Application (Port 8085)
    ↓
PgBouncer (Port 5434)
    ↓
PostgreSQL Primary (Port 5432)
    ↓
PostgreSQL Replica (Port 5433)
```

## API Endpoints

- `GET /health` - Health check
- `GET /health/db` - Database connection pool stats
- `POST /api/v1/users` - Create user
- `GET /api/v1/users` - List users
- `GET /api/v1/users/:id` - Get user
- `PUT /api/v1/users/:id` - Update user
- `DELETE /api/v1/users/:id` - Delete user

## Commands

```bash
# Development
make dev              # Run with direct PostgreSQL
make cluster-run      # Run with PgBouncer

# Database
make migrate-status   # Check migration status
make migrate-up       # Run migrations

# Performance Testing
make perf-test        # Run k6 tests
make jmeter-test      # Run JMeter tests
make perf-profile     # Start Go profiling server

# Monitoring
make cluster-monitor  # Monitor cluster health
make cluster-logs     # View cluster logs
```

## Configuration

- **Basic**: `config.env` (Direct PostgreSQL)
- **Cluster**: `config.cluster.env` (PgBouncer + Clustering)

## Performance Tools

- **k6**: Load testing scripts in `performance-tests/k6/`
- **JMeter**: Test plans in `performance-tests/jmeter/`
- **Go pprof**: Profiling on `http://localhost:6060/debug/pprof/`

## Documentation

- [Performance Testing Guide](PERFORMANCE_TESTING.md)
- [PostgreSQL Clustering](POSTGRES_CLUSTERING.md)
- [Database Migrations](MIGRATIONS.md)
