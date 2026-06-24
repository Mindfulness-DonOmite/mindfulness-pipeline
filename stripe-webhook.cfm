<cfcontent type="application/json; charset=utf-8">
<cfsetting showdebugoutput="false">

<cfscript>
function respond(required numeric statusCode, required string statusText, required string message) {
    cfheader(statuscode=arguments.statusCode, statustext=arguments.statusText);
    writeOutput(serializeJSON({ "message": arguments.message }));
    abort;
}

function getHeaderValue(required struct headers, required string headerName) {
    for (var key in arguments.headers) {
        if (compareNoCase(key, arguments.headerName) == 0) {
            return arguments.headers[key];
        }
    }

    return "";
}

function webhookGetEnvValue(required string name) {
    if (structKeyExists(server.system.environment, arguments.name)) {
        return server.system.environment[arguments.name];
    }

    return "";
}

function getWebhookSecret(required struct cfg) {
    var envSecret = trim(webhookGetEnvValue("STRIPE_WEBHOOK_SECRET"));

    if (len(envSecret)) {
        return envSecret;
    }

    if (
        structKeyExists(arguments.cfg, "stripe") &&
        isStruct(arguments.cfg.stripe) &&
        structKeyExists(arguments.cfg.stripe, "webhookSecret")
    ) {
        return trim(arguments.cfg.stripe.webhookSecret);
    }

    return "";
}

function parseStripeSignature(required string signatureHeader) {
    var parsed = { timestamp = "", signatures = [] };
    var parts = listToArray(arguments.signatureHeader, ",", false, true);

    for (var part in parts) {
        var trimmedPart = trim(part);
        var equalsPos = find("=", trimmedPart);

        if (equalsPos GT 1) {
            var name = left(trimmedPart, equalsPos - 1);
            var value = mid(trimmedPart, equalsPos + 1, len(trimmedPart) - equalsPos);

            if (name == "t") {
                parsed.timestamp = value;
            } else if (name == "v1") {
                arrayAppend(parsed.signatures, value);
            }
        }
    }

    return parsed;
}

function constantTimeEquals(required string leftValue, required string rightValue) {
    var a = lCase(arguments.leftValue);
    var b = lCase(arguments.rightValue);
    var diff = bitXor(len(a), len(b));
    var maxLen = max(len(a), len(b));

    for (var i = 1; i <= maxLen; i++) {
        var aCode = (i <= len(a)) ? asc(mid(a, i, 1)) : 0;
        var bCode = (i <= len(b)) ? asc(mid(b, i, 1)) : 0;
        diff = bitOr(diff, bitXor(aCode, bCode));
    }

    return diff == 0;
}

function verifyStripeSignature(required string rawBody, required string signatureHeader, required string webhookSecret) {
    var parsed = parseStripeSignature(arguments.signatureHeader);

    if (!len(parsed.timestamp) || !isNumeric(parsed.timestamp) || arrayLen(parsed.signatures) == 0) {
        return false;
    }

    if (abs(dateDiff("s", dateAdd("s", val(parsed.timestamp), createDateTime(1970, 1, 1, 0, 0, 0)), dateConvert("local2Utc", now()))) GT 300) {
        return false;
    }

    var signedPayload = parsed.timestamp & "." & arguments.rawBody;
    var expectedSignature = hmac(signedPayload, arguments.webhookSecret, "HmacSHA256", "utf-8");

    for (var signature in parsed.signatures) {
        if (constantTimeEquals(expectedSignature, trim(signature))) {
            return true;
        }
    }

    return false;
}

function requireString(required struct source, required string keyName) {
    if (!structKeyExists(arguments.source, arguments.keyName) || !len(trim(arguments.source[arguments.keyName] ?: ""))) {
        return "";
    }

    return trim(arguments.source[arguments.keyName]);
}

try {
    cfg = application.app.config;
    env = cfg.env ?: "unknown";
    requestData = getHttpRequestData();
    rawBody = requestData.content ?: "";
    signatureHeader = getHeaderValue(requestData.headers, "Stripe-Signature");
    webhookSecret = getWebhookSecret(cfg);

    if (!len(webhookSecret)) {
        cflog(file="mindfulnessptsd", type="error", text="Stripe webhook rejected: STRIPE_WEBHOOK_SECRET is not configured.");
        respond(500, "Configuration Error", "Webhook is not configured.");
    }

    if (!len(rawBody) || !len(signatureHeader) || !verifyStripeSignature(rawBody, signatureHeader, webhookSecret)) {
        cflog(file="mindfulnessptsd", type="warning", text="Stripe webhook rejected: invalid signature or empty payload.");
        respond(400, "Bad Request", "Invalid webhook signature.");
    }

    if (!isJSON(rawBody)) {
        respond(400, "Bad Request", "Invalid webhook payload.");
    }

    event = deserializeJSON(rawBody);

    if (!structKeyExists(event, "id") || !len(trim(event.id ?: "")) || !structKeyExists(event, "type") || !len(trim(event.type ?: ""))) {
        respond(400, "Bad Request", "Invalid webhook event.");
    }

    orderService = new app.services.OrderService(config = cfg);
    stripeEventId = trim(event.id);
    eventType = trim(event.type);
    stripeCreatedAt = structKeyExists(event, "created") ? event.created : "";

    sessionData = {};
    stripeSessionId = "";

    if (
        structKeyExists(event, "data") &&
        isStruct(event.data) &&
        structKeyExists(event.data, "object") &&
        isStruct(event.data.object)
    ) {
        sessionData = event.data.object;
        stripeSessionId = trim(sessionData.id ?: "");
    }

    claimResult = orderService.claimWebhookEvent(
        stripeEventId = stripeEventId,
        eventType = eventType,
        stripeCreatedAt = stripeCreatedAt,
        stripeSessionId = stripeSessionId,
        rawPayload = rawBody
    );

    if (claimResult.status == "already_done") {
        cflog(file="mindfulnessptsd", type="information", text="Stripe webhook duplicate accepted | eventId=#stripeEventId# | eventType=#eventType# | processingStatus=#claimResult.processingStatus#");
        respond(200, "OK", "Duplicate event accepted.");
    }

    if (claimResult.status == "retry") {
        cflog(file="mindfulnessptsd", type="information", text="Stripe webhook retry accepted | eventId=#stripeEventId# | eventType=#eventType# | previousStatus=#claimResult.processingStatus#");
    }

    if (eventType != "checkout.session.completed") {
        orderService.markEvent(stripeEventId, "ignored");
        respond(200, "OK", "Event ignored.");
    }

    if (!isStruct(sessionData) || !len(stripeSessionId)) {
        orderService.markEvent(stripeEventId, "failed", "Missing checkout session object.");
        respond(400, "Bad Request", "Invalid checkout session.");
    }

    paymentStatus = lCase(trim(sessionData.payment_status ?: ""));

    if (paymentStatus != "paid") {
        orderService.markEvent(stripeEventId, "ignored", "Checkout session payment_status was not paid.");
        respond(200, "OK", "Unpaid checkout session ignored.");
    }

    metadata = (structKeyExists(sessionData, "metadata") && isStruct(sessionData.metadata)) ? sessionData.metadata : {};
    productId = val(requireString(metadata, "product_id"));
    productSlug = lCase(requireString(metadata, "product_slug"));
    productType = lCase(requireString(metadata, "product_type"));

    if (
        productId LTE 0 ||
        !len(productSlug) ||
        !reFind("^[a-z0-9]+(?:-[a-z0-9]+)*$", productSlug) ||
        len(productSlug) GT 180 ||
        !listFindNoCase("ebook,audio,course,physical,service,other", productType)
    ) {
        orderService.markEvent(stripeEventId, "failed", "Invalid product metadata.");
        respond(400, "Bad Request", "Invalid product metadata.");
    }

    customerEmail = "";
    if (structKeyExists(sessionData, "customer_details") && isStruct(sessionData.customer_details)) {
        customerEmail = trim(sessionData.customer_details.email ?: "");
    }
    if (!len(customerEmail)) {
        customerEmail = trim(sessionData.customer_email ?: "");
    }

    amountTotalCents = val(sessionData.amount_total ?: -1);
    currency = lCase(trim(sessionData.currency ?: ""));

    if (amountTotalCents LT 0 || !reFind("^[a-z]{3}$", currency)) {
        orderService.markEvent(stripeEventId, "failed", "Invalid amount or currency.");
        respond(400, "Bad Request", "Invalid checkout amount.");
    }

    result = orderService.createOrderFromCheckoutSession({
        stripeSessionId = stripeSessionId,
        stripePaymentIntentId = trim(sessionData.payment_intent ?: ""),
        customerEmail = customerEmail,
        amountTotalCents = amountTotalCents,
        currency = currency,
        paymentStatus = paymentStatus,
        productId = productId,
        productSlug = productSlug,
        productType = productType
    });

    orderService.markEvent(stripeEventId, "processed");

    cflog(
        file = "mindfulnessptsd",
        type = "information",
        text = "Stripe checkout webhook processed | eventId=#stripeEventId# | sessionId=#stripeSessionId# | productSlug=#productSlug# | orderId=#result.orderId# | created=#result.created# | entitlementCreated=#result.entitlementCreated#"
    );

    respond(200, "OK", "Webhook processed.");
} catch (any e) {
    sanitizedMessage = left(reReplace((e.message ?: "Webhook processing failed."), "[\r\n\t]+", " ", "all"), 1000);

    if (isDefined("orderService") && isDefined("stripeEventId") && len(stripeEventId)) {
        try {
            orderService.markEvent(stripeEventId, "failed", sanitizedMessage);
        } catch (any markError) {
        }
    }

    cflog(
        file = "mindfulnessptsd",
        type = "error",
        text = "Stripe webhook processing failed | eventId=#isDefined("stripeEventId") ? stripeEventId : "unknown"# | eventType=#isDefined("eventType") ? eventType : "unknown"# | errorType=#e.type ?: "unknown"# | message=#sanitizedMessage#"
    );

    if ((e.type ?: "") == "ValidationError") {
        respond(400, "Bad Request", "Webhook validation failed.");
    }

    respond(500, "Server Error", "Webhook processing failed.");
}
</cfscript>
