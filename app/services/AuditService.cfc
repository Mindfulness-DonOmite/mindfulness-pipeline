component output="false" {

  property name="config";
  property name="dsn";

  public any function init(required struct config) {
    variables.config = arguments.config;
    variables.dsn = arguments.config.dsn ?: "";
    return this;
  }

  public void function logInfo(required string category, required string message, string correlationId="", struct meta={}) {
    writeLogRow("INFO", arguments.category, arguments.message, arguments.correlationId, arguments.meta);
  }

  public void function logError(required string category, required string message, string detail="", string correlationId="", struct meta={}) {
    meta.detail = detail;
    writeLogRow("ERROR", arguments.category, arguments.message, arguments.correlationId, meta);
  }

  private void function writeLogRow(required string level, required string category, required string message, required string correlationId, required struct meta) {
    // 1) File log
    cflog(file="mindfulnessptsd", type=(level=="ERROR"?"error":"information"),
          text="#level# #category# (#correlationId#) #message# meta=#serializeJson(meta)#");

    // 2) DB log (best-effort; never throw)
    if (!len(variables.dsn)) {
      cflog(file="mindfulnessptsd", type="error",
            text="CONFIGURATION ERROR: Datasource is not configured for audit logging.");
      return;
    }

    try {
      queryExecute(
        "INSERT INTO dbo.AppLogs (LogId, CorrelationId, Level, Category, Message, MetaJson, CreatedDate)
         VALUES (NEWID(), :cid, :lvl, :cat, :msg, :meta, SYSUTCDATETIME())",
        {
          cid={value=correlationId, cfsqltype="cf_sql_varchar"},
          lvl={value=level, cfsqltype="cf_sql_varchar"},
          cat={value=category, cfsqltype="cf_sql_varchar"},
          msg={value=message, cfsqltype="cf_sql_varchar"},
          meta={value=serializeJson(meta), cfsqltype="cf_sql_nvarchar"}
        },
        { datasource=variables.dsn }
      );
    } catch (any ignore) {}
  }

}
