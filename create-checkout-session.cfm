<cfcontent type="application/json; charset=utf-8">
<cfsetting showdebugoutput="false">

<cfscript>
try {
    host = lCase(cgi.http_host ?: "");
    defaultEnv = (find("localhost", host) || find("127.0.0.1", host)) ? "dev" : "prod";
    env = (server.system.environment["APP_ENV"] ?: defaultEnv);
    if (structKeyExists(application, "app") && structKeyExists(application.app, "config")) {
        cfg = application.app.config;
    } else {
        basePath = expandPath("/app/config/");
        defaultCfg = deserializeJSON(fileRead(basePath & "config.default.json"));
        envCfgPath = basePath & "config." & env & ".json";
        envCfg = fileExists(envCfgPath) ? deserializeJSON(fileRead(envCfgPath)) : {};

        cfg = defaultCfg;
        structAppend(cfg, envCfg, true);
    }

    requestData = getHttpRequestData();
    requestBody = isJSON(requestData.content ?: "") ? deserializeJSON(requestData.content) : {};
    productSlug = "workplace-trauma-book";

    if (structKeyExists(requestBody, "productSlug") && len(trim(requestBody.productSlug))) {
        productSlug = lCase(trim(requestBody.productSlug));
    } else if (structKeyExists(form, "productSlug") && len(trim(form.productSlug))) {
        productSlug = lCase(trim(form.productSlug));
    }

    if (!reFind("^[a-z0-9]+(?:-[a-z0-9]+)*$", productSlug) || len(productSlug) > 180) {
        cfheader(statuscode="400", statustext="Bad Request");
        writeOutput(serializeJSON({
            "message": "Invalid product slug."
        }));
        abort;
    }

    checkoutDsn = (structKeyExists(cfg, "dsn") && len(trim(cfg.dsn))) ? trim(cfg.dsn) : "";
    cflog(
        file = "mindfulnessptsd",
        type = "information",
        text = "Checkout product lookup config | env=#env# | application_config_dsn_present=#structKeyExists(application, "app") && structKeyExists(application.app, "config") && structKeyExists(application.app.config, "dsn") && len(trim(application.app.config.dsn)) GT 0# | productService_dsn_present=#len(checkoutDsn) GT 0# | productSlug=#productSlug#"
    );

    productService = new app.services.ProductService(config = cfg);
    product = productService.getCheckoutBySlug(productSlug);

    if (product.recordCount == 0) {
        cfheader(statuscode="404", statustext="Not Found");
        writeOutput(serializeJSON({
            "message": "Product not found."
        }));
        abort;
    }

    secretKey = "";
    priceId   = trim(product.StripePriceID[1] ?: "");
    siteUrl   = cfg.siteUrl ?: "";
    cancelPath = "/product.cfm?slug=" & urlEncodedFormat(product.Slug[1]);
    landingPageUrl = trim(product.LandingPageUrl[1] ?: "");

    if (
        len(landingPageUrl) &&
        left(landingPageUrl, 1) == "/" &&
        left(landingPageUrl, 2) != "//" &&
        !find("\", landingPageUrl) &&
        !findNoCase("javascript:", landingPageUrl) &&
        !findNoCase("http://", landingPageUrl) &&
        !findNoCase("https://", landingPageUrl)
    ) {
        cancelPath = landingPageUrl;
    }

    if (env != "prod" || !(cfg.stripe.enabled ?: true)) {
        writeOutput(serializeJSON({
            "url": "/thank-you.cfm?session_id=local_dev&productSlug=" & urlEncodedFormat(product.Slug[1])
        }));
        abort;
    }

    if (structKeyExists(server.system.environment, "STRIPE_SECRET_KEY")) {
        secretKey = trim(server.system.environment["STRIPE_SECRET_KEY"]);
    }

    if (!len(secretKey) || !len(priceId)) {
        cfheader(statuscode="500", statustext="Configuration Error");
        writeOutput(serializeJSON({
            "message": "Production Stripe configuration is missing required environment variables."
        }));
        abort;
    }

    successUrl = siteUrl & "/thank-you.cfm?session_id={CHECKOUT_SESSION_ID}";
    cancelUrl = siteUrl & cancelPath;

    cflog(
        file = "mindfulnessptsd",
        type = "information",
        text = "Stripe Checkout Session URL config | env=#env# | productSlug=#product.Slug[1]# | stripePriceId=#priceId# | siteUrl=#siteUrl# | success_url=#successUrl# | cancel_url=#cancelUrl#"
    );

    httpResult = "";

    cfhttp(
        url="https://api.stripe.com/v1/checkout/sessions",
        method="post",
        result="httpResult",
        charset="utf-8"
    ) {
        cfhttpparam(type="header", name="Authorization", value="Bearer #secretKey#");
        cfhttpparam(type="formfield", name="mode", value="payment");
        cfhttpparam(type="formfield", name="line_items[0][price]", value=priceId);
        cfhttpparam(type="formfield", name="line_items[0][quantity]", value="1");
        cfhttpparam(type="formfield", name="metadata[product_id]", value=product.ProductID[1]);
        cfhttpparam(type="formfield", name="metadata[product_slug]", value=product.Slug[1]);
        cfhttpparam(type="formfield", name="metadata[product_type]", value=product.ProductType[1]);
        cfhttpparam(type="formfield", name="success_url", value=successUrl);
        cfhttpparam(type="formfield", name="cancel_url", value=cancelUrl);
    }

    statusCode = val(listFirst(httpResult.statusCode, " "));
    responseBody = isJSON(httpResult.fileContent) ? deserializeJSON(httpResult.fileContent) : {};

    if (statusCode < 200 || statusCode >= 300 || !structKeyExists(responseBody, "url")) {
        cfheader(statuscode="500", statustext="Stripe Error");
        writeOutput(serializeJSON({
            "message": "Stripe session creation failed."
        }));
        abort;
    }

    cflog(
        file = "mindfulnessptsd",
        type = "information",
        text = "Stripe Checkout Session created | env=#env# | productSlug=#product.Slug[1]# | stripePriceId=#priceId# | stripeSessionId=#responseBody.id ?: "unknown"# | success_url=#successUrl# | cancel_url=#cancelUrl#"
    );

    writeOutput(serializeJSON({
        "url": responseBody.url
    }));
} catch (any e) {
    cflog(
        file = "mindfulnessptsd",
        type = "error",
        text = "Checkout session creation failed | env=#isDefined("env") ? env : "unknown"# | productSlug=#isDefined("productSlug") ? productSlug : "unknown"# | stripePriceId=#isDefined("priceId") ? priceId : "unknown"# | errorType=#e.type ?: "unknown"# | message=#e.message ?: ""# | detail=#e.detail ?: ""#"
    );

    cfheader(statuscode="500", statustext="Server Error");
    if (isDefined("env") && env != "prod") {
        writeOutput(serializeJSON({
            "message": e.message,
            "detail": e.detail ?: ""
        }));
    } else {
        writeOutput(serializeJSON({
            "message": "Unable to start checkout."
        }));
    }
}
</cfscript>
