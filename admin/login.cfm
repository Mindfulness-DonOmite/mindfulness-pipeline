<cfprocessingdirective pageencoding="utf-8">
<cfcontent type="text/html; charset=utf-8">
<cfsetting showdebugoutput="false">

<cfparam name="form.password" default="">
<cfset adminPassword = "">
<cfset loginError = "">

<cfif structKeyExists(server.system.environment, "MINDFULNESS_ADMIN_REPORT_KEY")>
  <cfset adminPassword = trim(server.system.environment["MINDFULNESS_ADMIN_REPORT_KEY"])>
</cfif>

<cfif NOT len(adminPassword)>
  <cfheader statuscode="403" statustext="Forbidden">
  <cfoutput>
    <h1>Admin access unavailable</h1>
    <p>MINDFULNESS_ADMIN_REPORT_KEY is not configured.</p>
  </cfoutput>
  <cfabort>
</cfif>

<cfif cgi.request_method EQ "POST">
  <cfif trim(form.password) EQ adminPassword>
    <cfset session.isArticleAdmin = true>
    <cfset session.articleAdminCsrfToken = hash(createUUID() & now() & session.sessionid, "SHA-256")>
    <cflocation url="/admin/index.cfm" addtoken="false">
  <cfelse>
    <cfset loginError = "Invalid password.">
  </cfif>
</cfif>

<!doctype html>
<html>
<head>
  <meta charset="utf-8">
  <title>Admin Login</title>
  <style>
    body { font-family: Arial, sans-serif; margin: 2rem; background: #f7f7f7; color: #222; }
    form { max-width: 420px; background: #fff; padding: 1.5rem; border: 1px solid #ddd; }
    label { display: block; font-weight: bold; margin-bottom: .5rem; }
    input { box-sizing: border-box; width: 100%; padding: .6rem; }
    button { margin-top: 1rem; }
    .error { color: #9b1c1c; }
  </style>
</head>
<body>
  <h1>Admin Login</h1>
  <cfif len(loginError)>
    <p class="error"><cfoutput>#encodeForHTML(loginError)#</cfoutput></p>
  </cfif>
  <form method="post" action="/admin/login.cfm">
    <label for="password">Password</label>
    <input id="password" name="password" type="password" autocomplete="current-password" required>
    <button type="submit">Log In</button>
  </form>
</body>
</html>
