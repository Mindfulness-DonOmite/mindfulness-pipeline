<cfsetting showdebugoutput="false">

<cfset request.adminPasswordConfigured = false>
<cfif structKeyExists(server.system.environment, "MINDFULNESS_ADMIN_REPORT_KEY") AND len(trim(server.system.environment["MINDFULNESS_ADMIN_REPORT_KEY"]))>
  <cfset request.adminPasswordConfigured = true>
</cfif>

<cfif NOT request.adminPasswordConfigured>
  <cfheader statuscode="403" statustext="Forbidden">
  <cfoutput>
    <h1>Admin access unavailable</h1>
    <p>MINDFULNESS_ADMIN_REPORT_KEY is not configured.</p>
  </cfoutput>
  <cfabort>
</cfif>

<cfif NOT (structKeyExists(session, "isArticleAdmin") AND session.isArticleAdmin)>
  <cflocation url="/admin/login.cfm" addtoken="false">
</cfif>

<cfif NOT structKeyExists(session, "articleAdminCsrfToken") OR NOT len(session.articleAdminCsrfToken)>
  <cfset session.articleAdminCsrfToken = hash(createUUID() & now() & session.sessionid, "SHA-256")>
</cfif>
