<cfprocessingdirective pageencoding="utf-8">
<cfcontent type="text/html; charset=utf-8">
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
	<cfif cgi.remote_addr EQ "172.59.172.164">
    	<cfabort>
	</cfif>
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
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Coming Soon | MindfulnessPTSD.com</title>

<link rel="stylesheet" href="/assets/css/site.css">
</head>

<body class="home-page">
<cfinclude template="includes/analytics.cfm">
<cfinclude template="includes/header.cfm">
<div class="container" style="padding:60px 20px; text-align:center;">

  <span class="eyebrow">Coming Soon</span>

  <h1>This resource is being built.</h1>

  <p style="max-width:600px; margin:0 auto;">
    We're putting together more practical tools for stress, grounding,
    and workplace overload.
  </p>

  <div style="margin-top:30px;">
    <a class="btn btn-primary" href="/3-minute-reset.cfm">
      Use the 3-Minute Reset
    </a>

    <a class="btn btn-secondary" href="/index.cfm">
      Back to Home
    </a>
  </div>

</div>

</body>
</html>
