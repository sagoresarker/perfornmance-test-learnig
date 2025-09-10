#!/bin/bash

# Performance Testing Script
# This script runs various performance tests on the Go CRUD API

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
BASE_URL="http://localhost:8080"
API_URL="${BASE_URL}/api/v1/users"
PROFILE_URL="http://localhost:6060"

echo -e "${BLUE}🚀 Performance Testing Suite for Go CRUD API${NC}"
echo "=================================================="

# Check if k6 is installed
if ! command -v k6 &> /dev/null; then
    echo -e "${RED}❌ k6 is not installed. Please install it first:${NC}"
    echo "   brew install k6"
    exit 1
fi

# Check if the API is running
echo -e "${YELLOW}🔍 Checking if API is running...${NC}"
if ! curl -s "${BASE_URL}/health" > /dev/null; then
    echo -e "${RED}❌ API is not running. Please start it first:${NC}"
    echo "   go run main.go"
    exit 1
fi
echo -e "${GREEN}✅ API is running${NC}"

# Check if profiling is enabled
echo -e "${YELLOW}🔍 Checking if profiling is enabled...${NC}"
if ! curl -s "${PROFILE_URL}/debug/pprof/" > /dev/null; then
    echo -e "${RED}❌ Profiling is not enabled. Please restart the API with profiling enabled.${NC}"
    exit 1
fi
echo -e "${GREEN}✅ Profiling is enabled${NC}"

# Create results directory
mkdir -p performance-tests/results
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
RESULTS_DIR="performance-tests/results/${TIMESTAMP}"
mkdir -p "${RESULTS_DIR}"

echo -e "${BLUE}📊 Running Performance Tests...${NC}"
echo "Results will be saved to: ${RESULTS_DIR}"

# Test 1: Basic Load Test
echo -e "\n${YELLOW}🧪 Test 1: Basic Load Test (10-50 users)${NC}"
k6 run --out json="${RESULTS_DIR}/basic-load-test.json" \
       --out csv="${RESULTS_DIR}/basic-load-test.csv" \
       -e BASE_URL="${BASE_URL}" \
       performance-tests/k6/basic-load-test.js

# Test 2: Stress Test
echo -e "\n${YELLOW}🧪 Test 2: Stress Test (10-200 users)${NC}"
k6 run --out json="${RESULTS_DIR}/stress-test.json" \
       --out csv="${RESULTS_DIR}/stress-test.csv" \
       -e BASE_URL="${BASE_URL}" \
       performance-tests/k6/stress-test.js

# Test 3: Spike Test
echo -e "\n${YELLOW}🧪 Test 3: Spike Test (sudden traffic spikes)${NC}"
k6 run --out json="${RESULTS_DIR}/spike-test.json" \
       --out csv="${RESULTS_DIR}/spike-test.csv" \
       -e BASE_URL="${BASE_URL}" \
       performance-tests/k6/spike-test.js

# Generate profiling data during stress test
echo -e "\n${YELLOW}🔬 Collecting Profiling Data...${NC}"

# CPU Profile
echo "Collecting CPU profile..."
curl -s "${PROFILE_URL}/debug/pprof/profile?seconds=30" > "${RESULTS_DIR}/cpu-profile.prof"

# Memory Profile
echo "Collecting memory profile..."
curl -s "${PROFILE_URL}/debug/pprof/heap" > "${RESULTS_DIR}/memory-profile.prof"

# Goroutine Profile
echo "Collecting goroutine profile..."
curl -s "${PROFILE_URL}/debug/pprof/goroutine" > "${RESULTS_DIR}/goroutine-profile.prof"

# Block Profile
echo "Collecting block profile..."
curl -s "${PROFILE_URL}/debug/pprof/block" > "${RESULTS_DIR}/block-profile.prof"

# Mutex Profile
echo "Collecting mutex profile..."
curl -s "${PROFILE_URL}/debug/pprof/mutex" > "${RESULTS_DIR}/mutex-profile.prof"

# Generate summary report
echo -e "\n${BLUE}📋 Generating Summary Report...${NC}"
cat > "${RESULTS_DIR}/summary.md" << EOF
# Performance Test Results - ${TIMESTAMP}

## Test Configuration
- **API URL**: ${API_URL}
- **Test Time**: $(date)
- **Results Directory**: ${RESULTS_DIR}

## Tests Performed
1. **Basic Load Test**: 10-50 users over 4 minutes
2. **Stress Test**: 10-200 users over 8 minutes
3. **Spike Test**: Sudden traffic spikes up to 500 users

## Profiling Data Collected
- CPU Profile: \`cpu-profile.prof\`
- Memory Profile: \`memory-profile.prof\`
- Goroutine Profile: \`goroutine-profile.prof\`
- Block Profile: \`block-profile.prof\`
- Mutex Profile: \`mutex-profile.prof\`

## Analysis Commands

### View CPU Profile
\`\`\`bash
go tool pprof -http=:8081 ${RESULTS_DIR}/cpu-profile.prof
\`\`\`

### View Memory Profile
\`\`\`bash
go tool pprof -http=:8081 ${RESULTS_DIR}/memory-profile.prof
\`\`\`

### View Goroutine Profile
\`\`\`bash
go tool pprof -http=:8081 ${RESULTS_DIR}/goroutine-profile.prof
\`\`\`

### Analyze k6 Results
\`\`\`bash
# View CSV results in spreadsheet application
open ${RESULTS_DIR}/*.csv

# Or use k6 to view JSON results
k6 run --out json=results.json performance-tests/k6/basic-load-test.js
\`\`\`

## Performance Metrics to Monitor
- **Response Time**: p50, p95, p99 percentiles
- **Throughput**: Requests per second
- **Error Rate**: Percentage of failed requests
- **Resource Usage**: CPU, Memory, Goroutines
- **Database Performance**: Query execution time

## Recommendations
1. Monitor response times during different load levels
2. Identify bottlenecks using profiling data
3. Optimize slow database queries
4. Consider connection pooling for high load
5. Implement caching for frequently accessed data
EOF

echo -e "${GREEN}✅ Performance tests completed!${NC}"
echo -e "${BLUE}📁 Results saved to: ${RESULTS_DIR}${NC}"
echo -e "${YELLOW}📊 View summary: cat ${RESULTS_DIR}/summary.md${NC}"
echo -e "${YELLOW}🔬 Analyze profiles: go tool pprof -http=:8081 ${RESULTS_DIR}/cpu-profile.prof${NC}"
