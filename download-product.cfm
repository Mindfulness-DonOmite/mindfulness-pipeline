<cfsetting showdebugoutput="false">
<cfparam name="url.session_id" default="">
<cfparam name="url.productSlug" default="">

<cfscript>
function fail(required numeric statusCode, required string statusText, required string message) {
    cfheader(statuscode = arguments.statusCode, statustext = arguments.statusText);
    writeOutput(arguments.message);
    abort;
}

function getAppConfig() {
    var host = lCase(cgi.http_host ?: "");
    var defaultEnv = (find("localhost", host) || find("127.0.0.1", host)) ? "dev" : "prod";
    var env = (server.system.environment["APP_ENV"] ?: defaultEnv);
    var basePath = "";
    var defaultCfg = {};
    var envCfgPath = "";
    var envCfg = {};
    var cfg = {};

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

    cfg.env = cfg.env ?: env;
    return cfg;
}

function canonicalPath(required string path) {
    return createObject("java", "java.io.File").init(arguments.path).getCanonicalPath();
}

function isInsideRoot(required string childPath, required string rootPath) {
    var child = replace(canonicalPath(arguments.childPath), "/", "\", "all");
    var root = replace(canonicalPath(arguments.rootPath), "/", "\", "all");

    if (right(root, 1) != "\") {
        root &= "\";
    }

    return left(lCase(child), len(lCase(root))) == lCase(root);
}

function isSafeRelativePath(required string filePath) {
    var value = trim(arguments.filePath);

    if (!len(value)) return false;
    if (left(value, 1) == "/" || left(value, 1) == "\") return false;
    if (find(":", value) || find("\", value) || find("//", value)) return false;
    if (findNoCase("http://", value) || findNoCase("https://", value) || findNoCase("javascript:", value)) return false;
    if (listFind(value, "..", "/")) return false;

    return true;
}

function contentTypeForFile(required string filePath) {
    var ext = lCase(listLast(arguments.filePath, "."));

    switch (ext) {
        case "pdf": return "application/pdf";
        case "mp3": return "audio/mpeg";
        case "wav": return "audio/wav";
        case "m4a": return "audio/mp4";
        case "mp4": return "video/mp4";
        case "zip": return "application/zip";
        default: return "application/octet-stream";
    }
}

sessionId = trim(url.session_id);
productSlug = lCase(trim(url.productSlug));

if (!len(sessionId)) {
    fail(400, "Bad Request", "Missing session_id.");
}

if (!len(productSlug) || !reFind("^[a-z0-9]+(?:-[a-z0-9]+)*$", productSlug) || len(productSlug) > 180) {
    fail(400, "Bad Request", "Invalid product slug.");
}

cfg = getAppConfig();
env = cfg.env ?: "prod";
productService = new app.services.ProductService(config = cfg);
product = productService.getActiveBySlug(productSlug);

if (product.recordCount == 0) {
    fail(404, "Not Found", "Product not found.");
}

productType = lCase(trim(product.ProductType[1] ?: ""));

if (!listFindNoCase("ebook,audio,course", productType)) {
    fail(403, "Forbidden", "This product is not downloadable.");
}

downloadFilePath = trim(product.DownloadFilePath[1] ?: "");

if (!len(downloadFilePath)) {
    fail(404, "Not Found", "Download is not configured for this product.");
}

if (!isSafeRelativePath(downloadFilePath)) {
    fail(403, "Forbidden", "Configured download path is not safe.");
}

if (!structKeyExists(cfg, "storage") || !isStruct(cfg.storage) || !len(trim(cfg.storage.localPath ?: ""))) {
    fail(500, "Configuration Error", "Private download root is not configured.");
}

downloadRoot = trim(cfg.storage.localPath);
webroot = expandPath("./");

if (!directoryExists(downloadRoot)) {
    fail(500, "Configuration Error", "Private download root does not exist.");
}

if (isInsideRoot(downloadRoot, webroot)) {
    fail(500, "Configuration Error", "Private download root must be outside the webroot.");
}

rootPath = canonicalPath(downloadRoot);
fullPath = canonicalPath(rootPath & "\" & replace(downloadFilePath, "/", "\", "all"));

if (!isInsideRoot(fullPath, rootPath)) {
    fail(403, "Forbidden", "Configured download path is outside the download root.");
}

if (!fileExists(fullPath)) {
    fail(404, "Not Found", "Download file not found.");
}

localDownloadEntitlementId = 0;
locallyVerified = false;
localValidationDenied = false;

if (env != "prod" || !(cfg.stripe.enabled ?: true)) {
    if (sessionId != "local_dev") {
        fail(403, "Forbidden", "Payment not verified.");
    }
} else {
    if (left(sessionId, 3) == "cs_") {
        try {
            orderService = new app.services.OrderService(config = cfg);
            localOrder = orderService.getPaidOrderByStripeSessionId(sessionId);

            if (localOrder.recordCount > 0) {
                orderItems = orderService.getOrderItems(localOrder.OrderID[1]);
                hasProductItem = false;

                for (itemRow = 1; itemRow <= orderItems.recordCount; itemRow++) {
                    if (lCase(trim(orderItems.ProductSlug[itemRow] ?: "")) == productSlug) {
                        hasProductItem = true;
                        break;
                    }
                }

                if (!hasProductItem) {
                    localValidationDenied = true;
                } else {
                    activeEntitlement = orderService.getActiveEntitlementBySessionAndProduct(sessionId, productSlug);
                    allEntitlements = orderService.getEntitlements(localOrder.OrderID[1]);
                    hasProductEntitlement = false;

                    for (entitlementRow = 1; entitlementRow <= allEntitlements.recordCount; entitlementRow++) {
                        if (lCase(trim(allEntitlements.ProductSlug[entitlementRow] ?: "")) == productSlug) {
                            hasProductEntitlement = true;
                            break;
                        }
                    }

                    if (activeEntitlement.recordCount > 0) {
                        localDownloadEntitlementId = activeEntitlement.DownloadEntitlementID[1];
                        locallyVerified = true;
                    } else if (!hasProductEntitlement) {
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
        fail(403, "Forbidden", "Payment not verified.");
    }

    if (!locallyVerified) {
        stripeSecretKey = "";

        if (structKeyExists(server.system.environment, "STRIPE_SECRET_KEY")) {
            stripeSecretKey = trim(server.system.environment["STRIPE_SECRET_KEY"]);
        }

        if (!len(stripeSecretKey)) {
            fail(500, "Configuration Error", "Production Stripe configuration is missing required environment variables.");
        }

        httpResult = "";
        cfhttp(
            url = "https://api.stripe.com/v1/checkout/sessions/#urlEncodedFormat(sessionId)#",
            method = "get",
            result = "httpResult",
            charset = "utf-8"
        ) {
            cfhttpparam(type = "header", name = "Authorization", value = "Bearer #stripeSecretKey#");
        }

        statusCode = val(listFirst(httpResult.statusCode, " "));
        responseBody = isJSON(httpResult.fileContent) ? deserializeJSON(httpResult.fileContent) : {};

        if (
            statusCode < 200 ||
            statusCode >= 300 ||
            !structKeyExists(responseBody, "payment_status") ||
            responseBody.payment_status != "paid"
        ) {
            fail(403, "Forbidden", "Payment not verified.");
        }

        metadata = (structKeyExists(responseBody, "metadata") && isStruct(responseBody.metadata)) ? responseBody.metadata : {};
        hasProductMetadata = structKeyExists(metadata, "product_id") || structKeyExists(metadata, "product_slug");

        if (structKeyExists(metadata, "product_id") && isNumeric(metadata.product_id) && val(metadata.product_id) != product.ProductID[1]) {
            fail(403, "Forbidden", "Purchased product does not match this download.");
        }

        if (structKeyExists(metadata, "product_slug") && len(trim(metadata.product_slug ?: "")) && lCase(trim(metadata.product_slug)) != productSlug) {
            fail(403, "Forbidden", "Purchased product does not match this download.");
        }

        if (!hasProductMetadata && productSlug != "workplace-trauma-book") {
            fail(403, "Forbidden", "Purchased product metadata is missing.");
        }
    }
}

downloadName = reReplace(listLast(downloadFilePath, "/"), "[^A-Za-z0-9._-]", "_", "all");

if (localDownloadEntitlementId > 0) {
    orderService.recordEntitlementDownload(localDownloadEntitlementId);
}

cfheader(name = "Content-Disposition", value = 'attachment; filename="#downloadName#"');
cfcontent(type = contentTypeForFile(fullPath), file = fullPath, deletefile = "false");
abort;
</cfscript>
