# PostgreSQL Clustering Setup

This document explains how to set up and use PostgreSQL clustering with PgBouncer for high-performance applications.

## 🏗️ Architecture

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Go Application │    │    PgBouncer    │    │ PostgreSQL      │
│   (Port 8085)   │───▶│  (Port 5434)    │───▶│ Primary (5432)  │
│                 │    │ Connection Pool │    │                 │
└─────────────────┘    └─────────────────┘    └─────────────────┘
                                │                        │
                                │                        ▼
                                │                ┌─────────────────┐
                                │                │ PostgreSQL      │
                                └───────────────▶│ Replica (5433)  │
                                                 │ (Read-only)     │
                                                 └─────────────────┘
```

## 🚀 Quick Start

### 1. Setup the Cluster
```bash
# Start PostgreSQL cluster with PgBouncer
make cluster-setup

# Or manually:
./setup-cluster.sh
```

### 2. Run Your Application
```bash
# Run with cluster configuration
make cluster-run

# Or manually:
export $(cat config.cluster.env | xargs) && go run main.go
```

### 3. Monitor the Cluster
```bash
# Check cluster health and performance
make cluster-monitor

# Or manually:
./monitor-cluster.sh
```

## 📊 Performance Optimizations

### PostgreSQL Configuration
- **Shared Buffers**: 256MB (25% of RAM)
- **Work Memory**: 4MB per operation
- **Maintenance Work Memory**: 64MB
- **Max Connections**: 200 per instance
- **Slow Query Logging**: Queries > 200ms
- **Connection Pooling**: Via PgBouncer

### PgBouncer Configuration
- **Pool Mode**: Transaction-level pooling
- **Max Client Connections**: 1000
- **Default Pool Size**: 25 connections
- **Min Pool Size**: 5 connections
- **Reserve Pool**: 5 connections
- **Server Reset Query**: DISCARD ALL

### Go Application Configuration
- **Max Idle Connections**: 10
- **Max Open Connections**: 100
- **Connection Max Lifetime**: 1 hour
- **Connection Max Idle Time**: 10 minutes

## 🔧 Configuration Files

### Environment Variables (`config.cluster.env`)
```bash
# Database Connection (via PgBouncer)
DB_HOST=localhost
DB_USER=cruduser
DB_PASSWORD=crudpass
DB_NAME=cruddb
DB_PORT=5434

# Connection Pool Settings
DB_MAX_IDLE_CONNS=10
DB_MAX_OPEN_CONNS=100
DB_CONN_MAX_LIFETIME=3600
DB_CONN_MAX_IDLE_TIME=600

# Application Settings
PORT=8085
GIN_MODE=debug
```

### Docker Compose (`docker-compose.cluster.yml`)
- PostgreSQL Primary (Port 5432)
- PostgreSQL Replica (Port 5433)
- PgBouncer (Port 5434)
- pgAdmin (Port 8081)

## 📈 Monitoring and Health Checks

### Health Check Endpoints
```bash
# Basic health check
curl http://localhost:8085/health

# Database health check with connection pool stats
curl http://localhost:8085/health/db
```

### Monitoring Commands
```bash
# Check cluster status
make cluster-monitor

# View logs
make cluster-logs

# Check PgBouncer pools
docker exec pgbouncer psql -h localhost -p 5432 -U cruduser -d cruddb -c "SHOW POOLS;"

# Check PostgreSQL connections
docker exec postgres-primary psql -U cruduser -d cruddb -c "SELECT count(*) FROM pg_stat_activity;"
```

## 🛠️ Troubleshooting

### Common Issues

#### 1. "Too Many Clients Already" Error
**Problem**: Connection pool exhaustion
**Solution**:
- Check PgBouncer pool settings
- Increase `max_client_conn` in PgBouncer
- Optimize connection usage in Go application

#### 2. Slow Queries (>200ms)
**Problem**: Database performance issues
**Solution**:
- Check slow query logs
- Optimize database indexes
- Tune PostgreSQL configuration
- Monitor connection pool utilization

#### 3. Connection Timeouts
**Problem**: Network or pool issues
**Solution**:
- Check PgBouncer health
- Verify PostgreSQL is running
- Check network connectivity
- Review connection pool settings

### Debug Commands
```bash
# Check container status
docker ps | grep postgres

# View PgBouncer logs
docker logs pgbouncer

# View PostgreSQL logs
docker logs postgres-primary
docker logs postgres-replica

# Test database connection
docker exec pgbouncer psql -h localhost -p 5432 -U cruduser -d cruddb -c "SELECT 1;"
```

## 📊 Performance Testing

### Load Testing with k6
```bash
# Run performance tests against clustered setup
export $(cat config.cluster.env | xargs) && go run main.go &
./performance-tests/k6/run-k6-tests.sh
```

### JMeter Testing
```bash
# Run JMeter tests
make jmeter-test
```

## 🔄 Maintenance

### Regular Tasks
1. **Monitor Connection Pool Usage**
   ```bash
   make cluster-monitor
   ```

2. **Check Slow Queries**
   ```bash
   docker exec postgres-primary grep "duration:" /var/lib/postgresql/data/log/postgresql-*.log
   ```

3. **Review Database Statistics**
   ```bash
   docker exec postgres-primary psql -U cruduser -d cruddb -c "SELECT * FROM pg_stat_user_tables;"
   ```

### Scaling
- **Horizontal**: Add more replica instances
- **Vertical**: Increase memory and CPU resources
- **Connection Pool**: Adjust PgBouncer settings

## 📚 Additional Resources

- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [PgBouncer Documentation](https://www.pgbouncer.org/)
- [GORM Connection Pooling](https://gorm.io/docs/generic_interface.html)
- [Docker Compose Documentation](https://docs.docker.com/compose/)

## 🎯 Performance Targets

- **Response Time**: < 200ms (95th percentile)
- **Throughput**: > 1000 RPS
- **Error Rate**: < 0.1%
- **Connection Pool Utilization**: < 80%
- **Database CPU Usage**: < 70%
- **Memory Usage**: < 80% of allocated

## 🚨 Alerts and Monitoring

Set up monitoring for:
- Connection pool exhaustion
- Slow queries (>200ms)
- High error rates
- Database connection failures
- Memory usage spikes
- CPU usage spikes

---

**Note**: This setup is optimized for development and testing. For production, consider additional security measures, backup strategies, and monitoring solutions.
