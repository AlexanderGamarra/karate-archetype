Feature: USSD Platform

  Background:
    * url 'http://181.224.248.52:9898/'

  Scenario Outline: HappyPath - Verificar inicio de sesión exitoso en la plataforma USSD
    Given url 'http://181.224.248.52:9898/UssdCmd'
    And request { "gwTransId": 2, "ussd_service_op": "USSD_SERVICE_PROCESS_UNSTRUCTURED_SS_REQUEST", "msisdn": "<msisdn>", "ussdString": "<ussdString>", "ussdGwId": "USSDGWS101" }
    When method post
    Then status <status_response>
    And match response == { "gwSessionId": 0, "gwTransId": 2, "sessionId": "#notnull", "ussd_service_op": "USSD_SERVICE_UNSTRUCTURED_SS_REQUEST", "msisdn": "<msisdn>", "vlr": "", "ussdString": "Bienvenido al sistema USSD\n1. Consultar saldo\n2. Recargar\n3. Estado de cuenta\n4. Salir", "ussdDataCoding": "GSM7_DEFAULT", "error": "OK", "ussdCoreId": "USSD-HAC-CORA1", "ussdGwId": "USSDGWS101", "type": "PULL"}
    Examples:
      | msisdn       | ussdString | status_response |
      | 541122556664 | *999#      | 200             |
      | 541122556665 | *999#      | 200             |

  Scenario Outline: HappyPath - Verificar inicio de sesión en la plataforma USSD de manera masiva leyendo un archivo .json
    Given url 'http://181.224.248.52:9898/UssdCmd'
    And request { "gwTransId": 2, "ussd_service_op": "USSD_SERVICE_PROCESS_UNSTRUCTURED_SS_REQUEST", "msisdn": "<msisdn>", "ussdString": "<ussdString>", "ussdGwId": "USSDGWS101" }
    When method post
    Then status <status_response>
    And match response == { "gwSessionId": 0, "gwTransId": 2, "sessionId": "#notnull", "ussd_service_op": "USSD_SERVICE_UNSTRUCTURED_SS_REQUEST", "msisdn": "<msisdn>", "vlr": "", "ussdString": "Bienvenido al sistema USSD\n1. Consultar saldo\n2. Recargar\n3. Estado de cuenta\n4. Salir", "ussdDataCoding": "GSM7_DEFAULT", "error": "OK", "ussdCoreId": "USSD-HAC-CORA1", "ussdGwId": "USSDGWS101", "type": "PULL"}
    Examples:
      | read('src/test/java/USSD_Platform/users.json') |

  Scenario Outline: HappyPath - Verificar consulta de saldo exitosa
    #1. Login
    Given url 'http://181.224.248.52:9898/UssdCmd'
    And request { "gwTransId": 2, "ussd_service_op": "USSD_SERVICE_PROCESS_UNSTRUCTURED_SS_REQUEST", "msisdn": "<msisdn>", "ussdString": "<ussdString>", "ussdGwId": "USSDGWS101" }
    When method post
    Then status 200
    And match response == { "gwSessionId": 0, "gwTransId": 2, "sessionId": "#notnull", "ussd_service_op": "USSD_SERVICE_UNSTRUCTURED_SS_REQUEST", "msisdn": "<msisdn>", "vlr": "", "ussdString": "Bienvenido al sistema USSD\n1. Consultar saldo\n2. Recargar\n3. Estado de cuenta\n4. Salir", "ussdDataCoding": "GSM7_DEFAULT", "error": "OK", "ussdCoreId": "USSD-HAC-CORA1", "ussdGwId": "USSDGWS101", "type": "PULL"}

    #2. Extrayendo información relevante
    * def SESSION_ID = response.sessionId

    #3. Realizando Consulta de saldo
    Given url 'http://181.224.248.52:9898/UssdCmd'
    And request {"gwSessionId": 0, "gwTransId": <gwTransId>, "sessionId": SESSION_ID, "ussd_service_op": "USSD_SERVICE_UNSTRUCTURED_SS_REQUEST", "msisdn": "<msisdn>","vlr": "", "ussdString": "<ussdString_option>", "ussdDataCoding": "GSM7_DEFAULT", "error": "OK", "ussdCoreId": "<ussdCoreId>", "ussdGwId": "<ussdGwId>", "type": "<type>"}
    When method post
    Then status 200
    And match response = {"gwSessionId": 0,"gwTransId": <gwTransId>, "sessionId": "SESSION_ID", "ussd_service_op": "USSD_SERVICE_UNSTRUCTURED_SS_REQUEST", "msisdn": "<msisdn>", "vlr": "", "ussdString": "#notnull", "ussdDataCoding": "GSM7_DEFAULT", "error": "OK", "ussdCoreId": "<ussdCoreId>", "ussdGwId": "<ussdGwId>", "type": "<type>"}
    And match response.ussdString contains '<message_result>'

    Examples:
      | msisdn       | ussdString | ussdString_option | gwTransId | ussdGwId   | ussdCoreId     | type | message_result |
      | 541122556664 | *999#      | 1                 | 2         | USSDGWS101 | USSD-HAC-CORA1 | PULL | Tu saldo es …  |

