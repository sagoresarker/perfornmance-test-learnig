#!/bin/bash

# Quick Smart JMeter Test Runner
# This script runs the smart JMeter test that creates users first

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
BASE_URL="http://localhost:8080"
RESULTS_DIR="performance-tests/results/jmeter"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

echo -e "${BLUE}🚀 Smart JMeter Test Runner${NC}"
echo "=================================="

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

echo -e "${BLUE}📊 Running Smart JMeter Test...${NC}"
echo "This test will:"
echo "  1. Create 10 users first (setup phase)"
echo "  2. Run load test with 20 users for 5 minutes"
echo "  3. Test all CRUD operations with realistic data"
echo ""

# Run the smart test
jmeter -n -t performance-tests/jmeter/smart-test.jmx \
       -l "${RESULTS_DIR}/${TIMESTAMP}/smart-load-test.jtl" \
       -e -o "${RESULTS_DIR}/${TIMESTAMP}/smart-load-report/" \
       -JBASE_URL="${BASE_URL}"

echo -e "\n${GREEN}✅ Smart JMeter test completed!${NC}"
echo -e "${BLUE}📁 Results saved to: ${RESULTS_DIR}/${TIMESTAMP}${NC}"
echo -e "${YELLOW}📊 View HTML report: open ${RESULTS_DIR}/${TIMESTAMP}/smart-load-report/index.html${NC}"

# Open the report
if [ -d "${RESULTS_DIR}/${TIMESTAMP}/smart-load-report" ]; then
    echo -e "\n${GREEN}🌐 Opening HTML report in browser...${NC}"
    open "${RESULTS_DIR}/${TIMESTAMP}/smart-load-report/index.html"
fi

echo -e "\n${BLUE}📋 Key Metrics to Check:${NC}"
echo "  - Response Time (should be < 500ms)"
echo "  - Throughput (requests per second)"
echo "  - Error Rate (should be < 1%)"
echo "  - Success Rate (should be > 99%)"
