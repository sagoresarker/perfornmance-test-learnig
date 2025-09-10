# Go Profiling Setup (pprof)

## Built-in Go Profiling

Go has excellent built-in profiling tools through the `runtime/pprof` and `net/http/pprof` packages.

### 1. Enable Profiling in Your Application

Add profiling endpoints to your main.go:

```go
import _ "net/http/pprof"

// Add this to your main function
go func() {
    log.Println(http.ListenAndServe("localhost:6060", nil))
}()
```

### 2. Profiling Endpoints

Once enabled, you can access:
- `http://localhost:6060/debug/pprof/` - Profiling index
- `http://localhost:6060/debug/pprof/profile` - CPU profile (30s)
- `http://localhost:6060/debug/pprof/heap` - Memory profile
- `http://localhost:6060/debug/pprof/goroutine` - Goroutine profile
- `http://localhost:6060/debug/pprof/block` - Blocking profile
- `http://localhost:6060/debug/pprof/mutex` - Mutex profile

### 3. Profiling Tools

#### Command Line Tools
```bash
# CPU profiling
go tool pprof http://localhost:6060/debug/pprof/profile

# Memory profiling
go tool pprof http://localhost:6060/debug/pprof/heap

# Interactive web interface
go tool pprof -http=:8081 http://localhost:6060/debug/pprof/profile
```

#### Web Interface
```bash
# Start web interface
go tool pprof -http=:8081 http://localhost:6060/debug/pprof/profile
# Open http://localhost:8081 in browser
```

### 4. Profiling Types

- **CPU Profile**: Shows where CPU time is spent
- **Memory Profile**: Shows memory allocation patterns
- **Goroutine Profile**: Shows goroutine states
- **Block Profile**: Shows blocking operations
- **Mutex Profile**: Shows mutex contention

### 5. Performance Analysis

#### Common Commands in pprof:
```bash
# Top functions by CPU usage
top

# Show call graph
web

# Show specific function
list functionName

# Show memory allocation
top -cum

# Show goroutine information
goroutine
```

### 6. Continuous Profiling

For production environments, consider:
- **Pyroscope** - Continuous profiling platform
- **Datadog** - APM with profiling
- **New Relic** - Application performance monitoring
