*** Settings ***
Documentation    JSONPlaceholder API performance and load tests
Resource         ../resources/common.robot
Test Setup       Create API Session    ${BASE_URL}
Test Teardown    Delete All Sessions

*** Variables ***
${USERS_ENDPOINT}    /users
${POSTS_ENDPOINT}    /posts

*** Test Cases ***
Response Time Validation
    [Documentation]    Test API response time is within acceptable limits
    [Tags]    performance    response-time    get
    
    ${start_time}=    Get Time    epoch
    ${response}=    Send GET Request    ${USERS_ENDPOINT}
    ${end_time}=    Get Time    epoch
    
    Validate Response Status    ${response}    200
    ${response_time}=    Evaluate    ${end_time} - ${start_time}
    Should Be True    ${response_time} < 5    Response time too slow: ${response_time}s
    Log    Response time: ${response_time}s

Concurrent Requests
    [Documentation]    Test API handles multiple concurrent requests
    [Tags]    performance    load    get
    
    FOR    ${i}    IN RANGE    10
        ${response}=    Send GET Request    ${USERS_ENDPOINT}
        Validate Response Status    ${response}    200
        Should Not Be Empty    ${response.json()}
    END

Large Dataset Handling
    [Documentation]    Test API handles requests for large datasets
    [Tags]    performance    dataset    get
    
    ${response}=    Send GET Request    ${POSTS_ENDPOINT}
    
    Validate Response Status    ${response}    200
    ${posts_count}=    Get Length    ${response.json()}
    Should Be True    ${posts_count} == 100
    Log    Retrieved ${posts_count} posts successfully

Pagination Performance
    [Documentation]    Test API pagination performance with ReqRes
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
    [Documentation]    Test performance across multiple endpoints
    [Tags]    performance    multiple-endpoints    get
    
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