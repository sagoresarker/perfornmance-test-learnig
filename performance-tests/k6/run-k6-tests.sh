#!/bin/bash

# k6 Performance Test Runner
# This script runs k6 performance tests for the Go CRUD API

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
BASE_URL="http://localhost:8085"
RESULTS_DIR="performance-tests/results/k6"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

echo -e "${BLUE}🚀 k6 Performance Testing Suite${NC}"
echo "====================================="

# Check if k6 is installed
if ! command -v k6 &> /dev/null; then
    echo -e "${RED}❌ k6 is not installed. Please install it first:${NC}"
    echo "   brew install k6"
    echo "   # Or download from: https://k6.io/docs/getting-started/installation/"
    exit 1
fi

# Check if the API is running
echo -e "${YELLOW}🔍 Checking if API is running...${NC}"
if ! curl -s "${BASE_URL}/health" > /dev/null; then
    echo -e "${RED}❌ API is not running. Please start it first:${NC}"
    echo "   go run main.go"
    exit 1
fi
echo -e "${GREEN}✅ API is running on port 8085${NC}"

# Create results directory
mkdir -p "${RESULTS_DIR}/${TIMESTAMP}"

echo -e "${BLUE}📊 Running k6 Tests...${NC}"
echo "Results will be saved to: ${RESULTS_DIR}/${TIMESTAMP}"

# Test 1: Smart Load Test (recommended)
echo -e "\n${YELLOW}🧪 Test 1: Smart Load Test (creates users first, then tests)${NC}"
k6 run performance-tests/k6/smart-load-test.js \
    --out json="${RESULTS_DIR}/${TIMESTAMP}/smart-load-test-results.json" \
    --summary-export="${RESULTS_DIR}/${TIMESTAMP}/smart-load-test-summary.json" \
    --env BASE_URL="${BASE_URL}"

# Test 2: Basic Load Test
echo -e "\n${YELLOW}🧪 Test 2: Basic Load Test (10-50 users)${NC}"
k6 run performance-tests/k6/basic-load-test.js \
    --out json="${RESULTS_DIR}/${TIMESTAMP}/basic-load-test-results.json" \
    --summary-export="${RESULTS_DIR}/${TIMESTAMP}/basic-load-test-summary.json" \
    --env BASE_URL="${BASE_URL}"

# Test 3: Stress Test
echo -e "\n${YELLOW}🧪 Test 3: Stress Test (10-200 users)${NC}"
k6 run performance-tests/k6/stress-test.js \
    --out json="${RESULTS_DIR}/${TIMESTAMP}/stress-test-results.json" \
    --summary-export="${RESULTS_DIR}/${TIMESTAMP}/stress-test-summary.json" \
    --env BASE_URL="${BASE_URL}"

# Test 4: Spike Test
echo -e "\n${YELLOW}🧪 Test 4: Spike Test (sudden traffic spikes)${NC}"
k6 run performance-tests/k6/spike-test.js \
    --out json="${RESULTS_DIR}/${TIMESTAMP}/spike-test-results.json" \
    --summary-export="${RESULTS_DIR}/${TIMESTAMP}/spike-test-summary.json" \
    --env BASE_URL="${BASE_URL}"

# Generate summary report
echo -e "\n${BLUE}📋 Generating Summary Report...${NC}"
cat > "${RESULTS_DIR}/${TIMESTAMP}/summary.md" << EOF
# k6 Performance Test Results - ${TIMESTAMP}

## Test Configuration
- **API URL**: ${BASE_URL}
- **Test Time**: $(date)
- **Results Directory**: ${RESULTS_DIR}/${TIMESTAMP}

## Tests Performed
1. **Smart Load Test**: Creates users first, then tests with real IDs (5-20 users, 4 minutes)
2. **Basic Load Test**: 10-50 users over 4 minutes
3. **Stress Test**: 10-200 users over 12 minutes
4. **Spike Test**: Sudden traffic spikes up to 500 users

## Results Files
- **JSON Files**: Raw test results (\*.json)
- **Summary Files**: Test summaries (\*summary.json)
- **Summary**: This markdown file

## View Results

### Command Line Analysis
\`\`\`bash
# View smart load test summary
cat ${RESULTS_DIR}/${TIMESTAMP}/smart-load-test-summary.json | jq

# View basic load test summary
cat ${RESULTS_DIR}/${TIMESTAMP}/basic-load-test-summary.json | jq

# View stress test summary
cat ${RESULTS_DIR}/${TIMESTAMP}/stress-test-summary.json | jq

# View spike test summary
cat ${RESULTS_DIR}/${TIMESTAMP}/spike-test-summary.json | jq
\`\`\`

## Key Metrics to Analyze
- **Response Time**: Average, Min, Max, 90th percentile
- **Throughput**: Requests per second
- **Error Rate**: Percentage of failed requests
- **VUs**: Virtual Users (concurrent users)
- **Iterations**: Total number of test iterations

## Performance Targets
- **Response Time**: < 500ms (95th percentile)
- **Throughput**: > 100 RPS
- **Error Rate**: < 1%
- **Availability**: > 99.9%

## Troubleshooting
If tests fail or show high error rates:
1. Check API logs for errors
2. Verify database connection
3. Monitor system resources (CPU, Memory)
4. Check network connectivity
5. Review k6 test configuration
EOF

echo -e "${GREEN}✅ k6 tests completed!${NC}"
echo -e "${BLUE}📁 Results saved to: ${RESULTS_DIR}/${TIMESTAMP}${NC}"
echo -e "${YELLOW}📊 View summaries: cat ${RESULTS_DIR}/${TIMESTAMP}/*summary.json | jq${NC}"
echo -e "${YELLOW}📋 View summary: cat ${RESULTS_DIR}/${TIMESTAMP}/summary.md${NC}"

echo -e "\n${BLUE}📋 Key Metrics to Check:${NC}"
echo "  - Response Time (should be < 500ms)"
echo "  - Throughput (requests per second)"
echo "  - Error Rate (should be < 1%)"
echo "  - Success Rate (should be > 99%)"
