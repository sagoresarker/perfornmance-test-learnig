#!/bin/bash

# JMeter Test Runner Script
# This script runs JMeter tests for the Go CRUD API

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
JMETER_HOME=$(which jmeter | sed 's|/bin/jmeter||')
RESULTS_DIR="performance-tests/results/jmeter"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

echo -e "${BLUE}🚀 JMeter Performance Testing Suite${NC}"
echo "=============================================="

# Check if JMeter is installed
if ! command -v jmeter &> /dev/null; then
    echo -e "${RED}❌ JMeter is not installed. Please install it first:${NC}"
    echo "   brew install jmeter"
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

# Create results directory
mkdir -p "${RESULTS_DIR}/${TIMESTAMP}"

echo -e "${BLUE}📊 Running JMeter Tests...${NC}"
echo "Results will be saved to: ${RESULTS_DIR}/${TIMESTAMP}"

# Test 1: Smart Load Test (recommended)
echo -e "\n${YELLOW}🧪 Test 1: Smart Load Test (creates users first, then tests)${NC}"
jmeter -n -t performance-tests/jmeter/smart-test.jmx \
       -l "${RESULTS_DIR}/${TIMESTAMP}/smart-load-test.jtl" \
       -e -o "${RESULTS_DIR}/${TIMESTAMP}/smart-load-report/" \
       -JBASE_URL="${BASE_URL}"

# Test 2: Basic Load Test
echo -e "\n${YELLOW}🧪 Test 2: Basic Load Test (10-50 users)${NC}"
jmeter -n -t performance-tests/jmeter/load-test.jmx \
       -l "${RESULTS_DIR}/${TIMESTAMP}/basic-load-test.jtl" \
       -e -o "${RESULTS_DIR}/${TIMESTAMP}/basic-load-report/" \
       -JBASE_URL="${BASE_URL}"

# Test 3: Stress Test (if stress-test.jmx exists)
if [ -f "performance-tests/jmeter/stress-test.jmx" ]; then
    echo -e "\n${YELLOW}🧪 Test 3: Stress Test (50-200 users)${NC}"
    jmeter -n -t performance-tests/jmeter/stress-test.jmx \
           -l "${RESULTS_DIR}/${TIMESTAMP}/stress-test.jtl" \
           -e -o "${RESULTS_DIR}/${TIMESTAMP}/stress-test-report/" \
           -JBASE_URL="${BASE_URL}"
fi

# Test 4: Spike Test (if spike-test.jmx exists)
if [ -f "performance-tests/jmeter/spike-test.jmx" ]; then
    echo -e "\n${YELLOW}🧪 Test 4: Spike Test (sudden traffic spikes)${NC}"
    jmeter -n -t performance-tests/jmeter/spike-test.jmx \
           -l "${RESULTS_DIR}/${TIMESTAMP}/spike-test.jtl" \
           -e -o "${RESULTS_DIR}/${TIMESTAMP}/spike-test-report/" \
           -JBASE_URL="${BASE_URL}"
fi

# Generate summary report
echo -e "\n${BLUE}📋 Generating Summary Report...${NC}"
cat > "${RESULTS_DIR}/${TIMESTAMP}/summary.md" << EOF
# JMeter Performance Test Results - ${TIMESTAMP}

## Test Configuration
- **API URL**: ${API_URL}
- **Test Time**: $(date)
- **Results Directory**: ${RESULTS_DIR}/${TIMESTAMP}

## Tests Performed
1. **Smart Load Test**: Creates users first, then tests with real IDs (20 users, 5 minutes)
2. **Basic Load Test**: 10-50 users over 10 minutes
3. **Stress Test**: 50-200 users (if available)
4. **Spike Test**: Sudden traffic spikes (if available)

## Results Files
- **JTL Files**: Raw test results (\*.jtl)
- **HTML Reports**: Detailed HTML reports in \*report/ directories
- **Summary**: This markdown file

## View Results

### HTML Reports
\`\`\`bash
# Open smart load test report (recommended)
open ${RESULTS_DIR}/${TIMESTAMP}/smart-load-report/index.html

# Open basic load test report
open ${RESULTS_DIR}/${TIMESTAMP}/basic-load-report/index.html

# Open stress test report (if available)
open ${RESULTS_DIR}/${TIMESTAMP}/stress-test-report/index.html

# Open spike test report (if available)
open ${RESULTS_DIR}/${TIMESTAMP}/spike-test-report/index.html
\`\`\`

### Command Line Analysis
\`\`\`bash
# View raw results
head -20 ${RESULTS_DIR}/${TIMESTAMP}/basic-load-test.jtl

# Count total requests
wc -l ${RESULTS_DIR}/${TIMESTAMP}/basic-load-test.jtl

# Filter successful requests
grep "true" ${RESULTS_DIR}/${TIMESTAMP}/basic-load-test.jtl | wc -l
\`\`\`

## Key Metrics to Analyze
- **Response Time**: Average, Min, Max, 90th percentile
- **Throughput**: Requests per second
- **Error Rate**: Percentage of failed requests
- **Active Threads**: Number of concurrent users
- **Response Codes**: Distribution of HTTP status codes

## Performance Targets
- **Response Time**: < 500ms (90th percentile)
- **Throughput**: > 100 RPS
- **Error Rate**: < 1%
- **Availability**: > 99.9%

## Troubleshooting
If tests fail or show high error rates:
1. Check API logs for errors
2. Verify database connection
3. Monitor system resources (CPU, Memory)
4. Check network connectivity
5. Review JMeter test configuration
EOF

echo -e "${GREEN}✅ JMeter tests completed!${NC}"
echo -e "${BLUE}📁 Results saved to: ${RESULTS_DIR}/${TIMESTAMP}${NC}"
echo -e "${YELLOW}📊 View Smart Load Test report: open ${RESULTS_DIR}/${TIMESTAMP}/smart-load-report/index.html${NC}"
echo -e "${YELLOW}📋 View summary: cat ${RESULTS_DIR}/${TIMESTAMP}/summary.md${NC}"

# Open the first available report
if [ -d "${RESULTS_DIR}/${TIMESTAMP}/smart-load-report" ]; then
    echo -e "\n${GREEN}🌐 Opening Smart Load Test report in browser...${NC}"
    open "${RESULTS_DIR}/${TIMESTAMP}/smart-load-report/index.html"
elif [ -d "${RESULTS_DIR}/${TIMESTAMP}/basic-load-report" ]; then
    echo -e "\n${GREEN}🌐 Opening Basic Load Test report in browser...${NC}"
    open "${RESULTS_DIR}/${TIMESTAMP}/basic-load-report/index.html"
fi
