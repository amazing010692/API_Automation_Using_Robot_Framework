*** Settings ***
Documentation    API performance and load tests.
...              Validates response times, sequential load handling, and multi-endpoint performance.
Resource         ../resources/common.robot
Test Setup       Create API Session    ${BASE_URL}
Test Teardown    Delete All Sessions

*** Variables ***
${USERS_ENDPOINT}    /users
${POSTS_ENDPOINT}    /posts

*** Test Cases ***
Response Time Under Threshold
    [Documentation]    Test single endpoint response time is within acceptable limits
    [Tags]    performance    response-time    get    smoke

    ${response}=    Measure Response Time    ${USERS_ENDPOINT}    max_time=5
    Validate Response Status    ${response}    200

Sequential Load Test
    [Documentation]    Test API handles 10 sequential requests without failure
    [Tags]    performance    load    get

    FOR    ${i}    IN RANGE    10
        ${response}=    Send GET Request    ${USERS_ENDPOINT}
        Validate Response Status    ${response}    200
        Should Not Be Empty    ${response.json()}
    END

Large Dataset Handling
    [Documentation]    Test API returns full dataset (100 posts) without timeout
    [Tags]    performance    dataset    get

    ${response}=    Measure Response Time    ${POSTS_ENDPOINT}    max_time=5
    Validate Response Status    ${response}    200
    ${posts_count}=    Get Length    ${response.json()}
    Should Be True    ${posts_count} == 100
    Log    Retrieved ${posts_count} posts successfully

Pagination Performance
    [Documentation]    Test paginated endpoint returns correct page size
    [Tags]    performance    pagination    get

    Create API Session    ${REQRES_BASE_URL}    alias=ReqResSession
    ${response}=    Send GET Request    /users?page=1&per_page=6    alias=ReqResSession

    Validate Response Status    ${response}    200
    ${data}=    Set Variable    ${response.json()}
    Should Be Equal As Numbers    ${data['per_page']}    6
    Should Be Equal As Numbers    ${data['page']}    1
    ${users_count}=    Get Length    ${data['data']}
    Should Be True    ${users_count} <= 6

    Delete All Sessions

Multiple Endpoint Performance
    [Documentation]    Test total time across 3 endpoints stays under 10 seconds
    [Tags]    performance    multiple-endpoints    get    regression

    ${start_time}=    Get Time    epoch

    ${users_response}=    Send GET Request    ${USERS_ENDPOINT}
    Validate Response Status    ${users_response}    200

    ${posts_response}=    Send GET Request    ${POSTS_ENDPOINT}
    Validate Response Status    ${posts_response}    200

    ${albums_response}=    Send GET Request    /albums
    Validate Response Status    ${albums_response}    200

    ${end_time}=    Get Time    epoch
    ${total_time}=    Evaluate    ${end_time} - ${start_time}
    Should Be True    ${total_time} < 10    Total time too slow: ${total_time}s
    Log    Total time for 3 endpoints: ${total_time}s
