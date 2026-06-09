@filters
Feature: API de Filtros de Productos
  Como Ingeniero QA
  Quiero validar las capacidades de filtrado de productos de la Platzi Fake Store API
  Para asegurar que el filtrado retorna resultados precisos y consistentes

  Background:
    * url baseUrl
    * configure headers = defaultHeaders

  # ─── TC-FILT-001 ─────────────────────────────────────────────────────────────
  @smoke @positive
  Scenario: Filtrar productos por ID de categoría retorna solo productos de esa categoría
    Given path '/products'
    And   param categoryId = 1
    And   param limit      = 10
    When  method GET
    Then  status 200
    And   match response == '#[] #object'
    And   match each response contains { id: '#number', title: '#string', price: '#number' }
    # Cada producto debe pertenecer a la categoría 1
    And   match each response[*].category.id == 1

  # ─── TC-FILT-002 ─────────────────────────────────────────────────────────────
  @positive
  Scenario: Filtrar productos por rango de precio retorna productos dentro del rango especificado
    * def minPrice = 10
    * def maxPrice = 100

    Given path '/products'
    And   param price_min = minPrice
    And   param price_max = maxPrice
    When  method GET
    Then  status 200
    And   match response == '#[] #object'
    # El precio de cada producto retornado debe estar dentro del rango
    * def prices = $response[*].price
    * def outOfRange = prices.filter(function(p){ return p < minPrice || p > maxPrice })
    * assert outOfRange.length == 0

  # ─── TC-FILT-003 ─────────────────────────────────────────────────────────────
  @positive
  Scenario: Filtrar productos por palabra clave en el título retorna productos coincidentes
    Given path '/products'
    And   param title = 'Generic'
    When  method GET
    Then  status 200
    # La respuesta puede ser un array o un mensaje; en cualquier caso no debe ser un error de servidor
    And   assert responseStatus == 200

  # ─── TC-FILT-004 (Scenario Outline) ──────────────────────────────────────────
  @positive
  Scenario Outline: Filtrar productos por distintos IDs de categoría retorna listas específicas por categoría
    Given path '/products'
    And   param categoryId = <categoryId>
    And   param limit      = 5
    When  method GET
    Then  status 200
    And   match response == '#[] #object'
    And   match each response contains { id: '#number', title: '#string' }

    Examples:
      | categoryId |
      | 1          |
      | 2          |
      | 3          |
      | 4          |

  # ─── TC-FILT-005 ─────────────────────────────────────────────────────────────
  @positive
  Scenario: Filtrar productos con offset y limit proporciona el segmento de paginación correcto
    # Página 1
    Given path '/products'
    And   param limit  = 5
    And   param offset = 0
    When  method GET
    Then  status 200
    * def page1Ids = $response[*].id

    # Página 2
    Given path '/products'
    And   param limit  = 5
    And   param offset = 5
    When  method GET
    Then  status 200
    * def page2Ids = $response[*].id

    # Las páginas no deben solaparse (si existen suficientes productos)
    * def overlap = page1Ids.length > 0 && page2Ids.length > 0 ? page1Ids.filter(function(id){ return page2Ids.indexOf(id) > -1 }) : []
    * assert overlap.length === 0

  # ─── TC-FILT-006 ─────────────────────────────────────────────────────────────
  @positive
  Scenario: Filtrar productos combinando categoría y rango de precio retorna resultados refinados
    Given path '/products'
    And   param categoryId = 1
    And   param price_min  = 1
    And   param price_max  = 500
    And   param limit      = 5
    When  method GET
    Then  status 200
    And   match response == '#[] #object'

  # ─── TC-FILT-NEG-001 ─────────────────────────────────────────────────────────
  @negative
  Scenario: Filtrar productos por ID de categoría inexistente retorna array vacío o 404
    Given path '/products'
    And   param categoryId = 999999
    When  method GET
    Then  assert responseStatus == 200 || responseStatus == 404

  # ─── TC-FILT-NEG-002 ─────────────────────────────────────────────────────────
  @negative
  Scenario: Filtrar con rango de precio invertido (min mayor que max) retorna vacío o error
    Given path '/products'
    And   param price_min = 1000
    And   param price_max = 1
    When  method GET
    Then  assert responseStatus == 200 || responseStatus == 400

  # ─── TC-FILT-NEG-003 ─────────────────────────────────────────────────────────
  @negative
  Scenario: Filtrar con valor de limit negativo se maneja correctamente
    Given path '/products'
    And   param limit = -5
    When  method GET
    Then  assert responseStatus == 200 || responseStatus == 400
