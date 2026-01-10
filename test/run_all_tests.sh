#!/bin/bash

# Test Runner Script for Metanoia Flutter App
# This script runs all tests in the test framework

set -e

echo "🧪 Running Metanoia Flutter Test Suite"
echo "========================================"
echo ""

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to run tests
run_tests() {
    local test_type=$1
    local test_path=$2
    local description=$3
    
    echo -e "${BLUE}Running $description...${NC}"
    if flutter test "$test_path" --reporter expanded; then
        echo -e "${GREEN}✅ $description passed${NC}"
        echo ""
        return 0
    else
        echo -e "${YELLOW}❌ $description failed${NC}"
        echo ""
        return 1
    fi
}

# Track failures
FAILED=0

# Run widget tests
echo -e "${BLUE}📱 Widget Tests${NC}"
echo "-------------------"
run_tests "widget" "test/widgets/" "Widget tests" || FAILED=1

# Run layout tests
echo -e "${BLUE}📐 Layout Tests${NC}"
echo "-------------------"
run_tests "layout" "test/layouts/" "Layout tests" || FAILED=1

# Run navigation tests
echo -e "${BLUE}🧭 Navigation Tests${NC}"
echo "-------------------"
run_tests "navigation" "test/navigation/" "Navigation tests" || FAILED=1

# Run functional tests
echo -e "${BLUE}⚙️  Functional Tests${NC}"
echo "-------------------"
run_tests "functional" "test/functional/" "Functional tests" || FAILED=1

# Run integration tests
echo -e "${BLUE}🔗 Integration Tests${NC}"
echo "-------------------"
if [ -d "integration_test" ]; then
    run_tests "integration" "integration_test/" "Integration tests" || FAILED=1
else
    echo -e "${YELLOW}⚠️  Integration tests directory not found${NC}"
    echo ""
fi

# Summary
echo "========================================"
if [ $FAILED -eq 0 ]; then
    echo -e "${GREEN}✅ All tests passed!${NC}"
    exit 0
else
    echo -e "${YELLOW}❌ Some tests failed${NC}"
    exit 1
fi
