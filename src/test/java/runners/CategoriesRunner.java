package runners;

import com.intuit.karate.junit5.Karate;
import org.junit.jupiter.api.Test;

/**
 * Categories-only Test Runner
 *
 * Run:
 *   ./gradlew test --tests runners.CategoriesRunner
 */
class CategoriesRunner {

    @Karate.Test
    Karate runCategories() {
        return Karate.run("classpath:features/categories")
                     .relativeTo(getClass());
    }
}
