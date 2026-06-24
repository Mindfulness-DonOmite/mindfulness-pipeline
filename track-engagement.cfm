<cfcontent type="application/json; charset=utf-8">

<cfparam name="form.sessionId" default="">
<cfparam name="form.visitId" default="">
<cfparam name="form.page" default="">
<cfparam name="form.durationMs" default="0">
<cfparam name="form.scrolled" default="0">
<cfparam name="form.maxScrollPercent" default="0">
<cfparam name="form.referrer" default="">

<cfset safeIP = cgi.remote_addr>

<cfif NOT (structKeyExists(request, "csvLoggingEnabled") AND request.csvLoggingEnabled)>
    <cfoutput>{"status":"ignored","reason":"csv logging disabled"}</cfoutput>
    <cfabort>
</cfif>

<cfif safeIP EQ "172.59.172.164">
    <cfoutput>{"status":"ignored","reason":"internal ip"}</cfoutput>
    <cfabort>
</cfif>

<cfset logPath = request.engagementLogPath>

<cfset safeSessionId = replace(form.sessionId, ",", ";", "all")>
<cfset safeVisitId = replace(form.visitId, ",", ";", "all")>
<cfset safePage = replace(form.page, ",", ";", "all")>
<cfset safeUA = replace(cgi.http_user_agent, ",", ";", "all")>
<cfset safeReferrer = replace(form.referrer, ",", ";", "all")>

<cfset logLine =
    dateFormat(now(),"yyyy-mm-dd") & "," &
    timeFormat(now(),"HH:mm:ss") & "," &
    safeSessionId & "," &
    safeVisitId & "," &
    safePage & "," &
    safeIP & "," &
    val(form.durationMs) & "," &
    val(form.scrolled) & "," &
    val(form.maxScrollPercent) & "," &
    safeReferrer & "," &
    safeUA & chr(13) & chr(10)>

<cflock timeout="5" scope="application" type="exclusive">
    <cffile action="append" file="#logPath#" output="#logLine#">
</cflock>

<cfoutput>{"status":"ok"}</cfoutput>
