package runners;

import com.intuit.karate.junit5.Karate;
import org.junit.jupiter.api.Test;

/**
 * Smoke Test Runner — executes only scenarios tagged with @smoke.
 *
 * Run:
 *   ./gradlew test --tests runners.SmokeRunner
 */
class SmokeRunner {

    @Karate.Test
    Karate runSmoke() {
        return Karate.run("classpath:features")
                     .tags("@smoke")
                     .relativeTo(getClass());
    }
}
