package runners;

import com.intuit.karate.junit5.Karate;
import org.junit.jupiter.api.Test;

/**
 * Filters-only Test Runner
 *
 * Run:
 *   ./gradlew test --tests runners.FiltersRunner
 */
class FiltersRunner {

    @Karate.Test
    Karate runFilters() {
        return Karate.run("classpath:features/filters")
                     .relativeTo(getClass());
    }
}
