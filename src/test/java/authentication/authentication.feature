Feature: Authentication

  Background:
    * url 'https://api.demoblaze.com/'
    * def default_password = 'YWxleGFuZGVyZ2FtYXJyYTEyMw=='
    * def registered_user =
    """
    {
    "username": "alexandergamarra123",
    "password": "#(default_password)"
    }
    """
    * def dynamic_user_name = 'user_' + java.lang.System.currentTimeMillis()
    * def user = { "username": "#(dynamic_user_name)", "password": "#(default_password)" }

  Scenario: HappyPath - Create a new user in the product store
    Given path 'signup'
    And request user
    When method post
    Then status 200


  Scenario: UnHappyPath - Create existing user in the product store
    Given path 'signup'
    And request registered_user
    When method post
    Then status 200
    And match response.errorMessage == 'This user already exist.'

  Scenario: HappyPath - User logs into the product store
    Given path 'login'
    And request registered_user
    When method post
    Then status 200
    And match response contains 'Auth_token'

  Scenario: UnHappyPath - User login unsuccessfully in the product store
    Given path 'login'
    And request user
    When method post
    Then status 200
    And match response.errorMessage == 'User does not exist.'


