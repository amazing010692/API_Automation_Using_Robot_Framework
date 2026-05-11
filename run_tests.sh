#!/bin/bash
set -e

echo "Starting API Test Automation..."
echo

mkdir -p results

echo "Running all tests..."
robot --outputdir results tests/
EXIT_CODE=$?

echo
echo "Test execution completed!"
echo "Check results/ folder for reports."

exit $EXIT_CODE
