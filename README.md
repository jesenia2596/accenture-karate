# Karate API QA Automation — Platzi Fake Store API

A **production-quality** REST API test automation project built with **Java 11 + Gradle + Karate Framework**, targeting the [Platzi Fake Store API](https://fakeapi.platzi.com/).

---

## Table of Contents

- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Prerequisites](#prerequisites)
- [Setup](#setup)
- [Running Tests](#running-tests)
- [Generating Reports](#generating-reports)
- [Test Coverage](#test-coverage)
- [Configuration](#configuration)
- [Design Decisions](#design-decisions)

---

## Tech Stack

| Tool | Version | Purpose |
|------|---------|---------|
| Java | 11+ | Runtime |
| Gradle | 8.x | Build tool |
| Karate | 1.4.1 | BDD test framework + HTTP client |
| JUnit 5 | 5.10.1 | Test runner integration |
| Cucumber Reporting | 5.7.8 | HTML reports |
| SLF4J Simple | 2.0.9 | Logging |

---

## Project Structure

```
karate-platzi-qa/
├── build.gradle                          # Build config + Cucumber report task
├── settings.gradle
├── README.md
└── src/
    ├── main/java/
    │   └── utils/
    │       └── TestDataHelper.java        # Java utility for test data generation
    └── test/
        ├── java/runners/
        │   ├── AllTestsRunner.java        # Runs all feature files
        │   ├── ProductsRunner.java        # Products suite only
        │   ├── CategoriesRunner.java      # Categories suite only
        │   ├── UsersRunner.java           # Users suite only
        │   ├── FiltersRunner.java         # Filters suite only
        │   └── SmokeRunner.java           # @smoke tag only
        └── resources/
            ├── karate-config.js           # Global config (baseUrl, headers, utils)
            ├── features/
            │   ├── products/
            │   │   └── products.feature   # 9 scenarios (6 positive + 3 negative)
            │   ├── categories/
            │   │   └── categories.feature # 8 scenarios (6 positive + 2 negative)
            │   ├── users/
            │   │   └── users.feature      # 10 scenarios (6 positive + 4 negative)
            │   └── filters/
            │       └── filters.feature    # 9 scenarios (6 positive + 3 negative)
            ├── data/
            │   ├── create-product.json    # Product creation payload
            │   ├── create-category.json   # Category creation payload
            │   ├── create-user.json       # User creation payload
            │   └── login-user.json        # Login credentials
            └── schemas/
                ├── product-schema.json    # Karate JSON schema for products
                ├── category-schema.json   # Karate JSON schema for categories
                ├── user-schema.json       # Karate JSON schema for users
                └── auth-schema.json       # Karate JSON schema for auth tokens
```

---

## Prerequisites

- **Java 11+** — verify with `java -version`
- **Gradle 7+** — or use the included wrapper `./gradlew`
- Internet access to reach `https://api.escuelajs.co`

---

## Setup

```bash
# 1. Clone / download the project
git clone <repo-url>
cd karate-platzi-qa

# 2. Verify Java version
java -version   # must be 11 or higher

# 3. Download dependencies (first run only)
./gradlew dependencies
```

---

## Running Tests

### Run all tests (default — `dev` environment)
```bash
./gradlew test
```

### Run all tests in a specific environment
```bash
./gradlew test -Dkarate.env=staging
./gradlew test -Dkarate.env=prod
```

### Run a specific suite
```bash
# Products only
./gradlew test --tests runners.ProductsRunner

# Categories only
./gradlew test --tests runners.CategoriesRunner

# Users only
./gradlew test --tests runners.UsersRunner

# Filter tests only
./gradlew test --tests runners.FiltersRunner
```

### Run only smoke tests (@smoke tag)
```bash
./gradlew test --tests runners.SmokeRunner
# or via system property:
./gradlew test -Dtags=@smoke
```

### Run only negative tests
```bash
./gradlew test -Dtags=@negative
```

### Run only positive tests
```bash
./gradlew test -Dtags=@positive
```

### Run a single feature file directly (via Karate options)
```bash
./gradlew test -Dkarate.options="classpath:features/products/products.feature"
```

---

## Generating Reports

Karate automatically generates reports after each test run. The Cucumber HTML report is also generated automatically via the `cucumberReport` task (which is wired to run after `test`).

### Reports location after `./gradlew test`

| Report | Path |
|--------|------|
| Karate native HTML | `build/karate-reports/karate-summary.html` |
| Karate native JSON | `build/karate-reports/*.json` |
| Cucumber master HTML | `build/cucumber-html-reports/overview-features.html` |

### Generate the Cucumber report manually (after tests have run)
```bash
./gradlew cucumberReport
```

Then open:
```
build/cucumber-html-reports/overview-features.html
```

---

## Test Coverage

| Service | Feature File | Positive | Negative | Total |
|---------|-------------|----------|----------|-------|
| Products | `products.feature` | 6 | 3 | 9 |
| Categories | `categories.feature` | 6 | 2 | 8 |
| Users | `users.feature` | 6 | 4 | 10 |
| Filters | `filters.feature` | 6 | 3 | 9 |
| **TOTAL** | | **24** | **12** | **36** |

### HTTP Methods covered

| Method | Endpoint Examples |
|--------|-----------------|
| GET | List all, get by ID, paginate, filter |
| POST | Create product, category, user, login |
| PUT | Update product, category, user |
| DELETE | Delete product, category |

### Status codes validated

| Code | Coverage |
|------|---------|
| 200 | All GET and successful PUT/DELETE |
| 201 | All successful POST (create) |
| 400 | Invalid input, bad request |
| 401 | Wrong credentials |
| 404 | Non-existent resource |

---

## Configuration

### `karate-config.js`

The global config file loaded automatically before every scenario. Key variables available in all feature files:

| Variable | Type | Description |
|----------|------|-------------|
| `baseUrl` | String | API base URL (`https://api.escuelajs.co/api/v1`) |
| `defaultHeaders` | Object | `Content-Type` and `Accept` headers |
| `randomInt(min,max)` | Function | Random integer generator |
| `randomString(length)` | Function | Random alphanumeric string |
| `uniqueEmail()` | Function | Generates unique test email |
| `uniqueProductName()` | Function | Generates unique product name |

### Environment variables

Set via `-Dkarate.env=<env>`:

| Env | Base URL |
|-----|---------|
| `dev` (default) | `https://api.escuelajs.co/api/v1` |
| `staging` | `https://api.escuelajs.co/api/v1` |
| `prod` | `https://api.escuelajs.co/api/v1` |

Extend `karate-config.js` with the appropriate overrides per environment.

---

## Design Decisions

### Karate features used
- **`Background`** — sets `url` and `headers` once per feature, avoiding repetition
- **`Scenario Outline + Examples`** — data-driven scenarios for pagination, categories, and limits
- **`match each`** — validates every element in an array against a shape
- **JSON schema files** — external `.json` schemas loaded with `read('classpath:schemas/...')`
- **External test data** — payloads loaded from `data/*.json`, fields overridden at runtime for uniqueness
- **Tags** — `@smoke`, `@positive`, `@negative` allow selective execution
- **JavaScript utility functions** — `uniqueEmail()`, `randomString()` in `karate-config.js`
- **Java helper class** — `TestDataHelper.java` for complex data generation via Java interop

### Negative test strategy
Negative tests use `assert responseStatus == X || responseStatus == Y` to document **actual API behaviour** without making the suite brittle against a public API that may handle edge cases inconsistently.

### Avoiding code duplication
- `Background` block handles shared setup per feature
- `karate-config.js` centralises all global state
- `data/` directory externalises payloads
- `schemas/` directory externalises JSON structure assertions

---

## Troubleshooting

| Issue | Fix |
|-------|-----|
| `./gradlew: Permission denied` | Run `chmod +x gradlew` |
| SSL errors | Ensure `karate.configure('ssl', true)` is in karate-config.js (it is) |
| No JSON reports for Cucumber | Run `./gradlew test` first, then `./gradlew cucumberReport` |
| `java.lang.UnsupportedClassVersionError` | Upgrade to Java 11+ |
| Tests timeout | Increase `connectTimeout`/`readTimeout` in `karate-config.js` |
