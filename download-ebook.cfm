<!---<cfsetting showdebugoutput="false">--->
<cfparam name="url.session_id" default="">

<cfscript>
if (!len(trim(url.session_id))) {
    cfheader(statuscode="400", statustext="Bad Request");
    writeOutput("Missing session_id.");
    abort;
}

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

stripeSecretKey = "";
localDownloadEntitlementId = 0;
locallyVerified = false;
localValidationDenied = false;

if (env != "prod" || !(cfg.stripe.enabled ?: true)) {
    if (url.session_id != "local_dev") {
        cfheader(statuscode="403", statustext="Forbidden");
        writeOutput("Payment not verified.");
        abort;
    }
} else {
    if (left(url.session_id, 3) == "cs_") {
        try {
            orderService = new app.services.OrderService(config = cfg);
            localOrder = orderService.getPaidOrderByStripeSessionId(url.session_id);

            if (localOrder.recordCount > 0) {
                orderItems = orderService.getOrderItems(localOrder.OrderID[1]);
                hasBookItem = false;

                for (itemRow = 1; itemRow <= orderItems.recordCount; itemRow++) {
                    if (lCase(trim(orderItems.ProductSlug[itemRow] ?: "")) == "workplace-trauma-book") {
                        hasBookItem = true;
                        break;
                    }
                }

                if (!hasBookItem) {
                    localValidationDenied = true;
                } else {
                    activeEntitlement = orderService.getActiveEntitlementBySessionAndProduct(url.session_id, "workplace-trauma-book");
                    allEntitlements = orderService.getEntitlements(localOrder.OrderID[1]);
                    hasBookEntitlement = false;

                    for (entitlementRow = 1; entitlementRow <= allEntitlements.recordCount; entitlementRow++) {
                        if (lCase(trim(allEntitlements.ProductSlug[entitlementRow] ?: "")) == "workplace-trauma-book") {
                            hasBookEntitlement = true;
                            break;
                        }
                    }

                    if (activeEntitlement.recordCount > 0) {
                        localDownloadEntitlementId = activeEntitlement.DownloadEntitlementID[1];
                        locallyVerified = true;
                    } else if (!hasBookEntitlement) {
                        locallyVerified = true;
                    } else {
                        localValidationDenied = true;
                    }
                }
            }
        } catch (any localValidationError) {
            locallyVerified = false;
            localDownloadEntitlementId = 0;
        }
    }

    if (localValidationDenied) {
        cfheader(statuscode="403", statustext="Forbidden");
        writeOutput("Payment not verified.");
        abort;
    }

    if (!locallyVerified) {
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
            statusCode < 200 ||
            statusCode >= 300 ||
            !structKeyExists(responseBody, "payment_status") ||
            responseBody.payment_status != "paid"
        ) {
            cfheader(statuscode="403", statustext="Forbidden");
            writeOutput("Payment not verified.");
            abort;
        }

        metadata = (structKeyExists(responseBody, "metadata") && isStruct(responseBody.metadata)) ? responseBody.metadata : {};

        if (structKeyExists(metadata, "product_slug") && len(trim(metadata.product_slug ?: "")) && lCase(trim(metadata.product_slug)) != "workplace-trauma-book") {
            cfheader(statuscode="403", statustext="Forbidden");
            writeOutput("Payment not verified.");
            abort;
        }

        if (structKeyExists(metadata, "product_type") && len(trim(metadata.product_type ?: "")) && lCase(trim(metadata.product_type)) != "ebook") {
            cfheader(statuscode="403", statustext="Forbidden");
            writeOutput("Payment not verified.");
            abort;
        }

        if (structKeyExists(metadata, "product_id") && len(trim(metadata.product_id ?: "")) && !isNumeric(metadata.product_id)) {
            cfheader(statuscode="403", statustext="Forbidden");
            writeOutput("Payment not verified.");
            abort;
        }

        // Temporary compatibility: old book checkout sessions may not have product metadata.
    }
}

if (
    !structKeyExists(cfg, "storage") ||
    !isStruct(cfg.storage) ||
    !structKeyExists(cfg.storage, "localPath") ||
    !len(trim(cfg.storage.localPath ?: ""))
) {
    cfheader(statuscode="500", statustext="Configuration Error");
    writeOutput("Download storage is not configured.");
    abort;
}

storageRoot = trim(cfg.storage.localPath);
pdfPath = storageRoot & (right(storageRoot, 1) == "\" ? "" : "\") & "workplace-trauma-book.pdf";

if (!fileExists(pdfPath)) {
    cfheader(statuscode="404", statustext="Not Found");
    writeOutput("File not found.");
    abort;
}

if (localDownloadEntitlementId > 0) {
    orderService.recordEntitlementDownload(localDownloadEntitlementId);
}

cfheader(
    name = "Content-Disposition",
    value = 'attachment; filename="workplace-trauma-book.pdf"'
);
cfcontent(
    type = "application/pdf",
    file = pdfPath,
    deletefile = "false"
);
abort;
</cfscript>
