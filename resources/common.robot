*** Settings ***
Documentation    Common resources shared across all test suites.
...              Imports the keyword layer (which handles all HTTP libraries)
...              and adds additional libraries needed at the test level.
Library          JSONLibrary
Resource         ../keywords/api_keywords.robot
Variables        ../config/test_config.py

*** Variables ***
${TIMEOUT}       ${DEFAULT_TIMEOUT}
${RETRY}         ${RETRY_COUNT}
