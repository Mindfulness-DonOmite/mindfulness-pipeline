component output="false" {

  property name="config";

  public any function init(required struct config) {
    variables.config = arguments.config;
    return this;
  }

  public void function bootstrap() {
    if (!structKeyExists(session, "csrfSecret")) {
      session.csrfSecret = hash(createUUID() & now(), "SHA-256");
    }
    request.csrfToken = generateToken();
  }

  public void function requireValid() {
    var token = "";
    if (structKeyExists(form, "csrfToken")) token = form.csrfToken;
    if (!len(token) && structKeyExists(getHttpRequestData().headers, "X-CSRF-Token")) {
      token = getHttpRequestData().headers["X-CSRF-Token"];
    }
    if (!len(token) || token != generateToken()) {
      cfheader(statuscode="403", statustext="Forbidden");
      writeOutput("CSRF validation failed");
      abort;
    }
  }

  private string function generateToken() {
    // 2-hour rolling bucket
    var bucket = int(getTickCount()/1000/60/120);
    return hmac("#session.sessionid#:#bucket#", session.csrfSecret, "HmacSHA256");
  }

}