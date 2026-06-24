component output="false" {

  this.name = "mindfulnessptsd";
	
  this.applicationTimeout = createTimeSpan(2, 0, 0, 0);

  this.sessionManagement = true;
  this.sessionTimeout = createTimeSpan(0, 2, 0, 0);
  this.setClientCookies = true;
  this.setDomainCookies = false;

  public boolean function onApplicationStart() {
    application.app = {};
    application.app.config = loadConfig();
    logConfigStartup("onApplicationStart", application.app.config);
    application.app.featureFlags = application.app.config.featureFlags;

    application.app.logger = new app.services.AuditService(
      config = application.app.config
    );

    // application.app.security = new app.lib.SecurityUtil(config=application.app.config);

    application.app.stripe = new app.services.StripeService(
      config = application.app.config,
      logger = application.app.logger
    );

    return true;
  }



  public void function onRequestStart(string targetPage) {
    var correlationId = createUUID();
    request.correlationId = correlationId;

   if (
    !findNoCase("localhost", cgi.http_host)
    && !findNoCase("127.0.0.1", cgi.http_host)
) {
    enforceHttps();
}

    applySecurityHeaders();

    request.startTs = getTickCount();
    request.ip = cgi.remote_addr ?: "";
    request.ua = cgi.http_user_agent ?: "";

    request.user = loadUserFromSession();

    if (!structKeyExists(application, "app")) {
      application.app = {};
    }

    if (!structKeyExists(application.app, "config")) {
      application.app.config = loadConfig();
      logConfigStartup("onRequestStart", application.app.config);
    }

    configureRequestTracking();

    new app.middleware.CsrfMiddleware(config = application.app.config)
      .bootstrap();
  }

  public void function onRequest(string targetPage) {
    include arguments.targetPage;
  }

  public void function onSessionStart() {
    session.csrfSecret = hash(createUUID() & now(), "SHA-256");
  }

  public void function onSessionEnd(struct sessionScope, struct applicationScope) {
    // Optional: write security event (logout/expiry)
  }

  private struct function loadConfig() {
    var env = (server.system.environment["APP_ENV"] ?: getDefaultEnv());
    var basePath = expandPath("/app/config/");
    var defaultPath = basePath & "config.default.json";
    var envCfgPath = basePath & "config." & env & ".json";

    var defaultCfg = deserializeJSON(fileRead(defaultPath));
    var envCfg = fileExists(envCfgPath) ? deserializeJSON(fileRead(envCfgPath)) : {};

    var cfg = defaultCfg;
    structAppend(cfg, envCfg, true);
    applySecretEnvOverrides(cfg, env);
    applyStorageEnvOverrides(cfg);

    cfg.featureFlags = deserializeJSON(fileRead(basePath & "featureFlags.json"));
    cfg.env = env;

    return cfg;
  }

  private void function applySecretEnvOverrides(required struct cfg, required string env) {
    var envDsn = trim(getEnvValue("MINDFULNESS_DSN"));
    var envSiteUrl = trim(getEnvValue("MINDFULNESS_SITE_URL"));

    if (len(envDsn)) {
      arguments.cfg.dsn = envDsn;
    }

    if (len(envSiteUrl)) {
      arguments.cfg.siteUrl = envSiteUrl;
    }

    if (arguments.env == "prod") {
      if (!structKeyExists(arguments.cfg, "stripe")) arguments.cfg.stripe = {};
      arguments.cfg.stripe.secretKey = getEnvValue("STRIPE_SECRET_KEY");
      arguments.cfg.stripe.ebookPriceId = getEnvValue("STRIPE_EBOOK_PRICE_ID");

      if (!structKeyExists(arguments.cfg, "mailerlite")) arguments.cfg.mailerlite = {};
      arguments.cfg.mailerlite.apiToken = getEnvValue("MAILERLITE_API_TOKEN");
      arguments.cfg.mailerlite.groupId = getEnvValue("MAILERLITE_GROUP_ID");
    }
  }

  private void function applyStorageEnvOverrides(required struct cfg) {
    var envStorageLocalPath = trim(getEnvValue("MINDFULNESS_STORAGE_LOCAL_PATH"));

    if (len(envStorageLocalPath)) {
      if (!structKeyExists(arguments.cfg, "storage") || !isStruct(arguments.cfg.storage)) {
        arguments.cfg.storage = {};
      }

      arguments.cfg.storage.localPath = envStorageLocalPath;
    }
  }

  private string function getEnvValue(required string name) {
    if (structKeyExists(server.system.environment, arguments.name)) {
      return server.system.environment[arguments.name];
    }

    return "";
  }

  private void function logConfigStartup(required string source, required struct cfg) {
    var envDsn = trim(getEnvValue("MINDFULNESS_DSN"));
    var finalDsn = "";
    var finalSiteUrl = "";
    var finalStorageLocalPath = "";

    if (structKeyExists(arguments.cfg, "dsn")) {
      finalDsn = trim(arguments.cfg.dsn);
    }

    if (structKeyExists(arguments.cfg, "siteUrl")) {
      finalSiteUrl = trim(arguments.cfg.siteUrl);
    }

    if (
      structKeyExists(arguments.cfg, "storage") &&
      isStruct(arguments.cfg.storage) &&
      structKeyExists(arguments.cfg.storage, "localPath")
    ) {
      finalStorageLocalPath = trim(arguments.cfg.storage.localPath);
    }

    cflog(
      file = "mindfulnessptsd",
      type = "information",
      text = "Application config loaded | source=#arguments.source# | env=#arguments.cfg.env ?: "unknown"# | MINDFULNESS_DSN_present=#len(envDsn) GT 0# | final_dsn=#len(finalDsn) ? finalDsn : "missing"# | final_siteUrl=#len(finalSiteUrl) ? finalSiteUrl : "missing"# | final_storage_localPath=#len(finalStorageLocalPath) ? finalStorageLocalPath : "missing"#"
    );
  }

  private string function getDefaultEnv() {
    var host = lCase(cgi.http_host ?: "");

    if (find("localhost", host) || find("127.0.0.1", host)) {
      return "dev";
    }

    return "prod";
  }

  private void function configureRequestTracking() {
    var cfg = application.app.config;
    var env = cfg.env ?: getDefaultEnv();
    var analyticsEnabled = false;
    var csvLoggingEnabled = false;

    if (structKeyExists(cfg, "analytics") && structKeyExists(cfg.analytics, "enabled")) {
      analyticsEnabled = cfg.analytics.enabled;
    }

    if (
      structKeyExists(cfg, "logging") &&
      structKeyExists(cfg.logging, "csv") &&
      structKeyExists(cfg.logging.csv, "enabled")
    ) {
      csvLoggingEnabled = cfg.logging.csv.enabled;
    }

    request.analyticsEnabled = (env == "prod" && analyticsEnabled);
    request.csvLoggingEnabled = (env == "prod" && csvLoggingEnabled);
    request.visitLogPath = "";
    request.engagementLogPath = "";

    if (request.csvLoggingEnabled) {
      request.visitLogPath = structKeyExists(cfg.logging.csv, "visitLogPath") ? trim(cfg.logging.csv.visitLogPath) : "";
      request.engagementLogPath = structKeyExists(cfg.logging.csv, "engagementLogPath") ? trim(cfg.logging.csv.engagementLogPath) : "";

      if (
        !len(request.visitLogPath) ||
        !len(request.engagementLogPath) ||
        isPathInsideWebroot(request.visitLogPath) ||
        isPathInsideWebroot(request.engagementLogPath)
      ) {
        request.csvLoggingEnabled = false;
        request.visitLogPath = "";
        request.engagementLogPath = "";
        cflog(
          file = "mindfulnessptsd",
          type = "warning",
          text = "CSV logging disabled: logging.csv.visitLogPath and logging.csv.engagementLogPath must be configured outside the webroot."
        );
      }
    }
  }

  private boolean function isPathInsideWebroot(required string path) {
    var webroot = expandPath("./");
    var normalizedWebroot = replace(webroot, "/", "\", "all");
    var normalizedPath = replace(arguments.path, "/", "\", "all");

    if (!reFind("^[A-Za-z]:\\|^\\\\", normalizedPath)) {
      return true;
    }

    if (right(normalizedWebroot, 1) != "\") {
      normalizedWebroot &= "\";
    }

    return left(lCase(normalizedPath), len(lCase(normalizedWebroot))) == lCase(normalizedWebroot);
  }

  private void function enforceHttps() {
    var isHttps = (cgi.https eq "on") OR (lCase(cgi.http_x_forwarded_proto ?: "") eq "https");

    if (!isHttps) {
      var host = cgi.http_host;
      var uri = cgi.request_uri;
      location("https://" & host & uri, false, 301);
    }
  }

  private void function applySecurityHeaders() {
    cfheader(name = "Strict-Transport-Security", value = "max-age=31536000; includeSubDomains; preload");
    cfheader(name = "X-Content-Type-Options", value = "nosniff");
    cfheader(name = "X-Frame-Options", value = "DENY");
    cfheader(name = "Referrer-Policy", value = "strict-origin-when-cross-origin");
    cfheader(name = "Permissions-Policy", value = "geolocation=(), microphone=(), camera=()");

    var env = getDefaultEnv();
    if (structKeyExists(application, "app") && structKeyExists(application.app, "config")) {
      env = application.app.config.env ?: "";
    }

    if (env != "prod") {
      cfheader(
        name = "Content-Security-Policy",
        value = "default-src 'self'; script-src 'self' 'unsafe-inline'; style-src 'self' 'unsafe-inline'; img-src 'self' data:; connect-src 'self'; frame-src 'self'; base-uri 'self'; form-action 'self'; frame-ancestors 'self'"
      );
      return;
    }

    var csp = "default-src 'self'; " &

  // SCRIPTS (ALLOW GA + META + INLINE)
  "script-src 'self' 'unsafe-inline' https://js.stripe.com https://m.stripe.network https://www.googletagmanager.com https://connect.facebook.net https://www.google-analytics.com; " &

  // STYLES
  "style-src 'self' 'unsafe-inline'; " &

  // IMAGES
  "img-src 'self' data: https:; " &

  // CONNECT (ALLOW TRACKING + STRIPE)
  "connect-src 'self' https://api.stripe.com https://r.stripe.com https://m.stripe.network https://www.google-analytics.com https://region1.google-analytics.com https://www.facebook.com; " &

  // FRAMES (STRIPE + META)
  "frame-src 'self' https://js.stripe.com https://hooks.stripe.com https://www.facebook.com; " &

  // MISC
  "base-uri 'self'; " &
  "form-action 'self' https://checkout.stripe.com; " &
  "frame-ancestors 'self'";

    cfheader(name = "Content-Security-Policy", value = csp);
  }

  private struct function loadUserFromSession() {
    if (structKeyExists(session, "userId") && len(session.userId)) {
      return new app.services.UserService(config = application.app.config)
        .getSessionUser(session.userId);
    }

    return { isAuthenticated = false };
  }

  private string function getRoute() {
    return (url.route ?: "home/index");
  }

  private void function handleGlobalException(any e) {
    application.app.logger.logError(
      category = "UNHANDLED",
      message = e.message,
      detail = e.detail ?: "",
      correlationId = request.correlationId,
      meta = {
        stack = e.stackTrace ?: "",
        route = getRoute(),
        ip = request.ip,
        ua = request.ua
      }
    );

    request.errorId = request.correlationId;
    include "/errors/500.cfm";
  }

}
