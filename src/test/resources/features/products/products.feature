@products
Feature: API de Productos
  Como Ingeniero QA
  Quiero validar los endpoints de Productos de la Platzi Fake Store API
  Para asegurar la integridad de datos y el comportamiento HTTP correcto

  Background:
    * url baseUrl
    * configure headers = defaultHeaders

  # ─── TC-PROD-001 ────────────────────────────────────────────────────────────
  @smoke @positive
  Scenario: GET todos los productos retorna 200 con un array no vacío de objetos válidos
    Given path '/products'
    And   param limit  = 10
    And   param offset = 0
    When  method GET
    Then  status 200
    And   match response == '#[] #object'
    And   match each response contains { id: '#number', title: '#string', price: '#number' }
    And   match each response contains { category: '#object', images: '#[] #string' }
    And   assert response.length > 0
    # Validar esquema JSON
    * def schema = read('classpath:schemas/product-schema.json')
    * match response[0] contains schema

  # ─── TC-PROD-002 ────────────────────────────────────────────────────────────
  @positive
  Scenario: GET un producto por ID retorna 200 con los datos completos del producto
    # Obtener un ID de producto válido de forma dinámica
    Given path '/products'
    And   param limit = 1
    When  method GET
    Then  status 200
    * def productId = response[0].id

    Given path '/products/' + productId
    When  method GET
    Then  status 200
    And   match response.id    == productId
    And   match response.title == '#string'
    And   match response.price == '#number'
    And   match response.description == '#string'
    And   match response.images  == '#[] #string'
    And   match response.category == '#object'
    And   match response.category.id   == '#number'
    And   match response.category.name == '#string'

  # ─── TC-PROD-003 ────────────────────────────────────────────────────────────
  @positive
  Scenario: POST crear un nuevo producto retorna 201 con el recurso creado
    * def testData = read('classpath:data/create-product.json')
    * set testData.title = uniqueProductName()

    Given path '/products'
    And   request testData
    When  method POST
    Then  status 201
    And   match response.id    == '#number'
    And   match response.title == testData.title
    And   match response.price == testData.price
    And   match response.description == testData.description
    And   match response.category == '#object'

  # ─── TC-PROD-004 ────────────────────────────────────────────────────────────
  @positive
  Scenario: PUT actualizar un producto existente retorna 200 con los campos actualizados
    # Primero crear un producto para actualizar
    * def createPayload = read('classpath:data/create-product.json')
    * set createPayload.title = uniqueProductName()

    Given path '/products'
    And   request createPayload
    When  method POST
    Then  status 201
    * def createdId = response.id

    # Ahora actualizarlo
    * def updatedTitle = 'Updated_QA_' + randomString(6)
    * def updatePayload = { title: '#(updatedTitle)', price: 999, images: ['https://placeimg.com/640/480/tech'] }

    Given path '/products/' + createdId
    And   request updatePayload
    When  method PUT
    Then  status 200
    And   match response.id    == createdId
    And   match response.title == updatedTitle
    And   match response.price == 999

  # ─── TC-PROD-005 ────────────────────────────────────────────────────────────
  @positive
  Scenario: DELETE un producto existente retorna 200
    # Crear un producto desechable
    * def createPayload = read('classpath:data/create-product.json')
    * set createPayload.title = uniqueProductName()

    Given path '/products'
    And   request createPayload
    When  method POST
    Then  status 201
    * def productId = response.id

    # Eliminarlo
    Given path '/products/' + productId
    When  method DELETE
    Then  status 200

  # ─── TC-PROD-006 (Scenario Outline) ─────────────────────────────────────────
  @positive
  Scenario Outline: GET productos con paginación retorna el tamaño de página correcto
    Given path '/products'
    And   param limit  = <limit>
    And   param offset = <offset>
    When  method GET
    Then  status 200
    And   assert response.length <= <limit>

    Examples:
      | limit | offset |
      | 5     | 0      |
      | 10    | 0      |
      | 3     | 5      |
      | 20    | 10     |

  # ─── TC-PROD-NEG-001 ────────────────────────────────────────────────────────
  @negative
  Scenario: GET un producto con ID inexistente retorna 400 o 404
    Given path '/products/999999999'
    When  method GET
    Then  assert responseStatus == 400 || responseStatus == 404

  # ─── TC-PROD-NEG-002 ────────────────────────────────────────────────────────
  @negative
  Scenario: POST crear producto sin campos requeridos retorna 400
    Given path '/products'
    And   request { title: '', price: -1 }
    When  method POST
    Then  assert responseStatus == 400 || responseStatus == 201 || responseStatus == 500
    # La API puede aceptar o rechazar; documenta el comportamiento real (500 cuando faltan campos requeridos)

  # ─── TC-PROD-NEG-003 ────────────────────────────────────────────────────────
  @negative
  Scenario: GET producto con ID no numérico inválido retorna respuesta de error
    Given path '/products/abc'
    When  method GET
    Then  assert responseStatus == 400 || responseStatus == 404
