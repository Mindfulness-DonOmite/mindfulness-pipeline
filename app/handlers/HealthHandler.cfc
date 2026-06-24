component output="false" {

  public void function status() {
    // Lightweight DB ping
    var ok = true;
    var message = "";
    try {
      var dsn = "";
      if (
        structKeyExists(application, "app") &&
        structKeyExists(application.app, "config") &&
        len(application.app.config.dsn ?: "")
      ) {
        dsn = application.app.config.dsn;
      }
      if (!len(dsn)) {
        throw(type="ConfigurationError", message="Datasource is not configured for health check.");
      }
      queryExecute("SELECT 1 AS ok", {}, { datasource=dsn });
    } catch (any e) {
      ok = false;
      message = e.message;
    }

    cfcontent(type="application/json");
    writeOutput( serializeJson({
      status = ok ? "ok" : "degraded",
      message = message,
      tsUtc  = dateTimeFormat(now(), "yyyy-mm-dd'T'HH:nn:ss'Z'"),
      version = "1.0.0"
    }) );
  }

}
