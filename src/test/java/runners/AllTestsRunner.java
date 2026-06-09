package runners;

import com.intuit.karate.junit5.Karate;
import org.junit.jupiter.api.Test;

/**
 * Master Test Runner
 *
 * Runs ALL feature files under src/test/resources/features.
 * Cucumber-compatible JSON reports are written to build/karate-reports.
 *
 * Run:
 *   ./gradlew test
 *   ./gradlew test -Dkarate.env=staging
 *   ./gradlew test -Dtags=@smoke
 */
class AllTestsRunner {

    @Karate.Test
    Karate runAllTests() {
        return Karate.run("classpath:features")
                     .relativeTo(getClass());
    }
}
