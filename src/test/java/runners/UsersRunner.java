package runners;

import com.intuit.karate.junit5.Karate;
import org.junit.jupiter.api.Test;

/**
 * Users-only Test Runner
 *
 * Run:
 *   ./gradlew test --tests runners.UsersRunner
 */
class UsersRunner {

    @Karate.Test
    Karate runUsers() {
        return Karate.run("classpath:features/users")
                     .relativeTo(getClass());
    }
}
