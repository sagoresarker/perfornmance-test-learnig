# k6 Setup for Performance Testing

## Installation

### macOS (using Homebrew)
```bash
# Install k6
brew install k6

# Verify installation
k6 version
```

### Alternative Installation Methods
```bash
# Using npm
npm install -g k6

# Using Docker
docker pull grafana/k6:latest

# Binary download
# https://github.com/grafana/k6/releases
```

## k6 Features

### Advantages over JMeter:
- **JavaScript-based** - Easy to write and maintain
- **Cloud-native** - Built for modern architectures
- **Real-time metrics** - Live performance monitoring
- **CI/CD integration** - Easy to integrate with pipelines
- **Resource efficient** - Lower memory footprint

### Test Types:
- **Load Testing** - Normal expected load
- **Stress Testing** - Beyond normal capacity
- **Spike Testing** - Sudden traffic spikes
- **Soak Testing** - Extended period testing
- **Smoke Testing** - Basic functionality verification

## k6 Test Structure

```javascript
import http from 'k6/http';
import { check, sleep } from 'k6';

export let options = {
  stages: [
    { duration: '2m', target: 100 }, // Ramp up
    { duration: '5m', target: 100 }, // Stay at 100 users
    { duration: '2m', target: 0 },   // Ramp down
  ],
};

export default function() {
  let response = http.get('http://localhost:8080/api/v1/users');
  check(response, { 'status is 200': (r) => r.status === 200 });
  sleep(1);
}
```

## Running k6 Tests

```bash
# Run a test file
k6 run performance-tests/k6/basic-load-test.js

# Run with custom options
k6 run --vus 10 --duration 30s performance-tests/k6/basic-load-test.js

# Run with environment variables
k6 run -e BASE_URL=http://localhost:8080 performance-tests/k6/basic-load-test.js
```
