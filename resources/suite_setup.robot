*** Settings ***
Documentation    Test suite configuration and setup
Resource         ../resources/common.robot
Suite Setup      Suite Setup Actions
Suite Teardown   Suite Teardown Actions

*** Keywords ***
Suite Setup Actions
    [Documentation]    Actions to perform before test suite execution
    Log    Starting test suite execution
    Set Global Variable    ${SUITE_START_TIME}    ${CURTIME}

Suite Teardown Actions
    [Documentation]    Actions to perform after test suite execution
    Log    Test suite execution completed
    ${execution_time}=    Evaluate    ${CURTIME} - ${SUITE_START_TIME}
    Log    Total execution time: ${execution_time} seconds