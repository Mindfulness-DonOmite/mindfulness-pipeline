<cfsetting showdebugoutput="false">

<cfparam name="url.key" default="">

<cfset hostName = lCase(cgi.http_host)>
<cfset appEnv = "prod">

<cfif find("localhost", hostName) OR find("127.0.0.1", hostName)>
    <cfset appEnv = "dev">
</cfif>

<cfif structKeyExists(server.system.environment, "APP_ENV") AND len(trim(server.system.environment["APP_ENV"]))>
    <cfset appEnv = trim(server.system.environment["APP_ENV"])>
</cfif>

<cfset adminKey = "">
<cfif structKeyExists(server.system.environment, "MINDFULNESS_ADMIN_REPORT_KEY")>
    <cfset adminKey = trim(server.system.environment["MINDFULNESS_ADMIN_REPORT_KEY"])>
</cfif>

<cfif NOT len(adminKey)>
    <cfheader statuscode="503" statustext="Configuration Error">
    <cfoutput>
        <h1>Admin report unavailable</h1>
        <p>MINDFULNESS_ADMIN_REPORT_KEY is not configured.</p>
    </cfoutput>
    <cfabort>
</cfif>

<cfif NOT len(trim(url.key)) OR url.key NEQ adminKey>
    <cfheader statuscode="403" statustext="Forbidden">
    <cfoutput>
        <h1>Access denied</h1>
    </cfoutput>
    <cfabort>
</cfif>

<cfset cfg = {}>

<cfif structKeyExists(application, "app") AND structKeyExists(application.app, "config")>
    <cfset cfg = application.app.config>
<cfelse>
    <cfset configPath = expandPath("/app/config/")>
    <cfset cfg = deserializeJSON(fileRead(configPath & "config.default.json"))>
    <cfset envConfigPath = configPath & "config." & appEnv & ".json">

    <cfif fileExists(envConfigPath)>
        <cfset structAppend(cfg, deserializeJSON(fileRead(envConfigPath)), true)>
    </cfif>
</cfif>

<cfset reportDsn = "">
<cfif structKeyExists(cfg, "dsn")>
    <cfset reportDsn = trim(cfg.dsn)>
</cfif>

<cfif NOT len(reportDsn)>
    <cfheader statuscode="503" statustext="Configuration Error">
    <cfoutput>
        <h1>Admin report unavailable</h1>
        <p>Datasource is not configured for this environment.</p>
    </cfoutput>
    <cfabort>
</cfif>

<cfquery name="qSubscribers" datasource="#reportDsn#">
    SELECT
        email,
        signup_date,
        source,
        ip_address,
        user_agent
    FROM email_subscribers
    ORDER BY signup_date DESC
</cfquery>

<!doctype html>
<html>
<head>
    <meta charset="utf-8">
    <title>Email Subscribers</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            padding: 2rem;
            background: #f7f7f7;
        }

        h1 {
            margin-bottom: .5rem;
        }

        .summary {
            margin-bottom: 1.5rem;
            color: #555;
        }

        table {
            width: 100%;
            border-collapse: collapse;
            background: #fff;
        }

        th, td {
            padding: .75rem;
            border-bottom: 1px solid #ddd;
            text-align: left;
            vertical-align: top;
        }

        th {
            background: #eee;
        }

        .user-agent {
            max-width: 400px;
            word-break: break-word;
            font-size: .85rem;
            color: #666;
        }
    </style>
</head>

<body>

<cfoutput>
    <h1>Email Subscribers</h1>

    <div class="summary">
        Total subscribers logged locally: #qSubscribers.recordCount#
    </div>

    <table>
        <thead>
            <tr>
                <th>Email</th>
                <th>Signup Date</th>
                <th>Source</th>
                <th>IP Address</th>
                <th>User Agent</th>
            </tr>
        </thead>
        <tbody>
            <cfloop query="qSubscribers">
                <tr>
                    <td>#encodeForHtml(email)#</td>
                    <td>#dateFormat(signup_date, "mm/dd/yyyy")# #timeFormat(signup_date, "h:mm tt")#</td>
                    <td>#encodeForHtml(source)#</td>
                    <td>#encodeForHtml(ip_address)#</td>
                    <td class="user-agent">#encodeForHtml(user_agent)#</td>
                </tr>
            </cfloop>
        </tbody>
    </table>
</cfoutput>

</body>
</html>
