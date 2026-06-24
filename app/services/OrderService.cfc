component output="false" {

  property name="dsn";

  public any function init(required struct config) {
    if (!structKeyExists(arguments.config, "dsn") || !len(trim(arguments.config.dsn))) {
      throw(type = "ConfigurationError", message = "Datasource is not configured for orders.");
    }

    variables.dsn = trim(arguments.config.dsn);
    return this;
  }

  public boolean function eventExists(required string stripeEventId) {
    var result = queryExecute(
      "
        SELECT TOP 1 StripeEventID
        FROM dbo.StripeWebhookEvents
        WHERE StripeEventID = :stripeEventId
      ",
      {
        stripeEventId = { value = arguments.stripeEventId, cfsqltype = "cf_sql_nvarchar", maxlength = 255 }
      },
      { datasource = variables.dsn }
    );

    return result.recordCount GT 0;
  }

  public struct function claimWebhookEvent(
    required string stripeEventId,
    required string eventType,
    any stripeCreatedAt = "",
    string stripeSessionId = "",
    string rawPayload = ""
  ) {
    try {
      recordEvent(
        stripeEventId = arguments.stripeEventId,
        eventType = arguments.eventType,
        stripeCreatedAt = arguments.stripeCreatedAt,
        stripeSessionId = arguments.stripeSessionId,
        rawPayload = arguments.rawPayload
      );

      return {
        status = "new",
        processingStatus = "received"
      };
    } catch (any insertError) {
      var existingEvent = getWebhookEvent(arguments.stripeEventId);

      if (existingEvent.recordCount EQ 0) {
        rethrow;
      }

      var currentStatus = lCase(trim(existingEvent.ProcessingStatus[1] ?: ""));

      if (listFindNoCase("processed,ignored", currentStatus)) {
        return {
          status = "already_done",
          processingStatus = currentStatus
        };
      }

      queryExecute(
        "
          UPDATE dbo.StripeWebhookEvents
          SET
            EventType = :eventType,
            StripeCreatedAt = :stripeCreatedAt,
            ProcessingStatus = :processingStatus,
            ProcessedAt = NULL,
            ErrorMessage = NULL,
            StripeSessionID = :stripeSessionId,
            RawPayload = :rawPayload
          WHERE StripeEventID = :stripeEventId
        ",
        {
          stripeEventId = { value = arguments.stripeEventId, cfsqltype = "cf_sql_nvarchar", maxlength = 255 },
          eventType = { value = arguments.eventType, cfsqltype = "cf_sql_nvarchar", maxlength = 100 },
          stripeCreatedAt = { value = stripeTimestampToDate(arguments.stripeCreatedAt), cfsqltype = "cf_sql_timestamp", null = !len(trim(arguments.stripeCreatedAt & "")) },
          processingStatus = { value = "received", cfsqltype = "cf_sql_nvarchar", maxlength = 50 },
          stripeSessionId = { value = arguments.stripeSessionId, cfsqltype = "cf_sql_nvarchar", maxlength = 255, null = !len(arguments.stripeSessionId) },
          rawPayload = { value = arguments.rawPayload, cfsqltype = "cf_sql_longnvarchar", null = !len(arguments.rawPayload) }
        },
        { datasource = variables.dsn }
      );

      return {
        status = "retry",
        processingStatus = currentStatus
      };
    }
  }

  public void function recordEvent(
    required string stripeEventId,
    required string eventType,
    any stripeCreatedAt = "",
    string stripeSessionId = "",
    string rawPayload = ""
  ) {
    queryExecute(
      "
        INSERT INTO dbo.StripeWebhookEvents (
          StripeEventID,
          EventType,
          StripeCreatedAt,
          ProcessingStatus,
          StripeSessionID,
          RawPayload
        )
        VALUES (
          :stripeEventId,
          :eventType,
          :stripeCreatedAt,
          :processingStatus,
          :stripeSessionId,
          :rawPayload
        )
      ",
      {
        stripeEventId = { value = arguments.stripeEventId, cfsqltype = "cf_sql_nvarchar", maxlength = 255 },
        eventType = { value = arguments.eventType, cfsqltype = "cf_sql_nvarchar", maxlength = 100 },
        stripeCreatedAt = { value = stripeTimestampToDate(arguments.stripeCreatedAt), cfsqltype = "cf_sql_timestamp", null = !len(trim(arguments.stripeCreatedAt & "")) },
        processingStatus = { value = "received", cfsqltype = "cf_sql_nvarchar", maxlength = 50 },
        stripeSessionId = { value = arguments.stripeSessionId, cfsqltype = "cf_sql_nvarchar", maxlength = 255, null = !len(arguments.stripeSessionId) },
        rawPayload = { value = arguments.rawPayload, cfsqltype = "cf_sql_longnvarchar", null = !len(arguments.rawPayload) }
      },
      { datasource = variables.dsn }
    );
  }

  public void function markEvent(
    required string stripeEventId,
    required string processingStatus,
    string errorMessage = ""
  ) {
    queryExecute(
      "
        UPDATE dbo.StripeWebhookEvents
        SET
          ProcessingStatus = :processingStatus,
          ProcessedAt = SYSUTCDATETIME(),
          ErrorMessage = :errorMessage
        WHERE StripeEventID = :stripeEventId
      ",
      {
        stripeEventId = { value = arguments.stripeEventId, cfsqltype = "cf_sql_nvarchar", maxlength = 255 },
        processingStatus = { value = arguments.processingStatus, cfsqltype = "cf_sql_nvarchar", maxlength = 50 },
        errorMessage = { value = left(arguments.errorMessage, 1000), cfsqltype = "cf_sql_nvarchar", maxlength = 1000, null = !len(arguments.errorMessage) }
      },
      { datasource = variables.dsn }
    );
  }

  public query function getOrderByStripeSessionId(required string sessionId) {
    return queryExecute(
      "
        SELECT TOP 1
          OrderID,
          OrderNumber,
          StripeSessionID,
          StripePaymentIntentID,
          CustomerEmail,
          AmountTotalCents,
          Currency,
          PaymentStatus,
          OrderStatus,
          CreatedAt,
          PaidAt
        FROM dbo.Orders
        WHERE StripeSessionID = :sessionId
      ",
      {
        sessionId = { value = arguments.sessionId, cfsqltype = "cf_sql_nvarchar", maxlength = 255 }
      },
      { datasource = variables.dsn }
    );
  }

  public query function getPaidOrderByStripeSessionId(required string sessionId) {
    return queryExecute(
      "
        SELECT TOP 1
          OrderID,
          OrderNumber,
          StripeSessionID,
          StripePaymentIntentID,
          CustomerEmail,
          AmountTotalCents,
          Currency,
          PaymentStatus,
          OrderStatus,
          CreatedAt,
          PaidAt
        FROM dbo.Orders
        WHERE StripeSessionID = :sessionId
          AND PaymentStatus = :paymentStatus
          AND OrderStatus = :orderStatus
      ",
      {
        sessionId = { value = arguments.sessionId, cfsqltype = "cf_sql_nvarchar", maxlength = 255 },
        paymentStatus = { value = "paid", cfsqltype = "cf_sql_nvarchar", maxlength = 50 },
        orderStatus = { value = "paid", cfsqltype = "cf_sql_nvarchar", maxlength = 50 }
      },
      { datasource = variables.dsn }
    );
  }

  public query function getOrderItems(required numeric orderId) {
    return queryExecute(
      "
        SELECT
          OrderItemID,
          OrderID,
          ProductID,
          ProductSlug,
          ProductName,
          ProductType,
          StripePriceID,
          Quantity,
          UnitAmountCents,
          Currency,
          CreatedAt
        FROM dbo.OrderItems
        WHERE OrderID = :orderId
        ORDER BY OrderItemID
      ",
      {
        orderId = { value = arguments.orderId, cfsqltype = "cf_sql_integer" }
      },
      { datasource = variables.dsn }
    );
  }

  public query function getEntitlements(required numeric orderId) {
    return queryExecute(
      "
        SELECT
          DownloadEntitlementID,
          OrderID,
          OrderItemID,
          ProductID,
          ProductSlug,
          IsActive,
          DownloadCount,
          MaxDownloads,
          ExpiresAt,
          CreatedAt,
          LastDownloadedAt
        FROM dbo.DownloadEntitlements
        WHERE OrderID = :orderId
        ORDER BY DownloadEntitlementID
      ",
      {
        orderId = { value = arguments.orderId, cfsqltype = "cf_sql_integer" }
      },
      { datasource = variables.dsn }
    );
  }

  public query function getActiveEntitlementBySessionAndProduct(required string sessionId, required string productSlug) {
    return queryExecute(
      "
        SELECT TOP 1
          de.DownloadEntitlementID,
          de.OrderID,
          de.OrderItemID,
          de.ProductID,
          de.ProductSlug,
          de.IsActive,
          de.DownloadCount,
          de.MaxDownloads,
          de.ExpiresAt,
          de.CreatedAt,
          de.LastDownloadedAt
        FROM dbo.DownloadEntitlements de
        INNER JOIN dbo.Orders o
          ON o.OrderID = de.OrderID
        WHERE o.StripeSessionID = :sessionId
          AND o.PaymentStatus = :paymentStatus
          AND o.OrderStatus = :orderStatus
          AND de.ProductSlug = :productSlug
          AND de.IsActive = :isActive
          AND (de.ExpiresAt IS NULL OR de.ExpiresAt > SYSUTCDATETIME())
          AND (de.MaxDownloads IS NULL OR COALESCE(de.DownloadCount, 0) < de.MaxDownloads)
        ORDER BY de.DownloadEntitlementID
      ",
      {
        sessionId = { value = arguments.sessionId, cfsqltype = "cf_sql_nvarchar", maxlength = 255 },
        paymentStatus = { value = "paid", cfsqltype = "cf_sql_nvarchar", maxlength = 50 },
        orderStatus = { value = "paid", cfsqltype = "cf_sql_nvarchar", maxlength = 50 },
        productSlug = { value = arguments.productSlug, cfsqltype = "cf_sql_nvarchar", maxlength = 180 },
        isActive = { value = 1, cfsqltype = "cf_sql_bit" }
      },
      { datasource = variables.dsn }
    );
  }

  public void function recordEntitlementDownload(required numeric entitlementId) {
    queryExecute(
      "
        UPDATE dbo.DownloadEntitlements
        SET
          DownloadCount = COALESCE(DownloadCount, 0) + 1,
          LastDownloadedAt = SYSUTCDATETIME()
        WHERE DownloadEntitlementID = :entitlementId
          AND IsActive = :isActive
          AND (ExpiresAt IS NULL OR ExpiresAt > SYSUTCDATETIME())
          AND (MaxDownloads IS NULL OR COALESCE(DownloadCount, 0) < MaxDownloads)
      ",
      {
        entitlementId = { value = arguments.entitlementId, cfsqltype = "cf_sql_integer" },
        isActive = { value = 1, cfsqltype = "cf_sql_bit" }
      },
      { datasource = variables.dsn }
    );
  }

  public struct function createOrderFromCheckoutSession(required struct sessionData) {
    var result = {
      created = false,
      orderId = 0,
      entitlementCreated = false
    };

    transaction {
      var existingOrder = queryExecute(
        "
          SELECT TOP 1 OrderID
          FROM dbo.Orders WITH (UPDLOCK, HOLDLOCK)
          WHERE StripeSessionID = :stripeSessionId
        ",
        {
          stripeSessionId = { value = arguments.sessionData.stripeSessionId, cfsqltype = "cf_sql_nvarchar", maxlength = 255 }
        },
        { datasource = variables.dsn }
      );

      if (existingOrder.recordCount GT 0) {
        result.orderId = existingOrder.OrderID[1];
      } else {
        var product = queryExecute(
          "
            SELECT TOP 1
              ProductID,
              Slug,
              Name,
              PriceCents,
              Currency,
              StripePriceID,
              ProductType
            FROM dbo.Products WITH (UPDLOCK, HOLDLOCK)
            WHERE IsActive = :isActive
              AND ProductID = :productId
              AND Slug = :productSlug
              AND ProductType = :productType
          ",
          {
            isActive = { value = 1, cfsqltype = "cf_sql_bit" },
            productId = { value = arguments.sessionData.productId, cfsqltype = "cf_sql_integer" },
            productSlug = { value = arguments.sessionData.productSlug, cfsqltype = "cf_sql_nvarchar", maxlength = 180 },
            productType = { value = arguments.sessionData.productType, cfsqltype = "cf_sql_nvarchar", maxlength = 50 }
          },
          { datasource = variables.dsn }
        );

        if (product.recordCount EQ 0) {
          throw(type = "ValidationError", message = "Webhook product metadata does not match an active product.");
        }

        var tempOrderNumber = "MPTSD-TEMP-" & left(replace(createUUID(), "-", "", "all"), 12);
        var orderResult = queryExecute(
          "
            INSERT INTO dbo.Orders (
              OrderNumber,
              StripeSessionID,
              StripePaymentIntentID,
              CustomerEmail,
              AmountTotalCents,
              Currency,
              PaymentStatus,
              OrderStatus,
              PaidAt
            )
            OUTPUT INSERTED.OrderID
            VALUES (
              :orderNumber,
              :stripeSessionId,
              :stripePaymentIntentId,
              :customerEmail,
              :amountTotalCents,
              :currency,
              :paymentStatus,
              :orderStatus,
              SYSUTCDATETIME()
            )
          ",
          {
            orderNumber = { value = tempOrderNumber, cfsqltype = "cf_sql_nvarchar", maxlength = 40 },
            stripeSessionId = { value = arguments.sessionData.stripeSessionId, cfsqltype = "cf_sql_nvarchar", maxlength = 255 },
            stripePaymentIntentId = { value = arguments.sessionData.stripePaymentIntentId, cfsqltype = "cf_sql_nvarchar", maxlength = 255, null = !len(arguments.sessionData.stripePaymentIntentId) },
            customerEmail = { value = arguments.sessionData.customerEmail, cfsqltype = "cf_sql_nvarchar", maxlength = 320, null = !len(arguments.sessionData.customerEmail) },
            amountTotalCents = { value = arguments.sessionData.amountTotalCents, cfsqltype = "cf_sql_integer" },
            currency = { value = arguments.sessionData.currency, cfsqltype = "cf_sql_char", maxlength = 3 },
            paymentStatus = { value = arguments.sessionData.paymentStatus, cfsqltype = "cf_sql_nvarchar", maxlength = 50 },
            orderStatus = { value = "paid", cfsqltype = "cf_sql_nvarchar", maxlength = 50 }
          },
          { datasource = variables.dsn }
        );

        result.orderId = orderResult.OrderID[1];

        queryExecute(
          "
            UPDATE dbo.Orders
            SET OrderNumber = 'MPTSD-' + CONVERT(CHAR(8), SYSUTCDATETIME(), 112) + '-' + RIGHT('000000' + CAST(OrderID AS VARCHAR(10)), 6)
            WHERE OrderID = :orderId
          ",
          {
            orderId = { value = result.orderId, cfsqltype = "cf_sql_integer" }
          },
          { datasource = variables.dsn }
        );

        var itemResult = queryExecute(
          "
            INSERT INTO dbo.OrderItems (
              OrderID,
              ProductID,
              ProductSlug,
              ProductName,
              ProductType,
              StripePriceID,
              Quantity,
              UnitAmountCents,
              Currency
            )
            OUTPUT INSERTED.OrderItemID
            VALUES (
              :orderId,
              :productId,
              :productSlug,
              :productName,
              :productType,
              :stripePriceId,
              :quantity,
              :unitAmountCents,
              :currency
            )
          ",
          {
            orderId = { value = result.orderId, cfsqltype = "cf_sql_integer" },
            productId = { value = product.ProductID[1], cfsqltype = "cf_sql_integer" },
            productSlug = { value = product.Slug[1], cfsqltype = "cf_sql_nvarchar", maxlength = 180 },
            productName = { value = product.Name[1], cfsqltype = "cf_sql_nvarchar", maxlength = 255 },
            productType = { value = product.ProductType[1], cfsqltype = "cf_sql_nvarchar", maxlength = 50 },
            stripePriceId = { value = product.StripePriceID[1], cfsqltype = "cf_sql_nvarchar", maxlength = 255 },
            quantity = { value = 1, cfsqltype = "cf_sql_integer" },
            unitAmountCents = { value = arguments.sessionData.amountTotalCents, cfsqltype = "cf_sql_integer" },
            currency = { value = arguments.sessionData.currency, cfsqltype = "cf_sql_char", maxlength = 3 }
          },
          { datasource = variables.dsn }
        );

        if (listFindNoCase("ebook,audio,course", product.ProductType[1])) {
          queryExecute(
            "
              INSERT INTO dbo.DownloadEntitlements (
                OrderID,
                OrderItemID,
                ProductID,
                ProductSlug
              )
              VALUES (
                :orderId,
                :orderItemId,
                :productId,
                :productSlug
              )
            ",
            {
              orderId = { value = result.orderId, cfsqltype = "cf_sql_integer" },
              orderItemId = { value = itemResult.OrderItemID[1], cfsqltype = "cf_sql_integer" },
              productId = { value = product.ProductID[1], cfsqltype = "cf_sql_integer" },
              productSlug = { value = product.Slug[1], cfsqltype = "cf_sql_nvarchar", maxlength = 180 }
            },
            { datasource = variables.dsn }
          );

          result.entitlementCreated = true;
        }

        result.created = true;
      }
    }

    return result;
  }

  private query function getWebhookEvent(required string stripeEventId) {
    return queryExecute(
      "
        SELECT TOP 1
          StripeEventID,
          ProcessingStatus
        FROM dbo.StripeWebhookEvents
        WHERE StripeEventID = :stripeEventId
      ",
      {
        stripeEventId = { value = arguments.stripeEventId, cfsqltype = "cf_sql_nvarchar", maxlength = 255 }
      },
      { datasource = variables.dsn }
    );
  }

  private any function stripeTimestampToDate(any timestampValue = "") {
    if (!len(trim(arguments.timestampValue & "")) || !isNumeric(arguments.timestampValue)) {
      return "";
    }

    return dateAdd("s", val(arguments.timestampValue), createDateTime(1970, 1, 1, 0, 0, 0));
  }

}
