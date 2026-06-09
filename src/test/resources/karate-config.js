function fn() {

  // ─── Environment resolution ───────────────────────────────────────────────
  var env = karate.env;
  if (!env) { env = 'dev'; }
  karate.log('[karate-config] environment =', env);

  // ─── Base config (defaults) ───────────────────────────────────────────────
  var config = {
    env:        env,
    baseUrl:    'https://api.escuelajs.co/api/v1',
    connectTimeout: 10000,
    readTimeout:    20000,
    defaultHeaders: {
      'Content-Type': 'application/json',
      'Accept':       'application/json'
    }
  };

  // ─── Per-environment overrides ────────────────────────────────────────────
  if (env === 'prod') {
    config.baseUrl = 'https://api.escuelajs.co/api/v1';
  } else if (env === 'staging') {
    config.baseUrl = 'https://api.escuelajs.co/api/v1'; // same for this demo
  }
  // dev uses defaults above

  // ─── Global Karate settings ───────────────────────────────────────────────
  karate.configure('connectTimeout', config.connectTimeout);
  karate.configure('readTimeout',    config.readTimeout);
  karate.configure('ssl', true);

  // ─── Reusable utility functions ───────────────────────────────────────────

  /**
   * Returns a random integer between min and max (inclusive)
   */
  config.randomInt = function(min, max) {
    return Math.floor(Math.random() * (max - min + 1)) + min;
  };

  /**
   * Returns a random alphanumeric string of given length
   */
  config.randomString = function(length) {
    var chars  = 'abcdefghijklmnopqrstuvwxyz0123456789';
    var result = '';
    for (var i = 0; i < length; i++) {
      result += chars.charAt(Math.floor(Math.random() * chars.length));
    }
    return result;
  };

  /**
   * Generates a unique email for test user creation
   */
  config.uniqueEmail = function() {
    return 'qa_' + config.randomString(8) + '@platzi-test.com';
  };

  /**
   * Generates a test product name
   */
  config.uniqueProductName = function() {
    return 'QA_Product_' + config.randomString(6);
  };

  return config;
}
