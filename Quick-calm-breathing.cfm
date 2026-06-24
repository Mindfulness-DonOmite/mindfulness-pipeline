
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
<cfinclude template="includes/analytics.cfm">
<cfprocessingdirective pageencoding="utf-8">
<cfcontent type="text/html; charset=utf-8">
<cfsetting showdebugoutput="false">
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Quick Calm Breathing | MindfulnessPTSD.com</title>
  <meta name="description" content="A simple breathing tool for stress spikes, overload, and anxious moments.">

  <link rel="stylesheet" href="/assets/css/site.css?v=20260407a">
  <link rel="stylesheet" href="/assets/css/index-home.css?v=20260407a">
</head>
<body class="home-page">

<header class="site-header">
  <div class="container header-inner">
    <a class="brand" href="/index.cfm">MindfulnessPTSD.com</a>
    <nav class="nav" aria-label="Primary">
      <a href="/index.cfm">Home</a>
      <a href="/3-minute-reset.cfm">3-Minute Reset</a>
      <a href="/free-resources.cfm">Free Resources</a>
      <a href="/workplace-trauma-book.cfm">The Book</a>
      <a href="/contact.cfm">Contact</a>
    </nav>
  </div>
</header>

<main>
  <section class="hero">
    <div class="container">
      <div class="callout text-center">
        <span class="eyebrow">Breathing Tool</span>
        <h1>Quick Calm Breathing</h1>
        <p class="subhead">
          A simple breathing pattern for moments when stress spikes and your system starts running hot.
        </p>
        <p>
          You do not need perfect posture, a quiet room, or extra time. Just use what helps.
        </p>
      </div>
    </div>
  </section>

  <section class="section-tight">
    <div class="container">
      <div class="callout">
        <span class="eyebrow">Start here</span>
        <h2>Use a longer exhale than inhale.</h2>
        <p>
          The goal is not to take giant breaths. The goal is to slow the stress response just enough
          to help your body stop piling on more fuel.
        </p>
      </div>
    </div>
  </section>

  <section class="section">
    <div class="container">
      <div class="section-head">
        <span class="eyebrow">Main pattern</span>
        <h2>4 in, 6 out</h2>
        <p>
          This is a simple, practical rhythm that works well for many people under stress.
        </p>
      </div>

      <div class="grid-2">
        <article class="card">
          <h3>How to do it</h3>
          <ul class="simple-list">
            <li>Breathe in gently through your nose for 4</li>
            <li>Breathe out slowly for 6</li>
            <li>Repeat 3 to 5 times</li>
          </ul>
        </article>

        <article class="card">
          <h3>What to remember</h3>
          <p>
            Keep it easy. Do not force a huge inhale. A smaller, steadier breath is usually better
            than trying to “breathe perfectly.”
          </p>
        </article>
      </div>
    </div>
  </section>

  <section class="section">
    <div class="container">
      <div class="section-head">
        <span class="eyebrow">If 4 and 6 feels too long</span>
        <h2>Use the easier version</h2>
        <p>
          When your system is already overloaded, simpler is often better.
        </p>
      </div>

      <div class="grid-2">
        <article class="card">
          <h3>Easy version</h3>
          <ul class="simple-list">
            <li>Breathe in for 3</li>
            <li>Breathe out for 4</li>
            <li>Repeat a few times</li>
          </ul>
        </article>

        <article class="card">
          <h3>The key idea</h3>
          <p>
            The exact numbers matter less than this:
            <strong>let the exhale be a little longer than the inhale.</strong>
          </p>
        </article>
      </div>
    </div>
  </section>

  <section class="section">
    <div class="container">
      <div class="section-head">
        <span class="eyebrow">Use this when</span>
        <h2>Good times to use Quick Calm Breathing</h2>
      </div>

      <div class="grid-4">
        <article class="card">
          <h3>Before a meeting</h3>
          <p>Use it to settle before walking into pressure.</p>
        </article>

        <article class="card">
          <h3>After a stressful email</h3>
          <p>Use it before reacting or sending something too fast.</p>
        </article>

        <article class="card">
          <h3>When your chest feels tight</h3>
          <p>Use it as a small interrupt when stress starts climbing.</p>
        </article>

        <article class="card">
          <h3>When thoughts are speeding up</h3>
          <p>Use it to slow the physical side of the spiral first.</p>
        </article>
      </div>
    </div>
  </section>

  <section class="section-tight">
    <div class="container">
      <div class="callout">
        <span class="eyebrow">Important note</span>
        <h2>If breathing makes you feel worse, stop.</h2>
        <p>
          Some people do not respond well to structured breathing during high stress. If that happens,
          switch to grounding instead: feet on the floor, look around the room, and orient to what is real.
        </p>

        <div class="hero-actions">
          <a class="btn btn-primary" href="/grounding-checklist.cfm">Use the Grounding Checklist</a>
          <a class="btn btn-secondary" href="/3-minute-reset.cfm">Try the 3-Minute Reset</a>
        </div>
      </div>
    </div>
  </section>

  <section class="section-tight">
    <div class="container">
      <div class="callout text-center">
        <span class="eyebrow">More support</span>
        <h2>Build a small reset toolkit</h2>
        <p>
          You do not need one perfect tool. It helps to have a few simple options you can use in different situations.
        </p>

        <div class="hero-actions" style="justify-content:center;">
          <a class="btn btn-primary" href="/free-resources.cfm">More Free Resources</a>
          <a class="btn btn-secondary" href="/workplace-trauma-book.cfm">Explore the Book</a>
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