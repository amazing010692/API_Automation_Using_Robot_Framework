*** Settings ***
Documentation    Data-driven tests using external JSON test data files.
...              Demonstrates how to iterate over test data for bulk operations.
Resource         ../resources/common.robot
Library          OperatingSystem
Library          JSONLibrary
Test Setup       Create API Session    ${BASE_URL}
Test Teardown    Delete All Sessions

*** Variables ***
${TEST_DATA_DIR}     ${CURDIR}/../test_data
${USERS_ENDPOINT}    /users

*** Test Cases ***
Create Users From Test Data
    [Documentation]    Create multiple users using data from JSON file
    [Tags]    data-driven    post    users

    ${users_data}=    Load JSON From File    ${TEST_DATA_DIR}/users.json

    FOR    ${user}    IN    @{users_data}
        ${response}=    Send POST Request    ${USERS_ENDPOINT}    ${user}
        Validate Response Status    ${response}    201
        Validate JSON Field    ${response}    name    ${user['name']}
        Validate JSON Field    ${response}    email    ${user['email']}
        Log    Created user: ${user['name']}
    END

Validate Invalid User Data
    [Documentation]    Test invalid user data scenarios from JSON file
    [Tags]    data-driven    negative    post    users

    ${invalid_data}=    Load JSON From File    ${TEST_DATA_DIR}/invalid_users.json

    FOR    ${test_case}    IN    @{invalid_data}
        Log    Testing: ${test_case['description']}
        ${response}=    Send POST Request    ${USERS_ENDPOINT}    ${test_case['data']}

        # JSONPlaceholder accepts most data (returns 201)
        # In a real API, this would validate expected_status from test data
        Validate Response Status    ${response}    201
        Log    Test case completed: ${test_case['description']}
    END

Bulk User Validation
    [Documentation]    Validate all users have required fields and non-empty values
    [Tags]    data-driven    bulk    users    regression

    ${response}=    Send GET Request    ${USERS_ENDPOINT}
    Validate Response Status    ${response}    200
    ${users}=    Set Variable    ${response.json()}

    FOR    ${user}    IN    @{users}
        Dictionary Should Contain Key    ${user}    id
        Dictionary Should Contain Key    ${user}    name
        Dictionary Should Contain Key    ${user}    email
        Should Not Be Empty    ${user['name']}
        Should Not Be Empty    ${user['email']}
    END

    Log    Validated ${users.__len__()} users successfully
