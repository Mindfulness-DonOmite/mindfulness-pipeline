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
  <title>Contact | MindfulnessPTSD.com</title>
  <meta name="description" content="Contact MindfulnessPTSD.com for questions about resources, downloads, and support.">

  <link rel="stylesheet" href="/assets/css/site.css?v=20260330a">
  <link rel="stylesheet" href="/assets/css/index-home.css?v=20260330a">
</head>

<body class="home-page">
<cfinclude template="includes/analytics.cfm">
<cfinclude template="includes/header.cfm">

<main>
  <section class="hero">
    <div class="container">
      <div class="callout text-center">
        <span class="eyebrow">Contact</span>
        <h1>Get in Touch</h1>
        <p class="subhead">
          Questions, support requests, or feedback about the site and resources.
        </p>
        <p>
          If you need help with a download, have a question about a resource,
          or just want to reach out, email us below.
        </p>
      </div>
    </div>
  </section>

  <section class="section-tight">
    <div class="container">
      <div class="callout">
        <span class="eyebrow">Email</span>
        <h2>Contact Email</h2>
        <p>
          The best way to reach us is by email:
        </p>

        <p style="font-size:1.2rem; font-weight:700; margin-top:1rem;">
          <a href="mailto:sales@mindfulnessptsd.com">sales@mindfulnessptsd.com</a>
        </p>

        <p>
          We will do our best to respond as quickly as possible.
        </p>
      </div>
    </div>
  </section>

  <section class="section">
    <div class="container">
      <div class="grid-2">
        <article class="card">
          <h3>Common reasons to contact us</h3>
          <ul>
            <li>Download or access issues</li>
            <li>Questions about a product or free resource</li>
            <li>General site feedback</li>
            <li>Business or partnership inquiries</li>
          </ul>
        </article>

        <article class="card">
          <h3>Please note</h3>
          <p>
            MindfulnessPTSD.com provides educational and self-help content.
            It is not a crisis service, medical provider, or emergency support line.
          </p>
          <p>
            If you are in immediate danger or need urgent mental health support,
            please contact local emergency services or a qualified crisis resource right away.
          </p>
        </article>
      </div>
    </div>
  </section>

  <section class="section-tight">
    <div class="container">
      <div class="callout text-center">
        <span class="eyebrow">Helpful links</span>
        <h2>Start with a practical tool</h2>
        <p>
          If you came here because you are overloaded right now, the fastest place to start is the 3-Minute Reset.
        </p>

        <div class="hero-actions" style="justify-content:center;">
          <a class="btn btn-primary" href="/3-minute-reset.cfm">Use the 3-Minute Reset</a>
          <a class="btn btn-secondary" href="/free-resources.cfm">Browse Free Resources</a>
        </div>
      </div>
    </div>
  </section>
</main>

<footer class="footer">
  <div class="container">
    <div class="footer-links">
      <a href="/index.cfm">Home</a>
      <a href="/3-minute-reset.cfm">3-Minute Reset</a>
      <a href="/free-resources.cfm">Free Resources</a>
      <a href="/workplace-trauma-book.cfm">The Book</a>
      <a href="/privacy-policy.cfm">Privacy Policy</a>
      <a href="/contact.cfm">Contact</a>
    </div>

    <div class="small-note">
      Practical mindfulness tools for stress, trauma, and daily overwhelm.
    </div>
  </div>
</footer>

</body>
</html>
