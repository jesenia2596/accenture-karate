package utils;

import java.time.Instant;
import java.util.UUID;

/**
 * TestDataHelper — static factory methods for generating unique test data.
 * Can be called from Karate feature files via Java interop:
 *
 *   * def helper = Java.type('utils.TestDataHelper')
 *   * def email  = helper.uniqueEmail()
 */
public class TestDataHelper {

    private TestDataHelper() { /* utility class */ }

    /** Returns a unique email address safe for test user creation. */
    public static String uniqueEmail() {
        return "qa_" + UUID.randomUUID().toString().substring(0, 8) + "@platzi-test.com";
    }

    /** Returns a unique product name with a timestamp suffix. */
    public static String uniqueProductName() {
        return "QA_Product_" + Instant.now().toEpochMilli();
    }

    /** Returns a unique category name. */
    public static String uniqueCategoryName() {
        return "QA_Category_" + UUID.randomUUID().toString().substring(0, 6);
    }

    /** Returns the current epoch second as a long. */
    public static long epochNow() {
        return Instant.now().getEpochSecond();
    }
}
