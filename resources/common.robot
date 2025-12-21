*** Settings ***
Documentation    Common resources and settings for all test suites
Library          RequestsLibrary
Library          Collections
Library          OperatingSystem
Library          JSONLibrary
Resource         ../keywords/api_keywords.robot
Variables        ../config/test_config.py

*** Variables ***
${TIMEOUT}       ${DEFAULT_TIMEOUT}
${RETRY}         ${RETRY_COUNT}