# Performance Testing Guide

This guide covers comprehensive performance testing for the Go CRUD API using industry-standard open-source tools.

## 🛠️ **Tools Setup**

### 1. k6 (Primary Performance Testing Tool)
```bash
# Install k6
brew install k6

# Verify installation
k6 version
```

### 2. Apache JMeter (Alternative Load Testing)
```bash
# Install JMeter
brew install jmeter

# Or download from: https://jmeter.apache.org/download_jmeter.cgi
```

### 3. Go Profiling (Built-in)
```bash
# Profiling is already enabled in the application
# Access at: http://localhost:6060/debug/pprof/
```

## 🚀 **Quick Start**

### 1. Start the Application
```bash
# Start PostgreSQL
make docker-up

# Start the API with profiling enabled
make run
```

### 2. Run Performance Tests
```bash
# Run all performance tests
make perf-test

# Or run individual tests
k6 run performance-tests/k6/basic-load-test.js
k6 run performance-tests/k6/stress-test.js
k6 run performance-tests/k6/spike-test.js
```

### 3. Analyze Results
```bash
# View profiling data
make perf-profile

# Analyze CPU profile
go tool pprof -http=:8081 http://localhost:6060/debug/pprof/profile

# Analyze memory profile
go tool pprof -http=:8081 http://localhost:6060/debug/pprof/heap
```

## 📊 **Test Scenarios**

### 1. Basic Load Test (`basic-load-test.js`)
- **Users**: 10-50 concurrent users
- **Duration**: 4 minutes
- **Purpose**: Normal expected load
- **Thresholds**: 95% requests < 500ms, Error rate < 10%

### 2. Stress Test (`stress-test.js`)
- **Users**: 10-200 concurrent users
- **Duration**: 8 minutes
- **Purpose**: Beyond normal capacity
- **Thresholds**: 95% requests < 1000ms, Error rate < 20%

### 3. Spike Test (`spike-test.js`)
- **Users**: Sudden spikes up to 500 users
- **Duration**: 5 minutes
- **Purpose**: Handle traffic spikes
- **Thresholds**: 95% requests < 2000ms, Error rate < 30%

## 🔬 **Profiling Analysis**

### CPU Profiling
```bash
# Collect 30-second CPU profile
curl -s "http://localhost:6060/debug/pprof/profile?seconds=30" > cpu-profile.prof

# Analyze in web interface
go tool pprof -http=:8081 cpu-profile.prof
```

### Memory Profiling
```bash
# Collect memory profile
curl -s "http://localhost:6060/debug/pprof/heap" > memory-profile.prof

# Analyze in web interface
go tool pprof -http=:8081 memory-profile.prof
```

### Goroutine Profiling
```bash
# Collect goroutine profile
curl -s "http://localhost:6060/debug/pprof/goroutine" > goroutine-profile.prof

# Analyze in web interface
go tool pprof -http=:8081 goroutine-profile.prof
```

## 📈 **Key Metrics to Monitor**

### Performance Metrics
- **Response Time**: p50, p95, p99 percentiles
- **Throughput**: Requests per second (RPS)
- **Error Rate**: Percentage of failed requests
- **Concurrent Users**: Number of active users

### Resource Metrics
- **CPU Usage**: CPU utilization percentage
- **Memory Usage**: Memory consumption and allocation
- **Goroutines**: Number of active goroutines
- **Database Connections**: Connection pool usage

### Database Metrics
- **Query Execution Time**: Database query performance
- **Connection Pool**: Active/idle connections
- **Lock Contention**: Database lock waits
- **Transaction Rate**: Transactions per second

## 🎯 **Performance Targets**

### Response Time Targets
- **Health Check**: < 100ms (p95)
- **GET /users**: < 300ms (p95)
- **GET /users/:id**: < 200ms (p95)
- **POST /users**: < 500ms (p95)
- **PUT /users/:id**: < 400ms (p95)
- **DELETE /users/:id**: < 300ms (p95)

### Throughput Targets
- **Normal Load**: 100+ RPS
- **Peak Load**: 500+ RPS
- **Sustained Load**: 200+ RPS for 10+ minutes

### Error Rate Targets
- **Normal Load**: < 1%
- **Peak Load**: < 5%
- **Stress Load**: < 10%

## 🔧 **Optimization Strategies**

### Application Level
1. **Connection Pooling**: Optimize database connection pool
2. **Caching**: Implement Redis for frequently accessed data
3. **Goroutine Pool**: Use worker pools for heavy operations
4. **Memory Management**: Optimize memory allocation patterns

### Database Level
1. **Indexing**: Add appropriate database indexes
2. **Query Optimization**: Optimize slow queries
3. **Connection Pooling**: Tune connection pool settings
4. **Query Caching**: Cache frequently executed queries

### Infrastructure Level
1. **Load Balancing**: Distribute load across multiple instances
2. **Horizontal Scaling**: Scale application horizontally
3. **Database Scaling**: Use read replicas for read operations
4. **CDN**: Use CDN for static content

## 📋 **Test Execution Workflow**

### 1. Pre-Test Setup
```bash
# Start database
make docker-up

# Start application
make run

# Verify endpoints
curl http://localhost:8080/health
```

### 2. Run Tests
```bash
# Run comprehensive test suite
make perf-test

# Or run individual tests
k6 run performance-tests/k6/basic-load-test.js
```

### 3. Collect Profiling Data
```bash
# During high load, collect profiles
curl -s "http://localhost:6060/debug/pprof/profile?seconds=30" > cpu.prof
curl -s "http://localhost:6060/debug/pprof/heap" > memory.prof
```

### 4. Analyze Results
```bash
# Open profiling web interface
go tool pprof -http=:8081 cpu.prof

# View test results
open performance-tests/results/latest/
```

## 🚨 **Troubleshooting**

### Common Issues
1. **High Response Times**: Check database queries and connection pool
2. **Memory Leaks**: Analyze memory profiles for allocation patterns
3. **Goroutine Leaks**: Check goroutine profiles for stuck goroutines
4. **Database Bottlenecks**: Monitor database connection pool and query performance

### Debugging Commands
```bash
# Check application logs
tail -f application.log

# Monitor system resources
top -p $(pgrep -f "go run main.go")

# Check database connections
docker exec -it crud_postgres psql -U cruduser -d cruddb -c "SELECT * FROM pg_stat_activity;"
```

## 📊 **Results Analysis**

### k6 Results
- **JSON Output**: Detailed metrics and timings
- **CSV Output**: Time-series data for analysis
- **HTML Report**: Visual representation of results

### Profiling Results
- **Flame Graphs**: Visual call stack analysis
- **Top Functions**: Most CPU/memory intensive functions
- **Call Graphs**: Function call relationships
- **Memory Allocation**: Memory allocation patterns

## 🔄 **Continuous Performance Testing**

### CI/CD Integration
```yaml
# Example GitHub Actions workflow
- name: Run Performance Tests
  run: |
    make docker-up
    make run &
    sleep 10
    make perf-test
```

### Monitoring Setup
- **Prometheus**: Metrics collection
- **Grafana**: Visualization dashboards
- **AlertManager**: Performance alerts
- **Jaeger**: Distributed tracing

## 📚 **Additional Resources**

- [k6 Documentation](https://k6.io/docs/)
- [JMeter Documentation](https://jmeter.apache.org/usermanual/)
- [Go Profiling Guide](https://golang.org/pkg/runtime/pprof/)
- [Performance Testing Best Practices](https://www.guru99.com/performance-testing.html)
