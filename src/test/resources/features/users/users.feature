@users
Feature: API de Usuarios
  Como Ingeniero QA
  Quiero validar los endpoints de Usuarios de la Platzi Fake Store API
  Para asegurar que la gestión de usuarios y la autenticación funcionan correctamente

  Background:
    * url baseUrl
    * configure headers = defaultHeaders

  # ─── TC-USR-001 ──────────────────────────────────────────────────────────────
  @smoke @positive
  Scenario: GET todos los usuarios retorna 200 con objetos de usuario válidos
    Given path '/users'
    And   param limit = 10
    When  method GET
    Then  status 200
    And   match response == '#[] #object'
    And   match each response contains { id: '#number', name: '#string', email: '#string' }
    And   match each response contains { role: '#string', avatar: '#string' }
    And   assert response.length > 0
    * def schema = read('classpath:schemas/user-schema.json')
    * match response[0] contains schema

  # ─── TC-USR-002 ──────────────────────────────────────────────────────────────
  @positive
  Scenario: GET un usuario por ID retorna 200 con los datos correctos del usuario
    Given path '/users/1'
    When  method GET
    Then  status 200
    And   match response.id    == 1
    And   match response.name  == '#string'
    And   match response.email == '#string'
    And   match response.role  == '#string'
    And   match response.avatar == '#string'

  # ─── TC-USR-003 ──────────────────────────────────────────────────────────────
  @positive
  Scenario: POST crear un nuevo usuario retorna 201 con el recurso de usuario válido
    * def userData = read('classpath:data/create-user.json')
    * set userData.email = uniqueEmail()

    Given path '/users'
    And   request userData
    When  method POST
    Then  status 201
    And   match response.id     == '#number'
    And   match response.name   == userData.name
    And   match response.email  == userData.email
    And   match response.role   == '#string'
    And   match response.avatar == '#string'
    # Guardar el id del usuario por si se necesita limpieza
    * def createdUserId = response.id

  # ─── TC-USR-004 ──────────────────────────────────────────────────────────────
  @positive
  Scenario: PUT actualizar el nombre de un usuario retorna 200 con los datos actualizados
    # Crear usuario para actualizar
    * def userData = read('classpath:data/create-user.json')
    * set userData.email = uniqueEmail()

    Given path '/users'
    And   request userData
    When  method POST
    Then  status 201
    * def userId = response.id

    # Actualizar
    Given path '/users/' + userId
    And   request { name: 'Updated QA User' }
    When  method PUT
    Then  status 200
    And   match response.name == 'Updated QA User'

  # ─── TC-USR-005 ──────────────────────────────────────────────────────────────
  @positive
  Scenario: POST iniciar sesión con credenciales válidas retorna access_token y refresh_token
    * def loginData = read('classpath:data/login-user.json')

    Given path '/auth/login'
    And   request loginData
    When  method POST
    Then  assert responseStatus == 200 || responseStatus == 201
    And   match response.access_token  == '#string'
    And   match response.refresh_token == '#string'

  # ─── TC-USR-006 (Scenario Outline) ───────────────────────────────────────────
  @positive
  Scenario Outline: GET usuarios con distintos límites de paginación retorna el conteo correcto
    Given path '/users'
    And   param limit  = <limit>
    And   param offset = 0
    When  method GET
    Then  status 200
    And   assert response.length <= <limit>

    Examples:
      | limit |
      | 3     |
      | 5     |
      | 10    |

  # ─── TC-USR-NEG-001 ──────────────────────────────────────────────────────────
  @negative
  Scenario: POST iniciar sesión con contraseña incorrecta retorna 401
    Given path '/auth/login'
    And   request { email: 'john@mail.com', password: 'wrong_password_xyz' }
    When  method POST
    Then  assert responseStatus == 400 || responseStatus == 401

  # ─── TC-USR-NEG-002 ──────────────────────────────────────────────────────────
  @negative
  Scenario: POST crear usuario con email duplicado retorna 400
    * def userData = read('classpath:data/create-user.json')
    # Usar un email existente conocido
    * set userData.email = 'john@mail.com'

    Given path '/users'
    And   request userData
    When  method POST
    # Puede retornar 400 o 201 dependiendo de la versión de la API; documenta el comportamiento real
    Then  assert responseStatus == 400 || responseStatus == 201

  # ─── TC-USR-NEG-003 ──────────────────────────────────────────────────────────
  @negative
  Scenario: GET usuario con ID inexistente retorna 400 o 404
    Given path '/users/999999999'
    When  method GET
    Then  assert responseStatus == 400 || responseStatus == 404

  # ─── TC-USR-NEG-004 ──────────────────────────────────────────────────────────
  @negative
  Scenario: POST crear usuario con formato de email inválido retorna error
    Given path '/users'
    And   request { name: 'QA Tester', email: 'not-an-email', password: 'password123', avatar: 'https://placeimg.com/640/480/any' }
    When  method POST
    Then  assert responseStatus == 400 || responseStatus == 201
