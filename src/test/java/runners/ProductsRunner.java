package runners;

import com.intuit.karate.junit5.Karate;
import org.junit.jupiter.api.Test;

/**
 * Products-only Test Runner
 *
 * Run:
 *   ./gradlew test --tests runners.ProductsRunner
 */
class ProductsRunner {

    @Karate.Test
    Karate runProducts() {
        return Karate.run("classpath:features/products")
                     .relativeTo(getClass());
    }
}
