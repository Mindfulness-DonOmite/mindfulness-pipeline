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
  <title>Privacy Policy | MindfulnessPTSD.com</title>
  <meta name="description" content="Privacy Policy for MindfulnessPTSD.com">

  <link rel="stylesheet" href="/assets/css/site.css?v=20260330a">
  <link rel="stylesheet" href="/assets/css/index-home.css?v=20260330a">
</head>

<body class="home-page">
<cfinclude template="includes/analytics.cfm">
<header class="site-header">
  <div class="container header-inner">
    <a class="brand" href="/index.cfm">MindfulnessPTSD.com</a>
    <nav class="nav" aria-label="Primary">
      <a href="/index.cfm">Home</a>
      <a href="/3-minute-reset.cfm">3-Minute Reset</a>
      <a href="/free-resources.cfm">Free Resources</a>
      <a href="/workplace-trauma-book.cfm">The Book</a>
    </nav>
  </div>
</header>

<main>
  <section class="hero">
    <div class="container">
      <div class="callout text-center">
        <span class="eyebrow">Privacy Policy</span>
        <h1>Privacy Policy</h1>
        <p class="subhead">
          Last updated: April 1, 2026
        </p>
        <p>
          This page explains what information may be collected on MindfulnessPTSD.com and how it is used.
        </p>
      </div>
    </div>
  </section>

  <section class="section">
    <div class="container">
      <div class="section-card">

        <h2>1. Information We May Collect</h2>
        <p>
          We may collect limited personal information when you voluntarily provide it, such as:
        </p>
        <ul>
          <li>Email address (for free resources, updates, or contact requests)</li>
          <li>Messages you send through email or contact inquiries</li>
        </ul>

        <p>
          We may also collect certain non-personal technical information automatically, such as:
        </p>
        <ul>
          <li>Pages visited</li>
          <li>Time spent on pages</li>
          <li>Basic browser and device information</li>
          <li>General visit and engagement data</li>
        </ul>

        <hr style="margin:2rem 0; border:none; border-top:1px solid #d9e5df;">

        <h2>2. How We Use Information</h2>
        <p>
          Information collected may be used to:
        </p>
        <ul>
          <li>Provide free resources and downloadable materials</li>
          <li>Send occasional updates, emails, or resource-related content</li>
          <li>Improve the website and understand what visitors find useful</li>
          <li>Respond to support or contact requests</li>
        </ul>

        <hr style="margin:2rem 0; border:none; border-top:1px solid #d9e5df;">

        <h2>3. Email Signups</h2>
        <p>
          If you provide your email address, it may be used to send:
        </p>
        <ul>
          <li>Free resources</li>
          <li>Helpful mindfulness and reset tools</li>
          <li>Occasional updates about new products, resources, or site content</li>
        </ul>

        <p>
          You can unsubscribe from email communications at any time.
        </p>

        <hr style="margin:2rem 0; border:none; border-top:1px solid #d9e5df;">

        <h2>4. Analytics and Site Activity</h2>
        <p>
          MindfulnessPTSD.com may use basic analytics, logging, and engagement tracking
          to understand how visitors use the site. This may include things like:
        </p>
        <ul>
          <li>Which pages are visited</li>
          <li>How long a visitor stays on a page</li>
          <li>Whether a visitor scrolls or interacts with certain pages</li>
        </ul>

        <p>
          This information is used to improve the usefulness, clarity, and performance of the site.
        </p>

        <hr style="margin:2rem 0; border:none; border-top:1px solid #d9e5df;">

        <h2>5. Sharing of Information</h2>
        <p>
          We do not sell your personal information.
        </p>

        <p>
          Information may be shared only when necessary to operate the website, deliver products or resources,
          process transactions, or comply with legal obligations.
        </p>

        <hr style="margin:2rem 0; border:none; border-top:1px solid #d9e5df;">

        <h2>6. Digital Products and Purchases</h2>
        <p>
          If you purchase a product through this site, payment processing may be handled by a third-party service.
          We do not store full payment card information directly on this website.
        </p>

        <hr style="margin:2rem 0; border:none; border-top:1px solid #d9e5df;">

        <h2>7. Third-Party Links</h2>
        <p>
          This site may contain links to third-party websites, tools, or services.
          We are not responsible for the privacy practices or content of third-party sites.
        </p>

        <hr style="margin:2rem 0; border:none; border-top:1px solid #d9e5df;">

        <h2>8. Data Security</h2>
        <p>
          Reasonable steps are taken to protect information collected through the site,
          but no website or transmission method can be guaranteed to be completely secure.
        </p>

        <hr style="margin:2rem 0; border:none; border-top:1px solid #d9e5df;">

        <h2>9. Not Medical or Crisis Care</h2>
        <p>
          MindfulnessPTSD.com provides educational and self-help information only.
          It is not medical advice, mental health treatment, crisis counseling, or emergency care.
        </p>

        <hr style="margin:2rem 0; border:none; border-top:1px solid #d9e5df;">

        <h2>10. Contact</h2>
        <p>
          If you have questions about this Privacy Policy, you can contact:
        </p>

        <p style="font-weight:700; margin-top:1rem;">
          <a href="mailto:sales@mindfulnessptsd.com">sales@mindfulnessptsd.com</a>
        </p>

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
Pages you now have either done or nearly done
Live / should exist now
/index.cfm
/3-minute-reset.cfm
/free-resources.cfm
/workplace-trauma-book.cfm
/coming-soon.cfm
/contact.cfm
/privacy-policy.cfm

That’s enough to make the site feel like a real, functioning product site, not just “one page and a dream.”

Best next move after this

Now that the skeleton is there, I’d do one of these next:

Option A — strongest business move

Build the first gated freebie:

grounding-checklist.cfm
Option B — strongest conversion move

Add a proper thank-you / download flow:

thank-you.cfm
reset-list-confirmation.cfm
Option C — strongest polish move

Do a sitewide link audit / sitemap cleanup
so every link points somewhere intentional

If you want, I can do the sitewide link audit next and give you a clean “what every page should link to” map so nothing gets orphaned.