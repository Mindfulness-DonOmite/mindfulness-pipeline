<cfprocessingdirective pageencoding="utf-8">
<cfsetting showdebugoutput="false">
<cfparam name="url.session_id" default="">
<!--- Personal Traffic logger --->
<cfset visitorIP = trim(cgi.remote_addr)>
<cfset userAgent = lcase(trim(cgi.http_user_agent))>
<cfset scriptName = cgi.script_name>
<cfset referrer = "">
<cfset queryString = "">

<cfif structKeyExists(cgi, "http_referer")>
    <cfset referrer = replace(cgi.http_referer, ",", ";", "all")>
</cfif>

<cfif structKeyExists(cgi, "query_string")>
    <cfset queryString = replace(cgi.query_string, ",", ";", "all")>
</cfif>

<!--- Your IP(s) to exclude --->
<cfset blockedIPs = "172.59.172.164">

<!--- Detect blocked IP --->
<cfset isBlockedIP = listFindNoCase(blockedIPs, visitorIP) GT 0>

<!--- Detect obvious bots / crawlers / ad preview fetchers --->
<cfset isBot = (
    findNoCase("facebookexternalhit", userAgent) OR
    findNoCase("meta-externalads", userAgent) OR
    findNoCase("googlebot", userAgent) OR
    findNoCase("bingpreview", userAgent) OR
    findNoCase("headless", userAgent) OR
    findNoCase("crawler", userAgent) OR
    findNoCase("bot", userAgent) OR
    findNoCase("spider", userAgent) OR
    findNoCase("preview", userAgent)
)>

<!--- Only log if not your IP and not an obvious bot --->
<cfif structKeyExists(request, "csvLoggingEnabled") AND request.csvLoggingEnabled AND NOT isBlockedIP AND NOT isBot>

    <cfset logPath = request.visitLogPath>
    <cfset logLine = dateFormat(now(),"yyyy-mm-dd") & "," &
        timeFormat(now(),"HH:mm:ss") & "," &
        scriptName & "," &
        visitorIP & "," &
        replace(cgi.http_user_agent, ",", ";", "all") & "," &
        referrer & "," &
        queryString & chr(13) & chr(10)>

    <cflock timeout="5" scope="application" type="exclusive">
        <cffile action="append" file="#logPath#" output="#logLine#">
    </cflock>

</cfif>
<!--- end logger --->

<cfscript>
isPaid = false;
downloadUrl = "";
purchaseValue = 9.99;
currencyCode = "USD";
productSlug = "workplace-trauma-book";
productName = "";
productType = "";
productId = 0;
productLoaded = false;
productDownloadConfigured = false;
sourceFromLocalOrder = false;

if (len(trim(url.session_id))) {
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

    productService = new app.services.ProductService(config = cfg);

    stripeSecretKey = "";

    if ((env != "prod" || !(cfg.stripe.enabled ?: true)) && url.session_id == "local_dev") {
        if (structKeyExists(url, "productSlug") && len(trim(url.productSlug))) {
            productSlug = lCase(trim(url.productSlug));
        }

        if (!reFind("^[a-z0-9]+(?:-[a-z0-9]+)*$", productSlug) || len(productSlug) > 180) {
            cfheader(statuscode="400", statustext="Bad Request");
            writeOutput("Invalid product slug.");
            abort;
        }

        product = productService.getActiveBySlug(productSlug);

        if (product.recordCount == 0) {
            cfheader(statuscode="404", statustext="Not Found");
            writeOutput("Product not found.");
            abort;
        }

        isPaid = true;
        productLoaded = true;
    } else if (env == "prod" && (cfg.stripe.enabled ?: true)) {
        localOrderFound = false;

        if (left(trim(url.session_id), 3) == "cs_") {
            orderService = new app.services.OrderService(config = cfg);
            localOrder = orderService.getOrderByStripeSessionId(trim(url.session_id));

            if (localOrder.recordCount GT 0) {
                localOrderFound = true;

                if (
                    lCase(trim(localOrder.PaymentStatus[1] ?: "")) == "paid" &&
                    lCase(trim(localOrder.OrderStatus[1] ?: "")) == "paid"
                ) {
                    localItems = orderService.getOrderItems(localOrder.OrderID[1]);

                    if (localItems.recordCount == 0) {
                        cfheader(statuscode="500", statustext="Order Error");
                        writeOutput("Order item was not found.");
                        abort;
                    }

                    isPaid = true;
                    productLoaded = true;
                    sourceFromLocalOrder = true;
                    purchaseValue = localOrder.AmountTotalCents[1] / 100;
                    currencyCode = uCase(localOrder.Currency[1]);
                    productId = localItems.ProductID[1];
                    productSlug = localItems.ProductSlug[1];
                    productName = localItems.ProductName[1];
                    productType = lCase(trim(localItems.ProductType[1] ?: ""));

                    product = productService.getActiveById(productId);
                    if (product.recordCount GT 0) {
                        productDownloadConfigured = len(trim(product.DownloadFilePath[1] ?: "")) GT 0;
                    }
                }
            }
        }

        if (!localOrderFound) {
            if (structKeyExists(server.system.environment, "STRIPE_SECRET_KEY")) {
                stripeSecretKey = trim(server.system.environment["STRIPE_SECRET_KEY"]);
            }

            if (!len(stripeSecretKey)) {
                cfheader(statuscode="500", statustext="Configuration Error");
                writeOutput("Production Stripe configuration is missing required environment variables.");
                abort;
            }

            httpResult = "";
            cfhttp(
                url = "https://api.stripe.com/v1/checkout/sessions/#urlEncodedFormat(url.session_id)#",
                method = "get",
                result = "httpResult",
                charset = "utf-8"
            ) {
                cfhttpparam(type="header", name="Authorization", value="Bearer #stripeSecretKey#");
            }

            statusCode = val(listFirst(httpResult.statusCode, " "));
            responseBody = isJSON(httpResult.fileContent) ? deserializeJSON(httpResult.fileContent) : {};

            if (
                statusCode >= 200 &&
                statusCode < 300 &&
                structKeyExists(responseBody, "payment_status") &&
                responseBody.payment_status == "paid"
            ) {
                isPaid = true;

                if (structKeyExists(responseBody, "amount_total") && isNumeric(responseBody.amount_total)) {
                    purchaseValue = responseBody.amount_total / 100;
                }

                if (structKeyExists(responseBody, "currency") && len(trim(responseBody.currency ?: ""))) {
                    currencyCode = uCase(responseBody.currency);
                }

                metadata = (structKeyExists(responseBody, "metadata") && isStruct(responseBody.metadata)) ? responseBody.metadata : {};
                metadataProductId = 0;
                metadataProductSlug = "";

                if (structKeyExists(metadata, "product_id") && isNumeric(metadata.product_id)) {
                    metadataProductId = val(metadata.product_id);
                }

                if (structKeyExists(metadata, "product_slug") && len(trim(metadata.product_slug ?: ""))) {
                    metadataProductSlug = lCase(trim(metadata.product_slug));
                }

                if (metadataProductId GT 0) {
                    product = productService.getActiveById(metadataProductId);
                } else {
                    if (!len(metadataProductSlug)) {
                        metadataProductSlug = "workplace-trauma-book";
                    }

                    if (!reFind("^[a-z0-9]+(?:-[a-z0-9]+)*$", metadataProductSlug) || len(metadataProductSlug) > 180) {
                        cfheader(statuscode="400", statustext="Bad Request");
                        writeOutput("Invalid product metadata.");
                        abort;
                    }

                    product = productService.getActiveBySlug(metadataProductSlug);
                }

                if (product.recordCount == 0) {
                    cfheader(statuscode="404", statustext="Not Found");
                    writeOutput("Purchased product was not found.");
                    abort;
                }

                productLoaded = true;
            }
        }
    }
}

if (productLoaded) {
    if (!sourceFromLocalOrder) {
        productId = product.ProductID[1];
        productSlug = product.Slug[1];
        productName = product.Name[1];
        productType = lCase(trim(product.ProductType[1] ?: ""));
        productDownloadConfigured = len(trim(product.DownloadFilePath[1] ?: "")) GT 0;
    }

    if (productSlug == "workplace-trauma-book") {
        downloadUrl = "/download-ebook.cfm?session_id=" & urlEncodedFormat(url.session_id);
    } else if (productDownloadConfigured && listFindNoCase("ebook,audio,course", productType)) {
        downloadUrl = "/download-product.cfm?session_id=" & urlEncodedFormat(url.session_id) & "&productSlug=" & urlEncodedFormat(productSlug);
    }
}

isDigitalProduct = listFindNoCase("ebook,audio,course", productType) GT 0;
</cfscript>

<cfif NOT isPaid>
    <cflocation url="/workplace-trauma-book.cfm" addtoken="false">
</cfif>

<!DOCTYPE html>
<!DOCTYPE html>
<html lang="en">
<head>
<cfinclude template="includes/analytics.cfm">
<meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Thank You</title>
  <link rel="stylesheet" href="/assets/css/book.css">
</head>
<body>
  <div class="wrap">
    <div class="card buy-card" style="max-width:700px; margin:60px auto;">

      <h1>Thank you for your purchase.</h1>

      <cfif isPaid>
        <cfoutput>
          <p>Your payment was confirmed for <strong>#encodeForHTML(productName)#</strong>.</p>

          <cfif isDigitalProduct>
            <cfif productSlug EQ "workplace-trauma-book">
              <p>Your ebook is ready.</p>
              <p>
                <a class="btn" href="#encodeForHTMLAttribute(downloadUrl)#">Download Your PDF</a>
              </p>
            <cfelseif len(downloadUrl)>
              <p>Your #encodeForHTML(productType)# is ready.</p>
              <p>
                <a class="btn" href="#encodeForHTMLAttribute(downloadUrl)#">Download Your Product</a>
              </p>
            <cfelse>
              <p>Your #encodeForHTML(productType)# purchase was confirmed. Product delivery is being prepared.</p>
              <p>Generic downloads are not enabled yet. If you need help, contact us at <a href="mailto:sales@mindfulnessptsd.com">sales@mindfulnessptsd.com</a>.</p>
            </cfif>
          <cfelse>
            <p>Your order was confirmed. No download is required for this product.</p>
          </cfif>

          <p>
            <a class="btn" href="/store.cfm">Return to Store</a>
          </p>
        </cfoutput>

        <p style="margin-top:18px;">
          If you continue to have trouble, contact us at
          <a href="mailto:sales@mindfulnessptsd.com">sales@mindfulnessptsd.com</a>.
        </p>

      <cfelse>
        <p>We could not verify your payment yet.</p>
        <p>Please refresh this page in a moment, or return to the product page and try again.</p>
        <p><a class="btn" href="/workplace-trauma-book.cfm">Return to Product Page</a></p>
      </cfif>

    </div>
  </div>

  <cfif isPaid>
    <cfoutput>
      <script>
        if (typeof gtag === "function") {
          gtag("event", "purchase", {
            transaction_id: "#encodeForJavaScript(url.session_id)#",
            value: #purchaseValue#,
            currency: "#encodeForJavaScript(currencyCode)#",
            items: [{
              item_id: "#encodeForJavaScript(productSlug)#",
              item_name: "#encodeForJavaScript(productName)#"
            }]
          });
        }
      </script>
    </cfoutput>
  </cfif>
</body>
</html>
