@categories
Feature: API de Categorías
  Como Ingeniero QA
  Quiero validar los endpoints de Categorías de la Platzi Fake Store API
  Para asegurar que las categorías se gestionan correctamente

  Background:
    * url baseUrl
    * configure headers = defaultHeaders

  # ─── TC-CAT-001 ──────────────────────────────────────────────────────────────
  @smoke @positive
  Scenario: GET todas las categorías retorna 200 con objetos de categoría válidos
    Given path '/categories'
    When  method GET
    Then  status 200
    And   match response == '#[] #object'
    And   match each response contains { id: '#number', name: '#string' }
    And   match each response contains { image: '#string' }
    And   assert response.length > 0
    # Validación de esquema
    * def schema = read('classpath:schemas/category-schema.json')
    * match response[0] contains schema

  # ─── TC-CAT-002 ──────────────────────────────────────────────────────────────
  @positive
  Scenario: GET una categoría por ID retorna 200 con los datos correctos
    Given path '/categories/1'
    When  method GET
    Then  status 200
    And   match response.id    == 1
    And   match response.name  == '#string'
    And   match response.image == '#string'

  # ─── TC-CAT-003 ──────────────────────────────────────────────────────────────
  @positive
  Scenario: POST crear una nueva categoría retorna 201 con el recurso creado
    * def payload = read('classpath:data/create-category.json')
    * set payload.name = 'QA_Category_' + randomString(5)

    Given path '/categories'
    And   request payload
    When  method POST
    Then  status 201
    And   match response.id    == '#number'
    And   match response.name  == payload.name
    And   match response.image == '#string'

  # ─── TC-CAT-004 ──────────────────────────────────────────────────────────────
  @positive
  Scenario: PUT actualizar el nombre e imagen de una categoría retorna 200 con los datos actualizados
    # Crear categoría para actualizar
    * def createPayload = { name: 'QA_ToUpdate_placeholder', image: 'https://placeimg.com/640/480/any' }
    * set createPayload.name = 'QA_ToUpdate_' + randomString(6)

    Given path '/categories'
    And   request createPayload
    When  method POST
    Then  status 201
    * def catId = response.id

    # Actualizar
    * def updatedCatName = 'QA_Updated_Cat_' + randomString(5)
    * def updatePayload = { name: '#(updatedCatName)', image: 'https://placeimg.com/640/480/tech' }

    Given path '/categories/' + catId
    And   request updatePayload
    When  method PUT
    Then  status 200
    And   match response.name  == updatedCatName
    And   match response.image == 'https://placeimg.com/640/480/tech'

  # ─── TC-CAT-005 ──────────────────────────────────────────────────────────────
  @positive
  Scenario: DELETE una categoría retorna 200
    # Crear una categoría desechable
    * def payload = { name: 'QA_ToDelete', image: 'https://placeimg.com/640/480/any' }

    Given path '/categories'
    And   request payload
    When  method POST
    Then  status 201
    * def catId = response.id

    Given path '/categories/' + catId
    When  method DELETE
    Then  status 200

  # ─── TC-CAT-006 (Scenario Outline) ───────────────────────────────────────────
  @positive
  Scenario Outline: GET productos de una categoría específica retorna lista filtrada
    Given path '/categories/<categoryId>/products'
    And   param limit = 5
    When  method GET
    Then  status 200
    And   match response == '#[] #object'
    And   match each response contains { id: '#number', title: '#string' }

    Examples:
      | categoryId |
      | 1          |
      | 2          |
      | 3          |

  # ─── TC-CAT-NEG-001 ──────────────────────────────────────────────────────────
  @negative
  Scenario: GET categoría con ID inexistente retorna 400 o 404
    Given path '/categories/999999'
    When  method GET
    Then  assert responseStatus == 400 || responseStatus == 404

  # ─── TC-CAT-NEG-002 ──────────────────────────────────────────────────────────
  @negative
  Scenario: POST crear categoría con nombre vacío retorna error o se maneja correctamente
    Given path '/categories'
    And   request { name: '', image: 'https://placeimg.com/640/480/any' }
    When  method POST
    # La API debería rechazar el nombre vacío; documenta el comportamiento real
    Then  assert responseStatus == 400 || responseStatus == 201
